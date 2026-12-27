import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/coming_soon.dart';

/// Someone's profile. Full screen.
final profileRoutes = <RouteBase>[
  GoRoute(path: '/profile/:username', builder: (context, state) => const ComingSoon('Profile')),
];
