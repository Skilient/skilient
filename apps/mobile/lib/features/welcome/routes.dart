import 'package:go_router/go_router.dart';
import 'package:skilient/features/welcome/welcome_screen.dart';

/// The pitch before sign-in (docs/mobile/plan.md §3). Full screen.
final welcomeRoutes = <RouteBase>[GoRoute(path: '/welcome', builder: (context, state) => const WelcomeScreen())];
