import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/coming_soon.dart';

/// The bell. Full screen.
final notificationRoutes = <RouteBase>[
  GoRoute(path: '/notifications', builder: (context, state) => const ComingSoon('Notifications')),
];
