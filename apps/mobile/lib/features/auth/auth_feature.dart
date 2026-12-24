import 'package:go_router/go_router.dart';

import 'screens/account_deletion_screen.dart';
import 'screens/agreement_screen.dart';
import 'screens/google_callback_screen.dart';
import 'screens/mfa_challenge_screen.dart';
import 'screens/onboarding_done_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/password_reset_screens.dart';
import 'screens/sign_in_screen.dart';
import 'screens/sign_up_screen.dart';

export 'data/auth_domain_helper.dart';
export 'data/auth_repository.dart';
export 'data/google_pkce.dart';
export 'screens/account_deletion_screen.dart';
export 'screens/agreement_screen.dart';
export 'screens/google_callback_screen.dart';
export 'screens/mfa_challenge_screen.dart';
export 'screens/onboarding_done_screen.dart';
export 'screens/onboarding_screen.dart';
export 'screens/password_reset_screens.dart';
export 'screens/sign_in_screen.dart';
export 'screens/sign_up_screen.dart';

/// Auth, Gate & Onboarding routes owned exclusively by the `feat-auth` worker.
List<RouteBase> authRoutes() => [
      GoRoute(
        path: '/signin',
        builder: (_, state) {
          final email = state.uri.queryParameters['email'] ?? '';
          final confirmed = state.uri.queryParameters['confirmed'] == '1';
          return SignInScreen(
            initialEmail: email,
            initialNotice: confirmed
                ? 'Your email is confirmed. Sign in to continue.'
                : null,
          );
        },
      ),
      GoRoute(
        path: '/auth/google',
        builder: (_, state) => GoogleCallbackScreen(
          code: state.uri.queryParameters['code'] ?? '',
          state: state.uri.queryParameters['state'] ?? '',
          error: state.uri.queryParameters['error'] ?? '',
        ),
      ),
      GoRoute(
        path: '/signup',
        builder: (_, state) => SignUpScreen(
          initialEmail: state.uri.queryParameters['email'] ?? '',
        ),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, state) => ForgotPasswordScreen(
          initialEmail: state.uri.queryParameters['email'] ?? '',
          expired: state.uri.queryParameters['expired'] == '1',
        ),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (_, state) => ResetPasswordScreen(
          initialToken: state.uri.queryParameters['token'] ?? '',
        ),
      ),
      GoRoute(
        path: '/signin/mfa',
        builder: (_, _) => const MfaChallengeScreen(),
      ),
      GoRoute(
        path: '/agreement',
        builder: (_, _) => const AgreementScreen(),
      ),
      GoRoute(
        path: '/onboarding/done',
        builder: (_, _) => const OnboardingDoneScreen(),
      ),
      GoRoute(
        path: '/onboarding/:step',
        builder: (_, state) => OnboardingScreen(
          stepSlug: state.pathParameters['step'] ?? 'university',
        ),
      ),
      GoRoute(
        path: '/settings/account/delete',
        builder: (_, _) => const AccountDeletionScreen(),
      ),
    ];
