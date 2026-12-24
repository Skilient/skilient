import 'package:go_router/go_router.dart';

import 'leaderboard_screen.dart';
import 'post_composer_screen.dart';
import 'post_detail_screen.dart';

export 'feed_tab_screen.dart' show FeedTabScreen;

/// Feed sub-routes owned exclusively by the `feat-feed` worker.
List<RouteBase> feedRoutes() => [
      GoRoute(
        path: '/post/new',
        builder: (_, _) => const PostComposerScreen(),
      ),
      GoRoute(
        path: '/post/:id',
        builder: (_, state) => PostDetailScreen(
          postId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/leaderboard',
        builder: (_, _) => const LeaderboardScreen(),
      ),
    ];
