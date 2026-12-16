import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:notice_101/core/config/provider_retry.dart';
import 'package:notice_101/core/error/failure.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/entities/notices_snapshot.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';

part 'notices_providers.freezed.dart';
part 'notices_providers.g.dart';

enum NoticeFilter { all, unread, exams, classes }

enum SaveFailureKind { single, unread, all }

@freezed
abstract class NoticesData with _$NoticesData {
  const factory NoticesData({
    required List<Notice> notices,
    required DateTime serverTime,
    required Duration serverUtcOffset,
    @Default(<String>{}) Set<String> pendingIds,
    @Default(false) bool markAllPending,
  }) = _NoticesData;
}

sealed class NoticesEffect {
  const NoticesEffect({required this.id});

  final int id;
}

final class SaveFailed extends NoticesEffect {
  const SaveFailed({required super.id, required this.kind, required this.ids});

  final SaveFailureKind kind;
  final List<String> ids;
}

final class RefreshFailed extends NoticesEffect {
  const RefreshFailed({required super.id});
}

@Riverpod(keepAlive: true)
NoticesRepository noticesRepository(Ref ref) {
  throw StateError('Override noticesRepositoryProvider in app/di.dart.');
}

@Riverpod(keepAlive: true, retry: noRetry)
class NoticesController extends _$NoticesController {
  // Prevent a late failure from undoing a newer change to the same notice.
  final _readVersions = <String, int>{};
  Set<String> _pendingMarkAllIds = <String>{};

  @override
  Future<NoticesData> build() async {
    final snapshot = await ref.watch(noticesRepositoryProvider).fetchNotices();
    return _fromSnapshot(snapshot);
  }

  Future<void> markRead(String id, {bool allowPending = false}) async {
    final current = state.value;
    if (current == null || (!allowPending && current.pendingIds.contains(id))) {
      return;
    }

    final notice = _findNotice(current.notices, id);
    if (notice == null || notice.isRead) {
      return;
    }

    final version = _setNoticeRead(id, isRead: true, pending: true);
    try {
      await ref.read(noticesRepositoryProvider).markRead(id);
      if (!ref.mounted) {
        return;
      }
      _finishMarkRead(id, version, targetIsRead: true, rollback: false);
    } on NoticesFailure {
      if (!ref.mounted) {
        return;
      }
      _finishMarkRead(id, version, targetIsRead: true, rollback: true);
      if (ref.read(expandedNoticeControllerProvider) == id) {
        ref.read(expandedNoticeControllerProvider.notifier).setExpandedId(null);
      }
      ref.read(noticesEffectsProvider.notifier).emitSaveFailed(
        SaveFailureKind.single,
        [id],
      );
    }
  }

  Future<void> markUnread(String id, {bool allowPending = false}) async {
    final current = state.value;
    if (current == null || (!allowPending && current.pendingIds.contains(id))) {
      return;
    }

    final notice = _findNotice(current.notices, id);
    if (notice == null || !notice.isRead) {
      return;
    }

    final version = _setNoticeRead(id, isRead: false, pending: true);
    try {
      await ref.read(noticesRepositoryProvider).markUnread(id);
      if (!ref.mounted) {
        return;
      }
      _finishMarkRead(id, version, targetIsRead: false, rollback: false);
    } on NoticesFailure {
      if (!ref.mounted) {
        return;
      }
      _finishMarkRead(id, version, targetIsRead: false, rollback: true);
      ref.read(noticesEffectsProvider.notifier).emitSaveFailed(
        SaveFailureKind.unread,
        [id],
      );
    }
  }

  Future<void> markAllRead() async {
    final current = state.value;
    if (current == null || current.markAllPending) {
      return;
    }

    final ids = current.notices
        .where((notice) => !notice.isRead)
        .map((notice) => notice.id)
        .toList(growable: false);
    if (ids.isEmpty) {
      return;
    }

    final versions = <String, int>{};
    for (final id in ids) {
      final version = (_readVersions[id] ?? 0) + 1;
      _readVersions[id] = version;
      versions[id] = version;
    }
    _pendingMarkAllIds = ids.toSet();
    final idSet = ids.toSet();
    state = AsyncData(
      current.copyWith(
        notices: current.notices
            .map(
              (notice) => idSet.contains(notice.id)
                  ? notice.copyWith(isRead: true)
                  : notice,
            )
            .toList(growable: false),
        markAllPending: true,
      ),
    );

    try {
      await ref.read(noticesRepositoryProvider).markAllRead(ids);
      if (!ref.mounted) {
        return;
      }
      _finishMarkAll(ids, versions, rollback: false);
    } on NoticesFailure {
      if (!ref.mounted) {
        return;
      }
      _finishMarkAll(ids, versions, rollback: true);
      ref
          .read(noticesEffectsProvider.notifier)
          .emitSaveFailed(SaveFailureKind.all, ids);
    }
  }

  Future<void> reload() async {
    state = const AsyncLoading<NoticesData>();
    try {
      final snapshot = await ref.read(noticesRepositoryProvider).fetchNotices();
      if (!ref.mounted) {
        return;
      }
      state = AsyncData(_fromSnapshot(snapshot));
    } on NoticesFailure catch (error, stackTrace) {
      if (ref.mounted) {
        state = AsyncError(error, stackTrace);
      }
    } catch (error, stackTrace) {
      if (ref.mounted) {
        state = AsyncError(error, stackTrace);
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  Future<void> refresh() async {
    final previous = state.value;
    if (previous == null) {
      await reload();
      return;
    }

    state = const AsyncLoading<NoticesData>();
    try {
      final snapshot = await ref.read(noticesRepositoryProvider).fetchNotices();
      if (!ref.mounted) {
        return;
      }
      final latest = state.value ?? previous;
      state = AsyncData(_fromSnapshot(snapshot, previous: latest));
    } on NoticesFailure {
      if (!ref.mounted) {
        return;
      }
      state = AsyncData(state.value ?? previous);
      ref.read(noticesEffectsProvider.notifier).emitRefreshFailed();
    } catch (error, stackTrace) {
      if (ref.mounted) {
        state = AsyncData(state.value ?? previous);
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  NoticesData _fromSnapshot(NoticesSnapshot snapshot, {NoticesData? previous}) {
    final previousById = <String, Notice>{
      for (final notice in previous?.notices ?? const <Notice>[])
        notice.id: notice,
    };
    final notices = snapshot.notices
        .map((notice) {
          final hasPendingRead =
              previous != null &&
              (previous.pendingIds.contains(notice.id) ||
                  previous.markAllPending &&
                      _pendingMarkAllIds.contains(notice.id));
          if (!hasPendingRead) {
            return notice;
          }
          return notice.copyWith(
            isRead: previousById[notice.id]?.isRead ?? notice.isRead,
          );
        })
        .toList(growable: false);

    return NoticesData(
      notices: notices,
      serverTime: snapshot.serverTime,
      serverUtcOffset: snapshot.serverUtcOffset,
      pendingIds: previous?.pendingIds ?? const <String>{},
      markAllPending: previous?.markAllPending ?? false,
    );
  }

  void _finishMarkAll(
    List<String> ids,
    Map<String, int> versions, {
    required bool rollback,
  }) {
    final current = state.value;
    if (current == null) {
      _pendingMarkAllIds = <String>{};
      return;
    }

    final rollbackIds = <String>{};
    if (rollback) {
      for (final id in ids) {
        final notice = _findNotice(current.notices, id);
        if (!current.pendingIds.contains(id) &&
            _readVersions[id] == versions[id] &&
            (notice?.isRead ?? false)) {
          rollbackIds.add(id);
          _readVersions[id] = versions[id]! + 1;
        }
      }
    }

    _pendingMarkAllIds = <String>{};
    state = AsyncData(
      current.copyWith(
        notices: rollbackIds.isEmpty
            ? current.notices
            : current.notices
                  .map(
                    (notice) => rollbackIds.contains(notice.id)
                        ? notice.copyWith(isRead: false)
                        : notice,
                  )
                  .toList(growable: false),
        markAllPending: false,
      ),
    );
  }

  int _setNoticeRead(String id, {required bool isRead, required bool pending}) {
    final current = state.value!;
    final version = (_readVersions[id] ?? 0) + 1;
    _readVersions[id] = version;
    final pendingIds = {...current.pendingIds};
    if (pending) {
      pendingIds.add(id);
    } else {
      pendingIds.remove(id);
    }
    state = AsyncData(
      current.copyWith(
        notices: current.notices
            .map(
              (notice) =>
                  notice.id == id ? notice.copyWith(isRead: isRead) : notice,
            )
            .toList(growable: false),
        pendingIds: pendingIds,
      ),
    );
    return version;
  }

  void _finishMarkRead(
    String id,
    int version, {
    required bool targetIsRead,
    required bool rollback,
  }) {
    final current = state.value;
    if (current == null) {
      return;
    }

    final ownsUpdate = _readVersions[id] == version;
    final notice = _findNotice(current.notices, id);
    final shouldRollback =
        rollback && ownsUpdate && (notice?.isRead == targetIsRead);
    final pendingIds = {...current.pendingIds};
    if (ownsUpdate) {
      pendingIds.remove(id);
    }
    if (shouldRollback) {
      _readVersions[id] = version + 1;
    }
    state = AsyncData(
      current.copyWith(
        notices: shouldRollback
            ? current.notices
                  .map(
                    (notice) => notice.id == id
                        ? notice.copyWith(isRead: !targetIsRead)
                        : notice,
                  )
                  .toList(growable: false)
            : current.notices,
        pendingIds: pendingIds,
      ),
    );
  }
}

Notice? _findNotice(List<Notice> notices, String id) {
  for (final notice in notices) {
    if (notice.id == id) {
      return notice;
    }
  }
  return null;
}

@Riverpod(keepAlive: true)
class NoticeFilterController extends _$NoticeFilterController {
  @override
  NoticeFilter build() => NoticeFilter.all;

  void select(NoticeFilter filter) {
    if (filter == state) {
      return;
    }

    ref.read(expandedNoticeControllerProvider.notifier).setExpandedId(null);
    state = filter;
  }
}

@Riverpod(keepAlive: true)
class ExpandedNoticeController extends _$ExpandedNoticeController {
  @override
  String? build() => null;

  void setExpandedId(String? id) {
    state = id;
  }
}

@Riverpod(keepAlive: true)
int unreadCount(Ref ref) {
  final notices = ref.watch(
    noticesControllerProvider.select(
      (value) => value.value?.notices ?? const <Notice>[],
    ),
  );
  return notices.where((notice) => !notice.isRead).length;
}

@Riverpod(keepAlive: true)
List<Notice> visibleNotices(Ref ref) {
  final notices = ref.watch(
    noticesControllerProvider.select(
      (value) => value.value?.notices ?? const <Notice>[],
    ),
  );
  final filter = ref.watch(noticeFilterControllerProvider);
  final expandedId = ref.watch(expandedNoticeControllerProvider);

  return notices
      .where((notice) {
        if (notice.id == expandedId) {
          return true;
        }
        return switch (filter) {
          NoticeFilter.all => true,
          NoticeFilter.unread => !notice.isRead,
          NoticeFilter.exams => notice.category == NoticeCategory.exams,
          NoticeFilter.classes => notice.category == NoticeCategory.classes,
        };
      })
      .toList(growable: false);
}

@Riverpod(keepAlive: true)
class NoticesEffects extends _$NoticesEffects {
  var _nextId = 0;

  @override
  NoticesEffect? build() => null;

  void emitRefreshFailed() {
    state = RefreshFailed(id: ++_nextId);
  }

  void emitSaveFailed(SaveFailureKind kind, Iterable<String> ids) {
    state = SaveFailed(id: ++_nextId, kind: kind, ids: ids.toList());
  }

  void clear() {
    state = null;
  }
}
