import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/coming_soon.dart';

/// The six steps and the welcome moment (docs/mobile/plan.md §3). Full screen.
final onboardingRoutes = <RouteBase>[
  GoRoute(path: '/onboarding/done', builder: (context, state) => const ComingSoon('Welcome to Skilient')),
  GoRoute(path: '/onboarding/:step', builder: (context, state) => ComingSoon('Onboarding: ${state.pathParameters['step']}')),
];
