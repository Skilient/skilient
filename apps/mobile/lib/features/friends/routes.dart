import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/coming_soon.dart';

/// Friends and requests. Full screen.
final friendRoutes = <RouteBase>[
  GoRoute(path: '/friends', builder: (context, state) => const ComingSoon('Friends')),
];
