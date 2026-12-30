import 'package:go_router/go_router.dart';
import 'package:skilient/features/onboarding/onboarding_screen.dart';
import 'package:skilient/features/onboarding/welcome_moment.dart';

/// The six steps and the welcome moment (docs/mobile/plan.md §3). Full screen.
final onboardingRoutes = <RouteBase>[
  GoRoute(path: '/onboarding/done', builder: (context, state) => const WelcomeMoment()),
  GoRoute(
    path: '/onboarding/:step',
    builder: (context, state) => OnboardingScreen(step: state.pathParameters['step']!),
  ),
];
