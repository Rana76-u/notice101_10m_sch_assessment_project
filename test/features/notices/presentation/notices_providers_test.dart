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

  test('filter selectors include the expanded read item in Unread', () async {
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
    expect(container.read(visibleNoticesProvider).map((notice) => notice.id), [
      'exam-unread',
      'exam-read',
    ]);

    container
        .read(noticeFilterControllerProvider.notifier)
        .select(NoticeFilter.classes);
    expect(container.read(visibleNoticesProvider).map((notice) => notice.id), [
      'class-read',
    ]);

    container
        .read(expandedNoticeControllerProvider.notifier)
        .setExpandedId('exam-read');
    container
        .read(noticeFilterControllerProvider.notifier)
        .select(NoticeFilter.unread);
    expect(container.read(visibleNoticesProvider).map((notice) => notice.id), [
      'exam-unread',
      'exam-read',
    ]);
    expect(container.read(unreadCountProvider), 1);
  });
}

class _FakeNoticesRepository implements NoticesRepository {
  _FakeNoticesRepository({this.failure});

  final NoticesFailure? failure;
  int fetchCalls = 0;
  Future<NoticesSnapshot> Function()? nextFetch;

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
    return Future<NoticesSnapshot>.value(_snapshot);
  }

  @override
  Future<void> markAllRead(Iterable<String> ids) async {}

  @override
  Future<void> markRead(String id) async {}

  @override
  Future<void> markUnread(String id) async {}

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
