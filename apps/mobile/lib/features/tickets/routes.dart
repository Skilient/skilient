import 'package:go_router/go_router.dart';
import 'package:skilient/features/tickets/ticket_screen.dart';
import 'package:skilient/features/tickets/tickets_screen.dart';

/// Tickets, which also open offline. Full screen.
final ticketRoutes = <RouteBase>[
  GoRoute(path: '/me/tickets', builder: (context, state) => const TicketsScreen()),
  GoRoute(path: '/events/:id([0-9a-f-]+)/ticket', builder: (context, state) => TicketScreen(state.pathParameters['id']!)),
];
