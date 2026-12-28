import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/gate/gate.dart';
import 'package:skilient/features/auth/routes.dart';
import 'package:skilient/features/chat/routes.dart';
import 'package:skilient/features/events/routes.dart';
import 'package:skilient/features/explore/routes.dart';
import 'package:skilient/features/feed/routes.dart';
import 'package:skilient/features/friends/routes.dart';
import 'package:skilient/features/me/routes.dart';
import 'package:skilient/features/notifications/routes.dart';
import 'package:skilient/features/onboarding/routes.dart';
import 'package:skilient/features/post/routes.dart';
import 'package:skilient/features/profile/routes.dart';
import 'package:skilient/features/settings/routes.dart';
import 'package:skilient/features/tickets/routes.dart';
import 'package:skilient/features/welcome/routes.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/shell.dart';

/// The app's paths are web's, so a link from a push, an email or a post opens the same thing in both.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/feed',
    refreshListenable: ProviderListenable(ref, stageProvider),
    redirect: (context, state) => redirectFor(ref.read(stageProvider), state.uri),
    routes: [
      ...welcomeRoutes,
      ...authRoutes,
      ...onboardingRoutes,
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: feedTabRoutes),
          StatefulShellBranch(routes: eventTabRoutes),
          StatefulShellBranch(routes: chatTabRoutes),
          StatefulShellBranch(routes: meTabRoutes),
        ],
      ),
      // Before eventRoutes, so /events/:id/ticket is matched whole.
      ...ticketRoutes,
      ...postRoutes,
      ...notificationRoutes,
      ...profileRoutes,
      ...chatRoutes,
      ...eventRoutes,
      ...meRoutes,
      ...friendRoutes,
      ...exploreRoutes,
      ...settingsRoutes,
    ],
    // A page the app doesn't have (a link to a venture, say) is the website's.
    onException: (context, state, router) {
      ref.read(webOpenerProvider).open('${state.uri}');
      if (router.routerDelegate.currentConfiguration.isEmpty) router.go('/feed');
    },
  );
  ref.onDispose(router.dispose);
  return router;
});

const _signedOutPages = ['/welcome', '/signin', '/signup', '/forgot-password', '/reset-password'];

/// The pages someone only sees on the way in: never a place to come back to.
const _between = [..._signedOutPages, '/onboarding', '/agreement', '/account-deleting', '/use-website'];

String? _safeNext(String? next) => next != null && next.startsWith('/') && !next.startsWith('//') ? next : null;

bool _under(String path, String prefix) => path == prefix || path.startsWith('$prefix/');

/// Where [uri] sends someone at [stage], or null to stay (web's `decideRoute` for the app's screens). The place they
/// were going is kept in `next` through sign-in.
String? redirectFor(AppStage stage, Uri uri) {
  final path = uri.path;
  // Kept through sign-in, two-factor and the agreement; web forgets it at onboarding, and so does this.
  final next = _safeNext(uri.queryParameters['next']) ?? (path == '/' || path == '/feed' || _between.any((p) => _under(path, p)) ? null : '$uri');
  String keep(String page) => next == null ? page : Uri(path: page, queryParameters: {'next': next}).toString();
  String? hold(String page) => path == page ? null : keep(page);
  switch (stage.kind) {
    case StageKind.signedOut || StageKind.emailNotAllowed || StageKind.portalClosed:
      if (path != '/signin/mfa' && _signedOutPages.any((p) => _under(path, p))) return null;
      return keep('/welcome');
    case StageKind.twoFactor:
      return hold('/signin/mfa');
    case StageKind.agreement:
      return hold('/agreement');
    case StageKind.deleting:
      return path == '/account-deleting' ? null : '/account-deleting';
    case StageKind.useWebsite:
      return path == '/use-website' ? null : '/use-website';
    case StageKind.onboarding:
      final current = '/onboarding/${stage.onboardingStep}';
      if (!_under(path, '/onboarding')) return current;
      final step = onboardingSteps.indexOf(path.split('/').elementAtOrNull(2) ?? '');
      // Back always works; skipping ahead of the saved step doesn't.
      return step >= 0 && step <= onboardingSteps.indexOf(stage.onboardingStep ?? '') ? null : current;
    case StageKind.ready:
      if (path == '/onboarding/done') return null;
      return path == '/' || _between.any((p) => _under(path, p)) ? next ?? '/feed' : null;
  }
}
