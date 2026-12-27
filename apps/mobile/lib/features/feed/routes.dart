import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/coming_soon.dart';

/// The Home tab.
final feedTabRoutes = <RouteBase>[
  GoRoute(path: '/feed', builder: (context, state) => const ComingSoon('Home')),
];
