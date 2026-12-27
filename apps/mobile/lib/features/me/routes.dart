import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/coming_soon.dart';

/// The Me tab.
final meTabRoutes = <RouteBase>[
  GoRoute(path: '/me', builder: (context, state) => const ComingSoon('Me')),
];

/// What the Me tab opens, over the tabs.
final meRoutes = <RouteBase>[
  GoRoute(path: '/me/skills', builder: (context, state) => const ComingSoon('Skills')),
  GoRoute(path: '/me/record', builder: (context, state) => const ComingSoon('The Record')),
  GoRoute(path: '/me/score', builder: (context, state) => const ComingSoon('Score')),
  GoRoute(path: '/me/cv', builder: (context, state) => const ComingSoon('CV')),
];
