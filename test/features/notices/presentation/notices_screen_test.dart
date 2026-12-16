import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notice_101/core/error/failure.dart';
import 'package:notice_101/core/theme/theme_data.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/entities/notices_snapshot.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';
import 'package:notice_101/features/notices/presentation/screens/notices_screen.dart';
import 'package:notice_101/features/notices/presentation/widgets/state_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  var localizedInitialized = false;

  Future<void> ensureLocalized() async {
    SharedPreferences.setMockInitialValues({});
    if (!localizedInitialized) {
      await EasyLocalization.ensureInitialized();
      localizedInitialized = true;
    }
  }

  testWidgets(
    'filtering closes the expanded item and retry preserves loading UI',
    (tester) async {
      await ensureLocalized();
      final repository = _FakeNoticesRepository();
      final container = ProviderContainer(
        overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      await _pumpScreen(tester, container);
      await container.read(noticesControllerProvider.future);
      await tester.pump();

      expect(find.text('Exam routine published'), findsOneWidget);
      expect(find.text('New'), findsNWidgets(2));
      expect(find.text('2'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('notice_card_exam')));
      await tester.pump();

      expect(container.read(expandedNoticeControllerProvider), 'exam');
      expect(container.read(unreadCountProvider), 1);
      expect(find.text('New'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('notice_body_skeleton')),
        findsOneWidget,
      );
      expect(find.text('The exam routine is available.'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('filter_classes')));
      await tester.pump();

      expect(container.read(expandedNoticeControllerProvider), isNull);
      expect(find.byKey(const ValueKey('notice_card_exam')), findsNothing);
      expect(find.byKey(const ValueKey('notice_card_class')), findsOneWidget);
      expect(find.byKey(const ValueKey('notice_body_skeleton')), findsNothing);
      expect(find.text('The exam routine is available.'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('notice_card_class')));
      await tester.pump();

      expect(container.read(expandedNoticeControllerProvider), 'class');
      expect(
        find.byKey(const ValueKey('notice_body_skeleton')),
        findsOneWidget,
      );
      expect(find.text('The class is available.'), findsNothing);
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('The class is available.'), findsOneWidget);
      expect(find.text('The exam routine is available.'), findsNothing);

      await tester.drag(find.byType(ListView), const Offset(0, 300));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(repository.fetchCalls, 2);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      final initialFetch = Completer<NoticesSnapshot>();
      final errorRepository = _FakeNoticesRepository()
        ..nextFetch = () => initialFetch.future;
      final errorContainer = ProviderContainer(
        overrides: [
          noticesRepositoryProvider.overrideWithValue(errorRepository),
        ],
      );
      addTearDown(errorContainer.dispose);
      await _pumpScreen(tester, errorContainer);

      final initialLoad = errorContainer.read(noticesControllerProvider.future);
      initialFetch.completeError(const NetworkFailure());
      await expectLater(initialLoad, throwsA(isA<NetworkFailure>()));
      await tester.pumpAndSettle();

      expect(errorContainer.read(noticesControllerProvider).hasError, isTrue);
      expect(find.byType(StateView), findsOneWidget);
      expect(find.text("Couldn't load notices"), findsOneWidget);

      final retryFetch = Completer<NoticesSnapshot>();
      errorRepository.nextFetch = () => retryFetch.future;
      final reload = errorContainer
          .read(noticesControllerProvider.notifier)
          .reload();
      await tester.pump();

      expect(find.byKey(const ValueKey('skeleton_list')), findsOneWidget);
      expect(find.text("Couldn't load notices"), findsNothing);

      retryFetch.completeError(const NetworkFailure());
      await reload;
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('skeleton_list')), findsNothing);
      expect(find.text("Couldn't load notices"), findsOneWidget);
    },
  );
}

Future<void> _pumpScreen(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        fallbackLocale: const Locale('en'),
        path: 'assets/translations',
        saveLocale: false,
        startLocale: const Locale('en'),
        child: Builder(
          builder: (context) => MaterialApp(
            theme: noticeLightTheme(),
            darkTheme: noticeDarkTheme(),
            supportedLocales: context.supportedLocales,
            localizationsDelegates: [
              context.localizationDelegates.first,
              ...GlobalMaterialLocalizations.delegates,
            ],
            locale: context.locale,
            home: const NoticesScreen(),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 500));
}

class _FakeNoticesRepository implements NoticesRepository {
  int fetchCalls = 0;
  Future<NoticesSnapshot> Function()? nextFetch;

  @override
  Future<NoticesSnapshot> fetchNotices() {
    fetchCalls++;
    final fetch = nextFetch;
    nextFetch = null;
    if (fetch != null) {
      return fetch();
    }
    return Future.value(_snapshot);
  }

  @override
  Future<void> markRead(String id) async {}

  @override
  Future<void> markAllRead(Iterable<String> ids) async {}

  @override
  Future<void> markUnread(String id) async {}

  static final _snapshot = NoticesSnapshot(
    notices: [
      Notice(
        id: 'exam',
        category: NoticeCategory.exams,
        titleEn: 'Exam routine published',
        titleBn: 'পরীক্ষার রুটিন',
        bodyEn: 'The exam routine is available.',
        bodyBn: 'পরীক্ষার রুটিন পাওয়া যাচ্ছে।',
        publishedAt: DateTime.utc(2026, 12, 9, 6),
        isRead: false,
      ),
      Notice(
        id: 'class',
        category: NoticeCategory.classes,
        titleEn: 'New live class added',
        titleBn: 'নতুন লাইভ ক্লাস',
        bodyEn: 'The class is available.',
        bodyBn: 'ক্লাসটি পাওয়া যাচ্ছে।',
        publishedAt: DateTime.utc(2026, 12, 8, 8),
        isRead: false,
      ),
    ],
    serverTime: DateTime.utc(2026, 12, 9, 8),
    serverUtcOffset: const Duration(hours: 6),
  );
}
