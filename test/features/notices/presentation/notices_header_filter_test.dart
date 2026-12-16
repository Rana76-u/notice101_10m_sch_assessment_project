import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notice_101/core/theme/theme_data.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_providers.dart';
import 'package:notice_101/features/notices/presentation/widgets/filter_chips.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_header.dart';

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
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
  }

  testWidgets('header and filter chips match T-040 metrics', (tester) async {
    var markedAll = 0;

    await pumpLocalized(
      tester,
      NoticesHeader(unreadCount: 3, onMarkAllRead: () => markedAll++),
    );

    expect(tester.getSize(find.byType(NoticesHeader)).height, 48);
    expect(find.text('Mark all read'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    expect(markedAll, 1);

    await pumpLocalized(
      tester,
      const NoticesHeader(unreadCount: 0, onMarkAllRead: _unusedMarkAll),
    );

    expect(find.text('Mark all read'), findsOneWidget);

    NoticeFilter selected = NoticeFilter.all;
    await pumpLocalized(
      tester,
      StatefulBuilder(
        builder: (context, setState) => FilterChips(
          selected: selected,
          unreadCount: 7,
          onSelected: (filter) {
            setState(() => selected = filter);
          },
        ),
      ),
    );

    expect(tester.getSize(find.byKey(const ValueKey('filter_all'))).height, 48);
    expect(find.text('7'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('filter_classes')));
    await tester.pump();

    expect(selected, NoticeFilter.classes);

    await pumpLocalized(
      tester,
      const FilterChips(
        selected: NoticeFilter.all,
        unreadCount: 0,
        onSelected: _unusedFilter,
      ),
    );
    expect(find.text('0'), findsNothing);

    await pumpLocalized(
      tester,
      const SizedBox(width: 360, child: Builder(builder: _scaledFilterChips)),
    );

    expect(find.byType(FilterChips), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    final all = tester.getTopLeft(find.text('All'));
    final unread = tester.getTopLeft(find.text('Unread'));
    final exams = tester.getTopLeft(find.text('Exams'));
    final classes = tester.getTopLeft(find.text('Classes'));

    expect(unread.dy, all.dy);
    expect(exams.dy, all.dy);
    expect(unread.dx, greaterThan(all.dx));
    expect(exams.dx, greaterThan(unread.dx));
    expect(classes.dy, greaterThan(exams.dy));
  });
}

Widget _scaledFilterChips(BuildContext context) => MediaQuery(
  // Ahem assigns each glyph a full em, unlike the device font in WF-1.
  data: MediaQuery.of(
    context,
  ).copyWith(textScaler: const TextScaler.linear(0.4)),
  child: const FilterChips(
    selected: NoticeFilter.all,
    unreadCount: 7,
    onSelected: _unusedFilter,
  ),
);

void _unusedMarkAll() {}

void _unusedFilter(NoticeFilter filter) {}
