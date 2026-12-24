import 'package:go_router/go_router.dart';

import 'screens/credentials_screen.dart';
import 'screens/feedback_appeals_screens.dart';
import 'screens/friends_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/record_screen.dart';
import 'screens/score_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/settings_sub_screens.dart';
import 'screens/skills_screen.dart';
import 'screens/verified_cv_screen.dart';
import 'screens/verify_checker_screen.dart';

export 'screens/me_hub_screen.dart' show ProfileHubTabScreen;

/// Profile, Record, CV, Score, Notifications & Settings routes owned by `feat-profile`.
List<RouteBase> profileRoutes() => [
      GoRoute(
        path: '/u/:username',
        builder: (_, state) => StudentProfileScreen(
          username: state.pathParameters['username'] ?? '',
        ),
      ),
      GoRoute(
        path: '/skills',
        builder: (_, _) => const SkillsScreen(),
      ),
      GoRoute(
        path: '/record',
        builder: (_, _) => const RecordScreen(),
      ),
      GoRoute(
        path: '/credentials',
        builder: (_, _) => const CredentialsScreen(),
      ),
      GoRoute(
        path: '/score',
        builder: (_, _) => const ScoreScreen(),
      ),
      GoRoute(
        path: '/cv',
        builder: (_, _) => const VerifiedCvScreen(),
      ),
      GoRoute(
        path: '/verify',
        builder: (_, _) => const VerifyCheckerScreen(),
      ),
      GoRoute(
        path: '/verify/:code',
        builder: (_, state) => VerifyCheckerScreen(
          initialCode: state.pathParameters['code'],
        ),
      ),
      GoRoute(
        path: '/friends',
        builder: (_, _) => const FriendsScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, _) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/settings/security',
        builder: (_, _) => const SecuritySettingsScreen(),
      ),
      GoRoute(
        path: '/settings/chat',
        builder: (_, _) => const ChatSettingsScreen(),
      ),
      GoRoute(
        path: '/settings/github',
        builder: (_, _) => const GithubSettingsScreen(),
      ),
      GoRoute(
        path: '/feedback',
        builder: (_, _) => const FeedbackScreen(),
      ),
      GoRoute(
        path: '/appeals',
        builder: (_, _) => const AppealsScreen(),
      ),
    ];
