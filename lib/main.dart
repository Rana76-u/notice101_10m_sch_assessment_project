import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/l10n/l10n_keys.dart';
import 'package:notice_101/core/l10n/localization.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeLocalization();
  runApp(
    EasyLocalization(
      supportedLocales: supportedLocalizationLocales,
      fallbackLocale: const Locale('en'),
      path: 'assets/translations',
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      supportedLocales: context.supportedLocales,
      localizationsDelegates: [
        context.localizationDelegates.first,
        ...GlobalMaterialLocalizations.delegates,
      ],
      locale: context.locale,
      home: Scaffold(
        body: Center(child: Text(context.tr(L10nKeys.noticesTitle))),
      ),
    );
  }
}
