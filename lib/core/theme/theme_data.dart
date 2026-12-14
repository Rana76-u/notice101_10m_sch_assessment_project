import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/theme/notice_tokens.dart';

ThemeData noticeLightTheme() {
  const tokens = NoticeTokens.light;
  final colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: tokens.primary,
    onPrimary: tokens.onPrimary,
    secondary: tokens.primary,
    onSecondary: tokens.onPrimary,
    surface: tokens.surface,
    onSurface: tokens.ink,
    error: tokens.error,
    onError: tokens.onPrimary,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: tokens.background,
    extensions: const <ThemeExtension<dynamic>>[tokens],
  );
}

ThemeData noticeDarkTheme() {
  const tokens = NoticeTokens.dark;
  final colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: tokens.primary,
    onPrimary: tokens.onPrimary,
    secondary: tokens.primary,
    onSecondary: tokens.onPrimary,
    surface: tokens.surface,
    onSurface: tokens.ink,
    error: tokens.error,
    onError: tokens.background,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: tokens.background,
    extensions: const <ThemeExtension<dynamic>>[tokens],
  );
}
