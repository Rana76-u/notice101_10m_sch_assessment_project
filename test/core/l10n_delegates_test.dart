import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/l10n_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Bangla pumps RefreshIndicator and SnackBar with composed delegates',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();

      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Builder(
              builder: (context) => Scaffold(
                body: RefreshIndicator(
                  onRefresh: () async {},
                  child: ListView(
                    children: [
                      Text(context.tr(L10nKeys.noticesTitle)),
                      TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(context.tr('snackbar.retry')),
                            ),
                          );
                        },
                        child: const Text('Show snackbar'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('bn')],
          fallbackLocale: const Locale('en'),
          path: 'assets/translations',
          saveLocale: false,
          startLocale: const Locale('bn'),
          child: Builder(
            builder: (context) => MaterialApp.router(
              routerConfig: router,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: [
                context.localizationDelegates.first,
                ...GlobalMaterialLocalizations.delegates,
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
      expect(find.text('বিজ্ঞপ্তি'), findsOneWidget);

      await tester.tap(find.text('Show snackbar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
      expect(find.text('আবার চেষ্টা'), findsOneWidget);
    },
  );
}
