import 'package:go_router/go_router.dart';
import 'package:skilient/features/feed/feed_screen.dart';
import 'package:skilient/features/feed/feed_state.dart';

/// The Home tab.
final feedTabRoutes = <RouteBase>[
  GoRoute(
    path: '/feed',
    builder: (context, state) {
      final asked = state.uri.queryParameters;
      return FeedScreen(scope: FeedScope.values.asNameMap()[asked['tab']] ?? FeedScope.university, filter: FeedFilter.values.asNameMap()[asked['filter']] ?? FeedFilter.all);
    },
  ),
];
