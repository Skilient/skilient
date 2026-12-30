import 'package:go_router/go_router.dart';
import 'package:skilient/features/settings/about.dart';
import 'package:skilient/features/settings/account.dart';
import 'package:skilient/features/settings/appearance.dart';
import 'package:skilient/features/settings/chat_settings.dart';
import 'package:skilient/features/settings/notification_settings.dart';
import 'package:skilient/features/settings/privacy.dart';
import 'package:skilient/features/settings/security.dart';
import 'package:skilient/features/settings/settings_screen.dart';

/// Settings. Full screen. Each section has its own route, so one the app doesn't have (`/settings/billing`) is the
/// website's, as any other page is.
final settingsRoutes = <RouteBase>[
  GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
  GoRoute(path: '/settings/account', builder: (context, state) => const AccountScreen()),
  GoRoute(path: '/settings/account/delete', builder: (context, state) => const DeleteAccountScreen()),
  GoRoute(path: '/settings/security', builder: (context, state) => const SecurityScreen()),
  GoRoute(path: '/settings/privacy', builder: (context, state) => const PrivacyScreen()),
  GoRoute(path: '/settings/chat', builder: (context, state) => const ChatSettingsScreen()),
  GoRoute(path: '/settings/notifications', builder: (context, state) => const NotificationSettingsScreen()),
  GoRoute(path: '/settings/appearance', builder: (context, state) => const AppearanceScreen()),
  GoRoute(path: '/settings/about', builder: (context, state) => const AboutScreen()),
];
