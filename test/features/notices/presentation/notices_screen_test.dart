import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notice_101/core/theme/theme_data.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/entities/notices_snapshot.dart';
import 'package:notice_101/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';
import 'package:notice_101/features/notices/presentation/screens/notices_screen.dart';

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
    'tapping unread expands, optimistically reads and opening another collapses',
    (tester) async {
      await ensureLocalized();
      final repository = _FakeNoticesRepository();
      final container = ProviderContainer(
        overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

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
      expect(find.text('The exam routine is available.'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('notice_card_class')));
      await tester.pump();

      expect(container.read(expandedNoticeControllerProvider), 'class');
      expect(find.text('The class is available.'), findsOneWidget);
      expect(find.text('The exam routine is available.'), findsNothing);

      await tester.drag(find.byType(ListView), const Offset(0, 300));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(repository.fetchCalls, 2);
    },
  );
}

class _FakeNoticesRepository implements NoticesRepository {
  int fetchCalls = 0;

  @override
  Future<NoticesSnapshot> fetchNotices() {
    fetchCalls++;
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
