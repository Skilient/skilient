// This is a generated file - do not edit.
//
// Generated from skilient/identity/v1/identity.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'identity.pb.dart' as $0;
import 'identity.pbjson.dart';

export 'identity.pb.dart';

abstract class IdentityServiceBase extends $pb.GeneratedService {
  $async.Future<$0.GetGateStateResponse> getGateState(
      $pb.ServerContext ctx, $0.GetGateStateRequest request);
  $async.Future<$0.SigninStatusResponse> signinStatus(
      $pb.ServerContext ctx, $0.SigninStatusRequest request);
  $async.Future<$0.BackupCodesRemainingResponse> backupCodesRemaining(
      $pb.ServerContext ctx, $0.BackupCodesRemainingRequest request);
  $async.Future<$0.StaffRolesOfResponse> staffRolesOf(
      $pb.ServerContext ctx, $0.StaffRolesOfRequest request);
  $async.Future<$0.CurrentAgreementVersionResponse> currentAgreementVersion(
      $pb.ServerContext ctx, $0.CurrentAgreementVersionRequest request);
  $async.Future<$0.MyAccountResponse> myAccount(
      $pb.ServerContext ctx, $0.MyAccountRequest request);
  $async.Future<$0.PersonalEmailDomainsResponse> personalEmailDomains(
      $pb.ServerContext ctx, $0.PersonalEmailDomainsRequest request);
  $async.Future<$0.OpsStaffResponse> opsStaff(
      $pb.ServerContext ctx, $0.OpsStaffRequest request);
  $async.Future<$0.OpsAccountFactsResponse> opsAccountFacts(
      $pb.ServerContext ctx, $0.OpsAccountFactsRequest request);
  $async.Future<$0.ListSecurityEventsResponse> listSecurityEvents(
      $pb.ServerContext ctx, $0.ListSecurityEventsRequest request);
  $async.Future<$0.ListAuthenticatorsResponse> listAuthenticators(
      $pb.ServerContext ctx, $0.ListAuthenticatorsRequest request);
  $async.Future<$0.ListSessionsResponse> listSessions(
      $pb.ServerContext ctx, $0.ListSessionsRequest request);
  $async.Future<$0.GetSignupDetailsResponse> getSignupDetails(
      $pb.ServerContext ctx, $0.GetSignupDetailsRequest request);
  $async.Future<$0.CheckEmailDomainsResponse> checkEmailDomains(
      $pb.ServerContext ctx, $0.CheckEmailDomainsRequest request);
  $async.Future<$0.ResolveEmailsResponse> resolveEmails(
      $pb.ServerContext ctx, $0.ResolveEmailsRequest request);
  $async.Future<$0.EmailsOfResponse> emailsOf(
      $pb.ServerContext ctx, $0.EmailsOfRequest request);
  $async.Future<$0.SendAddressCodeResponse> sendAddressCode(
      $pb.ServerContext ctx, $0.SendAddressCodeRequest request);
  $async.Future<$0.CheckAddressCodeResponse> checkAddressCode(
      $pb.ServerContext ctx, $0.CheckAddressCodeRequest request);
  $async.Future<$0.SignUpResponse> signUp(
      $pb.ServerContext ctx, $0.SignUpRequest request);
  $async.Future<$0.VerifyEmailResponse> verifyEmail(
      $pb.ServerContext ctx, $0.VerifyEmailRequest request);
  $async.Future<$0.RequestEmailCodeResponse> requestEmailCode(
      $pb.ServerContext ctx, $0.RequestEmailCodeRequest request);
  $async.Future<$0.SignInWithCodeResponse> signInWithCode(
      $pb.ServerContext ctx, $0.SignInWithCodeRequest request);
  $async.Future<$0.SignInPasswordResponse> signInPassword(
      $pb.ServerContext ctx, $0.SignInPasswordRequest request);
  $async.Future<$0.SignInWithGoogleResponse> signInWithGoogle(
      $pb.ServerContext ctx, $0.SignInWithGoogleRequest request);
  $async.Future<$0.SignInWithGoogleIdTokenResponse> signInWithGoogleIdToken(
      $pb.ServerContext ctx, $0.SignInWithGoogleIdTokenRequest request);
  $async.Future<$0.RefreshResponse> refresh(
      $pb.ServerContext ctx, $0.RefreshRequest request);
  $async.Future<$0.SignOutResponse> signOut(
      $pb.ServerContext ctx, $0.SignOutRequest request);
  $async.Future<$0.SecurityNotMeResponse> securityNotMe(
      $pb.ServerContext ctx, $0.SecurityNotMeRequest request);
  $async.Future<$0.LogSecurityEventResponse> logSecurityEvent(
      $pb.ServerContext ctx, $0.LogSecurityEventRequest request);
  $async.Future<$0.ChangePasswordResponse> changePassword(
      $pb.ServerContext ctx, $0.ChangePasswordRequest request);
  $async.Future<$0.RequestPasswordResetResponse> requestPasswordReset(
      $pb.ServerContext ctx, $0.RequestPasswordResetRequest request);
  $async.Future<$0.ResetPasswordResponse> resetPassword(
      $pb.ServerContext ctx, $0.ResetPasswordRequest request);
  $async.Future<$0.EnrollTotpResponse> enrollTotp(
      $pb.ServerContext ctx, $0.EnrollTotpRequest request);
  $async.Future<$0.VerifyTotpResponse> verifyTotp(
      $pb.ServerContext ctx, $0.VerifyTotpRequest request);
  $async.Future<$0.RemoveTotpResponse> removeTotp(
      $pb.ServerContext ctx, $0.RemoveTotpRequest request);
  $async.Future<$0.CreateBackupCodesResponse> createBackupCodes(
      $pb.ServerContext ctx, $0.CreateBackupCodesRequest request);
  $async.Future<$0.UseBackupCodeResponse> useBackupCode(
      $pb.ServerContext ctx, $0.UseBackupCodeRequest request);
  $async.Future<$0.DeleteBackupCodesResponse> deleteBackupCodes(
      $pb.ServerContext ctx, $0.DeleteBackupCodesRequest request);
  $async.Future<$0.AcceptAgreementResponse> acceptAgreement(
      $pb.ServerContext ctx, $0.AcceptAgreementRequest request);
  $async.Future<$0.RequestAccountDeletionResponse> requestAccountDeletion(
      $pb.ServerContext ctx, $0.RequestAccountDeletionRequest request);
  $async.Future<$0.CancelAccountDeletionResponse> cancelAccountDeletion(
      $pb.ServerContext ctx, $0.CancelAccountDeletionRequest request);
  $async.Future<$0.GrantStaffRoleResponse> grantStaffRole(
      $pb.ServerContext ctx, $0.GrantStaffRoleRequest request);
  $async.Future<$0.RevokeStaffRoleResponse> revokeStaffRole(
      $pb.ServerContext ctx, $0.RevokeStaffRoleRequest request);
  $async.Future<$0.OpsResetMfaResponse> opsResetMfa(
      $pb.ServerContext ctx, $0.OpsResetMfaRequest request);
  $async.Future<$0.SanctionUserResponse> sanctionUser(
      $pb.ServerContext ctx, $0.SanctionUserRequest request);
  $async.Future<$0.LiftSanctionResponse> liftSanction(
      $pb.ServerContext ctx, $0.LiftSanctionRequest request);
  $async.Future<$0.CompleteGithubLinkResponse> completeGithubLink(
      $pb.ServerContext ctx, $0.CompleteGithubLinkRequest request);
  $async.Future<$0.DisconnectGithubResponse> disconnectGithub(
      $pb.ServerContext ctx, $0.DisconnectGithubRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'GetGateState':
        return $0.GetGateStateRequest();
      case 'SigninStatus':
        return $0.SigninStatusRequest();
      case 'BackupCodesRemaining':
        return $0.BackupCodesRemainingRequest();
      case 'StaffRolesOf':
        return $0.StaffRolesOfRequest();
      case 'CurrentAgreementVersion':
        return $0.CurrentAgreementVersionRequest();
      case 'MyAccount':
        return $0.MyAccountRequest();
      case 'PersonalEmailDomains':
        return $0.PersonalEmailDomainsRequest();
      case 'OpsStaff':
        return $0.OpsStaffRequest();
      case 'OpsAccountFacts':
        return $0.OpsAccountFactsRequest();
      case 'ListSecurityEvents':
        return $0.ListSecurityEventsRequest();
      case 'ListAuthenticators':
        return $0.ListAuthenticatorsRequest();
      case 'ListSessions':
        return $0.ListSessionsRequest();
      case 'GetSignupDetails':
        return $0.GetSignupDetailsRequest();
      case 'CheckEmailDomains':
        return $0.CheckEmailDomainsRequest();
      case 'ResolveEmails':
        return $0.ResolveEmailsRequest();
      case 'EmailsOf':
        return $0.EmailsOfRequest();
      case 'SendAddressCode':
        return $0.SendAddressCodeRequest();
      case 'CheckAddressCode':
        return $0.CheckAddressCodeRequest();
      case 'SignUp':
        return $0.SignUpRequest();
      case 'VerifyEmail':
        return $0.VerifyEmailRequest();
      case 'RequestEmailCode':
        return $0.RequestEmailCodeRequest();
      case 'SignInWithCode':
        return $0.SignInWithCodeRequest();
      case 'SignInPassword':
        return $0.SignInPasswordRequest();
      case 'SignInWithGoogle':
        return $0.SignInWithGoogleRequest();
      case 'SignInWithGoogleIdToken':
        return $0.SignInWithGoogleIdTokenRequest();
      case 'Refresh':
        return $0.RefreshRequest();
      case 'SignOut':
        return $0.SignOutRequest();
      case 'SecurityNotMe':
        return $0.SecurityNotMeRequest();
      case 'LogSecurityEvent':
        return $0.LogSecurityEventRequest();
      case 'ChangePassword':
        return $0.ChangePasswordRequest();
      case 'RequestPasswordReset':
        return $0.RequestPasswordResetRequest();
      case 'ResetPassword':
        return $0.ResetPasswordRequest();
      case 'EnrollTotp':
        return $0.EnrollTotpRequest();
      case 'VerifyTotp':
        return $0.VerifyTotpRequest();
      case 'RemoveTotp':
        return $0.RemoveTotpRequest();
      case 'CreateBackupCodes':
        return $0.CreateBackupCodesRequest();
      case 'UseBackupCode':
        return $0.UseBackupCodeRequest();
      case 'DeleteBackupCodes':
        return $0.DeleteBackupCodesRequest();
      case 'AcceptAgreement':
        return $0.AcceptAgreementRequest();
      case 'RequestAccountDeletion':
        return $0.RequestAccountDeletionRequest();
      case 'CancelAccountDeletion':
        return $0.CancelAccountDeletionRequest();
      case 'GrantStaffRole':
        return $0.GrantStaffRoleRequest();
      case 'RevokeStaffRole':
        return $0.RevokeStaffRoleRequest();
      case 'OpsResetMfa':
        return $0.OpsResetMfaRequest();
      case 'SanctionUser':
        return $0.SanctionUserRequest();
      case 'LiftSanction':
        return $0.LiftSanctionRequest();
      case 'CompleteGithubLink':
        return $0.CompleteGithubLinkRequest();
      case 'DisconnectGithub':
        return $0.DisconnectGithubRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'GetGateState':
        return getGateState(ctx, request as $0.GetGateStateRequest);
      case 'SigninStatus':
        return signinStatus(ctx, request as $0.SigninStatusRequest);
      case 'BackupCodesRemaining':
        return backupCodesRemaining(
            ctx, request as $0.BackupCodesRemainingRequest);
      case 'StaffRolesOf':
        return staffRolesOf(ctx, request as $0.StaffRolesOfRequest);
      case 'CurrentAgreementVersion':
        return currentAgreementVersion(
            ctx, request as $0.CurrentAgreementVersionRequest);
      case 'MyAccount':
        return myAccount(ctx, request as $0.MyAccountRequest);
      case 'PersonalEmailDomains':
        return personalEmailDomains(
            ctx, request as $0.PersonalEmailDomainsRequest);
      case 'OpsStaff':
        return opsStaff(ctx, request as $0.OpsStaffRequest);
      case 'OpsAccountFacts':
        return opsAccountFacts(ctx, request as $0.OpsAccountFactsRequest);
      case 'ListSecurityEvents':
        return listSecurityEvents(ctx, request as $0.ListSecurityEventsRequest);
      case 'ListAuthenticators':
        return listAuthenticators(ctx, request as $0.ListAuthenticatorsRequest);
      case 'ListSessions':
        return listSessions(ctx, request as $0.ListSessionsRequest);
      case 'GetSignupDetails':
        return getSignupDetails(ctx, request as $0.GetSignupDetailsRequest);
      case 'CheckEmailDomains':
        return checkEmailDomains(ctx, request as $0.CheckEmailDomainsRequest);
      case 'ResolveEmails':
        return resolveEmails(ctx, request as $0.ResolveEmailsRequest);
      case 'EmailsOf':
        return emailsOf(ctx, request as $0.EmailsOfRequest);
      case 'SendAddressCode':
        return sendAddressCode(ctx, request as $0.SendAddressCodeRequest);
      case 'CheckAddressCode':
        return checkAddressCode(ctx, request as $0.CheckAddressCodeRequest);
      case 'SignUp':
        return signUp(ctx, request as $0.SignUpRequest);
      case 'VerifyEmail':
        return verifyEmail(ctx, request as $0.VerifyEmailRequest);
      case 'RequestEmailCode':
        return requestEmailCode(ctx, request as $0.RequestEmailCodeRequest);
      case 'SignInWithCode':
        return signInWithCode(ctx, request as $0.SignInWithCodeRequest);
      case 'SignInPassword':
        return signInPassword(ctx, request as $0.SignInPasswordRequest);
      case 'SignInWithGoogle':
        return signInWithGoogle(ctx, request as $0.SignInWithGoogleRequest);
      case 'SignInWithGoogleIdToken':
        return signInWithGoogleIdToken(
            ctx, request as $0.SignInWithGoogleIdTokenRequest);
      case 'Refresh':
        return refresh(ctx, request as $0.RefreshRequest);
      case 'SignOut':
        return signOut(ctx, request as $0.SignOutRequest);
      case 'SecurityNotMe':
        return securityNotMe(ctx, request as $0.SecurityNotMeRequest);
      case 'LogSecurityEvent':
        return logSecurityEvent(ctx, request as $0.LogSecurityEventRequest);
      case 'ChangePassword':
        return changePassword(ctx, request as $0.ChangePasswordRequest);
      case 'RequestPasswordReset':
        return requestPasswordReset(
            ctx, request as $0.RequestPasswordResetRequest);
      case 'ResetPassword':
        return resetPassword(ctx, request as $0.ResetPasswordRequest);
      case 'EnrollTotp':
        return enrollTotp(ctx, request as $0.EnrollTotpRequest);
      case 'VerifyTotp':
        return verifyTotp(ctx, request as $0.VerifyTotpRequest);
      case 'RemoveTotp':
        return removeTotp(ctx, request as $0.RemoveTotpRequest);
      case 'CreateBackupCodes':
        return createBackupCodes(ctx, request as $0.CreateBackupCodesRequest);
      case 'UseBackupCode':
        return useBackupCode(ctx, request as $0.UseBackupCodeRequest);
      case 'DeleteBackupCodes':
        return deleteBackupCodes(ctx, request as $0.DeleteBackupCodesRequest);
      case 'AcceptAgreement':
        return acceptAgreement(ctx, request as $0.AcceptAgreementRequest);
      case 'RequestAccountDeletion':
        return requestAccountDeletion(
            ctx, request as $0.RequestAccountDeletionRequest);
      case 'CancelAccountDeletion':
        return cancelAccountDeletion(
            ctx, request as $0.CancelAccountDeletionRequest);
      case 'GrantStaffRole':
        return grantStaffRole(ctx, request as $0.GrantStaffRoleRequest);
      case 'RevokeStaffRole':
        return revokeStaffRole(ctx, request as $0.RevokeStaffRoleRequest);
      case 'OpsResetMfa':
        return opsResetMfa(ctx, request as $0.OpsResetMfaRequest);
      case 'SanctionUser':
        return sanctionUser(ctx, request as $0.SanctionUserRequest);
      case 'LiftSanction':
        return liftSanction(ctx, request as $0.LiftSanctionRequest);
      case 'CompleteGithubLink':
        return completeGithubLink(ctx, request as $0.CompleteGithubLinkRequest);
      case 'DisconnectGithub':
        return disconnectGithub(ctx, request as $0.DisconnectGithubRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => IdentityServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => IdentityServiceBase$messageJson;
}
