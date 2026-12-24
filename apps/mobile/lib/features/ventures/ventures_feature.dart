import 'package:go_router/go_router.dart';

import 'presentation/screens/create_venture_screen.dart';
import 'presentation/screens/requests_inbox_screen.dart';
import 'presentation/screens/venture_detail_screen.dart';

export 'presentation/screens/ventures_hub_screen.dart' show VenturesTabScreen;

/// Ventures sub-routes owned exclusively by the `feat-ventures` worker.
List<RouteBase> venturesRoutes() => [
      GoRoute(
        path: '/ventures/new',
        builder: (_, state) => CreateVentureScreen(
          initialType: state.uri.queryParameters['type'] ?? 'project',
          ideaId: state.uri.queryParameters['ideaId'] ??
              state.uri.queryParameters['idea'],
          extra: state.extra,
        ),
      ),
      GoRoute(
        path: '/ventures/requests',
        builder: (_, _) => const RequestsInboxScreen(),
      ),
      GoRoute(
        path: '/ventures/:id',
        builder: (_, state) => VentureDetailScreen(
          ventureId: state.pathParameters['id'] ?? '',
        ),
      ),
    ];
