import 'package:go_router/go_router.dart';
import 'package:skilient/features/events/event_screen.dart';
import 'package:skilient/features/events/events_screen.dart';

/// The Events tab.
final eventTabRoutes = <RouteBase>[GoRoute(path: '/events', builder: (context, state) => const EventsScreen())];

/// One event, over the tabs. Only an id: `/events/new` and an event's other pages are the website's.
final eventRoutes = <RouteBase>[GoRoute(path: '/events/:id([0-9a-f-]+)', builder: (context, state) => EventScreen(state.pathParameters['id']!))];
