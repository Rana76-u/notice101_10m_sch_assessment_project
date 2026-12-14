import 'package:go_router/go_router.dart';

import 'package:notice_101/features/notices/presentation/screens/notices_screen.dart';

GoRouter createAppRouter() {
  return GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const NoticesScreen()),
    ],
  );
}
