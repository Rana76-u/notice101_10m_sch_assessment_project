import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notice_101/core/theme/notice_tokens.dart';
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

  testWidgets('all frame variants render in dark at 360 dp', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();

    final notice = Notice(
      id: 'exam',
      category: NoticeCategory.exams,
      titleEn: 'Exam routine published',
      titleBn: 'পরীক্ষার রুটিন',
      bodyEn: 'The exam routine is available.',
      bodyBn: 'পরীক্ষার রুটিন পাওয়া যাচ্ছে।',
      publishedAt: DateTime.utc(2026, 12, 9, 6),
      isRead: false,
    );

    final frames = <Widget>[
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NoticesHeader(unreadCount: 7, onMarkAllRead: _unusedMarkAll),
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
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NoticesHeader(unreadCount: 6, onMarkAllRead: _unusedMarkAll),
          const SizedBox(height: 12),
          const FilterChips(
            selected: NoticeFilter.all,
            unreadCount: 6,
            onSelected: _unusedFilter,
          ),
          const SizedBox(height: 12),
          NoticeCard(
            notice: notice.copyWith(isRead: true),
            serverTime: DateTime.utc(2026, 12, 9, 8),
            serverUtcOffset: const Duration(hours: 6),
            isExpanded: true,
            onTap: _unusedTap,
          ),
          NoticeBody(notice: notice),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NoticesHeader(unreadCount: 7, onMarkAllRead: _unusedMarkAll),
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
      const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NoticesHeader(
            unreadCount: 0,
            onMarkAllRead: _unusedMarkAll,
            showMarkAllRead: false,
          ),
          SizedBox(height: 12),
          SkeletonList(),
        ],
      ),
      const StateView(variant: StateViewVariant.empty),
      const StateView(variant: StateViewVariant.error),
    ];

    for (var index = 0; index < frames.length; index++) {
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
              themeMode: ThemeMode.dark,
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
                    child: frames[index],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).brightness,
        Brightness.dark,
      );
      expect(
        Theme.of(
          tester.element(find.byType(Scaffold)),
        ).extension<NoticeTokens>(),
        NoticeTokens.dark,
      );
    }
  });
}

void _unusedMarkAll() {}

void _unusedFilter(NoticeFilter filter) {}

void _unusedTap() {}
