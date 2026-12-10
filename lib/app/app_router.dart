import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/notices/presentation/screens/notices_screen.dart';

part 'app_router.g.dart';

/// Route names, so navigation never relies on raw strings.
abstract final class AppRoutes {
  static const notices = 'notices';
}

/// The app's router. A single screen today (the brief says there is no
/// detail screen), but routing is in place so features can grow without
/// touching `App`.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: AppRoutes.notices,
        builder: (context, state) => const NoticesScreen(),
      ),
    ],
    // Unknown deep links land on the board instead of an error page.
    redirect: (context, state) => state.matchedLocation == '/' ? null : '/',
  );
  ref.onDispose(router.dispose);
  return router;
}
