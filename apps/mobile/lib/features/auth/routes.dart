import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/coming_soon.dart';

/// Signing up and in, and the pages that hold someone until something is settled (docs/mobile/plan.md §4). Full
/// screen; the paths are web's where web has the page.
final authRoutes = <RouteBase>[
  GoRoute(path: '/signin', builder: (context, state) => const ComingSoon('Sign in')),
  GoRoute(path: '/signin/code', builder: (context, state) => const ComingSoon('Sign-in code')),
  GoRoute(path: '/signin/mfa', builder: (context, state) => const ComingSoon('Two-factor')),
  GoRoute(path: '/signup', builder: (context, state) => const ComingSoon('Sign up')),
  GoRoute(path: '/signup/verify', builder: (context, state) => const ComingSoon('Confirm your email')),
  GoRoute(path: '/forgot-password', builder: (context, state) => const ComingSoon('Forgot password')),
  GoRoute(path: '/reset-password', builder: (context, state) => const ComingSoon('New password')),
  GoRoute(path: '/agreement', builder: (context, state) => const ComingSoon('User Agreement')),
  GoRoute(path: '/use-website', builder: (context, state) => const ComingSoon('Use the website')),
  GoRoute(path: '/account-deleting', builder: (context, state) => const ComingSoon('Your account is being deleted')),
];
