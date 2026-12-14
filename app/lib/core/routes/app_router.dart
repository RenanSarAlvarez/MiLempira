import 'package:go_router/go_router.dart';

import '../../features/onboarding/views/welcome_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'welcome',
      builder: (context, state) {
        return const WelcomeScreen();
      },
    ),
  ],
);
