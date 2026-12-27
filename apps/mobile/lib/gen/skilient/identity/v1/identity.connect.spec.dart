//
//  Generated code. Do not modify.
//  source: skilient/identity/v1/identity.proto
//

import "package:connectrpc/connect.dart" as connect;
import "identity.pb.dart" as skilientidentityv1identity;

/// identity: accounts, sign-in, sessions, two-factor, signup gates, agreement versions, staff roles and
/// account deletion (docs/azure/prd.md, service catalogue and "Sign-in and sessions").
/// Methods that return a secret (a session, backup codes, a TOTP secret) never store their reply under an
/// idempotency key: a repeat refuses with already_applied (decision 2026-11-25, Q2).
/// Refusals carry a short reason in the x-refusal metadata, never user content.
/// ---- Reads ----
abstract final class IdentityService {
  /// Fully-qualified name of the IdentityService service.
  static const name = 'skilient.identity.v1.IdentityService';

  /// GetGateState is what the web app checks on every page: profile, onboarding, agreement, email domain, portals.
  static const getGateState = connect.Spec(
    '/$name/GetGateState',
    connect.StreamType.unary,
    skilientidentityv1identity.GetGateStateRequest.new,
    skilientidentityv1identity.GetGateStateResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// SigninStatus says whether a captcha is needed and how long to wait before the next password try.
  static const signinStatus = connect.Spec(
    '/$name/SigninStatus',
    connect.StreamType.unary,
    skilientidentityv1identity.SigninStatusRequest.new,
    skilientidentityv1identity.SigninStatusResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// BackupCodesRemaining counts the signed-in user's unused backup codes.
  static const backupCodesRemaining = connect.Spec(
    '/$name/BackupCodesRemaining',
    connect.StreamType.unary,
    skilientidentityv1identity.BackupCodesRemainingRequest.new,
    skilientidentityv1identity.BackupCodesRemainingResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// StaffRolesOf returns staff roles for many users in one call (the batch method other services use).
  static const staffRolesOf = connect.Spec(
    '/$name/StaffRolesOf',
    connect.StreamType.unary,
    skilientidentityv1identity.StaffRolesOfRequest.new,
    skilientidentityv1identity.StaffRolesOfResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// CurrentAgreementVersion is the newest published agreement version, or 0 when none is published.
  static const currentAgreementVersion = connect.Spec(
    '/$name/CurrentAgreementVersion',
    connect.StreamType.unary,
    skilientidentityv1identity.CurrentAgreementVersionRequest.new,
    skilientidentityv1identity.CurrentAgreementVersionResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// MyAccount is the signed-in user's own address (the account menu, Settings), never anyone else's.
  static const myAccount = connect.Spec(
    '/$name/MyAccount',
    connect.StreamType.unary,
    skilientidentityv1identity.MyAccountRequest.new,
    skilientidentityv1identity.MyAccountResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// PersonalEmailDomains lists the public email providers' domains refused as university emails (the signup
  /// page's fast feedback; signed-out web).
  static const personalEmailDomains = connect.Spec(
    '/$name/PersonalEmailDomains',
    connect.StreamType.unary,
    skilientidentityv1identity.PersonalEmailDomainsRequest.new,
    skilientidentityv1identity.PersonalEmailDomainsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// OpsStaff lists every staff member (super admins, with two-factor).
  static const opsStaff = connect.Spec(
    '/$name/OpsStaff',
    connect.StreamType.unary,
    skilientidentityv1identity.OpsStaffRequest.new,
    skilientidentityv1identity.OpsStaffResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// OpsAccountFacts is identity's line of /ops/users' record (any staff role, with two-factor): whether the
  /// email is confirmed, two-factor and the unused backup codes, the last sign-in and the staff roles (W13).
  static const opsAccountFacts = connect.Spec(
    '/$name/OpsAccountFacts',
    connect.StreamType.unary,
    skilientidentityv1identity.OpsAccountFactsRequest.new,
    skilientidentityv1identity.OpsAccountFactsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ListSecurityEvents is the signed-in user's recent activity (Settings → Security): sign-ins, new devices,
  /// password and two-factor changes. Newest first, at most 20.
  static const listSecurityEvents = connect.Spec(
    '/$name/ListSecurityEvents',
    connect.StreamType.unary,
    skilientidentityv1identity.ListSecurityEventsRequest.new,
    skilientidentityv1identity.ListSecurityEventsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ListAuthenticators lists the signed-in user's verified authenticator apps (Settings → Security).
  static const listAuthenticators = connect.Spec(
    '/$name/ListAuthenticators',
    connect.StreamType.unary,
    skilientidentityv1identity.ListAuthenticatorsRequest.new,
    skilientidentityv1identity.ListAuthenticatorsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ListSessions lists the signed-in user's active sessions, marking the current device (Settings → Security, UX-089).
  static const listSessions = connect.Spec(
    '/$name/ListSessions',
    connect.StreamType.unary,
    skilientidentityv1identity.ListSessionsRequest.new,
    skilientidentityv1identity.ListSessionsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// GetSignupDetails gives people what a new account entered at sign-up (its name), for user.created.
  /// Event payloads never carry names, so people reads them here, in one batch call.
  static const getSignupDetails = connect.Spec(
    '/$name/GetSignupDetails',
    connect.StreamType.unary,
    skilientidentityv1identity.GetSignupDetailsRequest.new,
    skilientidentityv1identity.GetSignupDetailsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// CheckEmailDomains says which domains are public email providers', for people's university requests and
  /// staff domain additions (decision 2026-11-25, W2 Q7). People only; one database trip.
  static const checkEmailDomains = connect.Spec(
    '/$name/CheckEmailDomains',
    connect.StreamType.unary,
    skilientidentityv1identity.CheckEmailDomainsRequest.new,
    skilientidentityv1identity.CheckEmailDomainsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ResolveEmails gives, for each address, the confirmed account that holds it and the universities owning its
  /// domain, for community's check-in by email (walk-ins). Community only; at most 50; one database trip.
  static const resolveEmails = connect.Spec(
    '/$name/ResolveEmails',
    connect.StreamType.unary,
    skilientidentityv1identity.ResolveEmailsRequest.new,
    skilientidentityv1identity.ResolveEmailsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// EmailsOf gives, for each account, its address, whether it is confirmed and whether a ban is in force now, for
  /// credentials (the CV's address and eligibility, the Record's claims by email hash). At most 500; one database
  /// trip.
  static const emailsOf = connect.Spec(
    '/$name/EmailsOf',
    connect.StreamType.unary,
    skilientidentityv1identity.EmailsOfRequest.new,
    skilientidentityv1identity.EmailsOfResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// SendAddressCode emails a 6-digit code to an address with no account behind it, proving whoever enters it holds
  /// the address (December 2026 rework, part 3.2): community's guests registering for an event. 15 minutes, 5 tries,
  /// 5 an hour per address; a new code replaces the open one. Community only.
  static const sendAddressCode = connect.Spec(
    '/$name/SendAddressCode',
    connect.StreamType.unary,
    skilientidentityv1identity.SendAddressCodeRequest.new,
    skilientidentityv1identity.SendAddressCodeResponse.new,
  );

  /// CheckAddressCode checks a code SendAddressCode sent: ok uses it up; a wrong code counts a try. Community only.
  static const checkAddressCode = connect.Spec(
    '/$name/CheckAddressCode',
    connect.StreamType.unary,
    skilientidentityv1identity.CheckAddressCodeRequest.new,
    skilientidentityv1identity.CheckAddressCodeResponse.new,
  );

  /// SignUp checks every signup gate, creates the account and emits user.created.
  static const signUp = connect.Spec(
    '/$name/SignUp',
    connect.StreamType.unary,
    skilientidentityv1identity.SignUpRequest.new,
    skilientidentityv1identity.SignUpResponse.new,
  );

  /// VerifyEmail confirms an email address with the code sent to it.
  static const verifyEmail = connect.Spec(
    '/$name/VerifyEmail',
    connect.StreamType.unary,
    skilientidentityv1identity.VerifyEmailRequest.new,
    skilientidentityv1identity.VerifyEmailResponse.new,
  );

  /// RequestEmailCode sends a one-time sign-in code or link.
  static const requestEmailCode = connect.Spec(
    '/$name/RequestEmailCode',
    connect.StreamType.unary,
    skilientidentityv1identity.RequestEmailCodeRequest.new,
    skilientidentityv1identity.RequestEmailCodeResponse.new,
  );

  /// SignInWithCode signs in with a one-time email code.
  static const signInWithCode = connect.Spec(
    '/$name/SignInWithCode',
    connect.StreamType.unary,
    skilientidentityv1identity.SignInWithCodeRequest.new,
    skilientidentityv1identity.SignInWithCodeResponse.new,
  );

  /// SignInPassword checks a password, counts failures, records the device and opens a session.
  static const signInPassword = connect.Spec(
    '/$name/SignInPassword',
    connect.StreamType.unary,
    skilientidentityv1identity.SignInPasswordRequest.new,
    skilientidentityv1identity.SignInPasswordResponse.new,
  );

  /// SignInWithGoogle completes Google sign-in for a university Google account.
  static const signInWithGoogle = connect.Spec(
    '/$name/SignInWithGoogle',
    connect.StreamType.unary,
    skilientidentityv1identity.SignInWithGoogleRequest.new,
    skilientidentityv1identity.SignInWithGoogleResponse.new,
  );

  /// SignInWithGoogleIdToken completes Google sign-in in the Android app, which holds a Google ID token instead of an
  /// authorization code. Same account rules as SignInWithGoogle; refused as google_unavailable without a client id.
  static const signInWithGoogleIdToken = connect.Spec(
    '/$name/SignInWithGoogleIdToken',
    connect.StreamType.unary,
    skilientidentityv1identity.SignInWithGoogleIdTokenRequest.new,
    skilientidentityv1identity.SignInWithGoogleIdTokenResponse.new,
  );

  /// Refresh rotates the refresh token; reuse within 10 s returns the same next session, reuse after ends the session family.
  static const refresh = connect.Spec(
    '/$name/Refresh',
    connect.StreamType.unary,
    skilientidentityv1identity.RefreshRequest.new,
    skilientidentityv1identity.RefreshResponse.new,
  );

  /// SignOut ends this device's session (local), every other session (others) or every session (global).
  static const signOut = connect.Spec(
    '/$name/SignOut',
    connect.StreamType.unary,
    skilientidentityv1identity.SignOutRequest.new,
    skilientidentityv1identity.SignOutResponse.new,
  );

  /// SecurityNotMe is the "this wasn't me" link in a new-device email: every session ends.
  static const securityNotMe = connect.Spec(
    '/$name/SecurityNotMe',
    connect.StreamType.unary,
    skilientidentityv1identity.SecurityNotMeRequest.new,
    skilientidentityv1identity.SecurityNotMeResponse.new,
  );

  /// LogSecurityEvent records one of the few events the user's own actions record.
  static const logSecurityEvent = connect.Spec(
    '/$name/LogSecurityEvent',
    connect.StreamType.unary,
    skilientidentityv1identity.LogSecurityEventRequest.new,
    skilientidentityv1identity.LogSecurityEventResponse.new,
  );

  /// ChangePassword checks the current password, sets a new one and ends every other session.
  static const changePassword = connect.Spec(
    '/$name/ChangePassword',
    connect.StreamType.unary,
    skilientidentityv1identity.ChangePasswordRequest.new,
    skilientidentityv1identity.ChangePasswordResponse.new,
  );

  /// RequestPasswordReset emails a reset link; it never says whether the account exists.
  static const requestPasswordReset = connect.Spec(
    '/$name/RequestPasswordReset',
    connect.StreamType.unary,
    skilientidentityv1identity.RequestPasswordResetRequest.new,
    skilientidentityv1identity.RequestPasswordResetResponse.new,
  );

  /// ResetPassword sets a new password from a reset link.
  static const resetPassword = connect.Spec(
    '/$name/ResetPassword',
    connect.StreamType.unary,
    skilientidentityv1identity.ResetPasswordRequest.new,
    skilientidentityv1identity.ResetPasswordResponse.new,
  );

  /// EnrollTotp starts authenticator enrolment and returns the secret to show once.
  static const enrollTotp = connect.Spec(
    '/$name/EnrollTotp',
    connect.StreamType.unary,
    skilientidentityv1identity.EnrollTotpRequest.new,
    skilientidentityv1identity.EnrollTotpResponse.new,
  );

  /// VerifyTotp checks an authenticator code: it finishes enrolment, or steps the session up to aal2.
  static const verifyTotp = connect.Spec(
    '/$name/VerifyTotp',
    connect.StreamType.unary,
    skilientidentityv1identity.VerifyTotpRequest.new,
    skilientidentityv1identity.VerifyTotpResponse.new,
  );

  /// RemoveTotp removes the authenticator (two-factor session required).
  static const removeTotp = connect.Spec(
    '/$name/RemoveTotp',
    connect.StreamType.unary,
    skilientidentityv1identity.RemoveTotpRequest.new,
    skilientidentityv1identity.RemoveTotpResponse.new,
  );

  /// CreateBackupCodes replaces the user's backup codes and returns them once.
  static const createBackupCodes = connect.Spec(
    '/$name/CreateBackupCodes',
    connect.StreamType.unary,
    skilientidentityv1identity.CreateBackupCodesRequest.new,
    skilientidentityv1identity.CreateBackupCodesResponse.new,
  );

  /// UseBackupCode signs in with a backup code in place of the authenticator, which it removes.
  static const useBackupCode = connect.Spec(
    '/$name/UseBackupCode',
    connect.StreamType.unary,
    skilientidentityv1identity.UseBackupCodeRequest.new,
    skilientidentityv1identity.UseBackupCodeResponse.new,
  );

  /// DeleteBackupCodes removes the user's backup codes.
  static const deleteBackupCodes = connect.Spec(
    '/$name/DeleteBackupCodes',
    connect.StreamType.unary,
    skilientidentityv1identity.DeleteBackupCodesRequest.new,
    skilientidentityv1identity.DeleteBackupCodesResponse.new,
  );

  /// AcceptAgreement accepts the current agreement version.
  static const acceptAgreement = connect.Spec(
    '/$name/AcceptAgreement',
    connect.StreamType.unary,
    skilientidentityv1identity.AcceptAgreementRequest.new,
    skilientidentityv1identity.AcceptAgreementResponse.new,
  );

  /// RequestAccountDeletion schedules the account for deletion after 14 days.
  static const requestAccountDeletion = connect.Spec(
    '/$name/RequestAccountDeletion',
    connect.StreamType.unary,
    skilientidentityv1identity.RequestAccountDeletionRequest.new,
    skilientidentityv1identity.RequestAccountDeletionResponse.new,
  );

  /// CancelAccountDeletion cancels a pending deletion.
  static const cancelAccountDeletion = connect.Spec(
    '/$name/CancelAccountDeletion',
    connect.StreamType.unary,
    skilientidentityv1identity.CancelAccountDeletionRequest.new,
    skilientidentityv1identity.CancelAccountDeletionResponse.new,
  );

  /// GrantStaffRole gives a role to an account with two-factor set up (super admins, audited).
  static const grantStaffRole = connect.Spec(
    '/$name/GrantStaffRole',
    connect.StreamType.unary,
    skilientidentityv1identity.GrantStaffRoleRequest.new,
    skilientidentityv1identity.GrantStaffRoleResponse.new,
  );

  /// RevokeStaffRole removes a role; never the last super admin (super admins, audited).
  static const revokeStaffRole = connect.Spec(
    '/$name/RevokeStaffRole',
    connect.StreamType.unary,
    skilientidentityv1identity.RevokeStaffRoleRequest.new,
    skilientidentityv1identity.RevokeStaffRoleResponse.new,
  );

  /// OpsResetMfa removes a user's two-factor after an identity check (super admins, audited).
  static const opsResetMfa = connect.Spec(
    '/$name/OpsResetMfa',
    connect.StreamType.unary,
    skilientidentityv1identity.OpsResetMfaRequest.new,
    skilientidentityv1identity.OpsResetMfaResponse.new,
  );

  /// SanctionUser applies identity's half of a sanction: ends sessions and, for a ban, sets the ban (trust calls it).
  static const sanctionUser = connect.Spec(
    '/$name/SanctionUser',
    connect.StreamType.unary,
    skilientidentityv1identity.SanctionUserRequest.new,
    skilientidentityv1identity.SanctionUserResponse.new,
  );

  /// LiftSanction lifts identity's half of a ban (trust calls it).
  static const liftSanction = connect.Spec(
    '/$name/LiftSanction',
    connect.StreamType.unary,
    skilientidentityv1identity.LiftSanctionRequest.new,
    skilientidentityv1identity.LiftSanctionResponse.new,
  );

  /// CompleteGithubLink records identity's security event for a GitHub link (work calls it).
  static const completeGithubLink = connect.Spec(
    '/$name/CompleteGithubLink',
    connect.StreamType.unary,
    skilientidentityv1identity.CompleteGithubLinkRequest.new,
    skilientidentityv1identity.CompleteGithubLinkResponse.new,
  );

  /// DisconnectGithub records identity's security event for a GitHub unlink (work calls it).
  static const disconnectGithub = connect.Spec(
    '/$name/DisconnectGithub',
    connect.StreamType.unary,
    skilientidentityv1identity.DisconnectGithubRequest.new,
    skilientidentityv1identity.DisconnectGithubResponse.new,
  );
}
