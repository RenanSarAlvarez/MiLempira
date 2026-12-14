import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/repositories/auth_repository.dart';
import '../../features/auth/views/auth_screen.dart';
import '../../features/auth/views/verify_email_screen.dart';
import '../../features/dashboard/views/dashboard_screen.dart';
import '../../features/onboarding/views/welcome_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',

    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final path = state.matchedLocation;

      if (auth.isLoading || auth.hasError) {
        return path == '/loading' ? null : '/loading';
      }

      final session = auth.asData?.value;

      final publicRoutes = ['/', '/login', '/register', '/reset-password'];

      if (session == null) {
        return publicRoutes.contains(path) ? null : '/';
      }

      if (!session.emailVerified) {
        return path == '/verify-email' ? null : '/verify-email';
      }

      if (publicRoutes.contains(path) ||
          path == '/verify-email' ||
          path == '/loading') {
        return '/dashboard';
      }

      return null;
    },

    routes: [
      GoRoute(path: '/', builder: (context, state) => const WelcomeScreen()),
      GoRoute(
        path: '/login',
        builder: (context, state) => const AuthScreen(mode: AuthMode.login),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const AuthScreen(mode: AuthMode.register),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => const AuthScreen(mode: AuthMode.reset),
      ),
      GoRoute(
        path: '/verify-email',
        builder: (context, state) => const VerifyEmailScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/loading',
        builder: (context, state) {
          return Consumer(
            builder: (context, ref, child) {
              final auth = ref.watch(authStateProvider);

              return Scaffold(
                body: Center(
                  child: auth.hasError
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('No se pudo comprobar tu sesión.'),
                            TextButton(
                              onPressed: () {
                                ref.invalidate(authStateProvider);
                              },
                              child: const Text('Reintentar'),
                            ),
                          ],
                        )
                      : const CircularProgressIndicator(),
                ),
              );
            },
          );
        },
      ),
    ],
  );

  ref.listen(authStateProvider, (previous, next) {
    router.refresh();
  });

  ref.onDispose(router.dispose);

  return router;
});
