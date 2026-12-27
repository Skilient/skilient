//
//  Generated code. Do not modify.
//  source: skilient/identity/v1/identity.proto
//

import "package:connectrpc/connect.dart" as connect;
import "identity.pb.dart" as skilientidentityv1identity;
import "identity.connect.spec.dart" as specs;

/// identity: accounts, sign-in, sessions, two-factor, signup gates, agreement versions, staff roles and
/// account deletion (docs/azure/prd.md, service catalogue and "Sign-in and sessions").
/// Methods that return a secret (a session, backup codes, a TOTP secret) never store their reply under an
/// idempotency key: a repeat refuses with already_applied (decision 2026-11-25, Q2).
/// Refusals carry a short reason in the x-refusal metadata, never user content.
/// ---- Reads ----
extension type IdentityServiceClient (connect.Transport _transport) {
  /// GetGateState is what the web app checks on every page: profile, onboarding, agreement, email domain, portals.
  Future<skilientidentityv1identity.GetGateStateResponse> getGateState(
    skilientidentityv1identity.GetGateStateRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.getGateState,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SigninStatus says whether a captcha is needed and how long to wait before the next password try.
  Future<skilientidentityv1identity.SigninStatusResponse> signinStatus(
    skilientidentityv1identity.SigninStatusRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.signinStatus,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// BackupCodesRemaining counts the signed-in user's unused backup codes.
  Future<skilientidentityv1identity.BackupCodesRemainingResponse> backupCodesRemaining(
    skilientidentityv1identity.BackupCodesRemainingRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.backupCodesRemaining,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// StaffRolesOf returns staff roles for many users in one call (the batch method other services use).
  Future<skilientidentityv1identity.StaffRolesOfResponse> staffRolesOf(
    skilientidentityv1identity.StaffRolesOfRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.staffRolesOf,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CurrentAgreementVersion is the newest published agreement version, or 0 when none is published.
  Future<skilientidentityv1identity.CurrentAgreementVersionResponse> currentAgreementVersion(
    skilientidentityv1identity.CurrentAgreementVersionRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.currentAgreementVersion,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MyAccount is the signed-in user's own address (the account menu, Settings), never anyone else's.
  Future<skilientidentityv1identity.MyAccountResponse> myAccount(
    skilientidentityv1identity.MyAccountRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.myAccount,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// PersonalEmailDomains lists the public email providers' domains refused as university emails (the signup
  /// page's fast feedback; signed-out web).
  Future<skilientidentityv1identity.PersonalEmailDomainsResponse> personalEmailDomains(
    skilientidentityv1identity.PersonalEmailDomainsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.personalEmailDomains,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpsStaff lists every staff member (super admins, with two-factor).
  Future<skilientidentityv1identity.OpsStaffResponse> opsStaff(
    skilientidentityv1identity.OpsStaffRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.opsStaff,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpsAccountFacts is identity's line of /ops/users' record (any staff role, with two-factor): whether the
  /// email is confirmed, two-factor and the unused backup codes, the last sign-in and the staff roles (W13).
  Future<skilientidentityv1identity.OpsAccountFactsResponse> opsAccountFacts(
    skilientidentityv1identity.OpsAccountFactsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.opsAccountFacts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListSecurityEvents is the signed-in user's recent activity (Settings → Security): sign-ins, new devices,
  /// password and two-factor changes. Newest first, at most 20.
  Future<skilientidentityv1identity.ListSecurityEventsResponse> listSecurityEvents(
    skilientidentityv1identity.ListSecurityEventsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.listSecurityEvents,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListAuthenticators lists the signed-in user's verified authenticator apps (Settings → Security).
  Future<skilientidentityv1identity.ListAuthenticatorsResponse> listAuthenticators(
    skilientidentityv1identity.ListAuthenticatorsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.listAuthenticators,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListSessions lists the signed-in user's active sessions, marking the current device (Settings → Security, UX-089).
  Future<skilientidentityv1identity.ListSessionsResponse> listSessions(
    skilientidentityv1identity.ListSessionsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.listSessions,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GetSignupDetails gives people what a new account entered at sign-up (its name), for user.created.
  /// Event payloads never carry names, so people reads them here, in one batch call.
  Future<skilientidentityv1identity.GetSignupDetailsResponse> getSignupDetails(
    skilientidentityv1identity.GetSignupDetailsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.getSignupDetails,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CheckEmailDomains says which domains are public email providers', for people's university requests and
  /// staff domain additions (decision 2026-11-25, W2 Q7). People only; one database trip.
  Future<skilientidentityv1identity.CheckEmailDomainsResponse> checkEmailDomains(
    skilientidentityv1identity.CheckEmailDomainsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.checkEmailDomains,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ResolveEmails gives, for each address, the confirmed account that holds it and the universities owning its
  /// domain, for community's check-in by email (walk-ins). Community only; at most 50; one database trip.
  Future<skilientidentityv1identity.ResolveEmailsResponse> resolveEmails(
    skilientidentityv1identity.ResolveEmailsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.resolveEmails,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// EmailsOf gives, for each account, its address, whether it is confirmed and whether a ban is in force now, for
  /// credentials (the CV's address and eligibility, the Record's claims by email hash). At most 500; one database
  /// trip.
  Future<skilientidentityv1identity.EmailsOfResponse> emailsOf(
    skilientidentityv1identity.EmailsOfRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.emailsOf,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SendAddressCode emails a 6-digit code to an address with no account behind it, proving whoever enters it holds
  /// the address (December 2026 rework, part 3.2): community's guests registering for an event. 15 minutes, 5 tries,
  /// 5 an hour per address; a new code replaces the open one. Community only.
  Future<skilientidentityv1identity.SendAddressCodeResponse> sendAddressCode(
    skilientidentityv1identity.SendAddressCodeRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.sendAddressCode,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CheckAddressCode checks a code SendAddressCode sent: ok uses it up; a wrong code counts a try. Community only.
  Future<skilientidentityv1identity.CheckAddressCodeResponse> checkAddressCode(
    skilientidentityv1identity.CheckAddressCodeRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.checkAddressCode,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SignUp checks every signup gate, creates the account and emits user.created.
  Future<skilientidentityv1identity.SignUpResponse> signUp(
    skilientidentityv1identity.SignUpRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.signUp,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// VerifyEmail confirms an email address with the code sent to it.
  Future<skilientidentityv1identity.VerifyEmailResponse> verifyEmail(
    skilientidentityv1identity.VerifyEmailRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.verifyEmail,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RequestEmailCode sends a one-time sign-in code or link.
  Future<skilientidentityv1identity.RequestEmailCodeResponse> requestEmailCode(
    skilientidentityv1identity.RequestEmailCodeRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.requestEmailCode,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SignInWithCode signs in with a one-time email code.
  Future<skilientidentityv1identity.SignInWithCodeResponse> signInWithCode(
    skilientidentityv1identity.SignInWithCodeRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.signInWithCode,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SignInPassword checks a password, counts failures, records the device and opens a session.
  Future<skilientidentityv1identity.SignInPasswordResponse> signInPassword(
    skilientidentityv1identity.SignInPasswordRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.signInPassword,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SignInWithGoogle completes Google sign-in for a university Google account.
  Future<skilientidentityv1identity.SignInWithGoogleResponse> signInWithGoogle(
    skilientidentityv1identity.SignInWithGoogleRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.signInWithGoogle,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SignInWithGoogleIdToken completes Google sign-in in the Android app, which holds a Google ID token instead of an
  /// authorization code. Same account rules as SignInWithGoogle; refused as google_unavailable without a client id.
  Future<skilientidentityv1identity.SignInWithGoogleIdTokenResponse> signInWithGoogleIdToken(
    skilientidentityv1identity.SignInWithGoogleIdTokenRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.signInWithGoogleIdToken,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// Refresh rotates the refresh token; reuse within 10 s returns the same next session, reuse after ends the session family.
  Future<skilientidentityv1identity.RefreshResponse> refresh(
    skilientidentityv1identity.RefreshRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.refresh,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SignOut ends this device's session (local), every other session (others) or every session (global).
  Future<skilientidentityv1identity.SignOutResponse> signOut(
    skilientidentityv1identity.SignOutRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.signOut,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SecurityNotMe is the "this wasn't me" link in a new-device email: every session ends.
  Future<skilientidentityv1identity.SecurityNotMeResponse> securityNotMe(
    skilientidentityv1identity.SecurityNotMeRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.securityNotMe,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// LogSecurityEvent records one of the few events the user's own actions record.
  Future<skilientidentityv1identity.LogSecurityEventResponse> logSecurityEvent(
    skilientidentityv1identity.LogSecurityEventRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.logSecurityEvent,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ChangePassword checks the current password, sets a new one and ends every other session.
  Future<skilientidentityv1identity.ChangePasswordResponse> changePassword(
    skilientidentityv1identity.ChangePasswordRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.changePassword,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RequestPasswordReset emails a reset link; it never says whether the account exists.
  Future<skilientidentityv1identity.RequestPasswordResetResponse> requestPasswordReset(
    skilientidentityv1identity.RequestPasswordResetRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.requestPasswordReset,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ResetPassword sets a new password from a reset link.
  Future<skilientidentityv1identity.ResetPasswordResponse> resetPassword(
    skilientidentityv1identity.ResetPasswordRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.resetPassword,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// EnrollTotp starts authenticator enrolment and returns the secret to show once.
  Future<skilientidentityv1identity.EnrollTotpResponse> enrollTotp(
    skilientidentityv1identity.EnrollTotpRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.enrollTotp,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// VerifyTotp checks an authenticator code: it finishes enrolment, or steps the session up to aal2.
  Future<skilientidentityv1identity.VerifyTotpResponse> verifyTotp(
    skilientidentityv1identity.VerifyTotpRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.verifyTotp,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RemoveTotp removes the authenticator (two-factor session required).
  Future<skilientidentityv1identity.RemoveTotpResponse> removeTotp(
    skilientidentityv1identity.RemoveTotpRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.removeTotp,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CreateBackupCodes replaces the user's backup codes and returns them once.
  Future<skilientidentityv1identity.CreateBackupCodesResponse> createBackupCodes(
    skilientidentityv1identity.CreateBackupCodesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.createBackupCodes,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UseBackupCode signs in with a backup code in place of the authenticator, which it removes.
  Future<skilientidentityv1identity.UseBackupCodeResponse> useBackupCode(
    skilientidentityv1identity.UseBackupCodeRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.useBackupCode,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DeleteBackupCodes removes the user's backup codes.
  Future<skilientidentityv1identity.DeleteBackupCodesResponse> deleteBackupCodes(
    skilientidentityv1identity.DeleteBackupCodesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.deleteBackupCodes,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// AcceptAgreement accepts the current agreement version.
  Future<skilientidentityv1identity.AcceptAgreementResponse> acceptAgreement(
    skilientidentityv1identity.AcceptAgreementRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.acceptAgreement,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RequestAccountDeletion schedules the account for deletion after 14 days.
  Future<skilientidentityv1identity.RequestAccountDeletionResponse> requestAccountDeletion(
    skilientidentityv1identity.RequestAccountDeletionRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.requestAccountDeletion,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CancelAccountDeletion cancels a pending deletion.
  Future<skilientidentityv1identity.CancelAccountDeletionResponse> cancelAccountDeletion(
    skilientidentityv1identity.CancelAccountDeletionRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.cancelAccountDeletion,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// GrantStaffRole gives a role to an account with two-factor set up (super admins, audited).
  Future<skilientidentityv1identity.GrantStaffRoleResponse> grantStaffRole(
    skilientidentityv1identity.GrantStaffRoleRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.grantStaffRole,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RevokeStaffRole removes a role; never the last super admin (super admins, audited).
  Future<skilientidentityv1identity.RevokeStaffRoleResponse> revokeStaffRole(
    skilientidentityv1identity.RevokeStaffRoleRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.revokeStaffRole,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// OpsResetMfa removes a user's two-factor after an identity check (super admins, audited).
  Future<skilientidentityv1identity.OpsResetMfaResponse> opsResetMfa(
    skilientidentityv1identity.OpsResetMfaRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.opsResetMfa,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SanctionUser applies identity's half of a sanction: ends sessions and, for a ban, sets the ban (trust calls it).
  Future<skilientidentityv1identity.SanctionUserResponse> sanctionUser(
    skilientidentityv1identity.SanctionUserRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.sanctionUser,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// LiftSanction lifts identity's half of a ban (trust calls it).
  Future<skilientidentityv1identity.LiftSanctionResponse> liftSanction(
    skilientidentityv1identity.LiftSanctionRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.liftSanction,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CompleteGithubLink records identity's security event for a GitHub link (work calls it).
  Future<skilientidentityv1identity.CompleteGithubLinkResponse> completeGithubLink(
    skilientidentityv1identity.CompleteGithubLinkRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.completeGithubLink,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DisconnectGithub records identity's security event for a GitHub unlink (work calls it).
  Future<skilientidentityv1identity.DisconnectGithubResponse> disconnectGithub(
    skilientidentityv1identity.DisconnectGithubRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.disconnectGithub,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
