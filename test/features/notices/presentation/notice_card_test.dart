import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notice_101/core/theme/theme_data.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_body.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  var localizedInitialized = false;

  Future<void> pumpLocalized(
    WidgetTester tester,
    Widget child, {
    Locale locale = const Locale('en'),
  }) async {
    SharedPreferences.setMockInitialValues({});
    if (!localizedInitialized) {
      await EasyLocalization.ensureInitialized();
      localizedInitialized = true;
    }
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        fallbackLocale: const Locale('en'),
        path: 'assets/translations',
        saveLocale: false,
        startLocale: locale,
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
            home: Scaffold(body: child),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('unread card shows New and 48 dp tile', (tester) async {
    final notice = Notice(
      id: 'exam',
      category: NoticeCategory.exams,
      titleEn: 'Exam routine published',
      titleBn: 'পরীক্ষার রুটিন প্রকাশিত',
      bodyEn: 'The exam routine is available.',
      bodyBn: 'পরীক্ষার রুটিন পাওয়া যাচ্ছে।',
      publishedAt: DateTime.utc(2026, 12, 9, 6),
      isRead: false,
    );

    await pumpLocalized(
      tester,
      Column(
        children: [
          NoticeCard(
            notice: notice,
            serverTime: DateTime.utc(2026, 12, 9, 8),
            serverUtcOffset: const Duration(hours: 6),
            isExpanded: false,
            onTap: () {},
          ),
          NoticeCard(
            notice: Notice(
              id: 'read',
              category: NoticeCategory.general,
              titleEn: 'Holiday notice',
              titleBn: 'ছুটির বিজ্ঞপ্তি',
              bodyEn: 'Classes are off.',
              bodyBn: 'ক্লাস বন্ধ থাকবে।',
              publishedAt: DateTime.utc(2026, 12, 7, 8),
              isRead: true,
            ),
            serverTime: DateTime.utc(2026, 12, 9, 8),
            serverUtcOffset: const Duration(hours: 6),
            isExpanded: false,
            onTap: () {},
          ),
        ],
      ),
    );

    expect(find.text('Exam routine published'), findsOneWidget);
    expect(find.text('2 h ago · Exams'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(find.text('📢'), findsOneWidget);

    final tile = find.ancestor(
      of: find.text('📢'),
      matching: find.byType(Container),
    );
    expect(tester.getSize(tile).width, 48);
    expect(tester.getSize(tile).height, 48);
    expect(find.text('Holiday notice'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('Bangla body and relative time are localized', (tester) async {
    final notice = Notice(
      id: 'bn',
      category: NoticeCategory.classes,
      titleEn: 'New live class added',
      titleBn: 'নতুন লাইভ ক্লাস যোগ হয়েছে',
      bodyEn: 'A live class was added.',
      bodyBn: 'একটি লাইভ ক্লাস যোগ করা হয়েছে।',
      publishedAt: DateTime.utc(2026, 12, 9, 6),
      isRead: false,
    );

    await pumpLocalized(
      tester,
      Column(
        children: [
          NoticeCard(
            notice: notice,
            serverTime: DateTime.utc(2026, 12, 9, 8),
            serverUtcOffset: const Duration(hours: 6),
            isExpanded: true,
            onTap: () {},
          ),
          NoticeBody(notice: notice),
        ],
      ),
      locale: const Locale('bn'),
    );

    expect(find.text('নতুন লাইভ ক্লাস যোগ হয়েছে'), findsOneWidget);
    expect(find.textContaining('ঘণ্টা আগে'), findsOneWidget);
    expect(find.text('একটি লাইভ ক্লাস যোগ করা হয়েছে।'), findsOneWidget);
  });
}
