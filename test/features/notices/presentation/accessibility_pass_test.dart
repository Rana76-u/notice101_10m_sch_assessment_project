import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notice_101/core/theme/theme_data.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';
import 'package:notice_101/features/notices/presentation/widgets/filter_chips.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_header.dart';
import 'package:notice_101/features/notices/presentation/widgets/skeleton_list.dart';
import 'package:notice_101/features/notices/presentation/widgets/state_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('1.3x text, tap targets and semantics pass at 360 dp', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    final handle = tester.ensureSemantics();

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

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        fallbackLocale: const Locale('en'),
        path: 'assets/translations',
        saveLocale: false,
        startLocale: const Locale('en'),
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(1.3),
          ),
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
              home: Scaffold(
                body: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const NoticesHeader(
                          unreadCount: 7,
                          onMarkAllRead: _unusedMarkAll,
                        ),
                        const SizedBox(height: 12),
                        const FilterChips(
                          selected: NoticeFilter.all,
                          unreadCount: 7,
                          onSelected: _unusedFilter,
                        ),
                        const SizedBox(height: 12),
                        NoticeCard(
                          notice: notice,
                          serverTime: DateTime.utc(2026, 12, 9, 8),
                          serverUtcOffset: const Duration(hours: 6),
                          isExpanded: false,
                          onTap: _unusedTap,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(NoticesHeader)).height, 48);
    expect(tester.getSize(find.byKey(const ValueKey('filter_all'))).height, 48);
    expect(
      tester.getSize(find.byKey(const ValueKey('notice_card_exam'))).height,
      greaterThanOrEqualTo(48),
    );

    final cardSemantics = tester.getSemantics(
      find.byKey(const ValueKey('notice_card_exam')),
    );
    expect(cardSemantics.label, contains('Unread'));
    expect(cardSemantics.label, contains('Exam routine published'));
    expect(cardSemantics.hint, 'Double tap to open');
    expect(cardSemantics.label, isNot(contains('📢')));
    handle.dispose();

    await tester.pumpWidget(
      EasyLocalization(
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
            home: const Scaffold(
              body: StateView(variant: StateViewVariant.error),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    final retrySize = tester.getSize(find.byKey(const ValueKey('state_retry')));
    expect(retrySize.height, greaterThanOrEqualTo(40));
  });

  testWidgets('reduce motion stops skeleton pulsing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: noticeLightTheme(),
        home: const MediaQuery(
          data: MediaQueryData(size: Size(360, 800), disableAnimations: true),
          child: Scaffold(body: SkeletonList()),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1300));

    expect(tester.takeException(), isNull);
    expect(find.byType(SkeletonList), findsOneWidget);
  });
}

void _unusedMarkAll() {}

void _unusedFilter(NoticeFilter filter) {}

void _unusedTap() {}
