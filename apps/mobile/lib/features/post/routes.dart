import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/coming_soon.dart';

/// One post, its photos and the composer. Full screen.
final postRoutes = <RouteBase>[
  GoRoute(path: '/post/new', builder: (context, state) => const ComingSoon('New post')),
  GoRoute(path: '/post/:id', builder: (context, state) => const ComingSoon('Post')),
  GoRoute(path: '/post/:id/photo/:n', builder: (context, state) => const ComingSoon('Photo')),
];
