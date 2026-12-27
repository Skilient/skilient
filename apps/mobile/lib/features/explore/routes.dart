import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/coming_soon.dart';

/// Search. Full screen.
final exploreRoutes = <RouteBase>[
  GoRoute(path: '/explore', builder: (context, state) => const ComingSoon('Explore')),
];
