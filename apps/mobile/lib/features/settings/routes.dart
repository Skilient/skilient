import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/coming_soon.dart';

/// Settings. Full screen.
final settingsRoutes = <RouteBase>[
  GoRoute(path: '/settings', builder: (context, state) => const ComingSoon('Settings')),
  GoRoute(path: '/settings/:section', builder: (context, state) => const ComingSoon('Settings')),
];
