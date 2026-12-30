// This is a generated file - do not edit.
//
// Generated from skilient/trust/v1/trust.proto.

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

@$core.Deprecated('Use noticeFactsRequestDescriptor instead')
const NoticeFactsRequest$json = {
  '1': 'NoticeFactsRequest',
  '2': [
    {'1': 'case_ids', '3': 1, '4': 3, '5': 9, '10': 'caseIds'},
    {'1': 'view_session_ids', '3': 2, '4': 3, '5': 9, '10': 'viewSessionIds'},
  ],
};

/// Descriptor for `NoticeFactsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List noticeFactsRequestDescriptor = $convert.base64Decode(
    'ChJOb3RpY2VGYWN0c1JlcXVlc3QSGQoIY2FzZV9pZHMYASADKAlSB2Nhc2VJZHMSKAoQdmlld1'
    '9zZXNzaW9uX2lkcxgCIAMoCVIOdmlld1Nlc3Npb25JZHM=');

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse$json = {
  '1': 'NoticeFactsResponse',
  '2': [
    {
      '1': 'cases',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.trust.v1.NoticeFactsResponse.Case',
      '10': 'cases'
    },
    {
      '1': 'views',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.trust.v1.NoticeFactsResponse.View',
      '10': 'views'
    },
  ],
  '3': [NoticeFactsResponse_Case$json, NoticeFactsResponse_View$json],
};

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse_Case$json = {
  '1': 'Case',
  '2': [
    {'1': 'case_id', '3': 1, '4': 1, '5': 9, '10': 'caseId'},
    {'1': 'target_type', '3': 2, '4': 1, '5': 9, '10': 'targetType'},
    {'1': 'excerpt', '3': 3, '4': 1, '5': 9, '10': 'excerpt'},
  ],
};

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse_View$json = {
  '1': 'View',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `NoticeFactsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List noticeFactsResponseDescriptor = $convert.base64Decode(
    'ChNOb3RpY2VGYWN0c1Jlc3BvbnNlEkEKBWNhc2VzGAEgAygLMisuc2tpbGllbnQudHJ1c3Qudj'
    'EuTm90aWNlRmFjdHNSZXNwb25zZS5DYXNlUgVjYXNlcxJBCgV2aWV3cxgCIAMoCzIrLnNraWxp'
    'ZW50LnRydXN0LnYxLk5vdGljZUZhY3RzUmVzcG9uc2UuVmlld1IFdmlld3MaWgoEQ2FzZRIXCg'
    'djYXNlX2lkGAEgASgJUgZjYXNlSWQSHwoLdGFyZ2V0X3R5cGUYAiABKAlSCnRhcmdldFR5cGUS'
    'GAoHZXhjZXJwdBgDIAEoCVIHZXhjZXJwdBo9CgRWaWV3Eh0KCnNlc3Npb25faWQYASABKAlSCX'
    'Nlc3Npb25JZBIWCgZyZWFzb24YAiABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use submitReportRequestDescriptor instead')
const SubmitReportRequest$json = {
  '1': 'SubmitReportRequest',
  '2': [
    {'1': 'target_type', '3': 1, '4': 1, '5': 9, '10': 'targetType'},
    {'1': 'target_id', '3': 2, '4': 1, '5': 9, '10': 'targetId'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'detail', '3': 4, '4': 1, '5': 9, '10': 'detail'},
    {'1': 'message_ids', '3': 5, '4': 3, '5': 9, '10': 'messageIds'},
  ],
};

/// Descriptor for `SubmitReportRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List submitReportRequestDescriptor = $convert.base64Decode(
    'ChNTdWJtaXRSZXBvcnRSZXF1ZXN0Eh8KC3RhcmdldF90eXBlGAEgASgJUgp0YXJnZXRUeXBlEh'
    'sKCXRhcmdldF9pZBgCIAEoCVIIdGFyZ2V0SWQSFgoGcmVhc29uGAMgASgJUgZyZWFzb24SFgoG'
    'ZGV0YWlsGAQgASgJUgZkZXRhaWwSHwoLbWVzc2FnZV9pZHMYBSADKAlSCm1lc3NhZ2VJZHM=');

@$core.Deprecated('Use submitReportResponseDescriptor instead')
const SubmitReportResponse$json = {
  '1': 'SubmitReportResponse',
  '2': [
    {'1': 'case_id', '3': 1, '4': 1, '5': 9, '10': 'caseId'},
  ],
};

/// Descriptor for `SubmitReportResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List submitReportResponseDescriptor =
    $convert.base64Decode(
        'ChRTdWJtaXRSZXBvcnRSZXNwb25zZRIXCgdjYXNlX2lkGAEgASgJUgZjYXNlSWQ=');

@$core.Deprecated('Use opsQueueRequestDescriptor instead')
const OpsQueueRequest$json = {
  '1': 'OpsQueueRequest',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `OpsQueueRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsQueueRequestDescriptor = $convert
    .base64Decode('Cg9PcHNRdWV1ZVJlcXVlc3QSFgoGc3RhdHVzGAEgASgJUgZzdGF0dXM=');

@$core.Deprecated('Use opsQueueResponseDescriptor instead')
const OpsQueueResponse$json = {
  '1': 'OpsQueueResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsQueueResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsQueueResponseDescriptor = $convert
    .base64Decode('ChBPcHNRdWV1ZVJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use opsCaseRequestDescriptor instead')
const OpsCaseRequest$json = {
  '1': 'OpsCaseRequest',
  '2': [
    {'1': 'case_id', '3': 1, '4': 1, '5': 9, '10': 'caseId'},
  ],
};

/// Descriptor for `OpsCaseRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsCaseRequestDescriptor = $convert
    .base64Decode('Cg5PcHNDYXNlUmVxdWVzdBIXCgdjYXNlX2lkGAEgASgJUgZjYXNlSWQ=');

@$core.Deprecated('Use opsCaseResponseDescriptor instead')
const OpsCaseResponse$json = {
  '1': 'OpsCaseResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsCaseResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsCaseResponseDescriptor = $convert
    .base64Decode('Cg9PcHNDYXNlUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use opsCaseOwnerRequestDescriptor instead')
const OpsCaseOwnerRequest$json = {
  '1': 'OpsCaseOwnerRequest',
  '2': [
    {'1': 'case_id', '3': 1, '4': 1, '5': 9, '10': 'caseId'},
  ],
};

/// Descriptor for `OpsCaseOwnerRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsCaseOwnerRequestDescriptor =
    $convert.base64Decode(
        'ChNPcHNDYXNlT3duZXJSZXF1ZXN0EhcKB2Nhc2VfaWQYASABKAlSBmNhc2VJZA==');

@$core.Deprecated('Use opsCaseOwnerResponseDescriptor instead')
const OpsCaseOwnerResponse$json = {
  '1': 'OpsCaseOwnerResponse',
  '2': [
    {'1': 'owner_id', '3': 1, '4': 1, '5': 9, '10': 'ownerId'},
  ],
};

/// Descriptor for `OpsCaseOwnerResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsCaseOwnerResponseDescriptor =
    $convert.base64Decode(
        'ChRPcHNDYXNlT3duZXJSZXNwb25zZRIZCghvd25lcl9pZBgBIAEoCVIHb3duZXJJZA==');

@$core.Deprecated('Use claimCaseRequestDescriptor instead')
const ClaimCaseRequest$json = {
  '1': 'ClaimCaseRequest',
  '2': [
    {'1': 'case_id', '3': 1, '4': 1, '5': 9, '10': 'caseId'},
    {'1': 'claim', '3': 2, '4': 1, '5': 8, '10': 'claim'},
  ],
};

/// Descriptor for `ClaimCaseRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List claimCaseRequestDescriptor = $convert.base64Decode(
    'ChBDbGFpbUNhc2VSZXF1ZXN0EhcKB2Nhc2VfaWQYASABKAlSBmNhc2VJZBIUCgVjbGFpbRgCIA'
    'EoCFIFY2xhaW0=');

@$core.Deprecated('Use claimCaseResponseDescriptor instead')
const ClaimCaseResponse$json = {
  '1': 'ClaimCaseResponse',
};

/// Descriptor for `ClaimCaseResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List claimCaseResponseDescriptor =
    $convert.base64Decode('ChFDbGFpbUNhc2VSZXNwb25zZQ==');

@$core.Deprecated('Use resolveCaseRequestDescriptor instead')
const ResolveCaseRequest$json = {
  '1': 'ResolveCaseRequest',
  '2': [
    {'1': 'case_id', '3': 1, '4': 1, '5': 9, '10': 'caseId'},
    {'1': 'action', '3': 2, '4': 1, '5': 9, '10': 'action'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'severity', '3': 4, '4': 1, '5': 9, '10': 'severity'},
  ],
};

/// Descriptor for `ResolveCaseRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resolveCaseRequestDescriptor = $convert.base64Decode(
    'ChJSZXNvbHZlQ2FzZVJlcXVlc3QSFwoHY2FzZV9pZBgBIAEoCVIGY2FzZUlkEhYKBmFjdGlvbh'
    'gCIAEoCVIGYWN0aW9uEhYKBnJlYXNvbhgDIAEoCVIGcmVhc29uEhoKCHNldmVyaXR5GAQgASgJ'
    'UghzZXZlcml0eQ==');

@$core.Deprecated('Use resolveCaseResponseDescriptor instead')
const ResolveCaseResponse$json = {
  '1': 'ResolveCaseResponse',
};

/// Descriptor for `ResolveCaseResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resolveCaseResponseDescriptor =
    $convert.base64Decode('ChNSZXNvbHZlQ2FzZVJlc3BvbnNl');

@$core.Deprecated('Use myModerationNoticeRequestDescriptor instead')
const MyModerationNoticeRequest$json = {
  '1': 'MyModerationNoticeRequest',
  '2': [
    {'1': 'case_id', '3': 1, '4': 1, '5': 9, '10': 'caseId'},
  ],
};

/// Descriptor for `MyModerationNoticeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myModerationNoticeRequestDescriptor =
    $convert.base64Decode(
        'ChlNeU1vZGVyYXRpb25Ob3RpY2VSZXF1ZXN0EhcKB2Nhc2VfaWQYASABKAlSBmNhc2VJZA==');

@$core.Deprecated('Use myModerationNoticeResponseDescriptor instead')
const MyModerationNoticeResponse$json = {
  '1': 'MyModerationNoticeResponse',
  '2': [
    {'1': 'found', '3': 1, '4': 1, '5': 8, '10': 'found'},
    {'1': 'target_type', '3': 2, '4': 1, '5': 9, '10': 'targetType'},
    {'1': 'excerpt', '3': 3, '4': 1, '5': 9, '10': 'excerpt'},
    {'1': 'status', '3': 4, '4': 1, '5': 9, '10': 'status'},
    {'1': 'reason', '3': 5, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'action', '3': 6, '4': 1, '5': 9, '10': 'action'},
  ],
};

/// Descriptor for `MyModerationNoticeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myModerationNoticeResponseDescriptor = $convert.base64Decode(
    'ChpNeU1vZGVyYXRpb25Ob3RpY2VSZXNwb25zZRIUCgVmb3VuZBgBIAEoCFIFZm91bmQSHwoLdG'
    'FyZ2V0X3R5cGUYAiABKAlSCnRhcmdldFR5cGUSGAoHZXhjZXJwdBgDIAEoCVIHZXhjZXJwdBIW'
    'CgZzdGF0dXMYBCABKAlSBnN0YXR1cxIWCgZyZWFzb24YBSABKAlSBnJlYXNvbhIWCgZhY3Rpb2'
    '4YBiABKAlSBmFjdGlvbg==');

@$core.Deprecated('Use sanctionUserRequestDescriptor instead')
const SanctionUserRequest$json = {
  '1': 'SanctionUserRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'kind', '3': 2, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'until', '3': 3, '4': 1, '5': 9, '10': 'until'},
    {'1': 'reason', '3': 4, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'case_id', '3': 5, '4': 1, '5': 9, '10': 'caseId'},
  ],
};

/// Descriptor for `SanctionUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sanctionUserRequestDescriptor = $convert.base64Decode(
    'ChNTYW5jdGlvblVzZXJSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBISCgRraW5kGA'
    'IgASgJUgRraW5kEhQKBXVudGlsGAMgASgJUgV1bnRpbBIWCgZyZWFzb24YBCABKAlSBnJlYXNv'
    'bhIXCgdjYXNlX2lkGAUgASgJUgZjYXNlSWQ=');

@$core.Deprecated('Use sanctionUserResponseDescriptor instead')
const SanctionUserResponse$json = {
  '1': 'SanctionUserResponse',
  '2': [
    {'1': 'sanction_id', '3': 1, '4': 1, '5': 9, '10': 'sanctionId'},
  ],
};

/// Descriptor for `SanctionUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sanctionUserResponseDescriptor = $convert.base64Decode(
    'ChRTYW5jdGlvblVzZXJSZXNwb25zZRIfCgtzYW5jdGlvbl9pZBgBIAEoCVIKc2FuY3Rpb25JZA'
    '==');

@$core.Deprecated('Use sanctionOrgRequestDescriptor instead')
const SanctionOrgRequest$json = {
  '1': 'SanctionOrgRequest',
  '2': [
    {'1': 'org_id', '3': 1, '4': 1, '5': 9, '10': 'orgId'},
    {'1': 'kind', '3': 2, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'until', '3': 3, '4': 1, '5': 9, '10': 'until'},
    {'1': 'per_day', '3': 4, '4': 1, '5': 5, '10': 'perDay'},
    {'1': 'reason', '3': 5, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `SanctionOrgRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sanctionOrgRequestDescriptor = $convert.base64Decode(
    'ChJTYW5jdGlvbk9yZ1JlcXVlc3QSFQoGb3JnX2lkGAEgASgJUgVvcmdJZBISCgRraW5kGAIgAS'
    'gJUgRraW5kEhQKBXVudGlsGAMgASgJUgV1bnRpbBIXCgdwZXJfZGF5GAQgASgFUgZwZXJEYXkS'
    'FgoGcmVhc29uGAUgASgJUgZyZWFzb24=');

@$core.Deprecated('Use sanctionOrgResponseDescriptor instead')
const SanctionOrgResponse$json = {
  '1': 'SanctionOrgResponse',
  '2': [
    {'1': 'sanction_id', '3': 1, '4': 1, '5': 9, '10': 'sanctionId'},
  ],
};

/// Descriptor for `SanctionOrgResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sanctionOrgResponseDescriptor = $convert.base64Decode(
    'ChNTYW5jdGlvbk9yZ1Jlc3BvbnNlEh8KC3NhbmN0aW9uX2lkGAEgASgJUgpzYW5jdGlvbklk');

@$core.Deprecated('Use liftSanctionRequestDescriptor instead')
const LiftSanctionRequest$json = {
  '1': 'LiftSanctionRequest',
  '2': [
    {'1': 'sanction_id', '3': 1, '4': 1, '5': 9, '10': 'sanctionId'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `LiftSanctionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List liftSanctionRequestDescriptor = $convert.base64Decode(
    'ChNMaWZ0U2FuY3Rpb25SZXF1ZXN0Eh8KC3NhbmN0aW9uX2lkGAEgASgJUgpzYW5jdGlvbklkEh'
    'YKBnJlYXNvbhgCIAEoCVIGcmVhc29u');

@$core.Deprecated('Use liftSanctionResponseDescriptor instead')
const LiftSanctionResponse$json = {
  '1': 'LiftSanctionResponse',
};

/// Descriptor for `LiftSanctionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List liftSanctionResponseDescriptor =
    $convert.base64Decode('ChRMaWZ0U2FuY3Rpb25SZXNwb25zZQ==');

@$core.Deprecated('Use opsSanctionsRequestDescriptor instead')
const OpsSanctionsRequest$json = {
  '1': 'OpsSanctionsRequest',
  '2': [
    {'1': 'active', '3': 1, '4': 1, '5': 8, '10': 'active'},
  ],
};

/// Descriptor for `OpsSanctionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsSanctionsRequestDescriptor =
    $convert.base64Decode(
        'ChNPcHNTYW5jdGlvbnNSZXF1ZXN0EhYKBmFjdGl2ZRgBIAEoCFIGYWN0aXZl');

@$core.Deprecated('Use opsSanctionsResponseDescriptor instead')
const OpsSanctionsResponse$json = {
  '1': 'OpsSanctionsResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsSanctionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsSanctionsResponseDescriptor = $convert
    .base64Decode('ChRPcHNTYW5jdGlvbnNSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use opsFindAccountRequestDescriptor instead')
const OpsFindAccountRequest$json = {
  '1': 'OpsFindAccountRequest',
  '2': [
    {'1': 'query', '3': 1, '4': 1, '5': 9, '10': 'query'},
  ],
};

/// Descriptor for `OpsFindAccountRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsFindAccountRequestDescriptor =
    $convert.base64Decode(
        'ChVPcHNGaW5kQWNjb3VudFJlcXVlc3QSFAoFcXVlcnkYASABKAlSBXF1ZXJ5');

@$core.Deprecated('Use opsFindAccountResponseDescriptor instead')
const OpsFindAccountResponse$json = {
  '1': 'OpsFindAccountResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsFindAccountResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsFindAccountResponseDescriptor =
    $convert.base64Decode(
        'ChZPcHNGaW5kQWNjb3VudFJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use myRestrictionRequestDescriptor instead')
const MyRestrictionRequest$json = {
  '1': 'MyRestrictionRequest',
};

/// Descriptor for `MyRestrictionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myRestrictionRequestDescriptor =
    $convert.base64Decode('ChRNeVJlc3RyaWN0aW9uUmVxdWVzdA==');

@$core.Deprecated('Use myRestrictionResponseDescriptor instead')
const MyRestrictionResponse$json = {
  '1': 'MyRestrictionResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `MyRestrictionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myRestrictionResponseDescriptor =
    $convert.base64Decode(
        'ChVNeVJlc3RyaWN0aW9uUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use myAppealableRequestDescriptor instead')
const MyAppealableRequest$json = {
  '1': 'MyAppealableRequest',
};

/// Descriptor for `MyAppealableRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myAppealableRequestDescriptor =
    $convert.base64Decode('ChNNeUFwcGVhbGFibGVSZXF1ZXN0');

@$core.Deprecated('Use myAppealableResponseDescriptor instead')
const MyAppealableResponse$json = {
  '1': 'MyAppealableResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `MyAppealableResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myAppealableResponseDescriptor = $convert
    .base64Decode('ChRNeUFwcGVhbGFibGVSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use myAppealsRequestDescriptor instead')
const MyAppealsRequest$json = {
  '1': 'MyAppealsRequest',
};

/// Descriptor for `MyAppealsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myAppealsRequestDescriptor =
    $convert.base64Decode('ChBNeUFwcGVhbHNSZXF1ZXN0');

@$core.Deprecated('Use myAppealsResponseDescriptor instead')
const MyAppealsResponse$json = {
  '1': 'MyAppealsResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `MyAppealsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myAppealsResponseDescriptor = $convert
    .base64Decode('ChFNeUFwcGVhbHNSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use submitAppealRequestDescriptor instead')
const SubmitAppealRequest$json = {
  '1': 'SubmitAppealRequest',
  '2': [
    {'1': 'decision_type', '3': 1, '4': 1, '5': 9, '10': 'decisionType'},
    {'1': 'decision_id', '3': 2, '4': 1, '5': 9, '10': 'decisionId'},
    {'1': 'body', '3': 3, '4': 1, '5': 9, '10': 'body'},
  ],
};

/// Descriptor for `SubmitAppealRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List submitAppealRequestDescriptor = $convert.base64Decode(
    'ChNTdWJtaXRBcHBlYWxSZXF1ZXN0EiMKDWRlY2lzaW9uX3R5cGUYASABKAlSDGRlY2lzaW9uVH'
    'lwZRIfCgtkZWNpc2lvbl9pZBgCIAEoCVIKZGVjaXNpb25JZBISCgRib2R5GAMgASgJUgRib2R5');

@$core.Deprecated('Use submitAppealResponseDescriptor instead')
const SubmitAppealResponse$json = {
  '1': 'SubmitAppealResponse',
  '2': [
    {'1': 'appeal_id', '3': 1, '4': 1, '5': 9, '10': 'appealId'},
  ],
};

/// Descriptor for `SubmitAppealResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List submitAppealResponseDescriptor =
    $convert.base64Decode(
        'ChRTdWJtaXRBcHBlYWxSZXNwb25zZRIbCglhcHBlYWxfaWQYASABKAlSCGFwcGVhbElk');

@$core.Deprecated('Use opsFileAppealRequestDescriptor instead')
const OpsFileAppealRequest$json = {
  '1': 'OpsFileAppealRequest',
  '2': [
    {'1': 'decision_type', '3': 1, '4': 1, '5': 9, '10': 'decisionType'},
    {'1': 'decision_id', '3': 2, '4': 1, '5': 9, '10': 'decisionId'},
    {'1': 'body', '3': 3, '4': 1, '5': 9, '10': 'body'},
    {'1': 'reason', '3': 4, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `OpsFileAppealRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsFileAppealRequestDescriptor = $convert.base64Decode(
    'ChRPcHNGaWxlQXBwZWFsUmVxdWVzdBIjCg1kZWNpc2lvbl90eXBlGAEgASgJUgxkZWNpc2lvbl'
    'R5cGUSHwoLZGVjaXNpb25faWQYAiABKAlSCmRlY2lzaW9uSWQSEgoEYm9keRgDIAEoCVIEYm9k'
    'eRIWCgZyZWFzb24YBCABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use opsFileAppealResponseDescriptor instead')
const OpsFileAppealResponse$json = {
  '1': 'OpsFileAppealResponse',
  '2': [
    {'1': 'appeal_id', '3': 1, '4': 1, '5': 9, '10': 'appealId'},
  ],
};

/// Descriptor for `OpsFileAppealResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsFileAppealResponseDescriptor = $convert.base64Decode(
    'ChVPcHNGaWxlQXBwZWFsUmVzcG9uc2USGwoJYXBwZWFsX2lkGAEgASgJUghhcHBlYWxJZA==');

@$core.Deprecated('Use opsAppealsRequestDescriptor instead')
const OpsAppealsRequest$json = {
  '1': 'OpsAppealsRequest',
  '2': [
    {'1': 'open', '3': 1, '4': 1, '5': 8, '10': 'open'},
  ],
};

/// Descriptor for `OpsAppealsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsAppealsRequestDescriptor = $convert
    .base64Decode('ChFPcHNBcHBlYWxzUmVxdWVzdBISCgRvcGVuGAEgASgIUgRvcGVu');

@$core.Deprecated('Use opsAppealsResponseDescriptor instead')
const OpsAppealsResponse$json = {
  '1': 'OpsAppealsResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsAppealsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsAppealsResponseDescriptor = $convert
    .base64Decode('ChJPcHNBcHBlYWxzUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use opsAppealCaseRequestDescriptor instead')
const OpsAppealCaseRequest$json = {
  '1': 'OpsAppealCaseRequest',
  '2': [
    {'1': 'appeal_id', '3': 1, '4': 1, '5': 9, '10': 'appealId'},
  ],
};

/// Descriptor for `OpsAppealCaseRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsAppealCaseRequestDescriptor =
    $convert.base64Decode(
        'ChRPcHNBcHBlYWxDYXNlUmVxdWVzdBIbCglhcHBlYWxfaWQYASABKAlSCGFwcGVhbElk');

@$core.Deprecated('Use opsAppealCaseResponseDescriptor instead')
const OpsAppealCaseResponse$json = {
  '1': 'OpsAppealCaseResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsAppealCaseResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsAppealCaseResponseDescriptor =
    $convert.base64Decode(
        'ChVPcHNBcHBlYWxDYXNlUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use claimAppealRequestDescriptor instead')
const ClaimAppealRequest$json = {
  '1': 'ClaimAppealRequest',
  '2': [
    {'1': 'appeal_id', '3': 1, '4': 1, '5': 9, '10': 'appealId'},
    {'1': 'claim', '3': 2, '4': 1, '5': 8, '10': 'claim'},
  ],
};

/// Descriptor for `ClaimAppealRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List claimAppealRequestDescriptor = $convert.base64Decode(
    'ChJDbGFpbUFwcGVhbFJlcXVlc3QSGwoJYXBwZWFsX2lkGAEgASgJUghhcHBlYWxJZBIUCgVjbG'
    'FpbRgCIAEoCFIFY2xhaW0=');

@$core.Deprecated('Use claimAppealResponseDescriptor instead')
const ClaimAppealResponse$json = {
  '1': 'ClaimAppealResponse',
};

/// Descriptor for `ClaimAppealResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List claimAppealResponseDescriptor =
    $convert.base64Decode('ChNDbGFpbUFwcGVhbFJlc3BvbnNl');

@$core.Deprecated('Use decideAppealRequestDescriptor instead')
const DecideAppealRequest$json = {
  '1': 'DecideAppealRequest',
  '2': [
    {'1': 'appeal_id', '3': 1, '4': 1, '5': 9, '10': 'appealId'},
    {'1': 'outcome', '3': 2, '4': 1, '5': 9, '10': 'outcome'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `DecideAppealRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List decideAppealRequestDescriptor = $convert.base64Decode(
    'ChNEZWNpZGVBcHBlYWxSZXF1ZXN0EhsKCWFwcGVhbF9pZBgBIAEoCVIIYXBwZWFsSWQSGAoHb3'
    'V0Y29tZRgCIAEoCVIHb3V0Y29tZRIWCgZyZWFzb24YAyABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use decideAppealResponseDescriptor instead')
const DecideAppealResponse$json = {
  '1': 'DecideAppealResponse',
};

/// Descriptor for `DecideAppealResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List decideAppealResponseDescriptor =
    $convert.base64Decode('ChREZWNpZGVBcHBlYWxSZXNwb25zZQ==');

@$core.Deprecated('Use opsAuditSearchRequestDescriptor instead')
const OpsAuditSearchRequest$json = {
  '1': 'OpsAuditSearchRequest',
  '2': [
    {'1': 'staff_id', '3': 1, '4': 1, '5': 9, '10': 'staffId'},
    {'1': 'action', '3': 2, '4': 1, '5': 9, '10': 'action'},
    {'1': 'target_type', '3': 3, '4': 1, '5': 9, '10': 'targetType'},
    {'1': 'target_id', '3': 4, '4': 1, '5': 9, '10': 'targetId'},
    {'1': 'from', '3': 5, '4': 1, '5': 9, '10': 'from'},
    {'1': 'to', '3': 6, '4': 1, '5': 9, '10': 'to'},
    {'1': 'before', '3': 7, '4': 1, '5': 9, '10': 'before'},
    {'1': 'limit', '3': 8, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `OpsAuditSearchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsAuditSearchRequestDescriptor = $convert.base64Decode(
    'ChVPcHNBdWRpdFNlYXJjaFJlcXVlc3QSGQoIc3RhZmZfaWQYASABKAlSB3N0YWZmSWQSFgoGYW'
    'N0aW9uGAIgASgJUgZhY3Rpb24SHwoLdGFyZ2V0X3R5cGUYAyABKAlSCnRhcmdldFR5cGUSGwoJ'
    'dGFyZ2V0X2lkGAQgASgJUgh0YXJnZXRJZBISCgRmcm9tGAUgASgJUgRmcm9tEg4KAnRvGAYgAS'
    'gJUgJ0bxIWCgZiZWZvcmUYByABKAlSBmJlZm9yZRIUCgVsaW1pdBgIIAEoBVIFbGltaXQ=');

@$core.Deprecated('Use opsAuditSearchResponseDescriptor instead')
const OpsAuditSearchResponse$json = {
  '1': 'OpsAuditSearchResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsAuditSearchResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsAuditSearchResponseDescriptor =
    $convert.base64Decode(
        'ChZPcHNBdWRpdFNlYXJjaFJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use opsAuditFiltersRequestDescriptor instead')
const OpsAuditFiltersRequest$json = {
  '1': 'OpsAuditFiltersRequest',
};

/// Descriptor for `OpsAuditFiltersRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsAuditFiltersRequestDescriptor =
    $convert.base64Decode('ChZPcHNBdWRpdEZpbHRlcnNSZXF1ZXN0');

@$core.Deprecated('Use opsAuditFiltersResponseDescriptor instead')
const OpsAuditFiltersResponse$json = {
  '1': 'OpsAuditFiltersResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsAuditFiltersResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsAuditFiltersResponseDescriptor =
    $convert.base64Decode(
        'ChdPcHNBdWRpdEZpbHRlcnNSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use opsAuditExportRequestDescriptor instead')
const OpsAuditExportRequest$json = {
  '1': 'OpsAuditExportRequest',
  '2': [
    {'1': 'reason', '3': 1, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'staff_id', '3': 2, '4': 1, '5': 9, '10': 'staffId'},
    {'1': 'action', '3': 3, '4': 1, '5': 9, '10': 'action'},
    {'1': 'target_type', '3': 4, '4': 1, '5': 9, '10': 'targetType'},
    {'1': 'from', '3': 5, '4': 1, '5': 9, '10': 'from'},
    {'1': 'to', '3': 6, '4': 1, '5': 9, '10': 'to'},
  ],
};

/// Descriptor for `OpsAuditExportRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsAuditExportRequestDescriptor = $convert.base64Decode(
    'ChVPcHNBdWRpdEV4cG9ydFJlcXVlc3QSFgoGcmVhc29uGAEgASgJUgZyZWFzb24SGQoIc3RhZm'
    'ZfaWQYAiABKAlSB3N0YWZmSWQSFgoGYWN0aW9uGAMgASgJUgZhY3Rpb24SHwoLdGFyZ2V0X3R5'
    'cGUYBCABKAlSCnRhcmdldFR5cGUSEgoEZnJvbRgFIAEoCVIEZnJvbRIOCgJ0bxgGIAEoCVICdG'
    '8=');

@$core.Deprecated('Use opsAuditExportResponseDescriptor instead')
const OpsAuditExportResponse$json = {
  '1': 'OpsAuditExportResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsAuditExportResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsAuditExportResponseDescriptor =
    $convert.base64Decode(
        'ChZPcHNBdWRpdEV4cG9ydFJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use opsInboxRequestDescriptor instead')
const OpsInboxRequest$json = {
  '1': 'OpsInboxRequest',
  '2': [
    {'1': 'queue', '3': 1, '4': 1, '5': 9, '10': 'queue'},
  ],
};

/// Descriptor for `OpsInboxRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsInboxRequestDescriptor = $convert
    .base64Decode('Cg9PcHNJbmJveFJlcXVlc3QSFAoFcXVldWUYASABKAlSBXF1ZXVl');

@$core.Deprecated('Use opsInboxResponseDescriptor instead')
const OpsInboxResponse$json = {
  '1': 'OpsInboxResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsInboxResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsInboxResponseDescriptor = $convert
    .base64Decode('ChBPcHNJbmJveFJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use opsUserSearchRequestDescriptor instead')
const OpsUserSearchRequest$json = {
  '1': 'OpsUserSearchRequest',
  '2': [
    {'1': 'query', '3': 1, '4': 1, '5': 9, '10': 'query'},
  ],
};

/// Descriptor for `OpsUserSearchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsUserSearchRequestDescriptor =
    $convert.base64Decode(
        'ChRPcHNVc2VyU2VhcmNoUmVxdWVzdBIUCgVxdWVyeRgBIAEoCVIFcXVlcnk=');

@$core.Deprecated('Use opsUserSearchResponseDescriptor instead')
const OpsUserSearchResponse$json = {
  '1': 'OpsUserSearchResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsUserSearchResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsUserSearchResponseDescriptor =
    $convert.base64Decode(
        'ChVPcHNVc2VyU2VhcmNoUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use opsUserRecordRequestDescriptor instead')
const OpsUserRecordRequest$json = {
  '1': 'OpsUserRecordRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `OpsUserRecordRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsUserRecordRequestDescriptor =
    $convert.base64Decode(
        'ChRPcHNVc2VyUmVjb3JkUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQ=');

@$core.Deprecated('Use opsUserRecordResponseDescriptor instead')
const OpsUserRecordResponse$json = {
  '1': 'OpsUserRecordResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsUserRecordResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsUserRecordResponseDescriptor =
    $convert.base64Decode(
        'ChVPcHNVc2VyUmVjb3JkUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use opsViewAsStartRequestDescriptor instead')
const OpsViewAsStartRequest$json = {
  '1': 'OpsViewAsStartRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `OpsViewAsStartRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsViewAsStartRequestDescriptor = $convert.base64Decode(
    'ChVPcHNWaWV3QXNTdGFydFJlcXVlc3QSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklkEhYKBnJlYX'
    'NvbhgCIAEoCVIGcmVhc29u');

@$core.Deprecated('Use opsViewAsStartResponseDescriptor instead')
const OpsViewAsStartResponse$json = {
  '1': 'OpsViewAsStartResponse',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'expires_at', '3': 2, '4': 1, '5': 9, '10': 'expiresAt'},
  ],
};

/// Descriptor for `OpsViewAsStartResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsViewAsStartResponseDescriptor =
    $convert.base64Decode(
        'ChZPcHNWaWV3QXNTdGFydFJlc3BvbnNlEh0KCnNlc3Npb25faWQYASABKAlSCXNlc3Npb25JZB'
        'IdCgpleHBpcmVzX2F0GAIgASgJUglleHBpcmVzQXQ=');

@$core.Deprecated('Use opsViewAsPageRequestDescriptor instead')
const OpsViewAsPageRequest$json = {
  '1': 'OpsViewAsPageRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'page', '3': 2, '4': 1, '5': 9, '10': 'page'},
  ],
};

/// Descriptor for `OpsViewAsPageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsViewAsPageRequestDescriptor = $convert.base64Decode(
    'ChRPcHNWaWV3QXNQYWdlUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQSEgoEcGFnZR'
    'gCIAEoCVIEcGFnZQ==');

@$core.Deprecated('Use opsViewAsPageResponseDescriptor instead')
const OpsViewAsPageResponse$json = {
  '1': 'OpsViewAsPageResponse',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'page', '3': 2, '4': 1, '5': 9, '10': 'page'},
    {'1': 'expires_at', '3': 3, '4': 1, '5': 9, '10': 'expiresAt'},
  ],
};

/// Descriptor for `OpsViewAsPageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsViewAsPageResponseDescriptor = $convert.base64Decode(
    'ChVPcHNWaWV3QXNQYWdlUmVzcG9uc2USHQoKc2Vzc2lvbl9pZBgBIAEoCVIJc2Vzc2lvbklkEh'
    'IKBHBhZ2UYAiABKAlSBHBhZ2USHQoKZXhwaXJlc19hdBgDIAEoCVIJZXhwaXJlc0F0');

@$core.Deprecated('Use opsConfigKeysRequestDescriptor instead')
const OpsConfigKeysRequest$json = {
  '1': 'OpsConfigKeysRequest',
};

/// Descriptor for `OpsConfigKeysRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsConfigKeysRequestDescriptor =
    $convert.base64Decode('ChRPcHNDb25maWdLZXlzUmVxdWVzdA==');

@$core.Deprecated('Use opsConfigKeysResponseDescriptor instead')
const OpsConfigKeysResponse$json = {
  '1': 'OpsConfigKeysResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsConfigKeysResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsConfigKeysResponseDescriptor =
    $convert.base64Decode(
        'ChVPcHNDb25maWdLZXlzUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use opsConfigHistoryRequestDescriptor instead')
const OpsConfigHistoryRequest$json = {
  '1': 'OpsConfigHistoryRequest',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
  ],
};

/// Descriptor for `OpsConfigHistoryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsConfigHistoryRequestDescriptor =
    $convert.base64Decode(
        'ChdPcHNDb25maWdIaXN0b3J5UmVxdWVzdBIQCgNrZXkYASABKAlSA2tleQ==');

@$core.Deprecated('Use opsConfigHistoryResponseDescriptor instead')
const OpsConfigHistoryResponse$json = {
  '1': 'OpsConfigHistoryResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsConfigHistoryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsConfigHistoryResponseDescriptor =
    $convert.base64Decode(
        'ChhPcHNDb25maWdIaXN0b3J5UmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use opsSetConfigRequestDescriptor instead')
const OpsSetConfigRequest$json = {
  '1': 'OpsSetConfigRequest',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value_json', '3': 2, '4': 1, '5': 9, '10': 'valueJson'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'expected_version', '3': 4, '4': 1, '5': 5, '10': 'expectedVersion'},
  ],
};

/// Descriptor for `OpsSetConfigRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsSetConfigRequestDescriptor = $convert.base64Decode(
    'ChNPcHNTZXRDb25maWdSZXF1ZXN0EhAKA2tleRgBIAEoCVIDa2V5Eh0KCnZhbHVlX2pzb24YAi'
    'ABKAlSCXZhbHVlSnNvbhIWCgZyZWFzb24YAyABKAlSBnJlYXNvbhIpChBleHBlY3RlZF92ZXJz'
    'aW9uGAQgASgFUg9leHBlY3RlZFZlcnNpb24=');

@$core.Deprecated('Use opsSetConfigResponseDescriptor instead')
const OpsSetConfigResponse$json = {
  '1': 'OpsSetConfigResponse',
  '2': [
    {'1': 'version', '3': 1, '4': 1, '5': 5, '10': 'version'},
  ],
};

/// Descriptor for `OpsSetConfigResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsSetConfigResponseDescriptor =
    $convert.base64Decode(
        'ChRPcHNTZXRDb25maWdSZXNwb25zZRIYCgd2ZXJzaW9uGAEgASgFUgd2ZXJzaW9u');

@$core.Deprecated('Use configValuesRequestDescriptor instead')
const ConfigValuesRequest$json = {
  '1': 'ConfigValuesRequest',
  '2': [
    {'1': 'keys', '3': 1, '4': 3, '5': 9, '10': 'keys'},
  ],
};

/// Descriptor for `ConfigValuesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List configValuesRequestDescriptor = $convert
    .base64Decode('ChNDb25maWdWYWx1ZXNSZXF1ZXN0EhIKBGtleXMYASADKAlSBGtleXM=');

@$core.Deprecated('Use configValuesResponseDescriptor instead')
const ConfigValuesResponse$json = {
  '1': 'ConfigValuesResponse',
  '2': [
    {
      '1': 'values',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.trust.v1.ConfigValuesResponse.Value',
      '10': 'values'
    },
  ],
  '3': [ConfigValuesResponse_Value$json],
};

@$core.Deprecated('Use configValuesResponseDescriptor instead')
const ConfigValuesResponse_Value$json = {
  '1': 'Value',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'version', '3': 2, '4': 1, '5': 5, '10': 'version'},
    {'1': 'value_json', '3': 3, '4': 1, '5': 9, '10': 'valueJson'},
  ],
};

/// Descriptor for `ConfigValuesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List configValuesResponseDescriptor = $convert.base64Decode(
    'ChRDb25maWdWYWx1ZXNSZXNwb25zZRJFCgZ2YWx1ZXMYASADKAsyLS5za2lsaWVudC50cnVzdC'
    '52MS5Db25maWdWYWx1ZXNSZXNwb25zZS5WYWx1ZVIGdmFsdWVzGlIKBVZhbHVlEhAKA2tleRgB'
    'IAEoCVIDa2V5EhgKB3ZlcnNpb24YAiABKAVSB3ZlcnNpb24SHQoKdmFsdWVfanNvbhgDIAEoCV'
    'IJdmFsdWVKc29u');

@$core.Deprecated('Use submitFeedbackRequestDescriptor instead')
const SubmitFeedbackRequest$json = {
  '1': 'SubmitFeedbackRequest',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 9, '10': 'type'},
    {'1': 'body', '3': 2, '4': 1, '5': 9, '10': 'body'},
    {'1': 'screenshot_path', '3': 3, '4': 1, '5': 9, '10': 'screenshotPath'},
    {'1': 'page', '3': 4, '4': 1, '5': 9, '10': 'page'},
    {'1': 'device', '3': 5, '4': 1, '5': 9, '10': 'device'},
    {'1': 'app_version', '3': 6, '4': 1, '5': 9, '10': 'appVersion'},
  ],
};

/// Descriptor for `SubmitFeedbackRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List submitFeedbackRequestDescriptor = $convert.base64Decode(
    'ChVTdWJtaXRGZWVkYmFja1JlcXVlc3QSEgoEdHlwZRgBIAEoCVIEdHlwZRISCgRib2R5GAIgAS'
    'gJUgRib2R5EicKD3NjcmVlbnNob3RfcGF0aBgDIAEoCVIOc2NyZWVuc2hvdFBhdGgSEgoEcGFn'
    'ZRgEIAEoCVIEcGFnZRIWCgZkZXZpY2UYBSABKAlSBmRldmljZRIfCgthcHBfdmVyc2lvbhgGIA'
    'EoCVIKYXBwVmVyc2lvbg==');

@$core.Deprecated('Use submitFeedbackResponseDescriptor instead')
const SubmitFeedbackResponse$json = {
  '1': 'SubmitFeedbackResponse',
  '2': [
    {'1': 'feedback_id', '3': 1, '4': 1, '5': 9, '10': 'feedbackId'},
  ],
};

/// Descriptor for `SubmitFeedbackResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List submitFeedbackResponseDescriptor =
    $convert.base64Decode(
        'ChZTdWJtaXRGZWVkYmFja1Jlc3BvbnNlEh8KC2ZlZWRiYWNrX2lkGAEgASgJUgpmZWVkYmFja0'
        'lk');

@$core.Deprecated('Use myFeedbackRequestDescriptor instead')
const MyFeedbackRequest$json = {
  '1': 'MyFeedbackRequest',
};

/// Descriptor for `MyFeedbackRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myFeedbackRequestDescriptor =
    $convert.base64Decode('ChFNeUZlZWRiYWNrUmVxdWVzdA==');

@$core.Deprecated('Use myFeedbackResponseDescriptor instead')
const MyFeedbackResponse$json = {
  '1': 'MyFeedbackResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `MyFeedbackResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myFeedbackResponseDescriptor = $convert
    .base64Decode('ChJNeUZlZWRiYWNrUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use feedbackQueueRequestDescriptor instead')
const FeedbackQueueRequest$json = {
  '1': 'FeedbackQueueRequest',
  '2': [
    {'1': 'open', '3': 1, '4': 1, '5': 8, '10': 'open'},
  ],
};

/// Descriptor for `FeedbackQueueRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List feedbackQueueRequestDescriptor = $convert
    .base64Decode('ChRGZWVkYmFja1F1ZXVlUmVxdWVzdBISCgRvcGVuGAEgASgIUgRvcGVu');

@$core.Deprecated('Use feedbackQueueResponseDescriptor instead')
const FeedbackQueueResponse$json = {
  '1': 'FeedbackQueueResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `FeedbackQueueResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List feedbackQueueResponseDescriptor =
    $convert.base64Decode(
        'ChVGZWVkYmFja1F1ZXVlUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use feedbackCaseRequestDescriptor instead')
const FeedbackCaseRequest$json = {
  '1': 'FeedbackCaseRequest',
  '2': [
    {'1': 'feedback_id', '3': 1, '4': 1, '5': 9, '10': 'feedbackId'},
  ],
};

/// Descriptor for `FeedbackCaseRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List feedbackCaseRequestDescriptor = $convert.base64Decode(
    'ChNGZWVkYmFja0Nhc2VSZXF1ZXN0Eh8KC2ZlZWRiYWNrX2lkGAEgASgJUgpmZWVkYmFja0lk');

@$core.Deprecated('Use feedbackCaseResponseDescriptor instead')
const FeedbackCaseResponse$json = {
  '1': 'FeedbackCaseResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `FeedbackCaseResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List feedbackCaseResponseDescriptor = $convert
    .base64Decode('ChRGZWVkYmFja0Nhc2VSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use claimFeedbackRequestDescriptor instead')
const ClaimFeedbackRequest$json = {
  '1': 'ClaimFeedbackRequest',
  '2': [
    {'1': 'feedback_id', '3': 1, '4': 1, '5': 9, '10': 'feedbackId'},
    {'1': 'claim', '3': 2, '4': 1, '5': 8, '10': 'claim'},
  ],
};

/// Descriptor for `ClaimFeedbackRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List claimFeedbackRequestDescriptor = $convert.base64Decode(
    'ChRDbGFpbUZlZWRiYWNrUmVxdWVzdBIfCgtmZWVkYmFja19pZBgBIAEoCVIKZmVlZGJhY2tJZB'
    'IUCgVjbGFpbRgCIAEoCFIFY2xhaW0=');

@$core.Deprecated('Use claimFeedbackResponseDescriptor instead')
const ClaimFeedbackResponse$json = {
  '1': 'ClaimFeedbackResponse',
};

/// Descriptor for `ClaimFeedbackResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List claimFeedbackResponseDescriptor =
    $convert.base64Decode('ChVDbGFpbUZlZWRiYWNrUmVzcG9uc2U=');

@$core.Deprecated('Use respondFeedbackRequestDescriptor instead')
const RespondFeedbackRequest$json = {
  '1': 'RespondFeedbackRequest',
  '2': [
    {'1': 'feedback_id', '3': 1, '4': 1, '5': 9, '10': 'feedbackId'},
    {'1': 'status', '3': 2, '4': 1, '5': 9, '10': 'status'},
    {'1': 'reply', '3': 3, '4': 1, '5': 9, '10': 'reply'},
  ],
};

/// Descriptor for `RespondFeedbackRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List respondFeedbackRequestDescriptor =
    $convert.base64Decode(
        'ChZSZXNwb25kRmVlZGJhY2tSZXF1ZXN0Eh8KC2ZlZWRiYWNrX2lkGAEgASgJUgpmZWVkYmFja0'
        'lkEhYKBnN0YXR1cxgCIAEoCVIGc3RhdHVzEhQKBXJlcGx5GAMgASgJUgVyZXBseQ==');

@$core.Deprecated('Use respondFeedbackResponseDescriptor instead')
const RespondFeedbackResponse$json = {
  '1': 'RespondFeedbackResponse',
};

/// Descriptor for `RespondFeedbackResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List respondFeedbackResponseDescriptor =
    $convert.base64Decode('ChdSZXNwb25kRmVlZGJhY2tSZXNwb25zZQ==');

@$core.Deprecated('Use opsMetricsRequestDescriptor instead')
const OpsMetricsRequest$json = {
  '1': 'OpsMetricsRequest',
};

/// Descriptor for `OpsMetricsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsMetricsRequestDescriptor =
    $convert.base64Decode('ChFPcHNNZXRyaWNzUmVxdWVzdA==');

@$core.Deprecated('Use opsMetricsResponseDescriptor instead')
const OpsMetricsResponse$json = {
  '1': 'OpsMetricsResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsMetricsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsMetricsResponseDescriptor = $convert
    .base64Decode('ChJPcHNNZXRyaWNzUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use recordServiceSignalRequestDescriptor instead')
const RecordServiceSignalRequest$json = {
  '1': 'RecordServiceSignalRequest',
  '2': [
    {'1': 'kind', '3': 1, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'value', '3': 2, '4': 1, '5': 1, '10': 'value'},
  ],
};

/// Descriptor for `RecordServiceSignalRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordServiceSignalRequestDescriptor =
    $convert.base64Decode(
        'ChpSZWNvcmRTZXJ2aWNlU2lnbmFsUmVxdWVzdBISCgRraW5kGAEgASgJUgRraW5kEhQKBXZhbH'
        'VlGAIgASgBUgV2YWx1ZQ==');

@$core.Deprecated('Use recordServiceSignalResponseDescriptor instead')
const RecordServiceSignalResponse$json = {
  '1': 'RecordServiceSignalResponse',
};

/// Descriptor for `RecordServiceSignalResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordServiceSignalResponseDescriptor =
    $convert.base64Decode('ChtSZWNvcmRTZXJ2aWNlU2lnbmFsUmVzcG9uc2U=');

@$core.Deprecated('Use recordWebVitalsRequestDescriptor instead')
const RecordWebVitalsRequest$json = {
  '1': 'RecordWebVitalsRequest',
  '2': [
    {'1': 'route', '3': 1, '4': 1, '5': 9, '10': 'route'},
    {'1': 'metrics_json', '3': 2, '4': 1, '5': 9, '10': 'metricsJson'},
  ],
};

/// Descriptor for `RecordWebVitalsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordWebVitalsRequestDescriptor =
    $convert.base64Decode(
        'ChZSZWNvcmRXZWJWaXRhbHNSZXF1ZXN0EhQKBXJvdXRlGAEgASgJUgVyb3V0ZRIhCgxtZXRyaW'
        'NzX2pzb24YAiABKAlSC21ldHJpY3NKc29u');

@$core.Deprecated('Use recordWebVitalsResponseDescriptor instead')
const RecordWebVitalsResponse$json = {
  '1': 'RecordWebVitalsResponse',
};

/// Descriptor for `RecordWebVitalsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordWebVitalsResponseDescriptor =
    $convert.base64Decode('ChdSZWNvcmRXZWJWaXRhbHNSZXNwb25zZQ==');

@$core.Deprecated('Use recordEmailSignalRequestDescriptor instead')
const RecordEmailSignalRequest$json = {
  '1': 'RecordEmailSignalRequest',
  '2': [
    {'1': 'event_key', '3': 1, '4': 1, '5': 9, '10': 'eventKey'},
    {'1': 'kind', '3': 2, '4': 1, '5': 9, '10': 'kind'},
  ],
};

/// Descriptor for `RecordEmailSignalRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordEmailSignalRequestDescriptor =
    $convert.base64Decode(
        'ChhSZWNvcmRFbWFpbFNpZ25hbFJlcXVlc3QSGwoJZXZlbnRfa2V5GAEgASgJUghldmVudEtleR'
        'ISCgRraW5kGAIgASgJUgRraW5k');

@$core.Deprecated('Use recordEmailSignalResponseDescriptor instead')
const RecordEmailSignalResponse$json = {
  '1': 'RecordEmailSignalResponse',
};

/// Descriptor for `RecordEmailSignalResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordEmailSignalResponseDescriptor =
    $convert.base64Decode('ChlSZWNvcmRFbWFpbFNpZ25hbFJlc3BvbnNl');

@$core.Deprecated('Use openUniversityCaseRequestDescriptor instead')
const OpenUniversityCaseRequest$json = {
  '1': 'OpenUniversityCaseRequest',
  '2': [
    {'1': 'target_type', '3': 1, '4': 1, '5': 9, '10': 'targetType'},
    {'1': 'target_id', '3': 2, '4': 1, '5': 9, '10': 'targetId'},
    {'1': 'owner_id', '3': 3, '4': 1, '5': 9, '10': 'ownerId'},
    {'1': 'snapshot_json', '3': 4, '4': 1, '5': 9, '10': 'snapshotJson'},
    {'1': 'university_id', '3': 5, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'reason', '3': 6, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `OpenUniversityCaseRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List openUniversityCaseRequestDescriptor = $convert.base64Decode(
    'ChlPcGVuVW5pdmVyc2l0eUNhc2VSZXF1ZXN0Eh8KC3RhcmdldF90eXBlGAEgASgJUgp0YXJnZX'
    'RUeXBlEhsKCXRhcmdldF9pZBgCIAEoCVIIdGFyZ2V0SWQSGQoIb3duZXJfaWQYAyABKAlSB293'
    'bmVySWQSIwoNc25hcHNob3RfanNvbhgEIAEoCVIMc25hcHNob3RKc29uEiMKDXVuaXZlcnNpdH'
    'lfaWQYBSABKAlSDHVuaXZlcnNpdHlJZBIWCgZyZWFzb24YBiABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use openUniversityCaseResponseDescriptor instead')
const OpenUniversityCaseResponse$json = {
  '1': 'OpenUniversityCaseResponse',
  '2': [
    {'1': 'case_id', '3': 1, '4': 1, '5': 9, '10': 'caseId'},
  ],
};

/// Descriptor for `OpenUniversityCaseResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List openUniversityCaseResponseDescriptor =
    $convert.base64Decode(
        'ChpPcGVuVW5pdmVyc2l0eUNhc2VSZXNwb25zZRIXCgdjYXNlX2lkGAEgASgJUgZjYXNlSWQ=');

const $core.Map<$core.String, $core.dynamic> TrustServiceBase$json = {
  '1': 'TrustService',
  '2': [
    {
      '1': 'SubmitReport',
      '2': '.skilient.trust.v1.SubmitReportRequest',
      '3': '.skilient.trust.v1.SubmitReportResponse'
    },
    {
      '1': 'OpsQueue',
      '2': '.skilient.trust.v1.OpsQueueRequest',
      '3': '.skilient.trust.v1.OpsQueueResponse',
      '4': {'34': 1},
    },
    {
      '1': 'OpsCase',
      '2': '.skilient.trust.v1.OpsCaseRequest',
      '3': '.skilient.trust.v1.OpsCaseResponse'
    },
    {
      '1': 'OpsCaseOwner',
      '2': '.skilient.trust.v1.OpsCaseOwnerRequest',
      '3': '.skilient.trust.v1.OpsCaseOwnerResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ClaimCase',
      '2': '.skilient.trust.v1.ClaimCaseRequest',
      '3': '.skilient.trust.v1.ClaimCaseResponse'
    },
    {
      '1': 'ResolveCase',
      '2': '.skilient.trust.v1.ResolveCaseRequest',
      '3': '.skilient.trust.v1.ResolveCaseResponse'
    },
    {
      '1': 'MyModerationNotice',
      '2': '.skilient.trust.v1.MyModerationNoticeRequest',
      '3': '.skilient.trust.v1.MyModerationNoticeResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SanctionUser',
      '2': '.skilient.trust.v1.SanctionUserRequest',
      '3': '.skilient.trust.v1.SanctionUserResponse'
    },
    {
      '1': 'SanctionOrg',
      '2': '.skilient.trust.v1.SanctionOrgRequest',
      '3': '.skilient.trust.v1.SanctionOrgResponse'
    },
    {
      '1': 'LiftSanction',
      '2': '.skilient.trust.v1.LiftSanctionRequest',
      '3': '.skilient.trust.v1.LiftSanctionResponse'
    },
    {
      '1': 'OpsSanctions',
      '2': '.skilient.trust.v1.OpsSanctionsRequest',
      '3': '.skilient.trust.v1.OpsSanctionsResponse'
    },
    {
      '1': 'OpsFindAccount',
      '2': '.skilient.trust.v1.OpsFindAccountRequest',
      '3': '.skilient.trust.v1.OpsFindAccountResponse'
    },
    {
      '1': 'MyRestriction',
      '2': '.skilient.trust.v1.MyRestrictionRequest',
      '3': '.skilient.trust.v1.MyRestrictionResponse',
      '4': {'34': 1},
    },
    {
      '1': 'MyAppealable',
      '2': '.skilient.trust.v1.MyAppealableRequest',
      '3': '.skilient.trust.v1.MyAppealableResponse'
    },
    {
      '1': 'MyAppeals',
      '2': '.skilient.trust.v1.MyAppealsRequest',
      '3': '.skilient.trust.v1.MyAppealsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SubmitAppeal',
      '2': '.skilient.trust.v1.SubmitAppealRequest',
      '3': '.skilient.trust.v1.SubmitAppealResponse'
    },
    {
      '1': 'OpsFileAppeal',
      '2': '.skilient.trust.v1.OpsFileAppealRequest',
      '3': '.skilient.trust.v1.OpsFileAppealResponse'
    },
    {
      '1': 'OpsAppeals',
      '2': '.skilient.trust.v1.OpsAppealsRequest',
      '3': '.skilient.trust.v1.OpsAppealsResponse'
    },
    {
      '1': 'OpsAppealCase',
      '2': '.skilient.trust.v1.OpsAppealCaseRequest',
      '3': '.skilient.trust.v1.OpsAppealCaseResponse'
    },
    {
      '1': 'ClaimAppeal',
      '2': '.skilient.trust.v1.ClaimAppealRequest',
      '3': '.skilient.trust.v1.ClaimAppealResponse'
    },
    {
      '1': 'DecideAppeal',
      '2': '.skilient.trust.v1.DecideAppealRequest',
      '3': '.skilient.trust.v1.DecideAppealResponse'
    },
    {
      '1': 'OpsAuditSearch',
      '2': '.skilient.trust.v1.OpsAuditSearchRequest',
      '3': '.skilient.trust.v1.OpsAuditSearchResponse'
    },
    {
      '1': 'OpsAuditFilters',
      '2': '.skilient.trust.v1.OpsAuditFiltersRequest',
      '3': '.skilient.trust.v1.OpsAuditFiltersResponse'
    },
    {
      '1': 'OpsAuditExport',
      '2': '.skilient.trust.v1.OpsAuditExportRequest',
      '3': '.skilient.trust.v1.OpsAuditExportResponse'
    },
    {
      '1': 'OpsInbox',
      '2': '.skilient.trust.v1.OpsInboxRequest',
      '3': '.skilient.trust.v1.OpsInboxResponse'
    },
    {
      '1': 'OpsUserSearch',
      '2': '.skilient.trust.v1.OpsUserSearchRequest',
      '3': '.skilient.trust.v1.OpsUserSearchResponse'
    },
    {
      '1': 'OpsUserRecord',
      '2': '.skilient.trust.v1.OpsUserRecordRequest',
      '3': '.skilient.trust.v1.OpsUserRecordResponse'
    },
    {
      '1': 'OpsViewAsStart',
      '2': '.skilient.trust.v1.OpsViewAsStartRequest',
      '3': '.skilient.trust.v1.OpsViewAsStartResponse'
    },
    {
      '1': 'OpsViewAsPage',
      '2': '.skilient.trust.v1.OpsViewAsPageRequest',
      '3': '.skilient.trust.v1.OpsViewAsPageResponse'
    },
    {
      '1': 'OpsConfigKeys',
      '2': '.skilient.trust.v1.OpsConfigKeysRequest',
      '3': '.skilient.trust.v1.OpsConfigKeysResponse'
    },
    {
      '1': 'OpsConfigHistory',
      '2': '.skilient.trust.v1.OpsConfigHistoryRequest',
      '3': '.skilient.trust.v1.OpsConfigHistoryResponse'
    },
    {
      '1': 'OpsSetConfig',
      '2': '.skilient.trust.v1.OpsSetConfigRequest',
      '3': '.skilient.trust.v1.OpsSetConfigResponse'
    },
    {
      '1': 'ConfigValues',
      '2': '.skilient.trust.v1.ConfigValuesRequest',
      '3': '.skilient.trust.v1.ConfigValuesResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SubmitFeedback',
      '2': '.skilient.trust.v1.SubmitFeedbackRequest',
      '3': '.skilient.trust.v1.SubmitFeedbackResponse'
    },
    {
      '1': 'MyFeedback',
      '2': '.skilient.trust.v1.MyFeedbackRequest',
      '3': '.skilient.trust.v1.MyFeedbackResponse',
      '4': {'34': 1},
    },
    {
      '1': 'FeedbackQueue',
      '2': '.skilient.trust.v1.FeedbackQueueRequest',
      '3': '.skilient.trust.v1.FeedbackQueueResponse'
    },
    {
      '1': 'FeedbackCase',
      '2': '.skilient.trust.v1.FeedbackCaseRequest',
      '3': '.skilient.trust.v1.FeedbackCaseResponse'
    },
    {
      '1': 'ClaimFeedback',
      '2': '.skilient.trust.v1.ClaimFeedbackRequest',
      '3': '.skilient.trust.v1.ClaimFeedbackResponse'
    },
    {
      '1': 'RespondFeedback',
      '2': '.skilient.trust.v1.RespondFeedbackRequest',
      '3': '.skilient.trust.v1.RespondFeedbackResponse'
    },
    {
      '1': 'OpsMetrics',
      '2': '.skilient.trust.v1.OpsMetricsRequest',
      '3': '.skilient.trust.v1.OpsMetricsResponse'
    },
    {
      '1': 'RecordServiceSignal',
      '2': '.skilient.trust.v1.RecordServiceSignalRequest',
      '3': '.skilient.trust.v1.RecordServiceSignalResponse'
    },
    {
      '1': 'RecordWebVitals',
      '2': '.skilient.trust.v1.RecordWebVitalsRequest',
      '3': '.skilient.trust.v1.RecordWebVitalsResponse'
    },
    {
      '1': 'RecordEmailSignal',
      '2': '.skilient.trust.v1.RecordEmailSignalRequest',
      '3': '.skilient.trust.v1.RecordEmailSignalResponse'
    },
    {
      '1': 'NoticeFacts',
      '2': '.skilient.trust.v1.NoticeFactsRequest',
      '3': '.skilient.trust.v1.NoticeFactsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'OpenUniversityCase',
      '2': '.skilient.trust.v1.OpenUniversityCaseRequest',
      '3': '.skilient.trust.v1.OpenUniversityCaseResponse'
    },
  ],
};

@$core.Deprecated('Use trustServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    TrustServiceBase$messageJson = {
  '.skilient.trust.v1.SubmitReportRequest': SubmitReportRequest$json,
  '.skilient.trust.v1.SubmitReportResponse': SubmitReportResponse$json,
  '.skilient.trust.v1.OpsQueueRequest': OpsQueueRequest$json,
  '.skilient.trust.v1.OpsQueueResponse': OpsQueueResponse$json,
  '.skilient.trust.v1.OpsCaseRequest': OpsCaseRequest$json,
  '.skilient.trust.v1.OpsCaseResponse': OpsCaseResponse$json,
  '.skilient.trust.v1.OpsCaseOwnerRequest': OpsCaseOwnerRequest$json,
  '.skilient.trust.v1.OpsCaseOwnerResponse': OpsCaseOwnerResponse$json,
  '.skilient.trust.v1.ClaimCaseRequest': ClaimCaseRequest$json,
  '.skilient.trust.v1.ClaimCaseResponse': ClaimCaseResponse$json,
  '.skilient.trust.v1.ResolveCaseRequest': ResolveCaseRequest$json,
  '.skilient.trust.v1.ResolveCaseResponse': ResolveCaseResponse$json,
  '.skilient.trust.v1.MyModerationNoticeRequest':
      MyModerationNoticeRequest$json,
  '.skilient.trust.v1.MyModerationNoticeResponse':
      MyModerationNoticeResponse$json,
  '.skilient.trust.v1.SanctionUserRequest': SanctionUserRequest$json,
  '.skilient.trust.v1.SanctionUserResponse': SanctionUserResponse$json,
  '.skilient.trust.v1.SanctionOrgRequest': SanctionOrgRequest$json,
  '.skilient.trust.v1.SanctionOrgResponse': SanctionOrgResponse$json,
  '.skilient.trust.v1.LiftSanctionRequest': LiftSanctionRequest$json,
  '.skilient.trust.v1.LiftSanctionResponse': LiftSanctionResponse$json,
  '.skilient.trust.v1.OpsSanctionsRequest': OpsSanctionsRequest$json,
  '.skilient.trust.v1.OpsSanctionsResponse': OpsSanctionsResponse$json,
  '.skilient.trust.v1.OpsFindAccountRequest': OpsFindAccountRequest$json,
  '.skilient.trust.v1.OpsFindAccountResponse': OpsFindAccountResponse$json,
  '.skilient.trust.v1.MyRestrictionRequest': MyRestrictionRequest$json,
  '.skilient.trust.v1.MyRestrictionResponse': MyRestrictionResponse$json,
  '.skilient.trust.v1.MyAppealableRequest': MyAppealableRequest$json,
  '.skilient.trust.v1.MyAppealableResponse': MyAppealableResponse$json,
  '.skilient.trust.v1.MyAppealsRequest': MyAppealsRequest$json,
  '.skilient.trust.v1.MyAppealsResponse': MyAppealsResponse$json,
  '.skilient.trust.v1.SubmitAppealRequest': SubmitAppealRequest$json,
  '.skilient.trust.v1.SubmitAppealResponse': SubmitAppealResponse$json,
  '.skilient.trust.v1.OpsFileAppealRequest': OpsFileAppealRequest$json,
  '.skilient.trust.v1.OpsFileAppealResponse': OpsFileAppealResponse$json,
  '.skilient.trust.v1.OpsAppealsRequest': OpsAppealsRequest$json,
  '.skilient.trust.v1.OpsAppealsResponse': OpsAppealsResponse$json,
  '.skilient.trust.v1.OpsAppealCaseRequest': OpsAppealCaseRequest$json,
  '.skilient.trust.v1.OpsAppealCaseResponse': OpsAppealCaseResponse$json,
  '.skilient.trust.v1.ClaimAppealRequest': ClaimAppealRequest$json,
  '.skilient.trust.v1.ClaimAppealResponse': ClaimAppealResponse$json,
  '.skilient.trust.v1.DecideAppealRequest': DecideAppealRequest$json,
  '.skilient.trust.v1.DecideAppealResponse': DecideAppealResponse$json,
  '.skilient.trust.v1.OpsAuditSearchRequest': OpsAuditSearchRequest$json,
  '.skilient.trust.v1.OpsAuditSearchResponse': OpsAuditSearchResponse$json,
  '.skilient.trust.v1.OpsAuditFiltersRequest': OpsAuditFiltersRequest$json,
  '.skilient.trust.v1.OpsAuditFiltersResponse': OpsAuditFiltersResponse$json,
  '.skilient.trust.v1.OpsAuditExportRequest': OpsAuditExportRequest$json,
  '.skilient.trust.v1.OpsAuditExportResponse': OpsAuditExportResponse$json,
  '.skilient.trust.v1.OpsInboxRequest': OpsInboxRequest$json,
  '.skilient.trust.v1.OpsInboxResponse': OpsInboxResponse$json,
  '.skilient.trust.v1.OpsUserSearchRequest': OpsUserSearchRequest$json,
  '.skilient.trust.v1.OpsUserSearchResponse': OpsUserSearchResponse$json,
  '.skilient.trust.v1.OpsUserRecordRequest': OpsUserRecordRequest$json,
  '.skilient.trust.v1.OpsUserRecordResponse': OpsUserRecordResponse$json,
  '.skilient.trust.v1.OpsViewAsStartRequest': OpsViewAsStartRequest$json,
  '.skilient.trust.v1.OpsViewAsStartResponse': OpsViewAsStartResponse$json,
  '.skilient.trust.v1.OpsViewAsPageRequest': OpsViewAsPageRequest$json,
  '.skilient.trust.v1.OpsViewAsPageResponse': OpsViewAsPageResponse$json,
  '.skilient.trust.v1.OpsConfigKeysRequest': OpsConfigKeysRequest$json,
  '.skilient.trust.v1.OpsConfigKeysResponse': OpsConfigKeysResponse$json,
  '.skilient.trust.v1.OpsConfigHistoryRequest': OpsConfigHistoryRequest$json,
  '.skilient.trust.v1.OpsConfigHistoryResponse': OpsConfigHistoryResponse$json,
  '.skilient.trust.v1.OpsSetConfigRequest': OpsSetConfigRequest$json,
  '.skilient.trust.v1.OpsSetConfigResponse': OpsSetConfigResponse$json,
  '.skilient.trust.v1.ConfigValuesRequest': ConfigValuesRequest$json,
  '.skilient.trust.v1.ConfigValuesResponse': ConfigValuesResponse$json,
  '.skilient.trust.v1.ConfigValuesResponse.Value':
      ConfigValuesResponse_Value$json,
  '.skilient.trust.v1.SubmitFeedbackRequest': SubmitFeedbackRequest$json,
  '.skilient.trust.v1.SubmitFeedbackResponse': SubmitFeedbackResponse$json,
  '.skilient.trust.v1.MyFeedbackRequest': MyFeedbackRequest$json,
  '.skilient.trust.v1.MyFeedbackResponse': MyFeedbackResponse$json,
  '.skilient.trust.v1.FeedbackQueueRequest': FeedbackQueueRequest$json,
  '.skilient.trust.v1.FeedbackQueueResponse': FeedbackQueueResponse$json,
  '.skilient.trust.v1.FeedbackCaseRequest': FeedbackCaseRequest$json,
  '.skilient.trust.v1.FeedbackCaseResponse': FeedbackCaseResponse$json,
  '.skilient.trust.v1.ClaimFeedbackRequest': ClaimFeedbackRequest$json,
  '.skilient.trust.v1.ClaimFeedbackResponse': ClaimFeedbackResponse$json,
  '.skilient.trust.v1.RespondFeedbackRequest': RespondFeedbackRequest$json,
  '.skilient.trust.v1.RespondFeedbackResponse': RespondFeedbackResponse$json,
  '.skilient.trust.v1.OpsMetricsRequest': OpsMetricsRequest$json,
  '.skilient.trust.v1.OpsMetricsResponse': OpsMetricsResponse$json,
  '.skilient.trust.v1.RecordServiceSignalRequest':
      RecordServiceSignalRequest$json,
  '.skilient.trust.v1.RecordServiceSignalResponse':
      RecordServiceSignalResponse$json,
  '.skilient.trust.v1.RecordWebVitalsRequest': RecordWebVitalsRequest$json,
  '.skilient.trust.v1.RecordWebVitalsResponse': RecordWebVitalsResponse$json,
  '.skilient.trust.v1.RecordEmailSignalRequest': RecordEmailSignalRequest$json,
  '.skilient.trust.v1.RecordEmailSignalResponse':
      RecordEmailSignalResponse$json,
  '.skilient.trust.v1.NoticeFactsRequest': NoticeFactsRequest$json,
  '.skilient.trust.v1.NoticeFactsResponse': NoticeFactsResponse$json,
  '.skilient.trust.v1.NoticeFactsResponse.Case': NoticeFactsResponse_Case$json,
  '.skilient.trust.v1.NoticeFactsResponse.View': NoticeFactsResponse_View$json,
  '.skilient.trust.v1.OpenUniversityCaseRequest':
      OpenUniversityCaseRequest$json,
  '.skilient.trust.v1.OpenUniversityCaseResponse':
      OpenUniversityCaseResponse$json,
};

/// Descriptor for `TrustService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List trustServiceDescriptor = $convert.base64Decode(
    'CgxUcnVzdFNlcnZpY2USXwoMU3VibWl0UmVwb3J0EiYuc2tpbGllbnQudHJ1c3QudjEuU3VibW'
    'l0UmVwb3J0UmVxdWVzdBonLnNraWxpZW50LnRydXN0LnYxLlN1Ym1pdFJlcG9ydFJlc3BvbnNl'
    'ElgKCE9wc1F1ZXVlEiIuc2tpbGllbnQudHJ1c3QudjEuT3BzUXVldWVSZXF1ZXN0GiMuc2tpbG'
    'llbnQudHJ1c3QudjEuT3BzUXVldWVSZXNwb25zZSIDkAIBElAKB09wc0Nhc2USIS5za2lsaWVu'
    'dC50cnVzdC52MS5PcHNDYXNlUmVxdWVzdBoiLnNraWxpZW50LnRydXN0LnYxLk9wc0Nhc2VSZX'
    'Nwb25zZRJkCgxPcHNDYXNlT3duZXISJi5za2lsaWVudC50cnVzdC52MS5PcHNDYXNlT3duZXJS'
    'ZXF1ZXN0Gicuc2tpbGllbnQudHJ1c3QudjEuT3BzQ2FzZU93bmVyUmVzcG9uc2UiA5ACARJWCg'
    'lDbGFpbUNhc2USIy5za2lsaWVudC50cnVzdC52MS5DbGFpbUNhc2VSZXF1ZXN0GiQuc2tpbGll'
    'bnQudHJ1c3QudjEuQ2xhaW1DYXNlUmVzcG9uc2USXAoLUmVzb2x2ZUNhc2USJS5za2lsaWVudC'
    '50cnVzdC52MS5SZXNvbHZlQ2FzZVJlcXVlc3QaJi5za2lsaWVudC50cnVzdC52MS5SZXNvbHZl'
    'Q2FzZVJlc3BvbnNlEnYKEk15TW9kZXJhdGlvbk5vdGljZRIsLnNraWxpZW50LnRydXN0LnYxLk'
    '15TW9kZXJhdGlvbk5vdGljZVJlcXVlc3QaLS5za2lsaWVudC50cnVzdC52MS5NeU1vZGVyYXRp'
    'b25Ob3RpY2VSZXNwb25zZSIDkAIBEl8KDFNhbmN0aW9uVXNlchImLnNraWxpZW50LnRydXN0Ln'
    'YxLlNhbmN0aW9uVXNlclJlcXVlc3QaJy5za2lsaWVudC50cnVzdC52MS5TYW5jdGlvblVzZXJS'
    'ZXNwb25zZRJcCgtTYW5jdGlvbk9yZxIlLnNraWxpZW50LnRydXN0LnYxLlNhbmN0aW9uT3JnUm'
    'VxdWVzdBomLnNraWxpZW50LnRydXN0LnYxLlNhbmN0aW9uT3JnUmVzcG9uc2USXwoMTGlmdFNh'
    'bmN0aW9uEiYuc2tpbGllbnQudHJ1c3QudjEuTGlmdFNhbmN0aW9uUmVxdWVzdBonLnNraWxpZW'
    '50LnRydXN0LnYxLkxpZnRTYW5jdGlvblJlc3BvbnNlEl8KDE9wc1NhbmN0aW9ucxImLnNraWxp'
    'ZW50LnRydXN0LnYxLk9wc1NhbmN0aW9uc1JlcXVlc3QaJy5za2lsaWVudC50cnVzdC52MS5PcH'
    'NTYW5jdGlvbnNSZXNwb25zZRJlCg5PcHNGaW5kQWNjb3VudBIoLnNraWxpZW50LnRydXN0LnYx'
    'Lk9wc0ZpbmRBY2NvdW50UmVxdWVzdBopLnNraWxpZW50LnRydXN0LnYxLk9wc0ZpbmRBY2NvdW'
    '50UmVzcG9uc2USZwoNTXlSZXN0cmljdGlvbhInLnNraWxpZW50LnRydXN0LnYxLk15UmVzdHJp'
    'Y3Rpb25SZXF1ZXN0Giguc2tpbGllbnQudHJ1c3QudjEuTXlSZXN0cmljdGlvblJlc3BvbnNlIg'
    'OQAgESXwoMTXlBcHBlYWxhYmxlEiYuc2tpbGllbnQudHJ1c3QudjEuTXlBcHBlYWxhYmxlUmVx'
    'dWVzdBonLnNraWxpZW50LnRydXN0LnYxLk15QXBwZWFsYWJsZVJlc3BvbnNlElsKCU15QXBwZW'
    'FscxIjLnNraWxpZW50LnRydXN0LnYxLk15QXBwZWFsc1JlcXVlc3QaJC5za2lsaWVudC50cnVz'
    'dC52MS5NeUFwcGVhbHNSZXNwb25zZSIDkAIBEl8KDFN1Ym1pdEFwcGVhbBImLnNraWxpZW50Ln'
    'RydXN0LnYxLlN1Ym1pdEFwcGVhbFJlcXVlc3QaJy5za2lsaWVudC50cnVzdC52MS5TdWJtaXRB'
    'cHBlYWxSZXNwb25zZRJiCg1PcHNGaWxlQXBwZWFsEicuc2tpbGllbnQudHJ1c3QudjEuT3BzRm'
    'lsZUFwcGVhbFJlcXVlc3QaKC5za2lsaWVudC50cnVzdC52MS5PcHNGaWxlQXBwZWFsUmVzcG9u'
    'c2USWQoKT3BzQXBwZWFscxIkLnNraWxpZW50LnRydXN0LnYxLk9wc0FwcGVhbHNSZXF1ZXN0Gi'
    'Uuc2tpbGllbnQudHJ1c3QudjEuT3BzQXBwZWFsc1Jlc3BvbnNlEmIKDU9wc0FwcGVhbENhc2US'
    'Jy5za2lsaWVudC50cnVzdC52MS5PcHNBcHBlYWxDYXNlUmVxdWVzdBooLnNraWxpZW50LnRydX'
    'N0LnYxLk9wc0FwcGVhbENhc2VSZXNwb25zZRJcCgtDbGFpbUFwcGVhbBIlLnNraWxpZW50LnRy'
    'dXN0LnYxLkNsYWltQXBwZWFsUmVxdWVzdBomLnNraWxpZW50LnRydXN0LnYxLkNsYWltQXBwZW'
    'FsUmVzcG9uc2USXwoMRGVjaWRlQXBwZWFsEiYuc2tpbGllbnQudHJ1c3QudjEuRGVjaWRlQXBw'
    'ZWFsUmVxdWVzdBonLnNraWxpZW50LnRydXN0LnYxLkRlY2lkZUFwcGVhbFJlc3BvbnNlEmUKDk'
    '9wc0F1ZGl0U2VhcmNoEiguc2tpbGllbnQudHJ1c3QudjEuT3BzQXVkaXRTZWFyY2hSZXF1ZXN0'
    'Gikuc2tpbGllbnQudHJ1c3QudjEuT3BzQXVkaXRTZWFyY2hSZXNwb25zZRJoCg9PcHNBdWRpdE'
    'ZpbHRlcnMSKS5za2lsaWVudC50cnVzdC52MS5PcHNBdWRpdEZpbHRlcnNSZXF1ZXN0Giouc2tp'
    'bGllbnQudHJ1c3QudjEuT3BzQXVkaXRGaWx0ZXJzUmVzcG9uc2USZQoOT3BzQXVkaXRFeHBvcn'
    'QSKC5za2lsaWVudC50cnVzdC52MS5PcHNBdWRpdEV4cG9ydFJlcXVlc3QaKS5za2lsaWVudC50'
    'cnVzdC52MS5PcHNBdWRpdEV4cG9ydFJlc3BvbnNlElMKCE9wc0luYm94EiIuc2tpbGllbnQudH'
    'J1c3QudjEuT3BzSW5ib3hSZXF1ZXN0GiMuc2tpbGllbnQudHJ1c3QudjEuT3BzSW5ib3hSZXNw'
    'b25zZRJiCg1PcHNVc2VyU2VhcmNoEicuc2tpbGllbnQudHJ1c3QudjEuT3BzVXNlclNlYXJjaF'
    'JlcXVlc3QaKC5za2lsaWVudC50cnVzdC52MS5PcHNVc2VyU2VhcmNoUmVzcG9uc2USYgoNT3Bz'
    'VXNlclJlY29yZBInLnNraWxpZW50LnRydXN0LnYxLk9wc1VzZXJSZWNvcmRSZXF1ZXN0Giguc2'
    'tpbGllbnQudHJ1c3QudjEuT3BzVXNlclJlY29yZFJlc3BvbnNlEmUKDk9wc1ZpZXdBc1N0YXJ0'
    'Eiguc2tpbGllbnQudHJ1c3QudjEuT3BzVmlld0FzU3RhcnRSZXF1ZXN0Gikuc2tpbGllbnQudH'
    'J1c3QudjEuT3BzVmlld0FzU3RhcnRSZXNwb25zZRJiCg1PcHNWaWV3QXNQYWdlEicuc2tpbGll'
    'bnQudHJ1c3QudjEuT3BzVmlld0FzUGFnZVJlcXVlc3QaKC5za2lsaWVudC50cnVzdC52MS5PcH'
    'NWaWV3QXNQYWdlUmVzcG9uc2USYgoNT3BzQ29uZmlnS2V5cxInLnNraWxpZW50LnRydXN0LnYx'
    'Lk9wc0NvbmZpZ0tleXNSZXF1ZXN0Giguc2tpbGllbnQudHJ1c3QudjEuT3BzQ29uZmlnS2V5c1'
    'Jlc3BvbnNlEmsKEE9wc0NvbmZpZ0hpc3RvcnkSKi5za2lsaWVudC50cnVzdC52MS5PcHNDb25m'
    'aWdIaXN0b3J5UmVxdWVzdBorLnNraWxpZW50LnRydXN0LnYxLk9wc0NvbmZpZ0hpc3RvcnlSZX'
    'Nwb25zZRJfCgxPcHNTZXRDb25maWcSJi5za2lsaWVudC50cnVzdC52MS5PcHNTZXRDb25maWdS'
    'ZXF1ZXN0Gicuc2tpbGllbnQudHJ1c3QudjEuT3BzU2V0Q29uZmlnUmVzcG9uc2USZAoMQ29uZm'
    'lnVmFsdWVzEiYuc2tpbGllbnQudHJ1c3QudjEuQ29uZmlnVmFsdWVzUmVxdWVzdBonLnNraWxp'
    'ZW50LnRydXN0LnYxLkNvbmZpZ1ZhbHVlc1Jlc3BvbnNlIgOQAgESZQoOU3VibWl0RmVlZGJhY2'
    'sSKC5za2lsaWVudC50cnVzdC52MS5TdWJtaXRGZWVkYmFja1JlcXVlc3QaKS5za2lsaWVudC50'
    'cnVzdC52MS5TdWJtaXRGZWVkYmFja1Jlc3BvbnNlEl4KCk15RmVlZGJhY2sSJC5za2lsaWVudC'
    '50cnVzdC52MS5NeUZlZWRiYWNrUmVxdWVzdBolLnNraWxpZW50LnRydXN0LnYxLk15RmVlZGJh'
    'Y2tSZXNwb25zZSIDkAIBEmIKDUZlZWRiYWNrUXVldWUSJy5za2lsaWVudC50cnVzdC52MS5GZW'
    'VkYmFja1F1ZXVlUmVxdWVzdBooLnNraWxpZW50LnRydXN0LnYxLkZlZWRiYWNrUXVldWVSZXNw'
    'b25zZRJfCgxGZWVkYmFja0Nhc2USJi5za2lsaWVudC50cnVzdC52MS5GZWVkYmFja0Nhc2VSZX'
    'F1ZXN0Gicuc2tpbGllbnQudHJ1c3QudjEuRmVlZGJhY2tDYXNlUmVzcG9uc2USYgoNQ2xhaW1G'
    'ZWVkYmFjaxInLnNraWxpZW50LnRydXN0LnYxLkNsYWltRmVlZGJhY2tSZXF1ZXN0Giguc2tpbG'
    'llbnQudHJ1c3QudjEuQ2xhaW1GZWVkYmFja1Jlc3BvbnNlEmgKD1Jlc3BvbmRGZWVkYmFjaxIp'
    'LnNraWxpZW50LnRydXN0LnYxLlJlc3BvbmRGZWVkYmFja1JlcXVlc3QaKi5za2lsaWVudC50cn'
    'VzdC52MS5SZXNwb25kRmVlZGJhY2tSZXNwb25zZRJZCgpPcHNNZXRyaWNzEiQuc2tpbGllbnQu'
    'dHJ1c3QudjEuT3BzTWV0cmljc1JlcXVlc3QaJS5za2lsaWVudC50cnVzdC52MS5PcHNNZXRyaW'
    'NzUmVzcG9uc2USdAoTUmVjb3JkU2VydmljZVNpZ25hbBItLnNraWxpZW50LnRydXN0LnYxLlJl'
    'Y29yZFNlcnZpY2VTaWduYWxSZXF1ZXN0Gi4uc2tpbGllbnQudHJ1c3QudjEuUmVjb3JkU2Vydm'
    'ljZVNpZ25hbFJlc3BvbnNlEmgKD1JlY29yZFdlYlZpdGFscxIpLnNraWxpZW50LnRydXN0LnYx'
    'LlJlY29yZFdlYlZpdGFsc1JlcXVlc3QaKi5za2lsaWVudC50cnVzdC52MS5SZWNvcmRXZWJWaX'
    'RhbHNSZXNwb25zZRJuChFSZWNvcmRFbWFpbFNpZ25hbBIrLnNraWxpZW50LnRydXN0LnYxLlJl'
    'Y29yZEVtYWlsU2lnbmFsUmVxdWVzdBosLnNraWxpZW50LnRydXN0LnYxLlJlY29yZEVtYWlsU2'
    'lnbmFsUmVzcG9uc2USYQoLTm90aWNlRmFjdHMSJS5za2lsaWVudC50cnVzdC52MS5Ob3RpY2VG'
    'YWN0c1JlcXVlc3QaJi5za2lsaWVudC50cnVzdC52MS5Ob3RpY2VGYWN0c1Jlc3BvbnNlIgOQAg'
    'EScQoST3BlblVuaXZlcnNpdHlDYXNlEiwuc2tpbGllbnQudHJ1c3QudjEuT3BlblVuaXZlcnNp'
    'dHlDYXNlUmVxdWVzdBotLnNraWxpZW50LnRydXN0LnYxLk9wZW5Vbml2ZXJzaXR5Q2FzZVJlc3'
    'BvbnNl');
