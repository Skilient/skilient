/// Signing up, in and out (docs/mobile/plan.md §4), through the gateway's `/api/app/auth` routes. Methods that end in
/// a session save it to the `SessionStore`, and the router moves on from there. Every method throws `ApiFailure`.
abstract interface class AuthRepository {
  /// Refused as `email_not_confirmed` when the address still needs its code: a new one has been sent.
  Future<void> signInWithPassword({required String email, required String password});

  /// Sends a 6-digit sign-in code. The answer is the same whether or not the account exists.
  Future<void> requestSignInCode(String email);
  Future<void> signInWithCode({required String email, required String code});

  /// Creates the account and sends the confirmation code. Refused as `choose_university` when several universities
  /// share the email domain and [universityId] is empty.
  Future<void> signUp({required String fullName, required String email, required String password, String universityId = ''});
  Future<void> verifyEmail({required String email, required String code});
  Future<void> resendVerification(String email);

  /// Google sign-in through Credential Manager. False when the person closed the picker. [acceptAgreement] is whether
  /// they had ticked the agreement (a new account needs it).
  Future<bool> signInWithGoogle({required bool acceptAgreement});

  /// Whether this build can offer Google at all.
  bool get googleAvailable;

  Future<void> requestPasswordReset(String email);
  Future<void> resetPassword({required String token, required String newPassword});

  /// The second step, for an account with two-factor on.
  Future<void> verifyTwoFactor(String code);
  Future<void> useBackupCode(String code);

  /// A token that is good for at least another 30 seconds, or null when signed out. Concurrent callers share one
  /// refresh.
  Future<String?> accessToken({bool forceRefresh = false});

  /// Gets a new access token after something that moves the gate (the agreement, an onboarding step).
  Future<void> refreshGate();

  Future<void> signOut();
}
