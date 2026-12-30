import 'package:go_router/go_router.dart';
import 'package:skilient/features/profile/edit_profile_screen.dart';
import 'package:skilient/features/profile/profile_screen.dart';

/// Someone's profile, with its tabs at web's addresses, and editing your own. Full screen.
final profileRoutes = <RouteBase>[
  GoRoute(
    path: '/profile/:username',
    builder: (context, state) => ProfileScreen(key: state.pageKey, username: state.pathParameters['username']!),
  ),
  GoRoute(
    path: '/profile/:username/:tab(ventures|skills|activity)',
    builder: (context, state) => ProfileScreen(key: state.pageKey, username: state.pathParameters['username']!, tab: ProfileTab.values.byName(state.pathParameters['tab']!)),
  ),
  // Before the Settings screens (lib/router.dart), which take every other `/settings/...`.
  GoRoute(path: '/settings/profile', builder: (context, state) => const EditProfileScreen()),
];
