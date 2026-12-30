import 'package:flutter/foundation.dart' show ValueKey;
import 'package:go_router/go_router.dart';
import 'package:skilient/features/auth/holding_screens.dart';
import 'package:skilient/features/auth/mfa_screen.dart';
import 'package:skilient/features/auth/password_reset_screens.dart';
import 'package:skilient/features/auth/signin_code_screen.dart';
import 'package:skilient/features/auth/signin_screen.dart';
import 'package:skilient/features/auth/signup_screen.dart';
import 'package:skilient/features/auth/verify_email_screen.dart';

/// Signing up and in, and the pages that hold someone until something is settled (docs/mobile/plan.md §4). Full
/// screen; the paths are web's where web has the page.
final authRoutes = <RouteBase>[
  GoRoute(path: '/signin', builder: (context, state) => const SigninScreen()),
  GoRoute(path: '/signin/code', builder: (context, state) => const SigninCodeScreen()),
  GoRoute(path: '/signin/mfa', builder: (context, state) => const MfaScreen()),
  GoRoute(path: '/signup', builder: (context, state) => const SignupScreen()),
  GoRoute(path: '/signup/verify', builder: (context, state) => const VerifyEmailScreen()),
  GoRoute(path: '/forgot-password', builder: (context, state) => const ForgotPasswordScreen()),
  GoRoute(
    path: '/reset-password',
    // A newer link opened over an expired one starts afresh.
    builder: (context, state) => ResetPasswordScreen(key: ValueKey(state.uri.queryParameters['token']), token: state.uri.queryParameters['token']),
  ),
  GoRoute(path: '/agreement', builder: (context, state) => const AgreementScreen()),
  GoRoute(path: '/use-website', builder: (context, state) => const UseWebsiteScreen()),
  GoRoute(path: '/account-deleting', builder: (context, state) => const AccountDeletingScreen()),
];
