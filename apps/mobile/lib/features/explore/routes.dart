import 'package:go_router/go_router.dart';
import 'package:skilient/features/explore/explore_screen.dart';
import 'package:skilient/features/explore/leaderboard.dart';

/// Search, and the leaderboard. Full screen.
final exploreRoutes = <RouteBase>[
  GoRoute(
    path: '/explore',
    builder: (context, state) => ExploreScreen(initialQuery: state.uri.queryParameters['q'] ?? ''),
  ),
  GoRoute(path: '/leaderboard', builder: (context, state) => const LeaderboardScreen()),
];
