import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notice_101/core/theme/theme_data.dart';
import 'package:notice_101/features/notices/presentation/widgets/state_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('StateView renders empty, caught-up, and error variants', (
    tester,
  ) async {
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
              body: StateView(variant: StateViewVariant.empty),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('No notices yet'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('state_circle'))),
      const Size(116, 116),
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
              body: StateView(variant: StateViewVariant.caughtUp),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text("You're all caught up"), findsOneWidget);
    expect(find.text('There are no unread notices right now.'), findsOneWidget);

    var retried = 0;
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
            home: Scaffold(
              body: StateView(
                variant: StateViewVariant.error,
                onRetry: () => retried++,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text("Couldn't load notices"), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('state_retry')));
    expect(retried, 1);
  });
}
