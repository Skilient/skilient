import 'package:go_router/go_router.dart';
import 'package:skilient/features/notifications/notifications_screen.dart';

/// The bell. Full screen.
final notificationRoutes = <RouteBase>[GoRoute(path: '/notifications', builder: (context, state) => const NotificationsScreen())];
