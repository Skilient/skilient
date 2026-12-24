import 'package:go_router/go_router.dart';

import 'presentation/screens/check_in_screen.dart';
import 'presentation/screens/create_event_screen.dart';
import 'presentation/screens/event_detail_screen.dart';
import 'presentation/screens/events_discovery_screen.dart';
import 'presentation/screens/societies_directory_screen.dart';
import 'presentation/screens/society_detail_screen.dart';
import 'presentation/screens/tickets_screen.dart';

export 'data/events_models_ext.dart';
export 'data/events_repository.dart';
export 'presentation/controllers/check_in_controller.dart';
export 'presentation/controllers/events_controller.dart';
export 'presentation/controllers/societies_controller.dart';
export 'presentation/controllers/tickets_controller.dart';
export 'presentation/screens/check_in_screen.dart';
export 'presentation/screens/create_event_screen.dart';
export 'presentation/screens/event_detail_screen.dart';
export 'presentation/screens/events_discovery_screen.dart';
export 'presentation/screens/societies_directory_screen.dart';
export 'presentation/screens/society_detail_screen.dart';
export 'presentation/screens/tickets_screen.dart';
export 'presentation/widgets/fullscreen_qr_modal.dart';
export 'presentation/widgets/qr_scanner_view.dart';

/// Societies, Events, Offline QR Tickets & Check-in routes owned by `feat-events`.
List<RouteBase> eventsRoutes() => [
      GoRoute(
        path: '/societies',
        builder: (_, _) => const SocietiesDirectoryScreen(),
      ),
      GoRoute(
        path: '/societies/:slug',
        builder: (_, state) => SocietyDetailScreen(
          slug: state.pathParameters['slug'] ?? '',
        ),
      ),
      GoRoute(
        path: '/events',
        builder: (_, _) => const EventsDiscoveryScreen(),
      ),
      GoRoute(
        path: '/events/new',
        builder: (_, _) => const CreateEventScreen(),
      ),
      GoRoute(
        path: '/events/:id',
        builder: (_, state) => EventDetailScreen(
          eventId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/events/:id/check-in',
        builder: (_, state) => CheckInScreen(
          eventId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/tickets',
        builder: (_, _) => const TicketsScreen(),
      ),
    ];
