import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notice_101/app/app.dart';
import 'package:notice_101/app/di.dart';
import 'package:notice_101/core/config/provider_retry.dart';
import 'package:notice_101/core/l10n/localization.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeLocalization();
  final preferences = await SharedPreferences.getInstance();
  runApp(
    EasyLocalization(
      supportedLocales: supportedLocalizationLocales,
      fallbackLocale: const Locale('en'),
      path: 'assets/translations',
      child: ProviderScope(
        retry: noRetry,
        overrides: createAppOverrides(preferences),
        child: const App(),
      ),
    ),
  );
}
