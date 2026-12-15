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

enum SaveFailureKind { single, all }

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
  @override
  Future<NoticesData> build() async {
    final snapshot = await ref.watch(noticesRepositoryProvider).fetchNotices();
    return _fromSnapshot(snapshot);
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
      state = AsyncData(_fromSnapshot(snapshot, previous: previous));
    } on NoticesFailure {
      if (!ref.mounted) {
        return;
      }
      state = AsyncData(previous);
      ref.read(noticesEffectsProvider.notifier).emitRefreshFailed();
    } catch (error, stackTrace) {
      if (ref.mounted) {
        state = AsyncData(previous);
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
          if (previous == null || !previous.pendingIds.contains(notice.id)) {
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
}

@Riverpod(keepAlive: true)
class NoticeFilterController extends _$NoticeFilterController {
  @override
  NoticeFilter build() => NoticeFilter.all;

  void select(NoticeFilter filter) {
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
        return switch (filter) {
          NoticeFilter.all => true,
          NoticeFilter.unread => !notice.isRead || notice.id == expandedId,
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
