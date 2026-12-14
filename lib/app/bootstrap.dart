import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/app/app.dart';
import 'package:notice_101/core/l10n/localization.dart';

Duration? noRetry(int retryCount, Object error) => null;

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeLocalization();
  runApp(
    EasyLocalization(
      supportedLocales: supportedLocalizationLocales,
      fallbackLocale: const Locale('en'),
      path: 'assets/translations',
      child: const ProviderScope(retry: noRetry, overrides: [], child: App()),
    ),
  );
}
