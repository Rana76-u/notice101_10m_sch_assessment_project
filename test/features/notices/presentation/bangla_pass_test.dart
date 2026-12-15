import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notice_101/core/theme/theme_data.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';
import 'package:notice_101/features/notices/presentation/widgets/filter_chips.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_body.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_header.dart';
import 'package:notice_101/features/notices/presentation/widgets/skeleton_list.dart';
import 'package:notice_101/features/notices/presentation/widgets/state_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Bangla frames, digits and weekday names fit at 360 dp', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();

    await initializeDateFormatting('en');
    await initializeDateFormatting('bn');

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

    final frames = <Widget>[
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NoticesHeader(unreadCount: 12, onMarkAllRead: _unusedMarkAll),
          const SizedBox(height: 12),
          const FilterChips(
            selected: NoticeFilter.all,
            unreadCount: 12,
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
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NoticesHeader(unreadCount: 11, onMarkAllRead: _unusedMarkAll),
          const SizedBox(height: 12),
          const FilterChips(
            selected: NoticeFilter.all,
            unreadCount: 11,
            onSelected: _unusedFilter,
          ),
          const SizedBox(height: 12),
          NoticeCard(
            notice: notice,
            serverTime: DateTime.utc(2026, 12, 9, 8),
            serverUtcOffset: const Duration(hours: 6),
            isExpanded: true,
            onTap: _unusedTap,
          ),
          NoticeBody(notice: notice),
        ],
      ),
      const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NoticesHeader(unreadCount: 12, onMarkAllRead: _unusedMarkAll),
          SizedBox(height: 12),
          SkeletonList(),
        ],
      ),
      const StateView(variant: StateViewVariant.empty),
      const StateView(variant: StateViewVariant.caughtUp),
      const StateView(variant: StateViewVariant.error),
    ];

    for (final frame in frames) {
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('bn')],
          fallbackLocale: const Locale('en'),
          path: 'assets/translations',
          saveLocale: false,
          startLocale: const Locale('bn'),
          child: Builder(
            builder: (context) => MaterialApp(
              theme: noticeLightTheme(),
              darkTheme: noticeDarkTheme(),
              themeMode: ThemeMode.light,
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
                    child: frame,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    }

    expect(NumberFormat.decimalPattern('bn').format(12), '১২');

    final weekday = DateFormat.E('bn').format(DateTime.utc(2026, 12, 9));
    expect(weekday, isNotEmpty);
    expect(RegExp(r'[A-Za-z]').hasMatch(weekday), isFalse);
  });
}

void _unusedMarkAll() {}

void _unusedFilter(NoticeFilter filter) {}

void _unusedTap() {}
