import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/post/composer_screen.dart';
import 'package:skilient/features/post/photo_screen.dart';
import 'package:skilient/features/post/post_screen.dart';

/// One post, its photos and the composer. Full screen.
final postRoutes = <RouteBase>[
  GoRoute(path: '/post/new', builder: (context, state) => const ComposerScreen()),
  GoRoute(
    path: '/post/:id',
    builder: (context, state) => PostScreen(key: state.pageKey, postId: state.pathParameters['id']!, toComments: state.uri.fragment == 'comments'),
  ),
  GoRoute(
    path: '/post/:id/photo/:n',
    // See-through, so a photo dragged down shows the page it goes back to.
    pageBuilder: (context, state) => CustomTransitionPage<void>(
      key: state.pageKey,
      opaque: false,
      transitionDuration: context.reducedMotion ? Duration.zero : SkDurations.base,
      reverseTransitionDuration: context.reducedMotion ? Duration.zero : SkDurations.fast,
      transitionsBuilder: (context, animation, _, child) => FadeTransition(opacity: animation, child: child),
      child: PhotoScreen(
        postId: state.pathParameters['id']!,
        start: (int.tryParse(state.pathParameters['n']!) ?? 1).clamp(1, 4),
        fromPost: state.uri.queryParameters['from'] == 'post',
      ),
    ),
  ),
];
