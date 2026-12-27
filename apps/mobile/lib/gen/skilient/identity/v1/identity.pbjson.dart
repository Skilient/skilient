// This is a generated file - do not edit.
//
// Generated from skilient/identity/v1/identity.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use accountRoleDescriptor instead')
const AccountRole$json = {
  '1': 'AccountRole',
  '2': [
    {'1': 'ACCOUNT_ROLE_UNSPECIFIED', '2': 0},
    {'1': 'ACCOUNT_ROLE_STUDENT', '2': 1},
    {'1': 'ACCOUNT_ROLE_FACULTY', '2': 2},
    {'1': 'ACCOUNT_ROLE_RECRUITER', '2': 3},
    {'1': 'ACCOUNT_ROLE_UNIVERSITY_ADMIN', '2': 4},
  ],
};

/// Descriptor for `AccountRole`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List accountRoleDescriptor = $convert.base64Decode(
    'CgtBY2NvdW50Um9sZRIcChhBQ0NPVU5UX1JPTEVfVU5TUEVDSUZJRUQQABIYChRBQ0NPVU5UX1'
    'JPTEVfU1RVREVOVBABEhgKFEFDQ09VTlRfUk9MRV9GQUNVTFRZEAISGgoWQUNDT1VOVF9ST0xF'
    'X1JFQ1JVSVRFUhADEiEKHUFDQ09VTlRfUk9MRV9VTklWRVJTSVRZX0FETUlOEAQ=');

@$core.Deprecated('Use staffRoleDescriptor instead')
const StaffRole$json = {
  '1': 'StaffRole',
  '2': [
    {'1': 'STAFF_ROLE_UNSPECIFIED', '2': 0},
    {'1': 'STAFF_ROLE_MODERATOR', '2': 1},
    {'1': 'STAFF_ROLE_TRUST_REVIEWER', '2': 2},
    {'1': 'STAFF_ROLE_ACCOUNTS', '2': 3},
    {'1': 'STAFF_ROLE_SUPER_ADMIN', '2': 4},
  ],
};

/// Descriptor for `StaffRole`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List staffRoleDescriptor = $convert.base64Decode(
    'CglTdGFmZlJvbGUSGgoWU1RBRkZfUk9MRV9VTlNQRUNJRklFRBAAEhgKFFNUQUZGX1JPTEVfTU'
    '9ERVJBVE9SEAESHQoZU1RBRkZfUk9MRV9UUlVTVF9SRVZJRVdFUhACEhcKE1NUQUZGX1JPTEVf'
    'QUNDT1VOVFMQAxIaChZTVEFGRl9ST0xFX1NVUEVSX0FETUlOEAQ=');

@$core.Deprecated('Use signOutScopeDescriptor instead')
const SignOutScope$json = {
  '1': 'SignOutScope',
  '2': [
    {'1': 'SIGN_OUT_SCOPE_UNSPECIFIED', '2': 0},
    {'1': 'SIGN_OUT_SCOPE_LOCAL', '2': 1},
    {'1': 'SIGN_OUT_SCOPE_OTHERS', '2': 2},
    {'1': 'SIGN_OUT_SCOPE_GLOBAL', '2': 3},
  ],
};

/// Descriptor for `SignOutScope`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List signOutScopeDescriptor = $convert.base64Decode(
    'CgxTaWduT3V0U2NvcGUSHgoaU0lHTl9PVVRfU0NPUEVfVU5TUEVDSUZJRUQQABIYChRTSUdOX0'
    '9VVF9TQ09QRV9MT0NBTBABEhkKFVNJR05fT1VUX1NDT1BFX09USEVSUxACEhkKFVNJR05fT1VU'
    'X1NDT1BFX0dMT0JBTBAD');

@$core.Deprecated('Use portalsDescriptor instead')
const Portals$json = {
  '1': 'Portals',
  '2': [
    {'1': 'recruiter', '3': 1, '4': 1, '5': 8, '10': 'recruiter'},
    {'1': 'university', '3': 2, '4': 1, '5': 8, '10': 'university'},
  ],
  '9': [
    {'1': 3, '2': 4},
  ],
  '10': ['faculty'],
};

/// Descriptor for `Portals`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List portalsDescriptor = $convert.base64Decode(
    'CgdQb3J0YWxzEhwKCXJlY3J1aXRlchgBIAEoCFIJcmVjcnVpdGVyEh4KCnVuaXZlcnNpdHkYAi'
    'ABKAhSCnVuaXZlcnNpdHlKBAgDEARSB2ZhY3VsdHk=');

@$core.Deprecated('Use sessionDescriptor instead')
const Session$json = {
  '1': 'Session',
  '2': [
    {'1': 'access_token', '3': 1, '4': 1, '5': 9, '10': 'accessToken'},
    {'1': 'refresh_token', '3': 2, '4': 1, '5': 9, '10': 'refreshToken'},
    {
      '1': 'expires_in_seconds',
      '3': 3,
      '4': 1,
      '5': 13,
      '10': 'expiresInSeconds'
    },
    {'1': 'session_id', '3': 4, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'aal', '3': 5, '4': 1, '5': 9, '10': 'aal'},
  ],
};

/// Descriptor for `Session`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sessionDescriptor = $convert.base64Decode(
    'CgdTZXNzaW9uEiEKDGFjY2Vzc190b2tlbhgBIAEoCVILYWNjZXNzVG9rZW4SIwoNcmVmcmVzaF'
    '90b2tlbhgCIAEoCVIMcmVmcmVzaFRva2VuEiwKEmV4cGlyZXNfaW5fc2Vjb25kcxgDIAEoDVIQ'
    'ZXhwaXJlc0luU2Vjb25kcxIdCgpzZXNzaW9uX2lkGAQgASgJUglzZXNzaW9uSWQSEAoDYWFsGA'
    'UgASgJUgNhYWw=');

@$core.Deprecated('Use myAccountRequestDescriptor instead')
const MyAccountRequest$json = {
  '1': 'MyAccountRequest',
};

/// Descriptor for `MyAccountRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myAccountRequestDescriptor =
    $convert.base64Decode('ChBNeUFjY291bnRSZXF1ZXN0');

@$core.Deprecated('Use myAccountResponseDescriptor instead')
const MyAccountResponse$json = {
  '1': 'MyAccountResponse',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'email', '3': 2, '4': 1, '5': 9, '10': 'email'},
    {'1': 'has_password', '3': 3, '4': 1, '5': 8, '10': 'hasPassword'},
  ],
};

/// Descriptor for `MyAccountResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myAccountResponseDescriptor = $convert.base64Decode(
    'ChFNeUFjY291bnRSZXNwb25zZRIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQSFAoFZW1haWwYAi'
    'ABKAlSBWVtYWlsEiEKDGhhc19wYXNzd29yZBgDIAEoCFILaGFzUGFzc3dvcmQ=');

@$core.Deprecated('Use opsAccountFactsRequestDescriptor instead')
const OpsAccountFactsRequest$json = {
  '1': 'OpsAccountFactsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `OpsAccountFactsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsAccountFactsRequestDescriptor =
    $convert.base64Decode(
        'ChZPcHNBY2NvdW50RmFjdHNSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZA==');

@$core.Deprecated('Use opsAccountFactsResponseDescriptor instead')
const OpsAccountFactsResponse$json = {
  '1': 'OpsAccountFactsResponse',
  '2': [
    {'1': 'email_confirmed', '3': 1, '4': 1, '5': 8, '10': 'emailConfirmed'},
    {'1': 'two_factor', '3': 2, '4': 1, '5': 8, '10': 'twoFactor'},
    {'1': 'backup_codes', '3': 3, '4': 1, '5': 5, '10': 'backupCodes'},
    {'1': 'last_sign_in_at', '3': 4, '4': 1, '5': 9, '10': 'lastSignInAt'},
    {'1': 'staff_roles', '3': 5, '4': 3, '5': 9, '10': 'staffRoles'},
  ],
};

/// Descriptor for `OpsAccountFactsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsAccountFactsResponseDescriptor = $convert.base64Decode(
    'ChdPcHNBY2NvdW50RmFjdHNSZXNwb25zZRInCg9lbWFpbF9jb25maXJtZWQYASABKAhSDmVtYW'
    'lsQ29uZmlybWVkEh0KCnR3b19mYWN0b3IYAiABKAhSCXR3b0ZhY3RvchIhCgxiYWNrdXBfY29k'
    'ZXMYAyABKAVSC2JhY2t1cENvZGVzEiUKD2xhc3Rfc2lnbl9pbl9hdBgEIAEoCVIMbGFzdFNpZ2'
    '5JbkF0Eh8KC3N0YWZmX3JvbGVzGAUgAygJUgpzdGFmZlJvbGVz');

@$core.Deprecated('Use personalEmailDomainsRequestDescriptor instead')
const PersonalEmailDomainsRequest$json = {
  '1': 'PersonalEmailDomainsRequest',
};

/// Descriptor for `PersonalEmailDomainsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List personalEmailDomainsRequestDescriptor =
    $convert.base64Decode('ChtQZXJzb25hbEVtYWlsRG9tYWluc1JlcXVlc3Q=');

@$core.Deprecated('Use personalEmailDomainsResponseDescriptor instead')
const PersonalEmailDomainsResponse$json = {
  '1': 'PersonalEmailDomainsResponse',
  '2': [
    {'1': 'domains', '3': 1, '4': 3, '5': 9, '10': 'domains'},
  ],
};

/// Descriptor for `PersonalEmailDomainsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List personalEmailDomainsResponseDescriptor =
    $convert.base64Decode(
        'ChxQZXJzb25hbEVtYWlsRG9tYWluc1Jlc3BvbnNlEhgKB2RvbWFpbnMYASADKAlSB2RvbWFpbn'
        'M=');

@$core.Deprecated('Use getGateStateRequestDescriptor instead')
const GetGateStateRequest$json = {
  '1': 'GetGateStateRequest',
};

/// Descriptor for `GetGateStateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getGateStateRequestDescriptor =
    $convert.base64Decode('ChNHZXRHYXRlU3RhdGVSZXF1ZXN0');

@$core.Deprecated('Use getGateStateResponseDescriptor instead')
const GetGateStateResponse$json = {
  '1': 'GetGateStateResponse',
  '2': [
    {'1': 'has_profile', '3': 1, '4': 1, '5': 8, '10': 'hasProfile'},
    {
      '1': 'role',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.skilient.identity.v1.AccountRole',
      '10': 'role'
    },
    {'1': 'university_id', '3': 3, '4': 1, '5': 9, '10': 'universityId'},
    {
      '1': 'onboarding_complete',
      '3': 4,
      '4': 1,
      '5': 8,
      '10': 'onboardingComplete'
    },
    {'1': 'onboarding_step', '3': 5, '4': 1, '5': 13, '10': 'onboardingStep'},
    {
      '1': 'agreement_version',
      '3': 6,
      '4': 1,
      '5': 13,
      '10': 'agreementVersion'
    },
    {
      '1': 'agreement_accepted',
      '3': 7,
      '4': 1,
      '5': 8,
      '10': 'agreementAccepted'
    },
    {'1': 'email_allowed', '3': 8, '4': 1, '5': 8, '10': 'emailAllowed'},
    {'1': 'status', '3': 9, '4': 1, '5': 9, '10': 'status'},
    {
      '1': 'portals',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.skilient.identity.v1.Portals',
      '10': 'portals'
    },
    {
      '1': 'has_accepted_before',
      '3': 11,
      '4': 1,
      '5': 8,
      '10': 'hasAcceptedBefore'
    },
  ],
};

/// Descriptor for `GetGateStateResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getGateStateResponseDescriptor = $convert.base64Decode(
    'ChRHZXRHYXRlU3RhdGVSZXNwb25zZRIfCgtoYXNfcHJvZmlsZRgBIAEoCFIKaGFzUHJvZmlsZR'
    'I1CgRyb2xlGAIgASgOMiEuc2tpbGllbnQuaWRlbnRpdHkudjEuQWNjb3VudFJvbGVSBHJvbGUS'
    'IwoNdW5pdmVyc2l0eV9pZBgDIAEoCVIMdW5pdmVyc2l0eUlkEi8KE29uYm9hcmRpbmdfY29tcG'
    'xldGUYBCABKAhSEm9uYm9hcmRpbmdDb21wbGV0ZRInCg9vbmJvYXJkaW5nX3N0ZXAYBSABKA1S'
    'Dm9uYm9hcmRpbmdTdGVwEisKEWFncmVlbWVudF92ZXJzaW9uGAYgASgNUhBhZ3JlZW1lbnRWZX'
    'JzaW9uEi0KEmFncmVlbWVudF9hY2NlcHRlZBgHIAEoCFIRYWdyZWVtZW50QWNjZXB0ZWQSIwoN'
    'ZW1haWxfYWxsb3dlZBgIIAEoCFIMZW1haWxBbGxvd2VkEhYKBnN0YXR1cxgJIAEoCVIGc3RhdH'
    'VzEjcKB3BvcnRhbHMYCiABKAsyHS5za2lsaWVudC5pZGVudGl0eS52MS5Qb3J0YWxzUgdwb3J0'
    'YWxzEi4KE2hhc19hY2NlcHRlZF9iZWZvcmUYCyABKAhSEWhhc0FjY2VwdGVkQmVmb3Jl');

@$core.Deprecated('Use signinStatusRequestDescriptor instead')
const SigninStatusRequest$json = {
  '1': 'SigninStatusRequest',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
    {'1': 'ip_hash', '3': 2, '4': 1, '5': 9, '10': 'ipHash'},
  ],
};

/// Descriptor for `SigninStatusRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signinStatusRequestDescriptor = $convert.base64Decode(
    'ChNTaWduaW5TdGF0dXNSZXF1ZXN0EhQKBWVtYWlsGAEgASgJUgVlbWFpbBIXCgdpcF9oYXNoGA'
    'IgASgJUgZpcEhhc2g=');

@$core.Deprecated('Use signinStatusResponseDescriptor instead')
const SigninStatusResponse$json = {
  '1': 'SigninStatusResponse',
  '2': [
    {'1': 'failures', '3': 1, '4': 1, '5': 13, '10': 'failures'},
    {'1': 'captcha_required', '3': 2, '4': 1, '5': 8, '10': 'captchaRequired'},
    {
      '1': 'retry_after_seconds',
      '3': 3,
      '4': 1,
      '5': 13,
      '10': 'retryAfterSeconds'
    },
  ],
};

/// Descriptor for `SigninStatusResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signinStatusResponseDescriptor = $convert.base64Decode(
    'ChRTaWduaW5TdGF0dXNSZXNwb25zZRIaCghmYWlsdXJlcxgBIAEoDVIIZmFpbHVyZXMSKQoQY2'
    'FwdGNoYV9yZXF1aXJlZBgCIAEoCFIPY2FwdGNoYVJlcXVpcmVkEi4KE3JldHJ5X2FmdGVyX3Nl'
    'Y29uZHMYAyABKA1SEXJldHJ5QWZ0ZXJTZWNvbmRz');

@$core.Deprecated('Use backupCodesRemainingRequestDescriptor instead')
const BackupCodesRemainingRequest$json = {
  '1': 'BackupCodesRemainingRequest',
};

/// Descriptor for `BackupCodesRemainingRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List backupCodesRemainingRequestDescriptor =
    $convert.base64Decode('ChtCYWNrdXBDb2Rlc1JlbWFpbmluZ1JlcXVlc3Q=');

@$core.Deprecated('Use backupCodesRemainingResponseDescriptor instead')
const BackupCodesRemainingResponse$json = {
  '1': 'BackupCodesRemainingResponse',
  '2': [
    {'1': 'remaining', '3': 1, '4': 1, '5': 13, '10': 'remaining'},
  ],
};

/// Descriptor for `BackupCodesRemainingResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List backupCodesRemainingResponseDescriptor =
    $convert.base64Decode(
        'ChxCYWNrdXBDb2Rlc1JlbWFpbmluZ1Jlc3BvbnNlEhwKCXJlbWFpbmluZxgBIAEoDVIJcmVtYW'
        'luaW5n');

@$core.Deprecated('Use staffRolesOfRequestDescriptor instead')
const StaffRolesOfRequest$json = {
  '1': 'StaffRolesOfRequest',
  '2': [
    {'1': 'user_ids', '3': 1, '4': 3, '5': 9, '10': 'userIds'},
  ],
};

/// Descriptor for `StaffRolesOfRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List staffRolesOfRequestDescriptor =
    $convert.base64Decode(
        'ChNTdGFmZlJvbGVzT2ZSZXF1ZXN0EhkKCHVzZXJfaWRzGAEgAygJUgd1c2VySWRz');

@$core.Deprecated('Use staffRolesOfResponseDescriptor instead')
const StaffRolesOfResponse$json = {
  '1': 'StaffRolesOfResponse',
  '2': [
    {
      '1': 'users',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.identity.v1.StaffRolesOfResponse.Entry',
      '10': 'users'
    },
  ],
  '3': [StaffRolesOfResponse_Entry$json],
};

@$core.Deprecated('Use staffRolesOfResponseDescriptor instead')
const StaffRolesOfResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {
      '1': 'roles',
      '3': 2,
      '4': 3,
      '5': 14,
      '6': '.skilient.identity.v1.StaffRole',
      '10': 'roles'
    },
  ],
};

/// Descriptor for `StaffRolesOfResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List staffRolesOfResponseDescriptor = $convert.base64Decode(
    'ChRTdGFmZlJvbGVzT2ZSZXNwb25zZRJGCgV1c2VycxgBIAMoCzIwLnNraWxpZW50LmlkZW50aX'
    'R5LnYxLlN0YWZmUm9sZXNPZlJlc3BvbnNlLkVudHJ5UgV1c2VycxpXCgVFbnRyeRIXCgd1c2Vy'
    'X2lkGAEgASgJUgZ1c2VySWQSNQoFcm9sZXMYAiADKA4yHy5za2lsaWVudC5pZGVudGl0eS52MS'
    '5TdGFmZlJvbGVSBXJvbGVz');

@$core.Deprecated('Use currentAgreementVersionRequestDescriptor instead')
const CurrentAgreementVersionRequest$json = {
  '1': 'CurrentAgreementVersionRequest',
  '2': [
    {'1': 'with_text', '3': 1, '4': 1, '5': 8, '10': 'withText'},
  ],
};

/// Descriptor for `CurrentAgreementVersionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List currentAgreementVersionRequestDescriptor =
    $convert.base64Decode(
        'Ch5DdXJyZW50QWdyZWVtZW50VmVyc2lvblJlcXVlc3QSGwoJd2l0aF90ZXh0GAEgASgIUgh3aX'
        'RoVGV4dA==');

@$core.Deprecated('Use currentAgreementVersionResponseDescriptor instead')
const CurrentAgreementVersionResponse$json = {
  '1': 'CurrentAgreementVersionResponse',
  '2': [
    {'1': 'version', '3': 1, '4': 1, '5': 13, '10': 'version'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'summary_md', '3': 3, '4': 1, '5': 9, '10': 'summaryMd'},
    {'1': 'body_md', '3': 4, '4': 1, '5': 9, '10': 'bodyMd'},
  ],
};

/// Descriptor for `CurrentAgreementVersionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List currentAgreementVersionResponseDescriptor =
    $convert.base64Decode(
        'Ch9DdXJyZW50QWdyZWVtZW50VmVyc2lvblJlc3BvbnNlEhgKB3ZlcnNpb24YASABKA1SB3Zlcn'
        'Npb24SFAoFdGl0bGUYAiABKAlSBXRpdGxlEh0KCnN1bW1hcnlfbWQYAyABKAlSCXN1bW1hcnlN'
        'ZBIXCgdib2R5X21kGAQgASgJUgZib2R5TWQ=');

@$core.Deprecated('Use opsStaffRequestDescriptor instead')
const OpsStaffRequest$json = {
  '1': 'OpsStaffRequest',
};

/// Descriptor for `OpsStaffRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsStaffRequestDescriptor =
    $convert.base64Decode('Cg9PcHNTdGFmZlJlcXVlc3Q=');

@$core.Deprecated('Use opsStaffResponseDescriptor instead')
const OpsStaffResponse$json = {
  '1': 'OpsStaffResponse',
  '2': [
    {
      '1': 'members',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.identity.v1.OpsStaffResponse.Member',
      '10': 'members'
    },
  ],
  '3': [OpsStaffResponse_Member$json],
};

@$core.Deprecated('Use opsStaffResponseDescriptor instead')
const OpsStaffResponse_Member$json = {
  '1': 'Member',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'email', '3': 2, '4': 1, '5': 9, '10': 'email'},
    {
      '1': 'roles',
      '3': 3,
      '4': 3,
      '5': 14,
      '6': '.skilient.identity.v1.StaffRole',
      '10': 'roles'
    },
    {'1': 'since', '3': 4, '4': 1, '5': 9, '10': 'since'},
    {'1': 'is_me', '3': 5, '4': 1, '5': 8, '10': 'isMe'},
    {'1': 'two_factor', '3': 6, '4': 1, '5': 8, '10': 'twoFactor'},
    {'1': 'name', '3': 7, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `OpsStaffResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsStaffResponseDescriptor = $convert.base64Decode(
    'ChBPcHNTdGFmZlJlc3BvbnNlEkcKB21lbWJlcnMYASADKAsyLS5za2lsaWVudC5pZGVudGl0eS'
    '52MS5PcHNTdGFmZlJlc3BvbnNlLk1lbWJlclIHbWVtYmVycxrMAQoGTWVtYmVyEhcKB3VzZXJf'
    'aWQYASABKAlSBnVzZXJJZBIUCgVlbWFpbBgCIAEoCVIFZW1haWwSNQoFcm9sZXMYAyADKA4yHy'
    '5za2lsaWVudC5pZGVudGl0eS52MS5TdGFmZlJvbGVSBXJvbGVzEhQKBXNpbmNlGAQgASgJUgVz'
    'aW5jZRITCgVpc19tZRgFIAEoCFIEaXNNZRIdCgp0d29fZmFjdG9yGAYgASgIUgl0d29GYWN0b3'
    'ISEgoEbmFtZRgHIAEoCVIEbmFtZQ==');

@$core.Deprecated('Use listSecurityEventsRequestDescriptor instead')
const ListSecurityEventsRequest$json = {
  '1': 'ListSecurityEventsRequest',
};

/// Descriptor for `ListSecurityEventsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSecurityEventsRequestDescriptor =
    $convert.base64Decode('ChlMaXN0U2VjdXJpdHlFdmVudHNSZXF1ZXN0');

@$core.Deprecated('Use listSecurityEventsResponseDescriptor instead')
const ListSecurityEventsResponse$json = {
  '1': 'ListSecurityEventsResponse',
  '2': [
    {
      '1': 'events',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.identity.v1.ListSecurityEventsResponse.Event',
      '10': 'events'
    },
  ],
  '3': [ListSecurityEventsResponse_Event$json],
};

@$core.Deprecated('Use listSecurityEventsResponseDescriptor instead')
const ListSecurityEventsResponse_Event$json = {
  '1': 'Event',
  '2': [
    {'1': 'kind', '3': 1, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'at', '3': 2, '4': 1, '5': 9, '10': 'at'},
    {'1': 'user_agent', '3': 3, '4': 1, '5': 9, '10': 'userAgent'},
    {'1': 'method', '3': 4, '4': 1, '5': 9, '10': 'method'},
    {'1': 'new_device', '3': 5, '4': 1, '5': 8, '10': 'newDevice'},
  ],
};

/// Descriptor for `ListSecurityEventsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSecurityEventsResponseDescriptor = $convert.base64Decode(
    'ChpMaXN0U2VjdXJpdHlFdmVudHNSZXNwb25zZRJOCgZldmVudHMYASADKAsyNi5za2lsaWVudC'
    '5pZGVudGl0eS52MS5MaXN0U2VjdXJpdHlFdmVudHNSZXNwb25zZS5FdmVudFIGZXZlbnRzGoEB'
    'CgVFdmVudBISCgRraW5kGAEgASgJUgRraW5kEg4KAmF0GAIgASgJUgJhdBIdCgp1c2VyX2FnZW'
    '50GAMgASgJUgl1c2VyQWdlbnQSFgoGbWV0aG9kGAQgASgJUgZtZXRob2QSHQoKbmV3X2Rldmlj'
    'ZRgFIAEoCFIJbmV3RGV2aWNl');

@$core.Deprecated('Use listAuthenticatorsRequestDescriptor instead')
const ListAuthenticatorsRequest$json = {
  '1': 'ListAuthenticatorsRequest',
};

/// Descriptor for `ListAuthenticatorsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listAuthenticatorsRequestDescriptor =
    $convert.base64Decode('ChlMaXN0QXV0aGVudGljYXRvcnNSZXF1ZXN0');

@$core.Deprecated('Use listAuthenticatorsResponseDescriptor instead')
const ListAuthenticatorsResponse$json = {
  '1': 'ListAuthenticatorsResponse',
  '2': [
    {
      '1': 'authenticators',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.identity.v1.ListAuthenticatorsResponse.Authenticator',
      '10': 'authenticators'
    },
  ],
  '3': [ListAuthenticatorsResponse_Authenticator$json],
};

@$core.Deprecated('Use listAuthenticatorsResponseDescriptor instead')
const ListAuthenticatorsResponse_Authenticator$json = {
  '1': 'Authenticator',
  '2': [
    {'1': 'factor_id', '3': 1, '4': 1, '5': 9, '10': 'factorId'},
    {'1': 'created_at', '3': 2, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'verified_at', '3': 3, '4': 1, '5': 9, '10': 'verifiedAt'},
  ],
};

/// Descriptor for `ListAuthenticatorsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listAuthenticatorsResponseDescriptor = $convert.base64Decode(
    'ChpMaXN0QXV0aGVudGljYXRvcnNSZXNwb25zZRJmCg5hdXRoZW50aWNhdG9ycxgBIAMoCzI+Ln'
    'NraWxpZW50LmlkZW50aXR5LnYxLkxpc3RBdXRoZW50aWNhdG9yc1Jlc3BvbnNlLkF1dGhlbnRp'
    'Y2F0b3JSDmF1dGhlbnRpY2F0b3JzGmwKDUF1dGhlbnRpY2F0b3ISGwoJZmFjdG9yX2lkGAEgAS'
    'gJUghmYWN0b3JJZBIdCgpjcmVhdGVkX2F0GAIgASgJUgljcmVhdGVkQXQSHwoLdmVyaWZpZWRf'
    'YXQYAyABKAlSCnZlcmlmaWVkQXQ=');

@$core.Deprecated('Use listSessionsRequestDescriptor instead')
const ListSessionsRequest$json = {
  '1': 'ListSessionsRequest',
};

/// Descriptor for `ListSessionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSessionsRequestDescriptor =
    $convert.base64Decode('ChNMaXN0U2Vzc2lvbnNSZXF1ZXN0');

@$core.Deprecated('Use listSessionsResponseDescriptor instead')
const ListSessionsResponse$json = {
  '1': 'ListSessionsResponse',
  '2': [
    {
      '1': 'sessions',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.identity.v1.ListSessionsResponse.ActiveSession',
      '10': 'sessions'
    },
  ],
  '3': [ListSessionsResponse_ActiveSession$json],
};

@$core.Deprecated('Use listSessionsResponseDescriptor instead')
const ListSessionsResponse_ActiveSession$json = {
  '1': 'ActiveSession',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'user_agent', '3': 2, '4': 1, '5': 9, '10': 'userAgent'},
    {'1': 'created_at', '3': 3, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'last_seen_at', '3': 4, '4': 1, '5': 9, '10': 'lastSeenAt'},
    {'1': 'current', '3': 5, '4': 1, '5': 8, '10': 'current'},
  ],
};

/// Descriptor for `ListSessionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSessionsResponseDescriptor = $convert.base64Decode(
    'ChRMaXN0U2Vzc2lvbnNSZXNwb25zZRJUCghzZXNzaW9ucxgBIAMoCzI4LnNraWxpZW50LmlkZW'
    '50aXR5LnYxLkxpc3RTZXNzaW9uc1Jlc3BvbnNlLkFjdGl2ZVNlc3Npb25SCHNlc3Npb25zGqgB'
    'Cg1BY3RpdmVTZXNzaW9uEh0KCnNlc3Npb25faWQYASABKAlSCXNlc3Npb25JZBIdCgp1c2VyX2'
    'FnZW50GAIgASgJUgl1c2VyQWdlbnQSHQoKY3JlYXRlZF9hdBgDIAEoCVIJY3JlYXRlZEF0EiAK'
    'DGxhc3Rfc2Vlbl9hdBgEIAEoCVIKbGFzdFNlZW5BdBIYCgdjdXJyZW50GAUgASgIUgdjdXJyZW'
    '50');

@$core.Deprecated('Use getSignupDetailsRequestDescriptor instead')
const GetSignupDetailsRequest$json = {
  '1': 'GetSignupDetailsRequest',
  '2': [
    {'1': 'user_ids', '3': 1, '4': 3, '5': 9, '10': 'userIds'},
  ],
};

/// Descriptor for `GetSignupDetailsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSignupDetailsRequestDescriptor =
    $convert.base64Decode(
        'ChdHZXRTaWdudXBEZXRhaWxzUmVxdWVzdBIZCgh1c2VyX2lkcxgBIAMoCVIHdXNlcklkcw==');

@$core.Deprecated('Use getSignupDetailsResponseDescriptor instead')
const GetSignupDetailsResponse$json = {
  '1': 'GetSignupDetailsResponse',
  '2': [
    {
      '1': 'users',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.identity.v1.GetSignupDetailsResponse.Entry',
      '10': 'users'
    },
  ],
  '3': [GetSignupDetailsResponse_Entry$json],
};

@$core.Deprecated('Use getSignupDetailsResponseDescriptor instead')
const GetSignupDetailsResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'full_name', '3': 2, '4': 1, '5': 9, '10': 'fullName'},
    {
      '1': 'role',
      '3': 3,
      '4': 1,
      '5': 14,
      '6': '.skilient.identity.v1.AccountRole',
      '10': 'role'
    },
    {'1': 'university_id', '3': 4, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'email_domain', '3': 5, '4': 1, '5': 9, '10': 'emailDomain'},
  ],
};

/// Descriptor for `GetSignupDetailsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSignupDetailsResponseDescriptor = $convert.base64Decode(
    'ChhHZXRTaWdudXBEZXRhaWxzUmVzcG9uc2USSgoFdXNlcnMYASADKAsyNC5za2lsaWVudC5pZG'
    'VudGl0eS52MS5HZXRTaWdudXBEZXRhaWxzUmVzcG9uc2UuRW50cnlSBXVzZXJzGrwBCgVFbnRy'
    'eRIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQSGwoJZnVsbF9uYW1lGAIgASgJUghmdWxsTmFtZR'
    'I1CgRyb2xlGAMgASgOMiEuc2tpbGllbnQuaWRlbnRpdHkudjEuQWNjb3VudFJvbGVSBHJvbGUS'
    'IwoNdW5pdmVyc2l0eV9pZBgEIAEoCVIMdW5pdmVyc2l0eUlkEiEKDGVtYWlsX2RvbWFpbhgFIA'
    'EoCVILZW1haWxEb21haW4=');

@$core.Deprecated('Use checkEmailDomainsRequestDescriptor instead')
const CheckEmailDomainsRequest$json = {
  '1': 'CheckEmailDomainsRequest',
  '2': [
    {'1': 'domains', '3': 1, '4': 3, '5': 9, '10': 'domains'},
  ],
};

/// Descriptor for `CheckEmailDomainsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkEmailDomainsRequestDescriptor =
    $convert.base64Decode(
        'ChhDaGVja0VtYWlsRG9tYWluc1JlcXVlc3QSGAoHZG9tYWlucxgBIAMoCVIHZG9tYWlucw==');

@$core.Deprecated('Use checkEmailDomainsResponseDescriptor instead')
const CheckEmailDomainsResponse$json = {
  '1': 'CheckEmailDomainsResponse',
  '2': [
    {
      '1': 'domains',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.identity.v1.CheckEmailDomainsResponse.Entry',
      '10': 'domains'
    },
  ],
  '3': [CheckEmailDomainsResponse_Entry$json],
};

@$core.Deprecated('Use checkEmailDomainsResponseDescriptor instead')
const CheckEmailDomainsResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'domain', '3': 1, '4': 1, '5': 9, '10': 'domain'},
    {'1': 'personal', '3': 2, '4': 1, '5': 8, '10': 'personal'},
  ],
};

/// Descriptor for `CheckEmailDomainsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkEmailDomainsResponseDescriptor = $convert.base64Decode(
    'ChlDaGVja0VtYWlsRG9tYWluc1Jlc3BvbnNlEk8KB2RvbWFpbnMYASADKAsyNS5za2lsaWVudC'
    '5pZGVudGl0eS52MS5DaGVja0VtYWlsRG9tYWluc1Jlc3BvbnNlLkVudHJ5Ugdkb21haW5zGjsK'
    'BUVudHJ5EhYKBmRvbWFpbhgBIAEoCVIGZG9tYWluEhoKCHBlcnNvbmFsGAIgASgIUghwZXJzb2'
    '5hbA==');

@$core.Deprecated('Use resolveEmailsRequestDescriptor instead')
const ResolveEmailsRequest$json = {
  '1': 'ResolveEmailsRequest',
  '2': [
    {'1': 'emails', '3': 1, '4': 3, '5': 9, '10': 'emails'},
  ],
};

/// Descriptor for `ResolveEmailsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resolveEmailsRequestDescriptor =
    $convert.base64Decode(
        'ChRSZXNvbHZlRW1haWxzUmVxdWVzdBIWCgZlbWFpbHMYASADKAlSBmVtYWlscw==');

@$core.Deprecated('Use resolveEmailsResponseDescriptor instead')
const ResolveEmailsResponse$json = {
  '1': 'ResolveEmailsResponse',
  '2': [
    {
      '1': 'emails',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.identity.v1.ResolveEmailsResponse.Entry',
      '10': 'emails'
    },
  ],
  '3': [ResolveEmailsResponse_Entry$json],
};

@$core.Deprecated('Use resolveEmailsResponseDescriptor instead')
const ResolveEmailsResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'university_ids', '3': 3, '4': 3, '5': 9, '10': 'universityIds'},
  ],
};

/// Descriptor for `ResolveEmailsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resolveEmailsResponseDescriptor = $convert.base64Decode(
    'ChVSZXNvbHZlRW1haWxzUmVzcG9uc2USSQoGZW1haWxzGAEgAygLMjEuc2tpbGllbnQuaWRlbn'
    'RpdHkudjEuUmVzb2x2ZUVtYWlsc1Jlc3BvbnNlLkVudHJ5UgZlbWFpbHMaXQoFRW50cnkSFAoF'
    'ZW1haWwYASABKAlSBWVtYWlsEhcKB3VzZXJfaWQYAiABKAlSBnVzZXJJZBIlCg51bml2ZXJzaX'
    'R5X2lkcxgDIAMoCVINdW5pdmVyc2l0eUlkcw==');

@$core.Deprecated('Use emailsOfRequestDescriptor instead')
const EmailsOfRequest$json = {
  '1': 'EmailsOfRequest',
  '2': [
    {'1': 'user_ids', '3': 1, '4': 3, '5': 9, '10': 'userIds'},
  ],
};

/// Descriptor for `EmailsOfRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List emailsOfRequestDescriptor = $convert.base64Decode(
    'Cg9FbWFpbHNPZlJlcXVlc3QSGQoIdXNlcl9pZHMYASADKAlSB3VzZXJJZHM=');

@$core.Deprecated('Use emailsOfResponseDescriptor instead')
const EmailsOfResponse$json = {
  '1': 'EmailsOfResponse',
  '2': [
    {
      '1': 'users',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.identity.v1.EmailsOfResponse.Entry',
      '10': 'users'
    },
  ],
  '3': [EmailsOfResponse_Entry$json],
};

@$core.Deprecated('Use emailsOfResponseDescriptor instead')
const EmailsOfResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'email', '3': 2, '4': 1, '5': 9, '10': 'email'},
    {'1': 'confirmed', '3': 3, '4': 1, '5': 8, '10': 'confirmed'},
    {'1': 'banned', '3': 4, '4': 1, '5': 8, '10': 'banned'},
    {'1': 'two_factor', '3': 5, '4': 1, '5': 8, '10': 'twoFactor'},
  ],
};

/// Descriptor for `EmailsOfResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List emailsOfResponseDescriptor = $convert.base64Decode(
    'ChBFbWFpbHNPZlJlc3BvbnNlEkIKBXVzZXJzGAEgAygLMiwuc2tpbGllbnQuaWRlbnRpdHkudj'
    'EuRW1haWxzT2ZSZXNwb25zZS5FbnRyeVIFdXNlcnMaiwEKBUVudHJ5EhcKB3VzZXJfaWQYASAB'
    'KAlSBnVzZXJJZBIUCgVlbWFpbBgCIAEoCVIFZW1haWwSHAoJY29uZmlybWVkGAMgASgIUgljb2'
    '5maXJtZWQSFgoGYmFubmVkGAQgASgIUgZiYW5uZWQSHQoKdHdvX2ZhY3RvchgFIAEoCFIJdHdv'
    'RmFjdG9y');

@$core.Deprecated('Use sendAddressCodeRequestDescriptor instead')
const SendAddressCodeRequest$json = {
  '1': 'SendAddressCodeRequest',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
    {'1': 'purpose', '3': 2, '4': 1, '5': 9, '10': 'purpose'},
    {'1': 'about', '3': 3, '4': 1, '5': 9, '10': 'about'},
  ],
};

/// Descriptor for `SendAddressCodeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendAddressCodeRequestDescriptor =
    $convert.base64Decode(
        'ChZTZW5kQWRkcmVzc0NvZGVSZXF1ZXN0EhQKBWVtYWlsGAEgASgJUgVlbWFpbBIYCgdwdXJwb3'
        'NlGAIgASgJUgdwdXJwb3NlEhQKBWFib3V0GAMgASgJUgVhYm91dA==');

@$core.Deprecated('Use sendAddressCodeResponseDescriptor instead')
const SendAddressCodeResponse$json = {
  '1': 'SendAddressCodeResponse',
  '2': [
    {'1': 'challenge_id', '3': 1, '4': 1, '5': 9, '10': 'challengeId'},
  ],
};

/// Descriptor for `SendAddressCodeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendAddressCodeResponseDescriptor =
    $convert.base64Decode(
        'ChdTZW5kQWRkcmVzc0NvZGVSZXNwb25zZRIhCgxjaGFsbGVuZ2VfaWQYASABKAlSC2NoYWxsZW'
        '5nZUlk');

@$core.Deprecated('Use checkAddressCodeRequestDescriptor instead')
const CheckAddressCodeRequest$json = {
  '1': 'CheckAddressCodeRequest',
  '2': [
    {'1': 'challenge_id', '3': 1, '4': 1, '5': 9, '10': 'challengeId'},
    {'1': 'email', '3': 2, '4': 1, '5': 9, '10': 'email'},
    {'1': 'purpose', '3': 3, '4': 1, '5': 9, '10': 'purpose'},
    {'1': 'code', '3': 4, '4': 1, '5': 9, '10': 'code'},
  ],
};

/// Descriptor for `CheckAddressCodeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkAddressCodeRequestDescriptor = $convert.base64Decode(
    'ChdDaGVja0FkZHJlc3NDb2RlUmVxdWVzdBIhCgxjaGFsbGVuZ2VfaWQYASABKAlSC2NoYWxsZW'
    '5nZUlkEhQKBWVtYWlsGAIgASgJUgVlbWFpbBIYCgdwdXJwb3NlGAMgASgJUgdwdXJwb3NlEhIK'
    'BGNvZGUYBCABKAlSBGNvZGU=');

@$core.Deprecated('Use checkAddressCodeResponseDescriptor instead')
const CheckAddressCodeResponse$json = {
  '1': 'CheckAddressCodeResponse',
  '2': [
    {'1': 'result', '3': 1, '4': 1, '5': 9, '10': 'result'},
  ],
};

/// Descriptor for `CheckAddressCodeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkAddressCodeResponseDescriptor =
    $convert.base64Decode(
        'ChhDaGVja0FkZHJlc3NDb2RlUmVzcG9uc2USFgoGcmVzdWx0GAEgASgJUgZyZXN1bHQ=');

@$core.Deprecated('Use signUpRequestDescriptor instead')
const SignUpRequest$json = {
  '1': 'SignUpRequest',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
    {'1': 'password', '3': 2, '4': 1, '5': 9, '10': 'password'},
    {
      '1': 'role',
      '3': 3,
      '4': 1,
      '5': 14,
      '6': '.skilient.identity.v1.AccountRole',
      '10': 'role'
    },
    {'1': 'university_id', '3': 4, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'full_name', '3': 5, '4': 1, '5': 9, '10': 'fullName'},
    {
      '1': 'agreement_version',
      '3': 6,
      '4': 1,
      '5': 13,
      '10': 'agreementVersion'
    },
    {'1': 'captcha_token', '3': 7, '4': 1, '5': 9, '10': 'captchaToken'},
  ],
};

/// Descriptor for `SignUpRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signUpRequestDescriptor = $convert.base64Decode(
    'Cg1TaWduVXBSZXF1ZXN0EhQKBWVtYWlsGAEgASgJUgVlbWFpbBIaCghwYXNzd29yZBgCIAEoCV'
    'IIcGFzc3dvcmQSNQoEcm9sZRgDIAEoDjIhLnNraWxpZW50LmlkZW50aXR5LnYxLkFjY291bnRS'
    'b2xlUgRyb2xlEiMKDXVuaXZlcnNpdHlfaWQYBCABKAlSDHVuaXZlcnNpdHlJZBIbCglmdWxsX2'
    '5hbWUYBSABKAlSCGZ1bGxOYW1lEisKEWFncmVlbWVudF92ZXJzaW9uGAYgASgNUhBhZ3JlZW1l'
    'bnRWZXJzaW9uEiMKDWNhcHRjaGFfdG9rZW4YByABKAlSDGNhcHRjaGFUb2tlbg==');

@$core.Deprecated('Use signUpResponseDescriptor instead')
const SignUpResponse$json = {
  '1': 'SignUpResponse',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {
      '1': 'verification_sent',
      '3': 2,
      '4': 1,
      '5': 8,
      '10': 'verificationSent'
    },
  ],
};

/// Descriptor for `SignUpResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signUpResponseDescriptor = $convert.base64Decode(
    'Cg5TaWduVXBSZXNwb25zZRIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQSKwoRdmVyaWZpY2F0aW'
    '9uX3NlbnQYAiABKAhSEHZlcmlmaWNhdGlvblNlbnQ=');

@$core.Deprecated('Use verifyEmailRequestDescriptor instead')
const VerifyEmailRequest$json = {
  '1': 'VerifyEmailRequest',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
    {'1': 'code', '3': 2, '4': 1, '5': 9, '10': 'code'},
  ],
};

/// Descriptor for `VerifyEmailRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifyEmailRequestDescriptor = $convert.base64Decode(
    'ChJWZXJpZnlFbWFpbFJlcXVlc3QSFAoFZW1haWwYASABKAlSBWVtYWlsEhIKBGNvZGUYAiABKA'
    'lSBGNvZGU=');

@$core.Deprecated('Use verifyEmailResponseDescriptor instead')
const VerifyEmailResponse$json = {
  '1': 'VerifyEmailResponse',
  '2': [
    {
      '1': 'session',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.skilient.identity.v1.Session',
      '10': 'session'
    },
  ],
};

/// Descriptor for `VerifyEmailResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifyEmailResponseDescriptor = $convert.base64Decode(
    'ChNWZXJpZnlFbWFpbFJlc3BvbnNlEjcKB3Nlc3Npb24YASABKAsyHS5za2lsaWVudC5pZGVudG'
    'l0eS52MS5TZXNzaW9uUgdzZXNzaW9u');

@$core.Deprecated('Use requestEmailCodeRequestDescriptor instead')
const RequestEmailCodeRequest$json = {
  '1': 'RequestEmailCodeRequest',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
    {'1': 'captcha_token', '3': 2, '4': 1, '5': 9, '10': 'captchaToken'},
    {'1': 'verify', '3': 3, '4': 1, '5': 8, '10': 'verify'},
  ],
};

/// Descriptor for `RequestEmailCodeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestEmailCodeRequestDescriptor = $convert.base64Decode(
    'ChdSZXF1ZXN0RW1haWxDb2RlUmVxdWVzdBIUCgVlbWFpbBgBIAEoCVIFZW1haWwSIwoNY2FwdG'
    'NoYV90b2tlbhgCIAEoCVIMY2FwdGNoYVRva2VuEhYKBnZlcmlmeRgDIAEoCFIGdmVyaWZ5');

@$core.Deprecated('Use requestEmailCodeResponseDescriptor instead')
const RequestEmailCodeResponse$json = {
  '1': 'RequestEmailCodeResponse',
};

/// Descriptor for `RequestEmailCodeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestEmailCodeResponseDescriptor =
    $convert.base64Decode('ChhSZXF1ZXN0RW1haWxDb2RlUmVzcG9uc2U=');

@$core.Deprecated('Use signInWithCodeRequestDescriptor instead')
const SignInWithCodeRequest$json = {
  '1': 'SignInWithCodeRequest',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
    {'1': 'code', '3': 2, '4': 1, '5': 9, '10': 'code'},
    {'1': 'device_hash', '3': 3, '4': 1, '5': 9, '10': 'deviceHash'},
    {'1': 'ip_hash', '3': 4, '4': 1, '5': 9, '10': 'ipHash'},
    {'1': 'user_agent', '3': 5, '4': 1, '5': 9, '10': 'userAgent'},
  ],
};

/// Descriptor for `SignInWithCodeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signInWithCodeRequestDescriptor = $convert.base64Decode(
    'ChVTaWduSW5XaXRoQ29kZVJlcXVlc3QSFAoFZW1haWwYASABKAlSBWVtYWlsEhIKBGNvZGUYAi'
    'ABKAlSBGNvZGUSHwoLZGV2aWNlX2hhc2gYAyABKAlSCmRldmljZUhhc2gSFwoHaXBfaGFzaBgE'
    'IAEoCVIGaXBIYXNoEh0KCnVzZXJfYWdlbnQYBSABKAlSCXVzZXJBZ2VudA==');

@$core.Deprecated('Use signInWithCodeResponseDescriptor instead')
const SignInWithCodeResponse$json = {
  '1': 'SignInWithCodeResponse',
  '2': [
    {
      '1': 'session',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.skilient.identity.v1.Session',
      '10': 'session'
    },
  ],
};

/// Descriptor for `SignInWithCodeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signInWithCodeResponseDescriptor =
    $convert.base64Decode(
        'ChZTaWduSW5XaXRoQ29kZVJlc3BvbnNlEjcKB3Nlc3Npb24YASABKAsyHS5za2lsaWVudC5pZG'
        'VudGl0eS52MS5TZXNzaW9uUgdzZXNzaW9u');

@$core.Deprecated('Use signInPasswordRequestDescriptor instead')
const SignInPasswordRequest$json = {
  '1': 'SignInPasswordRequest',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
    {'1': 'password', '3': 2, '4': 1, '5': 9, '10': 'password'},
    {'1': 'device_hash', '3': 3, '4': 1, '5': 9, '10': 'deviceHash'},
    {'1': 'ip_hash', '3': 4, '4': 1, '5': 9, '10': 'ipHash'},
    {'1': 'user_agent', '3': 5, '4': 1, '5': 9, '10': 'userAgent'},
    {'1': 'captcha_token', '3': 6, '4': 1, '5': 9, '10': 'captchaToken'},
  ],
};

/// Descriptor for `SignInPasswordRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signInPasswordRequestDescriptor = $convert.base64Decode(
    'ChVTaWduSW5QYXNzd29yZFJlcXVlc3QSFAoFZW1haWwYASABKAlSBWVtYWlsEhoKCHBhc3N3b3'
    'JkGAIgASgJUghwYXNzd29yZBIfCgtkZXZpY2VfaGFzaBgDIAEoCVIKZGV2aWNlSGFzaBIXCgdp'
    'cF9oYXNoGAQgASgJUgZpcEhhc2gSHQoKdXNlcl9hZ2VudBgFIAEoCVIJdXNlckFnZW50EiMKDW'
    'NhcHRjaGFfdG9rZW4YBiABKAlSDGNhcHRjaGFUb2tlbg==');

@$core.Deprecated('Use signInPasswordResponseDescriptor instead')
const SignInPasswordResponse$json = {
  '1': 'SignInPasswordResponse',
  '2': [
    {
      '1': 'session',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.skilient.identity.v1.Session',
      '10': 'session'
    },
    {
      '1': 'two_factor_required',
      '3': 2,
      '4': 1,
      '5': 8,
      '10': 'twoFactorRequired'
    },
  ],
};

/// Descriptor for `SignInPasswordResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signInPasswordResponseDescriptor = $convert.base64Decode(
    'ChZTaWduSW5QYXNzd29yZFJlc3BvbnNlEjcKB3Nlc3Npb24YASABKAsyHS5za2lsaWVudC5pZG'
    'VudGl0eS52MS5TZXNzaW9uUgdzZXNzaW9uEi4KE3R3b19mYWN0b3JfcmVxdWlyZWQYAiABKAhS'
    'EXR3b0ZhY3RvclJlcXVpcmVk');

@$core.Deprecated('Use signInWithGoogleRequestDescriptor instead')
const SignInWithGoogleRequest$json = {
  '1': 'SignInWithGoogleRequest',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
    {'1': 'code_verifier', '3': 2, '4': 1, '5': 9, '10': 'codeVerifier'},
    {'1': 'redirect_uri', '3': 3, '4': 1, '5': 9, '10': 'redirectUri'},
    {'1': 'device_hash', '3': 4, '4': 1, '5': 9, '10': 'deviceHash'},
    {'1': 'ip_hash', '3': 5, '4': 1, '5': 9, '10': 'ipHash'},
    {'1': 'user_agent', '3': 6, '4': 1, '5': 9, '10': 'userAgent'},
    {
      '1': 'agreement_version',
      '3': 7,
      '4': 1,
      '5': 13,
      '10': 'agreementVersion'
    },
  ],
};

/// Descriptor for `SignInWithGoogleRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signInWithGoogleRequestDescriptor = $convert.base64Decode(
    'ChdTaWduSW5XaXRoR29vZ2xlUmVxdWVzdBISCgRjb2RlGAEgASgJUgRjb2RlEiMKDWNvZGVfdm'
    'VyaWZpZXIYAiABKAlSDGNvZGVWZXJpZmllchIhCgxyZWRpcmVjdF91cmkYAyABKAlSC3JlZGly'
    'ZWN0VXJpEh8KC2RldmljZV9oYXNoGAQgASgJUgpkZXZpY2VIYXNoEhcKB2lwX2hhc2gYBSABKA'
    'lSBmlwSGFzaBIdCgp1c2VyX2FnZW50GAYgASgJUgl1c2VyQWdlbnQSKwoRYWdyZWVtZW50X3Zl'
    'cnNpb24YByABKA1SEGFncmVlbWVudFZlcnNpb24=');

@$core.Deprecated('Use signInWithGoogleResponseDescriptor instead')
const SignInWithGoogleResponse$json = {
  '1': 'SignInWithGoogleResponse',
  '2': [
    {
      '1': 'session',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.skilient.identity.v1.Session',
      '10': 'session'
    },
    {'1': 'new_account', '3': 2, '4': 1, '5': 8, '10': 'newAccount'},
  ],
};

/// Descriptor for `SignInWithGoogleResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signInWithGoogleResponseDescriptor = $convert.base64Decode(
    'ChhTaWduSW5XaXRoR29vZ2xlUmVzcG9uc2USNwoHc2Vzc2lvbhgBIAEoCzIdLnNraWxpZW50Lm'
    'lkZW50aXR5LnYxLlNlc3Npb25SB3Nlc3Npb24SHwoLbmV3X2FjY291bnQYAiABKAhSCm5ld0Fj'
    'Y291bnQ=');

@$core.Deprecated('Use signInWithGoogleIdTokenRequestDescriptor instead')
const SignInWithGoogleIdTokenRequest$json = {
  '1': 'SignInWithGoogleIdTokenRequest',
  '2': [
    {'1': 'id_token', '3': 1, '4': 1, '5': 9, '10': 'idToken'},
    {'1': 'nonce', '3': 2, '4': 1, '5': 9, '10': 'nonce'},
    {'1': 'device_hash', '3': 3, '4': 1, '5': 9, '10': 'deviceHash'},
    {'1': 'ip_hash', '3': 4, '4': 1, '5': 9, '10': 'ipHash'},
    {'1': 'user_agent', '3': 5, '4': 1, '5': 9, '10': 'userAgent'},
    {
      '1': 'agreement_version',
      '3': 6,
      '4': 1,
      '5': 13,
      '10': 'agreementVersion'
    },
  ],
};

/// Descriptor for `SignInWithGoogleIdTokenRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signInWithGoogleIdTokenRequestDescriptor =
    $convert.base64Decode(
        'Ch5TaWduSW5XaXRoR29vZ2xlSWRUb2tlblJlcXVlc3QSGQoIaWRfdG9rZW4YASABKAlSB2lkVG'
        '9rZW4SFAoFbm9uY2UYAiABKAlSBW5vbmNlEh8KC2RldmljZV9oYXNoGAMgASgJUgpkZXZpY2VI'
        'YXNoEhcKB2lwX2hhc2gYBCABKAlSBmlwSGFzaBIdCgp1c2VyX2FnZW50GAUgASgJUgl1c2VyQW'
        'dlbnQSKwoRYWdyZWVtZW50X3ZlcnNpb24YBiABKA1SEGFncmVlbWVudFZlcnNpb24=');

@$core.Deprecated('Use signInWithGoogleIdTokenResponseDescriptor instead')
const SignInWithGoogleIdTokenResponse$json = {
  '1': 'SignInWithGoogleIdTokenResponse',
  '2': [
    {
      '1': 'session',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.skilient.identity.v1.Session',
      '10': 'session'
    },
    {'1': 'new_account', '3': 2, '4': 1, '5': 8, '10': 'newAccount'},
  ],
};

/// Descriptor for `SignInWithGoogleIdTokenResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signInWithGoogleIdTokenResponseDescriptor =
    $convert.base64Decode(
        'Ch9TaWduSW5XaXRoR29vZ2xlSWRUb2tlblJlc3BvbnNlEjcKB3Nlc3Npb24YASABKAsyHS5za2'
        'lsaWVudC5pZGVudGl0eS52MS5TZXNzaW9uUgdzZXNzaW9uEh8KC25ld19hY2NvdW50GAIgASgI'
        'UgpuZXdBY2NvdW50');

@$core.Deprecated('Use refreshRequestDescriptor instead')
const RefreshRequest$json = {
  '1': 'RefreshRequest',
  '2': [
    {'1': 'refresh_token', '3': 1, '4': 1, '5': 9, '10': 'refreshToken'},
  ],
};

/// Descriptor for `RefreshRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List refreshRequestDescriptor = $convert.base64Decode(
    'Cg5SZWZyZXNoUmVxdWVzdBIjCg1yZWZyZXNoX3Rva2VuGAEgASgJUgxyZWZyZXNoVG9rZW4=');

@$core.Deprecated('Use refreshResponseDescriptor instead')
const RefreshResponse$json = {
  '1': 'RefreshResponse',
  '2': [
    {
      '1': 'session',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.skilient.identity.v1.Session',
      '10': 'session'
    },
  ],
};

/// Descriptor for `RefreshResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List refreshResponseDescriptor = $convert.base64Decode(
    'Cg9SZWZyZXNoUmVzcG9uc2USNwoHc2Vzc2lvbhgBIAEoCzIdLnNraWxpZW50LmlkZW50aXR5Ln'
    'YxLlNlc3Npb25SB3Nlc3Npb24=');

@$core.Deprecated('Use signOutRequestDescriptor instead')
const SignOutRequest$json = {
  '1': 'SignOutRequest',
  '2': [
    {
      '1': 'scope',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.skilient.identity.v1.SignOutScope',
      '10': 'scope'
    },
  ],
};

/// Descriptor for `SignOutRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signOutRequestDescriptor = $convert.base64Decode(
    'Cg5TaWduT3V0UmVxdWVzdBI4CgVzY29wZRgBIAEoDjIiLnNraWxpZW50LmlkZW50aXR5LnYxLl'
    'NpZ25PdXRTY29wZVIFc2NvcGU=');

@$core.Deprecated('Use signOutResponseDescriptor instead')
const SignOutResponse$json = {
  '1': 'SignOutResponse',
};

/// Descriptor for `SignOutResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List signOutResponseDescriptor =
    $convert.base64Decode('Cg9TaWduT3V0UmVzcG9uc2U=');

@$core.Deprecated('Use securityNotMeRequestDescriptor instead')
const SecurityNotMeRequest$json = {
  '1': 'SecurityNotMeRequest',
  '2': [
    {'1': 'token', '3': 1, '4': 1, '5': 9, '10': 'token'},
  ],
};

/// Descriptor for `SecurityNotMeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List securityNotMeRequestDescriptor =
    $convert.base64Decode(
        'ChRTZWN1cml0eU5vdE1lUmVxdWVzdBIUCgV0b2tlbhgBIAEoCVIFdG9rZW4=');

@$core.Deprecated('Use securityNotMeResponseDescriptor instead')
const SecurityNotMeResponse$json = {
  '1': 'SecurityNotMeResponse',
  '2': [
    {'1': 'ok', '3': 1, '4': 1, '5': 8, '10': 'ok'},
    {'1': 'email', '3': 2, '4': 1, '5': 9, '10': 'email'},
  ],
};

/// Descriptor for `SecurityNotMeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List securityNotMeResponseDescriptor = $convert.base64Decode(
    'ChVTZWN1cml0eU5vdE1lUmVzcG9uc2USDgoCb2sYASABKAhSAm9rEhQKBWVtYWlsGAIgASgJUg'
    'VlbWFpbA==');

@$core.Deprecated('Use logSecurityEventRequestDescriptor instead')
const LogSecurityEventRequest$json = {
  '1': 'LogSecurityEventRequest',
  '2': [
    {'1': 'kind', '3': 1, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'ip_hash', '3': 2, '4': 1, '5': 9, '10': 'ipHash'},
    {'1': 'user_agent', '3': 3, '4': 1, '5': 9, '10': 'userAgent'},
  ],
};

/// Descriptor for `LogSecurityEventRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List logSecurityEventRequestDescriptor =
    $convert.base64Decode(
        'ChdMb2dTZWN1cml0eUV2ZW50UmVxdWVzdBISCgRraW5kGAEgASgJUgRraW5kEhcKB2lwX2hhc2'
        'gYAiABKAlSBmlwSGFzaBIdCgp1c2VyX2FnZW50GAMgASgJUgl1c2VyQWdlbnQ=');

@$core.Deprecated('Use logSecurityEventResponseDescriptor instead')
const LogSecurityEventResponse$json = {
  '1': 'LogSecurityEventResponse',
};

/// Descriptor for `LogSecurityEventResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List logSecurityEventResponseDescriptor =
    $convert.base64Decode('ChhMb2dTZWN1cml0eUV2ZW50UmVzcG9uc2U=');

@$core.Deprecated('Use changePasswordRequestDescriptor instead')
const ChangePasswordRequest$json = {
  '1': 'ChangePasswordRequest',
  '2': [
    {'1': 'current_password', '3': 1, '4': 1, '5': 9, '10': 'currentPassword'},
    {'1': 'new_password', '3': 2, '4': 1, '5': 9, '10': 'newPassword'},
  ],
};

/// Descriptor for `ChangePasswordRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List changePasswordRequestDescriptor = $convert.base64Decode(
    'ChVDaGFuZ2VQYXNzd29yZFJlcXVlc3QSKQoQY3VycmVudF9wYXNzd29yZBgBIAEoCVIPY3Vycm'
    'VudFBhc3N3b3JkEiEKDG5ld19wYXNzd29yZBgCIAEoCVILbmV3UGFzc3dvcmQ=');

@$core.Deprecated('Use changePasswordResponseDescriptor instead')
const ChangePasswordResponse$json = {
  '1': 'ChangePasswordResponse',
  '2': [
    {
      '1': 'session',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.skilient.identity.v1.Session',
      '10': 'session'
    },
  ],
};

/// Descriptor for `ChangePasswordResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List changePasswordResponseDescriptor =
    $convert.base64Decode(
        'ChZDaGFuZ2VQYXNzd29yZFJlc3BvbnNlEjcKB3Nlc3Npb24YASABKAsyHS5za2lsaWVudC5pZG'
        'VudGl0eS52MS5TZXNzaW9uUgdzZXNzaW9u');

@$core.Deprecated('Use requestPasswordResetRequestDescriptor instead')
const RequestPasswordResetRequest$json = {
  '1': 'RequestPasswordResetRequest',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
    {'1': 'captcha_token', '3': 2, '4': 1, '5': 9, '10': 'captchaToken'},
  ],
};

/// Descriptor for `RequestPasswordResetRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestPasswordResetRequestDescriptor =
    $convert.base64Decode(
        'ChtSZXF1ZXN0UGFzc3dvcmRSZXNldFJlcXVlc3QSFAoFZW1haWwYASABKAlSBWVtYWlsEiMKDW'
        'NhcHRjaGFfdG9rZW4YAiABKAlSDGNhcHRjaGFUb2tlbg==');

@$core.Deprecated('Use requestPasswordResetResponseDescriptor instead')
const RequestPasswordResetResponse$json = {
  '1': 'RequestPasswordResetResponse',
};

/// Descriptor for `RequestPasswordResetResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestPasswordResetResponseDescriptor =
    $convert.base64Decode('ChxSZXF1ZXN0UGFzc3dvcmRSZXNldFJlc3BvbnNl');

@$core.Deprecated('Use resetPasswordRequestDescriptor instead')
const ResetPasswordRequest$json = {
  '1': 'ResetPasswordRequest',
  '2': [
    {'1': 'token', '3': 1, '4': 1, '5': 9, '10': 'token'},
    {'1': 'new_password', '3': 2, '4': 1, '5': 9, '10': 'newPassword'},
  ],
};

/// Descriptor for `ResetPasswordRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resetPasswordRequestDescriptor = $convert.base64Decode(
    'ChRSZXNldFBhc3N3b3JkUmVxdWVzdBIUCgV0b2tlbhgBIAEoCVIFdG9rZW4SIQoMbmV3X3Bhc3'
    'N3b3JkGAIgASgJUgtuZXdQYXNzd29yZA==');

@$core.Deprecated('Use resetPasswordResponseDescriptor instead')
const ResetPasswordResponse$json = {
  '1': 'ResetPasswordResponse',
  '2': [
    {
      '1': 'session',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.skilient.identity.v1.Session',
      '10': 'session'
    },
  ],
};

/// Descriptor for `ResetPasswordResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resetPasswordResponseDescriptor = $convert.base64Decode(
    'ChVSZXNldFBhc3N3b3JkUmVzcG9uc2USNwoHc2Vzc2lvbhgBIAEoCzIdLnNraWxpZW50LmlkZW'
    '50aXR5LnYxLlNlc3Npb25SB3Nlc3Npb24=');

@$core.Deprecated('Use enrollTotpRequestDescriptor instead')
const EnrollTotpRequest$json = {
  '1': 'EnrollTotpRequest',
};

/// Descriptor for `EnrollTotpRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List enrollTotpRequestDescriptor =
    $convert.base64Decode('ChFFbnJvbGxUb3RwUmVxdWVzdA==');

@$core.Deprecated('Use enrollTotpResponseDescriptor instead')
const EnrollTotpResponse$json = {
  '1': 'EnrollTotpResponse',
  '2': [
    {'1': 'factor_id', '3': 1, '4': 1, '5': 9, '10': 'factorId'},
    {'1': 'secret', '3': 2, '4': 1, '5': 9, '10': 'secret'},
    {'1': 'otpauth_uri', '3': 3, '4': 1, '5': 9, '10': 'otpauthUri'},
  ],
};

/// Descriptor for `EnrollTotpResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List enrollTotpResponseDescriptor = $convert.base64Decode(
    'ChJFbnJvbGxUb3RwUmVzcG9uc2USGwoJZmFjdG9yX2lkGAEgASgJUghmYWN0b3JJZBIWCgZzZW'
    'NyZXQYAiABKAlSBnNlY3JldBIfCgtvdHBhdXRoX3VyaRgDIAEoCVIKb3RwYXV0aFVyaQ==');

@$core.Deprecated('Use verifyTotpRequestDescriptor instead')
const VerifyTotpRequest$json = {
  '1': 'VerifyTotpRequest',
  '2': [
    {'1': 'factor_id', '3': 1, '4': 1, '5': 9, '10': 'factorId'},
    {'1': 'code', '3': 2, '4': 1, '5': 9, '10': 'code'},
  ],
};

/// Descriptor for `VerifyTotpRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifyTotpRequestDescriptor = $convert.base64Decode(
    'ChFWZXJpZnlUb3RwUmVxdWVzdBIbCglmYWN0b3JfaWQYASABKAlSCGZhY3RvcklkEhIKBGNvZG'
    'UYAiABKAlSBGNvZGU=');

@$core.Deprecated('Use verifyTotpResponseDescriptor instead')
const VerifyTotpResponse$json = {
  '1': 'VerifyTotpResponse',
  '2': [
    {
      '1': 'session',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.skilient.identity.v1.Session',
      '10': 'session'
    },
  ],
};

/// Descriptor for `VerifyTotpResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifyTotpResponseDescriptor = $convert.base64Decode(
    'ChJWZXJpZnlUb3RwUmVzcG9uc2USNwoHc2Vzc2lvbhgBIAEoCzIdLnNraWxpZW50LmlkZW50aX'
    'R5LnYxLlNlc3Npb25SB3Nlc3Npb24=');

@$core.Deprecated('Use removeTotpRequestDescriptor instead')
const RemoveTotpRequest$json = {
  '1': 'RemoveTotpRequest',
  '2': [
    {'1': 'factor_id', '3': 1, '4': 1, '5': 9, '10': 'factorId'},
  ],
};

/// Descriptor for `RemoveTotpRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeTotpRequestDescriptor = $convert.base64Decode(
    'ChFSZW1vdmVUb3RwUmVxdWVzdBIbCglmYWN0b3JfaWQYASABKAlSCGZhY3Rvcklk');

@$core.Deprecated('Use removeTotpResponseDescriptor instead')
const RemoveTotpResponse$json = {
  '1': 'RemoveTotpResponse',
};

/// Descriptor for `RemoveTotpResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeTotpResponseDescriptor =
    $convert.base64Decode('ChJSZW1vdmVUb3RwUmVzcG9uc2U=');

@$core.Deprecated('Use createBackupCodesRequestDescriptor instead')
const CreateBackupCodesRequest$json = {
  '1': 'CreateBackupCodesRequest',
};

/// Descriptor for `CreateBackupCodesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createBackupCodesRequestDescriptor =
    $convert.base64Decode('ChhDcmVhdGVCYWNrdXBDb2Rlc1JlcXVlc3Q=');

@$core.Deprecated('Use createBackupCodesResponseDescriptor instead')
const CreateBackupCodesResponse$json = {
  '1': 'CreateBackupCodesResponse',
  '2': [
    {'1': 'codes', '3': 1, '4': 3, '5': 9, '10': 'codes'},
  ],
};

/// Descriptor for `CreateBackupCodesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createBackupCodesResponseDescriptor =
    $convert.base64Decode(
        'ChlDcmVhdGVCYWNrdXBDb2Rlc1Jlc3BvbnNlEhQKBWNvZGVzGAEgAygJUgVjb2Rlcw==');

@$core.Deprecated('Use useBackupCodeRequestDescriptor instead')
const UseBackupCodeRequest$json = {
  '1': 'UseBackupCodeRequest',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
  ],
};

/// Descriptor for `UseBackupCodeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List useBackupCodeRequestDescriptor = $convert
    .base64Decode('ChRVc2VCYWNrdXBDb2RlUmVxdWVzdBISCgRjb2RlGAEgASgJUgRjb2Rl');

@$core.Deprecated('Use useBackupCodeResponseDescriptor instead')
const UseBackupCodeResponse$json = {
  '1': 'UseBackupCodeResponse',
  '2': [
    {'1': 'ok', '3': 1, '4': 1, '5': 8, '10': 'ok'},
    {
      '1': 'session',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.skilient.identity.v1.Session',
      '10': 'session'
    },
  ],
};

/// Descriptor for `UseBackupCodeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List useBackupCodeResponseDescriptor = $convert.base64Decode(
    'ChVVc2VCYWNrdXBDb2RlUmVzcG9uc2USDgoCb2sYASABKAhSAm9rEjcKB3Nlc3Npb24YAiABKA'
    'syHS5za2lsaWVudC5pZGVudGl0eS52MS5TZXNzaW9uUgdzZXNzaW9u');

@$core.Deprecated('Use deleteBackupCodesRequestDescriptor instead')
const DeleteBackupCodesRequest$json = {
  '1': 'DeleteBackupCodesRequest',
};

/// Descriptor for `DeleteBackupCodesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteBackupCodesRequestDescriptor =
    $convert.base64Decode('ChhEZWxldGVCYWNrdXBDb2Rlc1JlcXVlc3Q=');

@$core.Deprecated('Use deleteBackupCodesResponseDescriptor instead')
const DeleteBackupCodesResponse$json = {
  '1': 'DeleteBackupCodesResponse',
};

/// Descriptor for `DeleteBackupCodesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteBackupCodesResponseDescriptor =
    $convert.base64Decode('ChlEZWxldGVCYWNrdXBDb2Rlc1Jlc3BvbnNl');

@$core.Deprecated('Use acceptAgreementRequestDescriptor instead')
const AcceptAgreementRequest$json = {
  '1': 'AcceptAgreementRequest',
  '2': [
    {'1': 'version', '3': 1, '4': 1, '5': 13, '10': 'version'},
    {'1': 'ip_hash', '3': 2, '4': 1, '5': 9, '10': 'ipHash'},
  ],
};

/// Descriptor for `AcceptAgreementRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List acceptAgreementRequestDescriptor =
    $convert.base64Decode(
        'ChZBY2NlcHRBZ3JlZW1lbnRSZXF1ZXN0EhgKB3ZlcnNpb24YASABKA1SB3ZlcnNpb24SFwoHaX'
        'BfaGFzaBgCIAEoCVIGaXBIYXNo');

@$core.Deprecated('Use acceptAgreementResponseDescriptor instead')
const AcceptAgreementResponse$json = {
  '1': 'AcceptAgreementResponse',
};

/// Descriptor for `AcceptAgreementResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List acceptAgreementResponseDescriptor =
    $convert.base64Decode('ChdBY2NlcHRBZ3JlZW1lbnRSZXNwb25zZQ==');

@$core.Deprecated('Use requestAccountDeletionRequestDescriptor instead')
const RequestAccountDeletionRequest$json = {
  '1': 'RequestAccountDeletionRequest',
};

/// Descriptor for `RequestAccountDeletionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestAccountDeletionRequestDescriptor =
    $convert.base64Decode('Ch1SZXF1ZXN0QWNjb3VudERlbGV0aW9uUmVxdWVzdA==');

@$core.Deprecated('Use requestAccountDeletionResponseDescriptor instead')
const RequestAccountDeletionResponse$json = {
  '1': 'RequestAccountDeletionResponse',
  '2': [
    {'1': 'delete_after', '3': 1, '4': 1, '5': 9, '10': 'deleteAfter'},
  ],
};

/// Descriptor for `RequestAccountDeletionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestAccountDeletionResponseDescriptor =
    $convert.base64Decode(
        'Ch5SZXF1ZXN0QWNjb3VudERlbGV0aW9uUmVzcG9uc2USIQoMZGVsZXRlX2FmdGVyGAEgASgJUg'
        'tkZWxldGVBZnRlcg==');

@$core.Deprecated('Use cancelAccountDeletionRequestDescriptor instead')
const CancelAccountDeletionRequest$json = {
  '1': 'CancelAccountDeletionRequest',
};

/// Descriptor for `CancelAccountDeletionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelAccountDeletionRequestDescriptor =
    $convert.base64Decode('ChxDYW5jZWxBY2NvdW50RGVsZXRpb25SZXF1ZXN0');

@$core.Deprecated('Use cancelAccountDeletionResponseDescriptor instead')
const CancelAccountDeletionResponse$json = {
  '1': 'CancelAccountDeletionResponse',
};

/// Descriptor for `CancelAccountDeletionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelAccountDeletionResponseDescriptor =
    $convert.base64Decode('Ch1DYW5jZWxBY2NvdW50RGVsZXRpb25SZXNwb25zZQ==');

@$core.Deprecated('Use grantStaffRoleRequestDescriptor instead')
const GrantStaffRoleRequest$json = {
  '1': 'GrantStaffRoleRequest',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
    {
      '1': 'role',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.skilient.identity.v1.StaffRole',
      '10': 'role'
    },
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `GrantStaffRoleRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List grantStaffRoleRequestDescriptor = $convert.base64Decode(
    'ChVHcmFudFN0YWZmUm9sZVJlcXVlc3QSFAoFZW1haWwYASABKAlSBWVtYWlsEjMKBHJvbGUYAi'
    'ABKA4yHy5za2lsaWVudC5pZGVudGl0eS52MS5TdGFmZlJvbGVSBHJvbGUSFgoGcmVhc29uGAMg'
    'ASgJUgZyZWFzb24=');

@$core.Deprecated('Use grantStaffRoleResponseDescriptor instead')
const GrantStaffRoleResponse$json = {
  '1': 'GrantStaffRoleResponse',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `GrantStaffRoleResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List grantStaffRoleResponseDescriptor =
    $convert.base64Decode(
        'ChZHcmFudFN0YWZmUm9sZVJlc3BvbnNlEhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZA==');

@$core.Deprecated('Use revokeStaffRoleRequestDescriptor instead')
const RevokeStaffRoleRequest$json = {
  '1': 'RevokeStaffRoleRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {
      '1': 'role',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.skilient.identity.v1.StaffRole',
      '10': 'role'
    },
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `RevokeStaffRoleRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List revokeStaffRoleRequestDescriptor = $convert.base64Decode(
    'ChZSZXZva2VTdGFmZlJvbGVSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBIzCgRyb2'
    'xlGAIgASgOMh8uc2tpbGllbnQuaWRlbnRpdHkudjEuU3RhZmZSb2xlUgRyb2xlEhYKBnJlYXNv'
    'bhgDIAEoCVIGcmVhc29u');

@$core.Deprecated('Use revokeStaffRoleResponseDescriptor instead')
const RevokeStaffRoleResponse$json = {
  '1': 'RevokeStaffRoleResponse',
};

/// Descriptor for `RevokeStaffRoleResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List revokeStaffRoleResponseDescriptor =
    $convert.base64Decode('ChdSZXZva2VTdGFmZlJvbGVSZXNwb25zZQ==');

@$core.Deprecated('Use opsResetMfaRequestDescriptor instead')
const OpsResetMfaRequest$json = {
  '1': 'OpsResetMfaRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'identity_note', '3': 2, '4': 1, '5': 9, '10': 'identityNote'},
  ],
};

/// Descriptor for `OpsResetMfaRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsResetMfaRequestDescriptor = $convert.base64Decode(
    'ChJPcHNSZXNldE1mYVJlcXVlc3QSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklkEiMKDWlkZW50aX'
    'R5X25vdGUYAiABKAlSDGlkZW50aXR5Tm90ZQ==');

@$core.Deprecated('Use opsResetMfaResponseDescriptor instead')
const OpsResetMfaResponse$json = {
  '1': 'OpsResetMfaResponse',
};

/// Descriptor for `OpsResetMfaResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsResetMfaResponseDescriptor =
    $convert.base64Decode('ChNPcHNSZXNldE1mYVJlc3BvbnNl');

@$core.Deprecated('Use sanctionUserRequestDescriptor instead')
const SanctionUserRequest$json = {
  '1': 'SanctionUserRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'kind', '3': 2, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'until', '3': 3, '4': 1, '5': 9, '10': 'until'},
    {'1': 'reason', '3': 4, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'sanction_id', '3': 5, '4': 1, '5': 9, '10': 'sanctionId'},
  ],
};

/// Descriptor for `SanctionUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sanctionUserRequestDescriptor = $convert.base64Decode(
    'ChNTYW5jdGlvblVzZXJSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBISCgRraW5kGA'
    'IgASgJUgRraW5kEhQKBXVudGlsGAMgASgJUgV1bnRpbBIWCgZyZWFzb24YBCABKAlSBnJlYXNv'
    'bhIfCgtzYW5jdGlvbl9pZBgFIAEoCVIKc2FuY3Rpb25JZA==');

@$core.Deprecated('Use sanctionUserResponseDescriptor instead')
const SanctionUserResponse$json = {
  '1': 'SanctionUserResponse',
};

/// Descriptor for `SanctionUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sanctionUserResponseDescriptor =
    $convert.base64Decode('ChRTYW5jdGlvblVzZXJSZXNwb25zZQ==');

@$core.Deprecated('Use liftSanctionRequestDescriptor instead')
const LiftSanctionRequest$json = {
  '1': 'LiftSanctionRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'sanction_id', '3': 2, '4': 1, '5': 9, '10': 'sanctionId'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `LiftSanctionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List liftSanctionRequestDescriptor = $convert.base64Decode(
    'ChNMaWZ0U2FuY3Rpb25SZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBIfCgtzYW5jdG'
    'lvbl9pZBgCIAEoCVIKc2FuY3Rpb25JZBIWCgZyZWFzb24YAyABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use liftSanctionResponseDescriptor instead')
const LiftSanctionResponse$json = {
  '1': 'LiftSanctionResponse',
};

/// Descriptor for `LiftSanctionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List liftSanctionResponseDescriptor =
    $convert.base64Decode('ChRMaWZ0U2FuY3Rpb25SZXNwb25zZQ==');

@$core.Deprecated('Use completeGithubLinkRequestDescriptor instead')
const CompleteGithubLinkRequest$json = {
  '1': 'CompleteGithubLinkRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'github_login', '3': 2, '4': 1, '5': 9, '10': 'githubLogin'},
  ],
};

/// Descriptor for `CompleteGithubLinkRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List completeGithubLinkRequestDescriptor =
    $convert.base64Decode(
        'ChlDb21wbGV0ZUdpdGh1YkxpbmtSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBIhCg'
        'xnaXRodWJfbG9naW4YAiABKAlSC2dpdGh1YkxvZ2lu');

@$core.Deprecated('Use completeGithubLinkResponseDescriptor instead')
const CompleteGithubLinkResponse$json = {
  '1': 'CompleteGithubLinkResponse',
};

/// Descriptor for `CompleteGithubLinkResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List completeGithubLinkResponseDescriptor =
    $convert.base64Decode('ChpDb21wbGV0ZUdpdGh1YkxpbmtSZXNwb25zZQ==');

@$core.Deprecated('Use disconnectGithubRequestDescriptor instead')
const DisconnectGithubRequest$json = {
  '1': 'DisconnectGithubRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'github_login', '3': 2, '4': 1, '5': 9, '10': 'githubLogin'},
  ],
};

/// Descriptor for `DisconnectGithubRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List disconnectGithubRequestDescriptor =
    $convert.base64Decode(
        'ChdEaXNjb25uZWN0R2l0aHViUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQSIQoMZ2'
        'l0aHViX2xvZ2luGAIgASgJUgtnaXRodWJMb2dpbg==');

@$core.Deprecated('Use disconnectGithubResponseDescriptor instead')
const DisconnectGithubResponse$json = {
  '1': 'DisconnectGithubResponse',
};

/// Descriptor for `DisconnectGithubResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List disconnectGithubResponseDescriptor =
    $convert.base64Decode('ChhEaXNjb25uZWN0R2l0aHViUmVzcG9uc2U=');

const $core.Map<$core.String, $core.dynamic> IdentityServiceBase$json = {
  '1': 'IdentityService',
  '2': [
    {
      '1': 'GetGateState',
      '2': '.skilient.identity.v1.GetGateStateRequest',
      '3': '.skilient.identity.v1.GetGateStateResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SigninStatus',
      '2': '.skilient.identity.v1.SigninStatusRequest',
      '3': '.skilient.identity.v1.SigninStatusResponse',
      '4': {'34': 1},
    },
    {
      '1': 'BackupCodesRemaining',
      '2': '.skilient.identity.v1.BackupCodesRemainingRequest',
      '3': '.skilient.identity.v1.BackupCodesRemainingResponse',
      '4': {'34': 1},
    },
    {
      '1': 'StaffRolesOf',
      '2': '.skilient.identity.v1.StaffRolesOfRequest',
      '3': '.skilient.identity.v1.StaffRolesOfResponse',
      '4': {'34': 1},
    },
    {
      '1': 'CurrentAgreementVersion',
      '2': '.skilient.identity.v1.CurrentAgreementVersionRequest',
      '3': '.skilient.identity.v1.CurrentAgreementVersionResponse',
      '4': {'34': 1},
    },
    {
      '1': 'MyAccount',
      '2': '.skilient.identity.v1.MyAccountRequest',
      '3': '.skilient.identity.v1.MyAccountResponse',
      '4': {'34': 1},
    },
    {
      '1': 'PersonalEmailDomains',
      '2': '.skilient.identity.v1.PersonalEmailDomainsRequest',
      '3': '.skilient.identity.v1.PersonalEmailDomainsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'OpsStaff',
      '2': '.skilient.identity.v1.OpsStaffRequest',
      '3': '.skilient.identity.v1.OpsStaffResponse',
      '4': {'34': 1},
    },
    {
      '1': 'OpsAccountFacts',
      '2': '.skilient.identity.v1.OpsAccountFactsRequest',
      '3': '.skilient.identity.v1.OpsAccountFactsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ListSecurityEvents',
      '2': '.skilient.identity.v1.ListSecurityEventsRequest',
      '3': '.skilient.identity.v1.ListSecurityEventsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ListAuthenticators',
      '2': '.skilient.identity.v1.ListAuthenticatorsRequest',
      '3': '.skilient.identity.v1.ListAuthenticatorsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ListSessions',
      '2': '.skilient.identity.v1.ListSessionsRequest',
      '3': '.skilient.identity.v1.ListSessionsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'GetSignupDetails',
      '2': '.skilient.identity.v1.GetSignupDetailsRequest',
      '3': '.skilient.identity.v1.GetSignupDetailsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'CheckEmailDomains',
      '2': '.skilient.identity.v1.CheckEmailDomainsRequest',
      '3': '.skilient.identity.v1.CheckEmailDomainsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ResolveEmails',
      '2': '.skilient.identity.v1.ResolveEmailsRequest',
      '3': '.skilient.identity.v1.ResolveEmailsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'EmailsOf',
      '2': '.skilient.identity.v1.EmailsOfRequest',
      '3': '.skilient.identity.v1.EmailsOfResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SendAddressCode',
      '2': '.skilient.identity.v1.SendAddressCodeRequest',
      '3': '.skilient.identity.v1.SendAddressCodeResponse'
    },
    {
      '1': 'CheckAddressCode',
      '2': '.skilient.identity.v1.CheckAddressCodeRequest',
      '3': '.skilient.identity.v1.CheckAddressCodeResponse'
    },
    {
      '1': 'SignUp',
      '2': '.skilient.identity.v1.SignUpRequest',
      '3': '.skilient.identity.v1.SignUpResponse'
    },
    {
      '1': 'VerifyEmail',
      '2': '.skilient.identity.v1.VerifyEmailRequest',
      '3': '.skilient.identity.v1.VerifyEmailResponse'
    },
    {
      '1': 'RequestEmailCode',
      '2': '.skilient.identity.v1.RequestEmailCodeRequest',
      '3': '.skilient.identity.v1.RequestEmailCodeResponse'
    },
    {
      '1': 'SignInWithCode',
      '2': '.skilient.identity.v1.SignInWithCodeRequest',
      '3': '.skilient.identity.v1.SignInWithCodeResponse'
    },
    {
      '1': 'SignInPassword',
      '2': '.skilient.identity.v1.SignInPasswordRequest',
      '3': '.skilient.identity.v1.SignInPasswordResponse'
    },
    {
      '1': 'SignInWithGoogle',
      '2': '.skilient.identity.v1.SignInWithGoogleRequest',
      '3': '.skilient.identity.v1.SignInWithGoogleResponse'
    },
    {
      '1': 'SignInWithGoogleIdToken',
      '2': '.skilient.identity.v1.SignInWithGoogleIdTokenRequest',
      '3': '.skilient.identity.v1.SignInWithGoogleIdTokenResponse'
    },
    {
      '1': 'Refresh',
      '2': '.skilient.identity.v1.RefreshRequest',
      '3': '.skilient.identity.v1.RefreshResponse'
    },
    {
      '1': 'SignOut',
      '2': '.skilient.identity.v1.SignOutRequest',
      '3': '.skilient.identity.v1.SignOutResponse'
    },
    {
      '1': 'SecurityNotMe',
      '2': '.skilient.identity.v1.SecurityNotMeRequest',
      '3': '.skilient.identity.v1.SecurityNotMeResponse'
    },
    {
      '1': 'LogSecurityEvent',
      '2': '.skilient.identity.v1.LogSecurityEventRequest',
      '3': '.skilient.identity.v1.LogSecurityEventResponse'
    },
    {
      '1': 'ChangePassword',
      '2': '.skilient.identity.v1.ChangePasswordRequest',
      '3': '.skilient.identity.v1.ChangePasswordResponse'
    },
    {
      '1': 'RequestPasswordReset',
      '2': '.skilient.identity.v1.RequestPasswordResetRequest',
      '3': '.skilient.identity.v1.RequestPasswordResetResponse'
    },
    {
      '1': 'ResetPassword',
      '2': '.skilient.identity.v1.ResetPasswordRequest',
      '3': '.skilient.identity.v1.ResetPasswordResponse'
    },
    {
      '1': 'EnrollTotp',
      '2': '.skilient.identity.v1.EnrollTotpRequest',
      '3': '.skilient.identity.v1.EnrollTotpResponse'
    },
    {
      '1': 'VerifyTotp',
      '2': '.skilient.identity.v1.VerifyTotpRequest',
      '3': '.skilient.identity.v1.VerifyTotpResponse'
    },
    {
      '1': 'RemoveTotp',
      '2': '.skilient.identity.v1.RemoveTotpRequest',
      '3': '.skilient.identity.v1.RemoveTotpResponse'
    },
    {
      '1': 'CreateBackupCodes',
      '2': '.skilient.identity.v1.CreateBackupCodesRequest',
      '3': '.skilient.identity.v1.CreateBackupCodesResponse'
    },
    {
      '1': 'UseBackupCode',
      '2': '.skilient.identity.v1.UseBackupCodeRequest',
      '3': '.skilient.identity.v1.UseBackupCodeResponse'
    },
    {
      '1': 'DeleteBackupCodes',
      '2': '.skilient.identity.v1.DeleteBackupCodesRequest',
      '3': '.skilient.identity.v1.DeleteBackupCodesResponse'
    },
    {
      '1': 'AcceptAgreement',
      '2': '.skilient.identity.v1.AcceptAgreementRequest',
      '3': '.skilient.identity.v1.AcceptAgreementResponse'
    },
    {
      '1': 'RequestAccountDeletion',
      '2': '.skilient.identity.v1.RequestAccountDeletionRequest',
      '3': '.skilient.identity.v1.RequestAccountDeletionResponse'
    },
    {
      '1': 'CancelAccountDeletion',
      '2': '.skilient.identity.v1.CancelAccountDeletionRequest',
      '3': '.skilient.identity.v1.CancelAccountDeletionResponse'
    },
    {
      '1': 'GrantStaffRole',
      '2': '.skilient.identity.v1.GrantStaffRoleRequest',
      '3': '.skilient.identity.v1.GrantStaffRoleResponse'
    },
    {
      '1': 'RevokeStaffRole',
      '2': '.skilient.identity.v1.RevokeStaffRoleRequest',
      '3': '.skilient.identity.v1.RevokeStaffRoleResponse'
    },
    {
      '1': 'OpsResetMfa',
      '2': '.skilient.identity.v1.OpsResetMfaRequest',
      '3': '.skilient.identity.v1.OpsResetMfaResponse'
    },
    {
      '1': 'SanctionUser',
      '2': '.skilient.identity.v1.SanctionUserRequest',
      '3': '.skilient.identity.v1.SanctionUserResponse'
    },
    {
      '1': 'LiftSanction',
      '2': '.skilient.identity.v1.LiftSanctionRequest',
      '3': '.skilient.identity.v1.LiftSanctionResponse'
    },
    {
      '1': 'CompleteGithubLink',
      '2': '.skilient.identity.v1.CompleteGithubLinkRequest',
      '3': '.skilient.identity.v1.CompleteGithubLinkResponse'
    },
    {
      '1': 'DisconnectGithub',
      '2': '.skilient.identity.v1.DisconnectGithubRequest',
      '3': '.skilient.identity.v1.DisconnectGithubResponse'
    },
  ],
};

@$core.Deprecated('Use identityServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    IdentityServiceBase$messageJson = {
  '.skilient.identity.v1.GetGateStateRequest': GetGateStateRequest$json,
  '.skilient.identity.v1.GetGateStateResponse': GetGateStateResponse$json,
  '.skilient.identity.v1.Portals': Portals$json,
  '.skilient.identity.v1.SigninStatusRequest': SigninStatusRequest$json,
  '.skilient.identity.v1.SigninStatusResponse': SigninStatusResponse$json,
  '.skilient.identity.v1.BackupCodesRemainingRequest':
      BackupCodesRemainingRequest$json,
  '.skilient.identity.v1.BackupCodesRemainingResponse':
      BackupCodesRemainingResponse$json,
  '.skilient.identity.v1.StaffRolesOfRequest': StaffRolesOfRequest$json,
  '.skilient.identity.v1.StaffRolesOfResponse': StaffRolesOfResponse$json,
  '.skilient.identity.v1.StaffRolesOfResponse.Entry':
      StaffRolesOfResponse_Entry$json,
  '.skilient.identity.v1.CurrentAgreementVersionRequest':
      CurrentAgreementVersionRequest$json,
  '.skilient.identity.v1.CurrentAgreementVersionResponse':
      CurrentAgreementVersionResponse$json,
  '.skilient.identity.v1.MyAccountRequest': MyAccountRequest$json,
  '.skilient.identity.v1.MyAccountResponse': MyAccountResponse$json,
  '.skilient.identity.v1.PersonalEmailDomainsRequest':
      PersonalEmailDomainsRequest$json,
  '.skilient.identity.v1.PersonalEmailDomainsResponse':
      PersonalEmailDomainsResponse$json,
  '.skilient.identity.v1.OpsStaffRequest': OpsStaffRequest$json,
  '.skilient.identity.v1.OpsStaffResponse': OpsStaffResponse$json,
  '.skilient.identity.v1.OpsStaffResponse.Member': OpsStaffResponse_Member$json,
  '.skilient.identity.v1.OpsAccountFactsRequest': OpsAccountFactsRequest$json,
  '.skilient.identity.v1.OpsAccountFactsResponse': OpsAccountFactsResponse$json,
  '.skilient.identity.v1.ListSecurityEventsRequest':
      ListSecurityEventsRequest$json,
  '.skilient.identity.v1.ListSecurityEventsResponse':
      ListSecurityEventsResponse$json,
  '.skilient.identity.v1.ListSecurityEventsResponse.Event':
      ListSecurityEventsResponse_Event$json,
  '.skilient.identity.v1.ListAuthenticatorsRequest':
      ListAuthenticatorsRequest$json,
  '.skilient.identity.v1.ListAuthenticatorsResponse':
      ListAuthenticatorsResponse$json,
  '.skilient.identity.v1.ListAuthenticatorsResponse.Authenticator':
      ListAuthenticatorsResponse_Authenticator$json,
  '.skilient.identity.v1.ListSessionsRequest': ListSessionsRequest$json,
  '.skilient.identity.v1.ListSessionsResponse': ListSessionsResponse$json,
  '.skilient.identity.v1.ListSessionsResponse.ActiveSession':
      ListSessionsResponse_ActiveSession$json,
  '.skilient.identity.v1.GetSignupDetailsRequest': GetSignupDetailsRequest$json,
  '.skilient.identity.v1.GetSignupDetailsResponse':
      GetSignupDetailsResponse$json,
  '.skilient.identity.v1.GetSignupDetailsResponse.Entry':
      GetSignupDetailsResponse_Entry$json,
  '.skilient.identity.v1.CheckEmailDomainsRequest':
      CheckEmailDomainsRequest$json,
  '.skilient.identity.v1.CheckEmailDomainsResponse':
      CheckEmailDomainsResponse$json,
  '.skilient.identity.v1.CheckEmailDomainsResponse.Entry':
      CheckEmailDomainsResponse_Entry$json,
  '.skilient.identity.v1.ResolveEmailsRequest': ResolveEmailsRequest$json,
  '.skilient.identity.v1.ResolveEmailsResponse': ResolveEmailsResponse$json,
  '.skilient.identity.v1.ResolveEmailsResponse.Entry':
      ResolveEmailsResponse_Entry$json,
  '.skilient.identity.v1.EmailsOfRequest': EmailsOfRequest$json,
  '.skilient.identity.v1.EmailsOfResponse': EmailsOfResponse$json,
  '.skilient.identity.v1.EmailsOfResponse.Entry': EmailsOfResponse_Entry$json,
  '.skilient.identity.v1.SendAddressCodeRequest': SendAddressCodeRequest$json,
  '.skilient.identity.v1.SendAddressCodeResponse': SendAddressCodeResponse$json,
  '.skilient.identity.v1.CheckAddressCodeRequest': CheckAddressCodeRequest$json,
  '.skilient.identity.v1.CheckAddressCodeResponse':
      CheckAddressCodeResponse$json,
  '.skilient.identity.v1.SignUpRequest': SignUpRequest$json,
  '.skilient.identity.v1.SignUpResponse': SignUpResponse$json,
  '.skilient.identity.v1.VerifyEmailRequest': VerifyEmailRequest$json,
  '.skilient.identity.v1.VerifyEmailResponse': VerifyEmailResponse$json,
  '.skilient.identity.v1.Session': Session$json,
  '.skilient.identity.v1.RequestEmailCodeRequest': RequestEmailCodeRequest$json,
  '.skilient.identity.v1.RequestEmailCodeResponse':
      RequestEmailCodeResponse$json,
  '.skilient.identity.v1.SignInWithCodeRequest': SignInWithCodeRequest$json,
  '.skilient.identity.v1.SignInWithCodeResponse': SignInWithCodeResponse$json,
  '.skilient.identity.v1.SignInPasswordRequest': SignInPasswordRequest$json,
  '.skilient.identity.v1.SignInPasswordResponse': SignInPasswordResponse$json,
  '.skilient.identity.v1.SignInWithGoogleRequest': SignInWithGoogleRequest$json,
  '.skilient.identity.v1.SignInWithGoogleResponse':
      SignInWithGoogleResponse$json,
  '.skilient.identity.v1.SignInWithGoogleIdTokenRequest':
      SignInWithGoogleIdTokenRequest$json,
  '.skilient.identity.v1.SignInWithGoogleIdTokenResponse':
      SignInWithGoogleIdTokenResponse$json,
  '.skilient.identity.v1.RefreshRequest': RefreshRequest$json,
  '.skilient.identity.v1.RefreshResponse': RefreshResponse$json,
  '.skilient.identity.v1.SignOutRequest': SignOutRequest$json,
  '.skilient.identity.v1.SignOutResponse': SignOutResponse$json,
  '.skilient.identity.v1.SecurityNotMeRequest': SecurityNotMeRequest$json,
  '.skilient.identity.v1.SecurityNotMeResponse': SecurityNotMeResponse$json,
  '.skilient.identity.v1.LogSecurityEventRequest': LogSecurityEventRequest$json,
  '.skilient.identity.v1.LogSecurityEventResponse':
      LogSecurityEventResponse$json,
  '.skilient.identity.v1.ChangePasswordRequest': ChangePasswordRequest$json,
  '.skilient.identity.v1.ChangePasswordResponse': ChangePasswordResponse$json,
  '.skilient.identity.v1.RequestPasswordResetRequest':
      RequestPasswordResetRequest$json,
  '.skilient.identity.v1.RequestPasswordResetResponse':
      RequestPasswordResetResponse$json,
  '.skilient.identity.v1.ResetPasswordRequest': ResetPasswordRequest$json,
  '.skilient.identity.v1.ResetPasswordResponse': ResetPasswordResponse$json,
  '.skilient.identity.v1.EnrollTotpRequest': EnrollTotpRequest$json,
  '.skilient.identity.v1.EnrollTotpResponse': EnrollTotpResponse$json,
  '.skilient.identity.v1.VerifyTotpRequest': VerifyTotpRequest$json,
  '.skilient.identity.v1.VerifyTotpResponse': VerifyTotpResponse$json,
  '.skilient.identity.v1.RemoveTotpRequest': RemoveTotpRequest$json,
  '.skilient.identity.v1.RemoveTotpResponse': RemoveTotpResponse$json,
  '.skilient.identity.v1.CreateBackupCodesRequest':
      CreateBackupCodesRequest$json,
  '.skilient.identity.v1.CreateBackupCodesResponse':
      CreateBackupCodesResponse$json,
  '.skilient.identity.v1.UseBackupCodeRequest': UseBackupCodeRequest$json,
  '.skilient.identity.v1.UseBackupCodeResponse': UseBackupCodeResponse$json,
  '.skilient.identity.v1.DeleteBackupCodesRequest':
      DeleteBackupCodesRequest$json,
  '.skilient.identity.v1.DeleteBackupCodesResponse':
      DeleteBackupCodesResponse$json,
  '.skilient.identity.v1.AcceptAgreementRequest': AcceptAgreementRequest$json,
  '.skilient.identity.v1.AcceptAgreementResponse': AcceptAgreementResponse$json,
  '.skilient.identity.v1.RequestAccountDeletionRequest':
      RequestAccountDeletionRequest$json,
  '.skilient.identity.v1.RequestAccountDeletionResponse':
      RequestAccountDeletionResponse$json,
  '.skilient.identity.v1.CancelAccountDeletionRequest':
      CancelAccountDeletionRequest$json,
  '.skilient.identity.v1.CancelAccountDeletionResponse':
      CancelAccountDeletionResponse$json,
  '.skilient.identity.v1.GrantStaffRoleRequest': GrantStaffRoleRequest$json,
  '.skilient.identity.v1.GrantStaffRoleResponse': GrantStaffRoleResponse$json,
  '.skilient.identity.v1.RevokeStaffRoleRequest': RevokeStaffRoleRequest$json,
  '.skilient.identity.v1.RevokeStaffRoleResponse': RevokeStaffRoleResponse$json,
  '.skilient.identity.v1.OpsResetMfaRequest': OpsResetMfaRequest$json,
  '.skilient.identity.v1.OpsResetMfaResponse': OpsResetMfaResponse$json,
  '.skilient.identity.v1.SanctionUserRequest': SanctionUserRequest$json,
  '.skilient.identity.v1.SanctionUserResponse': SanctionUserResponse$json,
  '.skilient.identity.v1.LiftSanctionRequest': LiftSanctionRequest$json,
  '.skilient.identity.v1.LiftSanctionResponse': LiftSanctionResponse$json,
  '.skilient.identity.v1.CompleteGithubLinkRequest':
      CompleteGithubLinkRequest$json,
  '.skilient.identity.v1.CompleteGithubLinkResponse':
      CompleteGithubLinkResponse$json,
  '.skilient.identity.v1.DisconnectGithubRequest': DisconnectGithubRequest$json,
  '.skilient.identity.v1.DisconnectGithubResponse':
      DisconnectGithubResponse$json,
};

/// Descriptor for `IdentityService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List identityServiceDescriptor = $convert.base64Decode(
    'Cg9JZGVudGl0eVNlcnZpY2USagoMR2V0R2F0ZVN0YXRlEikuc2tpbGllbnQuaWRlbnRpdHkudj'
    'EuR2V0R2F0ZVN0YXRlUmVxdWVzdBoqLnNraWxpZW50LmlkZW50aXR5LnYxLkdldEdhdGVTdGF0'
    'ZVJlc3BvbnNlIgOQAgESagoMU2lnbmluU3RhdHVzEikuc2tpbGllbnQuaWRlbnRpdHkudjEuU2'
    'lnbmluU3RhdHVzUmVxdWVzdBoqLnNraWxpZW50LmlkZW50aXR5LnYxLlNpZ25pblN0YXR1c1Jl'
    'c3BvbnNlIgOQAgESggEKFEJhY2t1cENvZGVzUmVtYWluaW5nEjEuc2tpbGllbnQuaWRlbnRpdH'
    'kudjEuQmFja3VwQ29kZXNSZW1haW5pbmdSZXF1ZXN0GjIuc2tpbGllbnQuaWRlbnRpdHkudjEu'
    'QmFja3VwQ29kZXNSZW1haW5pbmdSZXNwb25zZSIDkAIBEmoKDFN0YWZmUm9sZXNPZhIpLnNraW'
    'xpZW50LmlkZW50aXR5LnYxLlN0YWZmUm9sZXNPZlJlcXVlc3QaKi5za2lsaWVudC5pZGVudGl0'
    'eS52MS5TdGFmZlJvbGVzT2ZSZXNwb25zZSIDkAIBEosBChdDdXJyZW50QWdyZWVtZW50VmVyc2'
    'lvbhI0LnNraWxpZW50LmlkZW50aXR5LnYxLkN1cnJlbnRBZ3JlZW1lbnRWZXJzaW9uUmVxdWVz'
    'dBo1LnNraWxpZW50LmlkZW50aXR5LnYxLkN1cnJlbnRBZ3JlZW1lbnRWZXJzaW9uUmVzcG9uc2'
    'UiA5ACARJhCglNeUFjY291bnQSJi5za2lsaWVudC5pZGVudGl0eS52MS5NeUFjY291bnRSZXF1'
    'ZXN0Gicuc2tpbGllbnQuaWRlbnRpdHkudjEuTXlBY2NvdW50UmVzcG9uc2UiA5ACARKCAQoUUG'
    'Vyc29uYWxFbWFpbERvbWFpbnMSMS5za2lsaWVudC5pZGVudGl0eS52MS5QZXJzb25hbEVtYWls'
    'RG9tYWluc1JlcXVlc3QaMi5za2lsaWVudC5pZGVudGl0eS52MS5QZXJzb25hbEVtYWlsRG9tYW'
    'luc1Jlc3BvbnNlIgOQAgESXgoIT3BzU3RhZmYSJS5za2lsaWVudC5pZGVudGl0eS52MS5PcHNT'
    'dGFmZlJlcXVlc3QaJi5za2lsaWVudC5pZGVudGl0eS52MS5PcHNTdGFmZlJlc3BvbnNlIgOQAg'
    'EScwoPT3BzQWNjb3VudEZhY3RzEiwuc2tpbGllbnQuaWRlbnRpdHkudjEuT3BzQWNjb3VudEZh'
    'Y3RzUmVxdWVzdBotLnNraWxpZW50LmlkZW50aXR5LnYxLk9wc0FjY291bnRGYWN0c1Jlc3Bvbn'
    'NlIgOQAgESfAoSTGlzdFNlY3VyaXR5RXZlbnRzEi8uc2tpbGllbnQuaWRlbnRpdHkudjEuTGlz'
    'dFNlY3VyaXR5RXZlbnRzUmVxdWVzdBowLnNraWxpZW50LmlkZW50aXR5LnYxLkxpc3RTZWN1cm'
    'l0eUV2ZW50c1Jlc3BvbnNlIgOQAgESfAoSTGlzdEF1dGhlbnRpY2F0b3JzEi8uc2tpbGllbnQu'
    'aWRlbnRpdHkudjEuTGlzdEF1dGhlbnRpY2F0b3JzUmVxdWVzdBowLnNraWxpZW50LmlkZW50aX'
    'R5LnYxLkxpc3RBdXRoZW50aWNhdG9yc1Jlc3BvbnNlIgOQAgESagoMTGlzdFNlc3Npb25zEiku'
    'c2tpbGllbnQuaWRlbnRpdHkudjEuTGlzdFNlc3Npb25zUmVxdWVzdBoqLnNraWxpZW50LmlkZW'
    '50aXR5LnYxLkxpc3RTZXNzaW9uc1Jlc3BvbnNlIgOQAgESdgoQR2V0U2lnbnVwRGV0YWlscxIt'
    'LnNraWxpZW50LmlkZW50aXR5LnYxLkdldFNpZ251cERldGFpbHNSZXF1ZXN0Gi4uc2tpbGllbn'
    'QuaWRlbnRpdHkudjEuR2V0U2lnbnVwRGV0YWlsc1Jlc3BvbnNlIgOQAgESeQoRQ2hlY2tFbWFp'
    'bERvbWFpbnMSLi5za2lsaWVudC5pZGVudGl0eS52MS5DaGVja0VtYWlsRG9tYWluc1JlcXVlc3'
    'QaLy5za2lsaWVudC5pZGVudGl0eS52MS5DaGVja0VtYWlsRG9tYWluc1Jlc3BvbnNlIgOQAgES'
    'bQoNUmVzb2x2ZUVtYWlscxIqLnNraWxpZW50LmlkZW50aXR5LnYxLlJlc29sdmVFbWFpbHNSZX'
    'F1ZXN0Gisuc2tpbGllbnQuaWRlbnRpdHkudjEuUmVzb2x2ZUVtYWlsc1Jlc3BvbnNlIgOQAgES'
    'XgoIRW1haWxzT2YSJS5za2lsaWVudC5pZGVudGl0eS52MS5FbWFpbHNPZlJlcXVlc3QaJi5za2'
    'lsaWVudC5pZGVudGl0eS52MS5FbWFpbHNPZlJlc3BvbnNlIgOQAgESbgoPU2VuZEFkZHJlc3ND'
    'b2RlEiwuc2tpbGllbnQuaWRlbnRpdHkudjEuU2VuZEFkZHJlc3NDb2RlUmVxdWVzdBotLnNraW'
    'xpZW50LmlkZW50aXR5LnYxLlNlbmRBZGRyZXNzQ29kZVJlc3BvbnNlEnEKEENoZWNrQWRkcmVz'
    'c0NvZGUSLS5za2lsaWVudC5pZGVudGl0eS52MS5DaGVja0FkZHJlc3NDb2RlUmVxdWVzdBouLn'
    'NraWxpZW50LmlkZW50aXR5LnYxLkNoZWNrQWRkcmVzc0NvZGVSZXNwb25zZRJTCgZTaWduVXAS'
    'Iy5za2lsaWVudC5pZGVudGl0eS52MS5TaWduVXBSZXF1ZXN0GiQuc2tpbGllbnQuaWRlbnRpdH'
    'kudjEuU2lnblVwUmVzcG9uc2USYgoLVmVyaWZ5RW1haWwSKC5za2lsaWVudC5pZGVudGl0eS52'
    'MS5WZXJpZnlFbWFpbFJlcXVlc3QaKS5za2lsaWVudC5pZGVudGl0eS52MS5WZXJpZnlFbWFpbF'
    'Jlc3BvbnNlEnEKEFJlcXVlc3RFbWFpbENvZGUSLS5za2lsaWVudC5pZGVudGl0eS52MS5SZXF1'
    'ZXN0RW1haWxDb2RlUmVxdWVzdBouLnNraWxpZW50LmlkZW50aXR5LnYxLlJlcXVlc3RFbWFpbE'
    'NvZGVSZXNwb25zZRJrCg5TaWduSW5XaXRoQ29kZRIrLnNraWxpZW50LmlkZW50aXR5LnYxLlNp'
    'Z25JbldpdGhDb2RlUmVxdWVzdBosLnNraWxpZW50LmlkZW50aXR5LnYxLlNpZ25JbldpdGhDb2'
    'RlUmVzcG9uc2USawoOU2lnbkluUGFzc3dvcmQSKy5za2lsaWVudC5pZGVudGl0eS52MS5TaWdu'
    'SW5QYXNzd29yZFJlcXVlc3QaLC5za2lsaWVudC5pZGVudGl0eS52MS5TaWduSW5QYXNzd29yZF'
    'Jlc3BvbnNlEnEKEFNpZ25JbldpdGhHb29nbGUSLS5za2lsaWVudC5pZGVudGl0eS52MS5TaWdu'
    'SW5XaXRoR29vZ2xlUmVxdWVzdBouLnNraWxpZW50LmlkZW50aXR5LnYxLlNpZ25JbldpdGhHb2'
    '9nbGVSZXNwb25zZRKGAQoXU2lnbkluV2l0aEdvb2dsZUlkVG9rZW4SNC5za2lsaWVudC5pZGVu'
    'dGl0eS52MS5TaWduSW5XaXRoR29vZ2xlSWRUb2tlblJlcXVlc3QaNS5za2lsaWVudC5pZGVudG'
    'l0eS52MS5TaWduSW5XaXRoR29vZ2xlSWRUb2tlblJlc3BvbnNlElYKB1JlZnJlc2gSJC5za2ls'
    'aWVudC5pZGVudGl0eS52MS5SZWZyZXNoUmVxdWVzdBolLnNraWxpZW50LmlkZW50aXR5LnYxLl'
    'JlZnJlc2hSZXNwb25zZRJWCgdTaWduT3V0EiQuc2tpbGllbnQuaWRlbnRpdHkudjEuU2lnbk91'
    'dFJlcXVlc3QaJS5za2lsaWVudC5pZGVudGl0eS52MS5TaWduT3V0UmVzcG9uc2USaAoNU2VjdX'
    'JpdHlOb3RNZRIqLnNraWxpZW50LmlkZW50aXR5LnYxLlNlY3VyaXR5Tm90TWVSZXF1ZXN0Gisu'
    'c2tpbGllbnQuaWRlbnRpdHkudjEuU2VjdXJpdHlOb3RNZVJlc3BvbnNlEnEKEExvZ1NlY3VyaX'
    'R5RXZlbnQSLS5za2lsaWVudC5pZGVudGl0eS52MS5Mb2dTZWN1cml0eUV2ZW50UmVxdWVzdBou'
    'LnNraWxpZW50LmlkZW50aXR5LnYxLkxvZ1NlY3VyaXR5RXZlbnRSZXNwb25zZRJrCg5DaGFuZ2'
    'VQYXNzd29yZBIrLnNraWxpZW50LmlkZW50aXR5LnYxLkNoYW5nZVBhc3N3b3JkUmVxdWVzdBos'
    'LnNraWxpZW50LmlkZW50aXR5LnYxLkNoYW5nZVBhc3N3b3JkUmVzcG9uc2USfQoUUmVxdWVzdF'
    'Bhc3N3b3JkUmVzZXQSMS5za2lsaWVudC5pZGVudGl0eS52MS5SZXF1ZXN0UGFzc3dvcmRSZXNl'
    'dFJlcXVlc3QaMi5za2lsaWVudC5pZGVudGl0eS52MS5SZXF1ZXN0UGFzc3dvcmRSZXNldFJlc3'
    'BvbnNlEmgKDVJlc2V0UGFzc3dvcmQSKi5za2lsaWVudC5pZGVudGl0eS52MS5SZXNldFBhc3N3'
    'b3JkUmVxdWVzdBorLnNraWxpZW50LmlkZW50aXR5LnYxLlJlc2V0UGFzc3dvcmRSZXNwb25zZR'
    'JfCgpFbnJvbGxUb3RwEicuc2tpbGllbnQuaWRlbnRpdHkudjEuRW5yb2xsVG90cFJlcXVlc3Qa'
    'KC5za2lsaWVudC5pZGVudGl0eS52MS5FbnJvbGxUb3RwUmVzcG9uc2USXwoKVmVyaWZ5VG90cB'
    'InLnNraWxpZW50LmlkZW50aXR5LnYxLlZlcmlmeVRvdHBSZXF1ZXN0Giguc2tpbGllbnQuaWRl'
    'bnRpdHkudjEuVmVyaWZ5VG90cFJlc3BvbnNlEl8KClJlbW92ZVRvdHASJy5za2lsaWVudC5pZG'
    'VudGl0eS52MS5SZW1vdmVUb3RwUmVxdWVzdBooLnNraWxpZW50LmlkZW50aXR5LnYxLlJlbW92'
    'ZVRvdHBSZXNwb25zZRJ0ChFDcmVhdGVCYWNrdXBDb2RlcxIuLnNraWxpZW50LmlkZW50aXR5Ln'
    'YxLkNyZWF0ZUJhY2t1cENvZGVzUmVxdWVzdBovLnNraWxpZW50LmlkZW50aXR5LnYxLkNyZWF0'
    'ZUJhY2t1cENvZGVzUmVzcG9uc2USaAoNVXNlQmFja3VwQ29kZRIqLnNraWxpZW50LmlkZW50aX'
    'R5LnYxLlVzZUJhY2t1cENvZGVSZXF1ZXN0Gisuc2tpbGllbnQuaWRlbnRpdHkudjEuVXNlQmFj'
    'a3VwQ29kZVJlc3BvbnNlEnQKEURlbGV0ZUJhY2t1cENvZGVzEi4uc2tpbGllbnQuaWRlbnRpdH'
    'kudjEuRGVsZXRlQmFja3VwQ29kZXNSZXF1ZXN0Gi8uc2tpbGllbnQuaWRlbnRpdHkudjEuRGVs'
    'ZXRlQmFja3VwQ29kZXNSZXNwb25zZRJuCg9BY2NlcHRBZ3JlZW1lbnQSLC5za2lsaWVudC5pZG'
    'VudGl0eS52MS5BY2NlcHRBZ3JlZW1lbnRSZXF1ZXN0Gi0uc2tpbGllbnQuaWRlbnRpdHkudjEu'
    'QWNjZXB0QWdyZWVtZW50UmVzcG9uc2USgwEKFlJlcXVlc3RBY2NvdW50RGVsZXRpb24SMy5za2'
    'lsaWVudC5pZGVudGl0eS52MS5SZXF1ZXN0QWNjb3VudERlbGV0aW9uUmVxdWVzdBo0LnNraWxp'
    'ZW50LmlkZW50aXR5LnYxLlJlcXVlc3RBY2NvdW50RGVsZXRpb25SZXNwb25zZRKAAQoVQ2FuY2'
    'VsQWNjb3VudERlbGV0aW9uEjIuc2tpbGllbnQuaWRlbnRpdHkudjEuQ2FuY2VsQWNjb3VudERl'
    'bGV0aW9uUmVxdWVzdBozLnNraWxpZW50LmlkZW50aXR5LnYxLkNhbmNlbEFjY291bnREZWxldG'
    'lvblJlc3BvbnNlEmsKDkdyYW50U3RhZmZSb2xlEisuc2tpbGllbnQuaWRlbnRpdHkudjEuR3Jh'
    'bnRTdGFmZlJvbGVSZXF1ZXN0Giwuc2tpbGllbnQuaWRlbnRpdHkudjEuR3JhbnRTdGFmZlJvbG'
    'VSZXNwb25zZRJuCg9SZXZva2VTdGFmZlJvbGUSLC5za2lsaWVudC5pZGVudGl0eS52MS5SZXZv'
    'a2VTdGFmZlJvbGVSZXF1ZXN0Gi0uc2tpbGllbnQuaWRlbnRpdHkudjEuUmV2b2tlU3RhZmZSb2'
    'xlUmVzcG9uc2USYgoLT3BzUmVzZXRNZmESKC5za2lsaWVudC5pZGVudGl0eS52MS5PcHNSZXNl'
    'dE1mYVJlcXVlc3QaKS5za2lsaWVudC5pZGVudGl0eS52MS5PcHNSZXNldE1mYVJlc3BvbnNlEm'
    'UKDFNhbmN0aW9uVXNlchIpLnNraWxpZW50LmlkZW50aXR5LnYxLlNhbmN0aW9uVXNlclJlcXVl'
    'c3QaKi5za2lsaWVudC5pZGVudGl0eS52MS5TYW5jdGlvblVzZXJSZXNwb25zZRJlCgxMaWZ0U2'
    'FuY3Rpb24SKS5za2lsaWVudC5pZGVudGl0eS52MS5MaWZ0U2FuY3Rpb25SZXF1ZXN0Giouc2tp'
    'bGllbnQuaWRlbnRpdHkudjEuTGlmdFNhbmN0aW9uUmVzcG9uc2USdwoSQ29tcGxldGVHaXRodW'
    'JMaW5rEi8uc2tpbGllbnQuaWRlbnRpdHkudjEuQ29tcGxldGVHaXRodWJMaW5rUmVxdWVzdBow'
    'LnNraWxpZW50LmlkZW50aXR5LnYxLkNvbXBsZXRlR2l0aHViTGlua1Jlc3BvbnNlEnEKEERpc2'
    'Nvbm5lY3RHaXRodWISLS5za2lsaWVudC5pZGVudGl0eS52MS5EaXNjb25uZWN0R2l0aHViUmVx'
    'dWVzdBouLnNraWxpZW50LmlkZW50aXR5LnYxLkRpc2Nvbm5lY3RHaXRodWJSZXNwb25zZQ==');
