import 'package:go_router/go_router.dart';
import 'package:skilient/features/me/cv_screen.dart';
import 'package:skilient/features/me/me_screen.dart';
import 'package:skilient/features/me/record_screen.dart';
import 'package:skilient/features/me/score_screen.dart';
import 'package:skilient/features/me/skills_screen.dart';

/// The Me tab.
final meTabRoutes = <RouteBase>[GoRoute(path: '/me', builder: (context, state) => const MeScreen())];

/// What the Me tab opens, over the tabs.
final meRoutes = <RouteBase>[
  GoRoute(path: '/me/skills', builder: (context, state) => const SkillsScreen()),
  GoRoute(path: '/me/record', builder: (context, state) => const RecordScreen()),
  GoRoute(path: '/me/score', builder: (context, state) => const ScoreScreen()),
  GoRoute(path: '/me/cv', builder: (context, state) => const CvScreen()),
];
