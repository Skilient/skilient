import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/coming_soon.dart';

/// The Events tab.
final eventTabRoutes = <RouteBase>[
  GoRoute(path: '/events', builder: (context, state) => const ComingSoon('Events')),
];

/// One event, over the tabs.
final eventRoutes = <RouteBase>[
  GoRoute(path: '/events/:id', builder: (context, state) => const ComingSoon('Event')),
];
