import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:notice_101/core/error/failure.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/entities/notices_snapshot.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';

void main() {
  test('offline initial load retries from loading after reconnect', () async {
    final repository = _FakeNoticesRepository(failure: const NetworkFailure());
    final container = ProviderContainer(
      overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    await expectLater(
      container.read(noticesControllerProvider.future),
      throwsA(anything),
    );
    expect(container.read(noticesControllerProvider).hasError, isTrue);

    final reconnectResult = Completer<NoticesSnapshot>();
    repository.nextFetch = () => reconnectResult.future;
    final reload = container.read(noticesControllerProvider.notifier).reload();

    final loading = container.read(noticesControllerProvider);
    expect(loading.isLoading, isTrue);
    expect(loading.value, isNull);

    reconnectResult.complete(_FakeNoticesRepository._snapshot);
    await reload;

    expect(container.read(noticesControllerProvider).hasValue, isTrue);
    expect(
      container.read(noticesControllerProvider).requireValue.notices,
      isNotEmpty,
    );
  });

  test('a failed initial load reaches AsyncError without retrying', () async {
    final repository = _FakeNoticesRepository(failure: const NetworkFailure());
    final container = ProviderContainer(
      overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(
      noticesControllerProvider,
      (_, _) {},
      fireImmediately: true,
    );
    addTearDown(subscription.close);

    await expectLater(
      container.read(noticesControllerProvider.future),
      throwsA(anything),
    );

    expect(container.read(noticesControllerProvider).hasError, isTrue);
    expect(repository.fetchCalls, 1);
  });

  test('refresh keeps current data while loading and after failure', () async {
    final repository = _FakeNoticesRepository();
    final container = ProviderContainer(
      overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(noticesControllerProvider.future);
    final original = container.read(noticesControllerProvider).requireValue;
    final refreshResult = Completer<NoticesSnapshot>();
    repository.nextFetch = () => refreshResult.future;

    final refresh = container
        .read(noticesControllerProvider.notifier)
        .refresh();

    final loading = container.read(noticesControllerProvider);
    expect(loading.isLoading, isTrue);
    expect(loading.value, same(original));
    refreshResult.completeError(const ServerFailure());
    await refresh;

    expect(
      container.read(noticesControllerProvider).requireValue,
      same(original),
    );
    expect(container.read(noticesEffectsProvider), isA<RefreshFailed>());
  });

  test('reload enters loading and fetches a fresh snapshot', () async {
    final repository = _FakeNoticesRepository();
    final container = ProviderContainer(
      overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(noticesControllerProvider.future);
    final nextSnapshot = _FakeNoticesRepository._snapshot.copyWith(
      serverTime: DateTime.utc(2026, 12, 10),
    );
    final reloadResult = Completer<NoticesSnapshot>();
    repository.nextFetch = () => reloadResult.future;

    final reload = container.read(noticesControllerProvider.notifier).reload();
    expect(container.read(noticesControllerProvider).isLoading, isTrue);
    expect(container.read(noticesControllerProvider).value, isNotNull);
    reloadResult.complete(nextSnapshot);
    await reload;

    expect(repository.fetchCalls, 2);
    expect(
      container.read(noticesControllerProvider).requireValue.serverTime,
      nextSnapshot.serverTime,
    );
  });

  test(
    'changing filters collapses the expanded item and filters strictly',
    () async {
      final repository = _FakeNoticesRepository();
      final container = ProviderContainer(
        overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      await container.read(noticesControllerProvider.future);

      expect(container.read(visibleNoticesProvider), hasLength(3));
      container
          .read(noticeFilterControllerProvider.notifier)
          .select(NoticeFilter.exams);
      expect(
        container.read(visibleNoticesProvider).map((notice) => notice.id),
        ['exam-unread', 'exam-read'],
      );

      container
          .read(expandedNoticeControllerProvider.notifier)
          .setExpandedId('exam-read');
      container
          .read(noticeFilterControllerProvider.notifier)
          .select(NoticeFilter.classes);
      expect(container.read(expandedNoticeControllerProvider), isNull);
      expect(
        container.read(visibleNoticesProvider).map((notice) => notice.id),
        ['class-read'],
      );

      container
          .read(noticeFilterControllerProvider.notifier)
          .select(NoticeFilter.unread);
      expect(
        container.read(visibleNoticesProvider).map((notice) => notice.id),
        ['exam-unread'],
      );
      expect(container.read(unreadCountProvider), 1);
    },
  );

  test(
    'markRead updates immediately and ignores duplicate in-flight calls',
    () async {
      final repository = _FakeNoticesRepository();
      final saveResult = Completer<void>();
      repository.nextMarkRead = (_) => saveResult.future;
      final container = ProviderContainer(
        overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      await container.read(noticesControllerProvider.future);
      container
          .read(expandedNoticeControllerProvider.notifier)
          .setExpandedId('exam-unread');
      final controller = container.read(noticesControllerProvider.notifier);

      final save = controller.markRead('exam-unread');

      final optimistic = container.read(noticesControllerProvider).requireValue;
      expect(_noticeById(optimistic.notices, 'exam-unread').isRead, isTrue);
      expect(optimistic.pendingIds, contains('exam-unread'));
      expect(container.read(unreadCountProvider), 0);

      await controller.markRead('exam-unread');
      expect(repository.markReadCalls, 1);
      saveResult.complete();
      await save;

      final saved = container.read(noticesControllerProvider).requireValue;
      expect(_noticeById(saved.notices, 'exam-unread').isRead, isTrue);
      expect(saved.pendingIds, isEmpty);
      expect(container.read(unreadCountProvider), 0);
      expect(container.read(expandedNoticeControllerProvider), 'exam-unread');
      expect(container.read(noticesEffectsProvider), isNull);
    },
  );

  test('markUnread updates immediately and undo reverses it', () async {
    final repository = _FakeNoticesRepository();
    final container = ProviderContainer(
      overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(noticesControllerProvider.future);

    final controller = container.read(noticesControllerProvider.notifier);
    await controller.markUnread('exam-read');

    var state = container.read(noticesControllerProvider).requireValue;
    expect(_noticeById(state.notices, 'exam-read').isRead, isFalse);
    expect(container.read(unreadCountProvider), 2);
    expect(repository.markUnreadCalls, 1);

    await controller.markRead('exam-read', allowPending: true);

    state = container.read(noticesControllerProvider).requireValue;
    expect(_noticeById(state.notices, 'exam-read').isRead, isTrue);
    expect(container.read(unreadCountProvider), 1);
  });

  test(
    'failed markRead rolls back, collapses, and emits a retry effect',
    () async {
      final repository = _FakeNoticesRepository();
      final saveResult = Completer<void>();
      repository.nextMarkRead = (_) => saveResult.future;
      final container = ProviderContainer(
        overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      await container.read(noticesControllerProvider.future);
      container
          .read(expandedNoticeControllerProvider.notifier)
          .setExpandedId('exam-unread');

      final controller = container.read(noticesControllerProvider.notifier);
      final save = controller.markRead('exam-unread');
      expect(container.read(unreadCountProvider), 0);
      saveResult.completeError(const ServerFailure());
      await save;

      final restored = container.read(noticesControllerProvider).requireValue;
      expect(_noticeById(restored.notices, 'exam-unread').isRead, isFalse);
      expect(restored.pendingIds, isEmpty);
      expect(container.read(unreadCountProvider), 1);
      expect(container.read(expandedNoticeControllerProvider), isNull);
      final effect = container.read(noticesEffectsProvider);
      final saveFailed = effect! as SaveFailed;
      expect(saveFailed.kind, SaveFailureKind.single);
      expect(saveFailed.ids, ['exam-unread']);

      final retry = controller.markRead('exam-unread');
      expect(container.read(unreadCountProvider), 0);
      expect(container.read(expandedNoticeControllerProvider), isNull);
      await retry;
      final retried = container.read(noticesControllerProvider).requireValue;
      expect(_noticeById(retried.notices, 'exam-unread').isRead, isTrue);
      expect(retried.pendingIds, isEmpty);
      expect(container.read(unreadCountProvider), 0);
    },
  );

  test(
    'markRead rollback preserves refreshed notices after a concurrent refresh',
    () async {
      final repository = _FakeNoticesRepository();
      final saveResult = Completer<void>();
      repository.nextMarkRead = (_) => saveResult.future;
      final container = ProviderContainer(
        overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      await container.read(noticesControllerProvider.future);
      final controller = container.read(noticesControllerProvider.notifier);

      final save = controller.markRead('exam-unread');
      final refreshedSnapshot = _FakeNoticesRepository._snapshot.copyWith(
        notices: [
          _FakeNoticesRepository._notice(
            'exam-unread',
            NoticeCategory.exams,
            isRead: false,
          ).copyWith(titleEn: 'Updated exam notice'),
          _FakeNoticesRepository._notice(
            'class-read',
            NoticeCategory.classes,
            isRead: false,
          ).copyWith(titleEn: 'Updated class notice'),
        ],
      );
      repository.nextFetch = () => Future.value(refreshedSnapshot);
      await controller.refresh();
      saveResult.completeError(const ServerFailure());
      await save;

      final refreshed = container.read(noticesControllerProvider).requireValue;
      expect(refreshed.notices.map((notice) => notice.id), [
        'exam-unread',
        'class-read',
      ]);
      expect(refreshed.notices.first.titleEn, 'Updated exam notice');
      expect(refreshed.notices.first.isRead, isFalse);
      expect(refreshed.notices.last.titleEn, 'Updated class notice');
      expect(refreshed.notices.last.isRead, isFalse);
      expect(refreshed.pendingIds, isEmpty);
    },
  );

  test(
    'markAllRead updates all unread notices once and clears its pending flag',
    () async {
      final repository = _FakeNoticesRepository();
      final saveResult = Completer<void>();
      repository.nextMarkAll = (_) => saveResult.future;
      final container = ProviderContainer(
        overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      await container.read(noticesControllerProvider.future);
      final controller = container.read(noticesControllerProvider.notifier);

      final save = controller.markAllRead();

      final optimistic = container.read(noticesControllerProvider).requireValue;
      expect(_unreadIds(optimistic.notices), isEmpty);
      expect(optimistic.markAllPending, isTrue);
      expect(container.read(unreadCountProvider), 0);
      await controller.markAllRead();
      expect(repository.markAllCalls, 1);
      expect(repository.markAllRequests.single, ['exam-unread']);

      saveResult.complete();
      await save;
      final saved = container.read(noticesControllerProvider).requireValue;
      expect(_unreadIds(saved.notices), isEmpty);
      expect(saved.markAllPending, isFalse);
      expect(container.read(unreadCountProvider), 0);

      await controller.markAllRead();
      expect(repository.markAllCalls, 1);
    },
  );

  test(
    'failed markAllRead restores only its snapshot after a refresh',
    () async {
      final repository = _FakeNoticesRepository();
      final saveResult = Completer<void>();
      repository.nextMarkAll = (_) => saveResult.future;
      final container = ProviderContainer(
        overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      await container.read(noticesControllerProvider.future);
      final controller = container.read(noticesControllerProvider.notifier);

      final save = controller.markAllRead();
      final refreshedSnapshot = _FakeNoticesRepository._snapshot.copyWith(
        notices: [
          _FakeNoticesRepository._notice(
            'exam-unread',
            NoticeCategory.exams,
            isRead: false,
          ).copyWith(titleEn: 'Refreshed snapshot notice'),
          _FakeNoticesRepository._notice(
            'exam-read',
            NoticeCategory.exams,
            isRead: false,
          ),
          _FakeNoticesRepository._notice(
            'class-read',
            NoticeCategory.classes,
            isRead: true,
          ),
          _FakeNoticesRepository._notice(
            'late-unread',
            NoticeCategory.general,
            isRead: false,
          ),
        ],
      );
      repository.nextFetch = () => Future.value(refreshedSnapshot);
      await controller.refresh();
      expect(
        container.read(noticesControllerProvider).requireValue.markAllPending,
        isTrue,
      );
      expect(
        _noticeById(
          container.read(noticesControllerProvider).requireValue.notices,
          'exam-unread',
        ).isRead,
        isTrue,
      );

      saveResult.completeError(const ServerFailure());
      await save;

      final restored = container.read(noticesControllerProvider).requireValue;
      expect(restored.markAllPending, isFalse);
      expect(_noticeById(restored.notices, 'exam-unread').isRead, isFalse);
      expect(
        _noticeById(restored.notices, 'exam-unread').titleEn,
        'Refreshed snapshot notice',
      );
      expect(_noticeById(restored.notices, 'exam-read').isRead, isFalse);
      expect(_noticeById(restored.notices, 'class-read').isRead, isTrue);
      expect(_noticeById(restored.notices, 'late-unread').isRead, isFalse);
      final effect = container.read(noticesEffectsProvider) as SaveFailed;
      expect(effect.kind, SaveFailureKind.all);
      expect(effect.ids, ['exam-unread']);
      expect(container.read(unreadCountProvider), 3);
    },
  );

  test(
    'markAllRead excludes an in-flight single save and is single-flight',
    () async {
      final repository = _FakeNoticesRepository()
        ..responseSnapshot = _FakeNoticesRepository._snapshot.copyWith(
          notices: [
            ..._FakeNoticesRepository._snapshot.notices,
            _FakeNoticesRepository._notice(
              'class-unread',
              NoticeCategory.classes,
              isRead: false,
            ),
          ],
        );
      final singleSaveResult = Completer<void>();
      final allSaveResult = Completer<void>();
      repository.nextMarkRead = (_) => singleSaveResult.future;
      repository.nextMarkAll = (_) => allSaveResult.future;
      final container = ProviderContainer(
        overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      await container.read(noticesControllerProvider.future);
      final controller = container.read(noticesControllerProvider.notifier);

      final singleSave = controller.markRead('exam-unread');
      final allSave = controller.markAllRead();
      await controller.markAllRead();

      expect(repository.markReadCalls, 1);
      expect(repository.markAllCalls, 1);
      expect(repository.markAllRequests.single, ['class-unread']);
      expect(
        container.read(noticesControllerProvider).requireValue.pendingIds,
        contains('exam-unread'),
      );

      allSaveResult.completeError(const ServerFailure());
      await allSave;
      var current = container.read(noticesControllerProvider).requireValue;
      expect(current.markAllPending, isFalse);
      expect(_noticeById(current.notices, 'exam-unread').isRead, isTrue);
      expect(_noticeById(current.notices, 'class-unread').isRead, isFalse);
      expect(current.pendingIds, contains('exam-unread'));

      singleSaveResult.complete();
      await singleSave;
      current = container.read(noticesControllerProvider).requireValue;
      expect(_noticeById(current.notices, 'exam-unread').isRead, isTrue);
      expect(current.pendingIds, isEmpty);
    },
  );

  test('markAllRead is a no-op when every notice is already read', () async {
    final repository = _FakeNoticesRepository()
      ..responseSnapshot = _FakeNoticesRepository._snapshot.copyWith(
        notices: [
          for (final notice in _FakeNoticesRepository._snapshot.notices)
            notice.copyWith(isRead: true),
        ],
      );
    final container = ProviderContainer(
      overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(noticesControllerProvider.future);
    final before = container.read(noticesControllerProvider).requireValue;

    await container.read(noticesControllerProvider.notifier).markAllRead();

    expect(repository.markAllCalls, 0);
    expect(
      container.read(noticesControllerProvider).requireValue,
      same(before),
    );
    expect(container.read(noticesEffectsProvider), isNull);
  });
}

class _FakeNoticesRepository implements NoticesRepository {
  _FakeNoticesRepository({this.failure});

  final NoticesFailure? failure;
  int fetchCalls = 0;
  int markReadCalls = 0;
  int markUnreadCalls = 0;
  int markAllCalls = 0;
  List<List<String>> markAllRequests = [];
  NoticesSnapshot? responseSnapshot;
  Future<NoticesSnapshot> Function()? nextFetch;
  Future<void> Function(String id)? nextMarkRead;
  Future<void> Function(List<String> ids)? nextMarkAll;

  @override
  Future<NoticesSnapshot> fetchNotices() {
    fetchCalls++;
    final queuedFetch = nextFetch;
    nextFetch = null;
    if (queuedFetch != null) {
      return queuedFetch();
    }
    if (failure case final error?) {
      return Future<NoticesSnapshot>.error(error);
    }
    return Future<NoticesSnapshot>.value(responseSnapshot ?? _snapshot);
  }

  @override
  Future<void> markAllRead(Iterable<String> ids) {
    markAllCalls++;
    final idList = ids.toList();
    markAllRequests.add(idList);
    final queuedSave = nextMarkAll;
    nextMarkAll = null;
    return queuedSave?.call(idList) ?? Future<void>.value();
  }

  @override
  Future<void> markRead(String id) {
    markReadCalls++;
    final queuedSave = nextMarkRead;
    nextMarkRead = null;
    return queuedSave?.call(id) ?? Future<void>.value();
  }

  @override
  Future<void> markUnread(String id) async {
    markUnreadCalls++;
  }

  static final _snapshot = NoticesSnapshot(
    notices: [
      _notice('exam-unread', NoticeCategory.exams, isRead: false),
      _notice('exam-read', NoticeCategory.exams, isRead: true),
      _notice('class-read', NoticeCategory.classes, isRead: true),
    ],
    serverTime: DateTime.utc(2026, 12, 9),
    serverUtcOffset: const Duration(hours: 6),
  );

  static Notice _notice(
    String id,
    NoticeCategory category, {
    required bool isRead,
  }) => Notice(
    id: id,
    category: category,
    titleEn: id,
    titleBn: id,
    bodyEn: id,
    bodyBn: id,
    publishedAt: DateTime.utc(2026, 12, 9),
    isRead: isRead,
  );
}

Notice _noticeById(List<Notice> notices, String id) =>
    notices.singleWhere((notice) => notice.id == id);

List<String> _unreadIds(List<Notice> notices) => [
  for (final notice in notices)
    if (!notice.isRead) notice.id,
];
