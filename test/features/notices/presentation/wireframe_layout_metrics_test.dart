import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notice_101/core/theme/theme_data.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';
import 'package:notice_101/features/notices/presentation/widgets/filter_chips.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_header.dart';
import 'package:notice_101/features/notices/presentation/widgets/skeleton_list.dart';
import 'package:notice_101/features/notices/presentation/widgets/state_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('fixed wireframe layout metrics at 360 dp', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();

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
              body: SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      NoticesHeader(
                        unreadCount: 7,
                        onMarkAllRead: _unusedMarkAll,
                      ),
                      SizedBox(height: 12),
                      FilterChips(
                        selected: NoticeFilter.all,
                        unreadCount: 7,
                        onSelected: _unusedFilter,
                      ),
                      SizedBox(height: 12),
                      SkeletonList(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.getSize(find.byType(NoticesHeader)).height, 48);
    expect(tester.getSize(find.byKey(const ValueKey('filter_all'))).height, 48);

    final chipVisuals = find.descendant(
      of: find.byKey(const ValueKey('filter_all')),
      matching: find.byType(SizedBox),
    );
    expect(
      tester.widgetList<SizedBox>(chipVisuals).any((box) => box.height == 38),
      isTrue,
    );

    expect(find.byKey(const ValueKey('skeleton_row_0')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('skeleton_tile')).first).width,
      68,
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('skeleton_tile')).first).height,
      68,
    );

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

    expect(
      tester.getSize(find.byKey(const ValueKey('state_circle'))),
      const Size(116, 116),
    );
  });
}

void _unusedMarkAll() {}

void _unusedFilter(NoticeFilter filter) {}
