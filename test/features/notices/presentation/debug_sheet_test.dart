import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notice_101/core/debug/debug_flags.dart';
import 'package:notice_101/core/theme/theme_data.dart';
import 'package:notice_101/features/notices/presentation/widgets/debug_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('debug sheet toggles flags and changes language', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    final container = ProviderContainer();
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
              home: const Scaffold(body: DebugSheet()),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Debug tools'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('debug_fail_next_load')));
    await tester.pump();
    expect(container.read(debugFlagsProvider).failNextLoad, isTrue);

    await tester.tap(find.byKey(const ValueKey('debug_fail_next_save')));
    await tester.pump();
    expect(container.read(debugFlagsProvider).failNextSave, isTrue);

    await tester.tap(find.byKey(const ValueKey('debug_return_empty')));
    await tester.pump();
    expect(container.read(debugFlagsProvider).returnEmpty, isTrue);

    await tester.tap(find.byKey(const ValueKey('debug_language_bn')));
    await tester.pump();
    expect(find.text('ডিবাগ টুলস'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('debug_language_en')));
    await tester.pump();
    expect(find.text('Debug tools'), findsOneWidget);
  });
}
