import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/coming_soon.dart';

/// Tickets, which also open offline. Full screen.
final ticketRoutes = <RouteBase>[
  GoRoute(path: '/me/tickets', builder: (context, state) => const ComingSoon('Tickets')),
  GoRoute(path: '/events/:id/ticket', builder: (context, state) => const ComingSoon('Ticket')),
];
