import 'package:easy_localization/easy_localization.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

const supportedLocalizationLocales = <Locale>[Locale('en'), Locale('bn')];

Future<void> initializeLocalization() async {
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting('en');
  await initializeDateFormatting('bn');
}
