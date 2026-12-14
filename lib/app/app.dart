import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/app/router.dart';
import 'package:notice_101/core/theme/theme_data.dart';

final appRouterProvider = Provider<GoRouter>((ref) => createAppRouter());

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      routerConfig: router,
      theme: noticeLightTheme(),
      darkTheme: noticeDarkTheme(),
      themeMode: ThemeMode.system,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: [
        context.localizationDelegates.first,
        ...GlobalMaterialLocalizations.delegates,
      ],
      locale: context.locale,
    );
  }
}
