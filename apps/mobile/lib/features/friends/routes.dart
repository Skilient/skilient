import 'package:go_router/go_router.dart';
import 'package:skilient/features/friends/friends_screen.dart';

/// Friends and requests. Full screen.
final friendRoutes = <RouteBase>[
  GoRoute(
    path: '/friends',
    builder: (context, state) => FriendsScreen(tab: state.uri.queryParameters['tab'] ?? 'friends'),
  ),
];
