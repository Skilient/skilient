import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/auth/gate_evaluator.dart';
import '../core/auth/session_controller.dart';
import '../core/providers.dart';
import '../core/widgets/skilient_logo.dart';
import '../features/auth/auth_feature.dart';
import '../features/chat/chat_feature.dart';
import '../features/events/events_feature.dart';
import '../features/feed/feed_feature.dart';
import '../features/openings/openings_feature.dart';
import '../features/profile/profile_feature.dart';
import '../features/ventures/ventures_feature.dart';
import 'shell_scaffold.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Exposes a GoRouter wired to `sessionProvider` and the Skilient GateState rules.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen<SessionState>(
    sessionProvider,
    (_, _) => refreshNotifier.trigger(),
  );
  ref.onDispose(refreshNotifier.dispose);

  String? pendingDeepLink;

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      final uri = state.uri;
      final path = uri.path;

      // Normalize custom scheme `skilient://auth/google?code=...&state=...`
      // (where Dart Uri parses host='auth', path='/google') to `/auth/google?...`.
      if (path == '/google' &&
          (uri.host == 'auth' ||
              uri.queryParameters.containsKey('code') ||
              uri.queryParameters.containsKey('error') ||
              uri.queryParameters.containsKey('state'))) {
        final normalized = Uri(
          path: '/auth/google',
          queryParameters:
              uri.queryParameters.isEmpty ? null : uri.queryParameters,
        ).toString();
        if (session.status == SessionStatus.loading) {
          pendingDeepLink = normalized;
          return '/splash';
        }
        return normalized;
      }

      final fullLocation = uri.toString();

      if (session.status == SessionStatus.loading) {
        if (path != '/splash') {
          pendingDeepLink = fullLocation;
          return '/splash';
        }
        return null;
      }

      if (path == '/splash' && pendingDeepLink != null) {
        final target = pendingDeepLink!;
        pendingDeepLink = null;
        return target;
      }

      final decision = session.gateDecision;
      final isPublic = _isPublicMobilePath(path);
      final isResetPassword = path == '/reset-password';
      final isGoogleCallback = path == '/auth/google';
      final isAuthPage = path == '/signin' ||
          path == '/signup' ||
          path == '/forgot-password';

      if (decision.kind == GateDestinationKind.unauthenticated ||
          decision.kind == GateDestinationKind.signOutInvalidAccount) {
        if (isPublic || isAuthPage || isResetPassword || isGoogleCallback) {
          return null;
        }
        return '/signin';
      }

      if (decision.kind == GateDestinationKind.mfaRequired) {
        return path == '/signin/mfa' ? null : '/signin/mfa';
      }

      if (decision.kind == GateDestinationKind.deletingAccount) {
        return path == '/settings/account/delete'
            ? null
            : '/settings/account/delete';
      }

      if (decision.kind == GateDestinationKind.agreementRequired) {
        if (path == '/agreement' || path == '/settings/account/delete') {
          return null;
        }
        return '/agreement';
      }

      if (decision.kind == GateDestinationKind.onboardingRequired) {
        if (path.startsWith('/onboarding/')) {
          final slug = path.split('/').length > 2 ? path.split('/')[2] : '';
          final step = onboardingStepNumberForSlug(slug);
          final savedStep = decision.onboardingStep ?? 1;
          if (step != null && step <= savedStep) return null;
        }
        return decision.routePath;
      }

      // Ready: allow /reset-password (matches apps/web/lib/auth/gate.ts);
      // redirect away from splash, auth, agreement, or incomplete onboarding.
      if (isResetPassword) return null;
      if (path == '/splash' ||
          isAuthPage ||
          isGoogleCallback ||
          path == '/signin/mfa' ||
          path == '/agreement' ||
          (path.startsWith('/onboarding/') && path != '/onboarding/done')) {
        return '/feed';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, _) => const _SplashScreen(),
      ),
      // 5-tab persistent shell dock
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ShellScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/feed',
                builder: (_, _) => const FeedTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/openings',
                builder: (_, _) => const OpeningsTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/ventures',
                builder: (_, _) => const VenturesTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/chat',
                builder: (_, _) => const ChatTabScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/me',
                builder: (_, _) => const ProfileHubTabScreen(),
              ),
            ],
          ),
        ],
      ),
      // Feature-owned route tables (zero router merge conflicts across workers)
      ...authRoutes(),
      ...feedRoutes(),
      ...openingsRoutes(),
      ...venturesRoutes(),
      ...chatRoutes(),
      ...eventsRoutes(),
      ...profileRoutes(),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});

bool _isPublicMobilePath(String path) {
  return path == '/verify' ||
      path.startsWith('/verify/') ||
      path.startsWith('/post/') ||
      path.startsWith('/events/');
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void trigger() => notifyListeners();
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SkilientLogo(height: 36),
            SizedBox(height: 24),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.2),
            ),
          ],
        ),
      ),
    );
  }
}
