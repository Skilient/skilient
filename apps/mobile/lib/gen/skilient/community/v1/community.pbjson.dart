// This is a generated file - do not edit.
//
// Generated from skilient/community/v1/community.proto.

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

@$core.Deprecated('Use societyNameCheckRequestDescriptor instead')
const SocietyNameCheckRequest$json = {
  '1': 'SocietyNameCheckRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `SocietyNameCheckRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyNameCheckRequestDescriptor =
    $convert.base64Decode(
        'ChdTb2NpZXR5TmFtZUNoZWNrUmVxdWVzdBISCgRuYW1lGAEgASgJUgRuYW1l');

@$core.Deprecated('Use societyNameCheckResponseDescriptor instead')
const SocietyNameCheckResponse$json = {
  '1': 'SocietyNameCheckResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `SocietyNameCheckResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyNameCheckResponseDescriptor =
    $convert.base64Decode(
        'ChhTb2NpZXR5TmFtZUNoZWNrUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use requestSocietyRequestDescriptor instead')
const RequestSocietyRequest$json = {
  '1': 'RequestSocietyRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'category', '3': 2, '4': 1, '5': 9, '10': 'category'},
    {'1': 'about', '3': 3, '4': 1, '5': 9, '10': 'about'},
    {'1': 'proof_path', '3': 4, '4': 1, '5': 9, '10': 'proofPath'},
    {'1': 'proof_url', '3': 5, '4': 1, '5': 9, '10': 'proofUrl'},
    {'1': 'office_bearer', '3': 6, '4': 1, '5': 8, '10': 'officeBearer'},
  ],
};

/// Descriptor for `RequestSocietyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestSocietyRequestDescriptor = $convert.base64Decode(
    'ChVSZXF1ZXN0U29jaWV0eVJlcXVlc3QSEgoEbmFtZRgBIAEoCVIEbmFtZRIaCghjYXRlZ29yeR'
    'gCIAEoCVIIY2F0ZWdvcnkSFAoFYWJvdXQYAyABKAlSBWFib3V0Eh0KCnByb29mX3BhdGgYBCAB'
    'KAlSCXByb29mUGF0aBIbCglwcm9vZl91cmwYBSABKAlSCHByb29mVXJsEiMKDW9mZmljZV9iZW'
    'FyZXIYBiABKAhSDG9mZmljZUJlYXJlcg==');

@$core.Deprecated('Use requestSocietyResponseDescriptor instead')
const RequestSocietyResponse$json = {
  '1': 'RequestSocietyResponse',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
  ],
};

/// Descriptor for `RequestSocietyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestSocietyResponseDescriptor =
    $convert.base64Decode(
        'ChZSZXF1ZXN0U29jaWV0eVJlc3BvbnNlEh0KCnNvY2lldHlfaWQYASABKAlSCXNvY2lldHlJZA'
        '==');

@$core.Deprecated('Use resubmitSocietyRequestDescriptor instead')
const ResubmitSocietyRequest$json = {
  '1': 'ResubmitSocietyRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'about', '3': 2, '4': 1, '5': 9, '10': 'about'},
    {'1': 'category', '3': 3, '4': 1, '5': 9, '10': 'category'},
    {'1': 'proof_path', '3': 4, '4': 1, '5': 9, '10': 'proofPath'},
    {'1': 'proof_url', '3': 5, '4': 1, '5': 9, '10': 'proofUrl'},
  ],
};

/// Descriptor for `ResubmitSocietyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resubmitSocietyRequestDescriptor = $convert.base64Decode(
    'ChZSZXN1Ym1pdFNvY2lldHlSZXF1ZXN0Eh0KCnNvY2lldHlfaWQYASABKAlSCXNvY2lldHlJZB'
    'IUCgVhYm91dBgCIAEoCVIFYWJvdXQSGgoIY2F0ZWdvcnkYAyABKAlSCGNhdGVnb3J5Eh0KCnBy'
    'b29mX3BhdGgYBCABKAlSCXByb29mUGF0aBIbCglwcm9vZl91cmwYBSABKAlSCHByb29mVXJs');

@$core.Deprecated('Use resubmitSocietyResponseDescriptor instead')
const ResubmitSocietyResponse$json = {
  '1': 'ResubmitSocietyResponse',
};

/// Descriptor for `ResubmitSocietyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resubmitSocietyResponseDescriptor =
    $convert.base64Decode('ChdSZXN1Ym1pdFNvY2lldHlSZXNwb25zZQ==');

@$core.Deprecated('Use mySocietyRequestsRequestDescriptor instead')
const MySocietyRequestsRequest$json = {
  '1': 'MySocietyRequestsRequest',
};

/// Descriptor for `MySocietyRequestsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List mySocietyRequestsRequestDescriptor =
    $convert.base64Decode('ChhNeVNvY2lldHlSZXF1ZXN0c1JlcXVlc3Q=');

@$core.Deprecated('Use mySocietyRequestsResponseDescriptor instead')
const MySocietyRequestsResponse$json = {
  '1': 'MySocietyRequestsResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `MySocietyRequestsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List mySocietyRequestsResponseDescriptor =
    $convert.base64Decode(
        'ChlNeVNvY2lldHlSZXF1ZXN0c1Jlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use setSocietyImagesRequestDescriptor instead')
const SetSocietyImagesRequest$json = {
  '1': 'SetSocietyImagesRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'logo_path', '3': 2, '4': 1, '5': 9, '10': 'logoPath'},
    {'1': 'cover_path', '3': 3, '4': 1, '5': 9, '10': 'coverPath'},
  ],
};

/// Descriptor for `SetSocietyImagesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setSocietyImagesRequestDescriptor = $convert.base64Decode(
    'ChdTZXRTb2NpZXR5SW1hZ2VzUmVxdWVzdBIdCgpzb2NpZXR5X2lkGAEgASgJUglzb2NpZXR5SW'
    'QSGwoJbG9nb19wYXRoGAIgASgJUghsb2dvUGF0aBIdCgpjb3Zlcl9wYXRoGAMgASgJUgljb3Zl'
    'clBhdGg=');

@$core.Deprecated('Use setSocietyImagesResponseDescriptor instead')
const SetSocietyImagesResponse$json = {
  '1': 'SetSocietyImagesResponse',
};

/// Descriptor for `SetSocietyImagesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setSocietyImagesResponseDescriptor =
    $convert.base64Decode('ChhTZXRTb2NpZXR5SW1hZ2VzUmVzcG9uc2U=');

@$core.Deprecated('Use updateSocietyRequestDescriptor instead')
const UpdateSocietyRequest$json = {
  '1': 'UpdateSocietyRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'about', '3': 2, '4': 1, '5': 9, '10': 'about'},
    {'1': 'category', '3': 3, '4': 1, '5': 9, '10': 'category'},
  ],
};

/// Descriptor for `UpdateSocietyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateSocietyRequestDescriptor = $convert.base64Decode(
    'ChRVcGRhdGVTb2NpZXR5UmVxdWVzdBIdCgpzb2NpZXR5X2lkGAEgASgJUglzb2NpZXR5SWQSFA'
    'oFYWJvdXQYAiABKAlSBWFib3V0EhoKCGNhdGVnb3J5GAMgASgJUghjYXRlZ29yeQ==');

@$core.Deprecated('Use updateSocietyResponseDescriptor instead')
const UpdateSocietyResponse$json = {
  '1': 'UpdateSocietyResponse',
};

/// Descriptor for `UpdateSocietyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateSocietyResponseDescriptor =
    $convert.base64Decode('ChVVcGRhdGVTb2NpZXR5UmVzcG9uc2U=');

@$core.Deprecated('Use setMembershipModeRequestDescriptor instead')
const SetMembershipModeRequest$json = {
  '1': 'SetMembershipModeRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'mode', '3': 2, '4': 1, '5': 9, '10': 'mode'},
  ],
};

/// Descriptor for `SetMembershipModeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setMembershipModeRequestDescriptor =
    $convert.base64Decode(
        'ChhTZXRNZW1iZXJzaGlwTW9kZVJlcXVlc3QSHQoKc29jaWV0eV9pZBgBIAEoCVIJc29jaWV0eU'
        'lkEhIKBG1vZGUYAiABKAlSBG1vZGU=');

@$core.Deprecated('Use setMembershipModeResponseDescriptor instead')
const SetMembershipModeResponse$json = {
  '1': 'SetMembershipModeResponse',
};

/// Descriptor for `SetMembershipModeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setMembershipModeResponseDescriptor =
    $convert.base64Decode('ChlTZXRNZW1iZXJzaGlwTW9kZVJlc3BvbnNl');

@$core.Deprecated('Use societiesDirectoryRequestDescriptor instead')
const SocietiesDirectoryRequest$json = {
  '1': 'SocietiesDirectoryRequest',
  '2': [
    {'1': 'query', '3': 1, '4': 1, '5': 9, '10': 'query'},
    {'1': 'category', '3': 2, '4': 1, '5': 9, '10': 'category'},
  ],
};

/// Descriptor for `SocietiesDirectoryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societiesDirectoryRequestDescriptor =
    $convert.base64Decode(
        'ChlTb2NpZXRpZXNEaXJlY3RvcnlSZXF1ZXN0EhQKBXF1ZXJ5GAEgASgJUgVxdWVyeRIaCghjYX'
        'RlZ29yeRgCIAEoCVIIY2F0ZWdvcnk=');

@$core.Deprecated('Use societiesDirectoryResponseDescriptor instead')
const SocietiesDirectoryResponse$json = {
  '1': 'SocietiesDirectoryResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `SocietiesDirectoryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societiesDirectoryResponseDescriptor =
    $convert.base64Decode(
        'ChpTb2NpZXRpZXNEaXJlY3RvcnlSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use societyPageRequestDescriptor instead')
const SocietyPageRequest$json = {
  '1': 'SocietyPageRequest',
  '2': [
    {'1': 'slug', '3': 1, '4': 1, '5': 9, '10': 'slug'},
  ],
};

/// Descriptor for `SocietyPageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyPageRequestDescriptor = $convert
    .base64Decode('ChJTb2NpZXR5UGFnZVJlcXVlc3QSEgoEc2x1ZxgBIAEoCVIEc2x1Zw==');

@$core.Deprecated('Use societyPageResponseDescriptor instead')
const SocietyPageResponse$json = {
  '1': 'SocietyPageResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
    {
      '1': 'tiers',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.SocietyPageResponse.TiersEntry',
      '10': 'tiers'
    },
  ],
  '3': [SocietyPageResponse_TiersEntry$json],
};

@$core.Deprecated('Use societyPageResponseDescriptor instead')
const SocietyPageResponse_TiersEntry$json = {
  '1': 'TiersEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `SocietyPageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyPageResponseDescriptor = $convert.base64Decode(
    'ChNTb2NpZXR5UGFnZVJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24SSwoFdGllcnMYAiADKA'
    'syNS5za2lsaWVudC5jb21tdW5pdHkudjEuU29jaWV0eVBhZ2VSZXNwb25zZS5UaWVyc0VudHJ5'
    'UgV0aWVycxo4CgpUaWVyc0VudHJ5EhAKA2tleRgBIAEoCVIDa2V5EhQKBXZhbHVlGAIgASgJUg'
    'V2YWx1ZToCOAE=');

@$core.Deprecated('Use societyManageRequestDescriptor instead')
const SocietyManageRequest$json = {
  '1': 'SocietyManageRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
  ],
};

/// Descriptor for `SocietyManageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyManageRequestDescriptor = $convert.base64Decode(
    'ChRTb2NpZXR5TWFuYWdlUmVxdWVzdBIdCgpzb2NpZXR5X2lkGAEgASgJUglzb2NpZXR5SWQ=');

@$core.Deprecated('Use societyManageResponseDescriptor instead')
const SocietyManageResponse$json = {
  '1': 'SocietyManageResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
    {
      '1': 'tiers',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.SocietyManageResponse.TiersEntry',
      '10': 'tiers'
    },
  ],
  '3': [SocietyManageResponse_TiersEntry$json],
};

@$core.Deprecated('Use societyManageResponseDescriptor instead')
const SocietyManageResponse_TiersEntry$json = {
  '1': 'TiersEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `SocietyManageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyManageResponseDescriptor = $convert.base64Decode(
    'ChVTb2NpZXR5TWFuYWdlUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbhJNCgV0aWVycxgCIA'
    'MoCzI3LnNraWxpZW50LmNvbW11bml0eS52MS5Tb2NpZXR5TWFuYWdlUmVzcG9uc2UuVGllcnNF'
    'bnRyeVIFdGllcnMaOAoKVGllcnNFbnRyeRIQCgNrZXkYASABKAlSA2tleRIUCgV2YWx1ZRgCIA'
    'EoCVIFdmFsdWU6AjgB');

@$core.Deprecated('Use followSocietyRequestDescriptor instead')
const FollowSocietyRequest$json = {
  '1': 'FollowSocietyRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'on', '3': 2, '4': 1, '5': 8, '10': 'on'},
  ],
};

/// Descriptor for `FollowSocietyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List followSocietyRequestDescriptor = $convert.base64Decode(
    'ChRGb2xsb3dTb2NpZXR5UmVxdWVzdBIdCgpzb2NpZXR5X2lkGAEgASgJUglzb2NpZXR5SWQSDg'
    'oCb24YAiABKAhSAm9u');

@$core.Deprecated('Use followSocietyResponseDescriptor instead')
const FollowSocietyResponse$json = {
  '1': 'FollowSocietyResponse',
};

/// Descriptor for `FollowSocietyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List followSocietyResponseDescriptor =
    $convert.base64Decode('ChVGb2xsb3dTb2NpZXR5UmVzcG9uc2U=');

@$core.Deprecated('Use joinSocietyRequestDescriptor instead')
const JoinSocietyRequest$json = {
  '1': 'JoinSocietyRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
  ],
};

/// Descriptor for `JoinSocietyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List joinSocietyRequestDescriptor =
    $convert.base64Decode(
        'ChJKb2luU29jaWV0eVJlcXVlc3QSHQoKc29jaWV0eV9pZBgBIAEoCVIJc29jaWV0eUlk');

@$core.Deprecated('Use joinSocietyResponseDescriptor instead')
const JoinSocietyResponse$json = {
  '1': 'JoinSocietyResponse',
  '2': [
    {'1': 'result', '3': 1, '4': 1, '5': 9, '10': 'result'},
  ],
};

/// Descriptor for `JoinSocietyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List joinSocietyResponseDescriptor =
    $convert.base64Decode(
        'ChNKb2luU29jaWV0eVJlc3BvbnNlEhYKBnJlc3VsdBgBIAEoCVIGcmVzdWx0');

@$core.Deprecated('Use decideJoinRequestRequestDescriptor instead')
const DecideJoinRequestRequest$json = {
  '1': 'DecideJoinRequestRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'accept', '3': 3, '4': 1, '5': 8, '10': 'accept'},
  ],
};

/// Descriptor for `DecideJoinRequestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List decideJoinRequestRequestDescriptor =
    $convert.base64Decode(
        'ChhEZWNpZGVKb2luUmVxdWVzdFJlcXVlc3QSHQoKc29jaWV0eV9pZBgBIAEoCVIJc29jaWV0eU'
        'lkEhcKB3VzZXJfaWQYAiABKAlSBnVzZXJJZBIWCgZhY2NlcHQYAyABKAhSBmFjY2VwdA==');

@$core.Deprecated('Use decideJoinRequestResponseDescriptor instead')
const DecideJoinRequestResponse$json = {
  '1': 'DecideJoinRequestResponse',
};

/// Descriptor for `DecideJoinRequestResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List decideJoinRequestResponseDescriptor =
    $convert.base64Decode('ChlEZWNpZGVKb2luUmVxdWVzdFJlc3BvbnNl');

@$core.Deprecated('Use leaveSocietyRequestDescriptor instead')
const LeaveSocietyRequest$json = {
  '1': 'LeaveSocietyRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
  ],
};

/// Descriptor for `LeaveSocietyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List leaveSocietyRequestDescriptor = $convert.base64Decode(
    'ChNMZWF2ZVNvY2lldHlSZXF1ZXN0Eh0KCnNvY2lldHlfaWQYASABKAlSCXNvY2lldHlJZA==');

@$core.Deprecated('Use leaveSocietyResponseDescriptor instead')
const LeaveSocietyResponse$json = {
  '1': 'LeaveSocietyResponse',
};

/// Descriptor for `LeaveSocietyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List leaveSocietyResponseDescriptor =
    $convert.base64Decode('ChRMZWF2ZVNvY2lldHlSZXNwb25zZQ==');

@$core.Deprecated('Use inviteOfficerRequestDescriptor instead')
const InviteOfficerRequest$json = {
  '1': 'InviteOfficerRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'term_start', '3': 4, '4': 1, '5': 9, '10': 'termStart'},
    {'1': 'term_end', '3': 5, '4': 1, '5': 9, '10': 'termEnd'},
  ],
};

/// Descriptor for `InviteOfficerRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List inviteOfficerRequestDescriptor = $convert.base64Decode(
    'ChRJbnZpdGVPZmZpY2VyUmVxdWVzdBIdCgpzb2NpZXR5X2lkGAEgASgJUglzb2NpZXR5SWQSGg'
    'oIdXNlcm5hbWUYAiABKAlSCHVzZXJuYW1lEhQKBXRpdGxlGAMgASgJUgV0aXRsZRIdCgp0ZXJt'
    'X3N0YXJ0GAQgASgJUgl0ZXJtU3RhcnQSGQoIdGVybV9lbmQYBSABKAlSB3Rlcm1FbmQ=');

@$core.Deprecated('Use inviteOfficerResponseDescriptor instead')
const InviteOfficerResponse$json = {
  '1': 'InviteOfficerResponse',
  '2': [
    {'1': 'invite_id', '3': 1, '4': 1, '5': 9, '10': 'inviteId'},
  ],
};

/// Descriptor for `InviteOfficerResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List inviteOfficerResponseDescriptor = $convert.base64Decode(
    'ChVJbnZpdGVPZmZpY2VyUmVzcG9uc2USGwoJaW52aXRlX2lkGAEgASgJUghpbnZpdGVJZA==');

@$core.Deprecated('Use offerHandoverRequestDescriptor instead')
const OfferHandoverRequest$json = {
  '1': 'OfferHandoverRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `OfferHandoverRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List offerHandoverRequestDescriptor = $convert.base64Decode(
    'ChRPZmZlckhhbmRvdmVyUmVxdWVzdBIdCgpzb2NpZXR5X2lkGAEgASgJUglzb2NpZXR5SWQSGg'
    'oIdXNlcm5hbWUYAiABKAlSCHVzZXJuYW1l');

@$core.Deprecated('Use offerHandoverResponseDescriptor instead')
const OfferHandoverResponse$json = {
  '1': 'OfferHandoverResponse',
  '2': [
    {'1': 'invite_id', '3': 1, '4': 1, '5': 9, '10': 'inviteId'},
  ],
};

/// Descriptor for `OfferHandoverResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List offerHandoverResponseDescriptor = $convert.base64Decode(
    'ChVPZmZlckhhbmRvdmVyUmVzcG9uc2USGwoJaW52aXRlX2lkGAEgASgJUghpbnZpdGVJZA==');

@$core.Deprecated('Use answerSocietyInviteRequestDescriptor instead')
const AnswerSocietyInviteRequest$json = {
  '1': 'AnswerSocietyInviteRequest',
  '2': [
    {'1': 'invite_id', '3': 1, '4': 1, '5': 9, '10': 'inviteId'},
    {'1': 'accept', '3': 2, '4': 1, '5': 8, '10': 'accept'},
  ],
};

/// Descriptor for `AnswerSocietyInviteRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List answerSocietyInviteRequestDescriptor =
    $convert.base64Decode(
        'ChpBbnN3ZXJTb2NpZXR5SW52aXRlUmVxdWVzdBIbCglpbnZpdGVfaWQYASABKAlSCGludml0ZU'
        'lkEhYKBmFjY2VwdBgCIAEoCFIGYWNjZXB0');

@$core.Deprecated('Use answerSocietyInviteResponseDescriptor instead')
const AnswerSocietyInviteResponse$json = {
  '1': 'AnswerSocietyInviteResponse',
};

/// Descriptor for `AnswerSocietyInviteResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List answerSocietyInviteResponseDescriptor =
    $convert.base64Decode('ChtBbnN3ZXJTb2NpZXR5SW52aXRlUmVzcG9uc2U=');

@$core.Deprecated('Use mySocietyInvitesRequestDescriptor instead')
const MySocietyInvitesRequest$json = {
  '1': 'MySocietyInvitesRequest',
};

/// Descriptor for `MySocietyInvitesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List mySocietyInvitesRequestDescriptor =
    $convert.base64Decode('ChdNeVNvY2lldHlJbnZpdGVzUmVxdWVzdA==');

@$core.Deprecated('Use mySocietyInvitesResponseDescriptor instead')
const MySocietyInvitesResponse$json = {
  '1': 'MySocietyInvitesResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `MySocietyInvitesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List mySocietyInvitesResponseDescriptor =
    $convert.base64Decode(
        'ChhNeVNvY2lldHlJbnZpdGVzUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use removeOfficerRequestDescriptor instead')
const RemoveOfficerRequest$json = {
  '1': 'RemoveOfficerRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `RemoveOfficerRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeOfficerRequestDescriptor = $convert.base64Decode(
    'ChRSZW1vdmVPZmZpY2VyUmVxdWVzdBIdCgpzb2NpZXR5X2lkGAEgASgJUglzb2NpZXR5SWQSFw'
    'oHdXNlcl9pZBgCIAEoCVIGdXNlcklk');

@$core.Deprecated('Use removeOfficerResponseDescriptor instead')
const RemoveOfficerResponse$json = {
  '1': 'RemoveOfficerResponse',
};

/// Descriptor for `RemoveOfficerResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeOfficerResponseDescriptor =
    $convert.base64Decode('ChVSZW1vdmVPZmZpY2VyUmVzcG9uc2U=');

@$core.Deprecated('Use confirmTermRequestDescriptor instead')
const ConfirmTermRequest$json = {
  '1': 'ConfirmTermRequest',
  '2': [
    {'1': 'term_id', '3': 1, '4': 1, '5': 9, '10': 'termId'},
  ],
};

/// Descriptor for `ConfirmTermRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmTermRequestDescriptor =
    $convert.base64Decode(
        'ChJDb25maXJtVGVybVJlcXVlc3QSFwoHdGVybV9pZBgBIAEoCVIGdGVybUlk');

@$core.Deprecated('Use confirmTermResponseDescriptor instead')
const ConfirmTermResponse$json = {
  '1': 'ConfirmTermResponse',
};

/// Descriptor for `ConfirmTermResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmTermResponseDescriptor =
    $convert.base64Decode('ChNDb25maXJtVGVybVJlc3BvbnNl');

@$core.Deprecated('Use myOfficerSocietiesRequestDescriptor instead')
const MyOfficerSocietiesRequest$json = {
  '1': 'MyOfficerSocietiesRequest',
};

/// Descriptor for `MyOfficerSocietiesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myOfficerSocietiesRequestDescriptor =
    $convert.base64Decode('ChlNeU9mZmljZXJTb2NpZXRpZXNSZXF1ZXN0');

@$core.Deprecated('Use myOfficerSocietiesResponseDescriptor instead')
const MyOfficerSocietiesResponse$json = {
  '1': 'MyOfficerSocietiesResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `MyOfficerSocietiesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myOfficerSocietiesResponseDescriptor =
    $convert.base64Decode(
        'ChpNeU9mZmljZXJTb2NpZXRpZXNSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use inductionRoleDescriptor instead')
const InductionRole$json = {
  '1': 'InductionRole',
  '2': [
    {'1': 'title', '3': 1, '4': 1, '5': 9, '10': 'title'},
    {'1': 'seats', '3': 2, '4': 1, '5': 5, '10': 'seats'},
    {'1': 'skill_ids', '3': 3, '4': 3, '5': 9, '10': 'skillIds'},
  ],
};

/// Descriptor for `InductionRole`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List inductionRoleDescriptor = $convert.base64Decode(
    'Cg1JbmR1Y3Rpb25Sb2xlEhQKBXRpdGxlGAEgASgJUgV0aXRsZRIUCgVzZWF0cxgCIAEoBVIFc2'
    'VhdHMSGwoJc2tpbGxfaWRzGAMgAygJUghza2lsbElkcw==');

@$core.Deprecated('Use saveInductionRoundRequestDescriptor instead')
const SaveInductionRoundRequest$json = {
  '1': 'SaveInductionRoundRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'round_id', '3': 2, '4': 1, '5': 9, '10': 'roundId'},
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'description', '3': 4, '4': 1, '5': 9, '10': 'description'},
    {'1': 'deadline', '3': 5, '4': 1, '5': 9, '10': 'deadline'},
    {
      '1': 'roles',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.InductionRole',
      '10': 'roles'
    },
    {'1': 'questions', '3': 7, '4': 3, '5': 9, '10': 'questions'},
  ],
};

/// Descriptor for `SaveInductionRoundRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveInductionRoundRequestDescriptor = $convert.base64Decode(
    'ChlTYXZlSW5kdWN0aW9uUm91bmRSZXF1ZXN0Eh0KCnNvY2lldHlfaWQYASABKAlSCXNvY2lldH'
    'lJZBIZCghyb3VuZF9pZBgCIAEoCVIHcm91bmRJZBIUCgV0aXRsZRgDIAEoCVIFdGl0bGUSIAoL'
    'ZGVzY3JpcHRpb24YBCABKAlSC2Rlc2NyaXB0aW9uEhoKCGRlYWRsaW5lGAUgASgJUghkZWFkbG'
    'luZRI6CgVyb2xlcxgGIAMoCzIkLnNraWxpZW50LmNvbW11bml0eS52MS5JbmR1Y3Rpb25Sb2xl'
    'UgVyb2xlcxIcCglxdWVzdGlvbnMYByADKAlSCXF1ZXN0aW9ucw==');

@$core.Deprecated('Use saveInductionRoundResponseDescriptor instead')
const SaveInductionRoundResponse$json = {
  '1': 'SaveInductionRoundResponse',
  '2': [
    {'1': 'round_id', '3': 1, '4': 1, '5': 9, '10': 'roundId'},
  ],
};

/// Descriptor for `SaveInductionRoundResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveInductionRoundResponseDescriptor =
    $convert.base64Decode(
        'ChpTYXZlSW5kdWN0aW9uUm91bmRSZXNwb25zZRIZCghyb3VuZF9pZBgBIAEoCVIHcm91bmRJZA'
        '==');

@$core.Deprecated('Use publishInductionRoundRequestDescriptor instead')
const PublishInductionRoundRequest$json = {
  '1': 'PublishInductionRoundRequest',
  '2': [
    {'1': 'round_id', '3': 1, '4': 1, '5': 9, '10': 'roundId'},
  ],
};

/// Descriptor for `PublishInductionRoundRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List publishInductionRoundRequestDescriptor =
    $convert.base64Decode(
        'ChxQdWJsaXNoSW5kdWN0aW9uUm91bmRSZXF1ZXN0EhkKCHJvdW5kX2lkGAEgASgJUgdyb3VuZE'
        'lk');

@$core.Deprecated('Use publishInductionRoundResponseDescriptor instead')
const PublishInductionRoundResponse$json = {
  '1': 'PublishInductionRoundResponse',
};

/// Descriptor for `PublishInductionRoundResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List publishInductionRoundResponseDescriptor =
    $convert.base64Decode('Ch1QdWJsaXNoSW5kdWN0aW9uUm91bmRSZXNwb25zZQ==');

@$core.Deprecated('Use inductionRoundPageRequestDescriptor instead')
const InductionRoundPageRequest$json = {
  '1': 'InductionRoundPageRequest',
  '2': [
    {'1': 'round_id', '3': 1, '4': 1, '5': 9, '10': 'roundId'},
  ],
};

/// Descriptor for `InductionRoundPageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List inductionRoundPageRequestDescriptor =
    $convert.base64Decode(
        'ChlJbmR1Y3Rpb25Sb3VuZFBhZ2VSZXF1ZXN0EhkKCHJvdW5kX2lkGAEgASgJUgdyb3VuZElk');

@$core.Deprecated('Use inductionRoundPageResponseDescriptor instead')
const InductionRoundPageResponse$json = {
  '1': 'InductionRoundPageResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `InductionRoundPageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List inductionRoundPageResponseDescriptor =
    $convert.base64Decode(
        'ChpJbmR1Y3Rpb25Sb3VuZFBhZ2VSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use applyInductionRequestDescriptor instead')
const ApplyInductionRequest$json = {
  '1': 'ApplyInductionRequest',
  '2': [
    {'1': 'round_id', '3': 1, '4': 1, '5': 9, '10': 'roundId'},
    {'1': 'role_id', '3': 2, '4': 1, '5': 9, '10': 'roleId'},
    {'1': 'answers', '3': 3, '4': 3, '5': 9, '10': 'answers'},
  ],
};

/// Descriptor for `ApplyInductionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List applyInductionRequestDescriptor = $convert.base64Decode(
    'ChVBcHBseUluZHVjdGlvblJlcXVlc3QSGQoIcm91bmRfaWQYASABKAlSB3JvdW5kSWQSFwoHcm'
    '9sZV9pZBgCIAEoCVIGcm9sZUlkEhgKB2Fuc3dlcnMYAyADKAlSB2Fuc3dlcnM=');

@$core.Deprecated('Use applyInductionResponseDescriptor instead')
const ApplyInductionResponse$json = {
  '1': 'ApplyInductionResponse',
  '2': [
    {'1': 'application_id', '3': 1, '4': 1, '5': 9, '10': 'applicationId'},
  ],
};

/// Descriptor for `ApplyInductionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List applyInductionResponseDescriptor =
    $convert.base64Decode(
        'ChZBcHBseUluZHVjdGlvblJlc3BvbnNlEiUKDmFwcGxpY2F0aW9uX2lkGAEgASgJUg1hcHBsaW'
        'NhdGlvbklk');

@$core.Deprecated('Use decideInductionApplicationRequestDescriptor instead')
const DecideInductionApplicationRequest$json = {
  '1': 'DecideInductionApplicationRequest',
  '2': [
    {'1': 'application_id', '3': 1, '4': 1, '5': 9, '10': 'applicationId'},
    {'1': 'action', '3': 2, '4': 1, '5': 9, '10': 'action'},
    {'1': 'note', '3': 3, '4': 1, '5': 9, '10': 'note'},
  ],
};

/// Descriptor for `DecideInductionApplicationRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List decideInductionApplicationRequestDescriptor =
    $convert.base64Decode(
        'CiFEZWNpZGVJbmR1Y3Rpb25BcHBsaWNhdGlvblJlcXVlc3QSJQoOYXBwbGljYXRpb25faWQYAS'
        'ABKAlSDWFwcGxpY2F0aW9uSWQSFgoGYWN0aW9uGAIgASgJUgZhY3Rpb24SEgoEbm90ZRgDIAEo'
        'CVIEbm90ZQ==');

@$core.Deprecated('Use decideInductionApplicationResponseDescriptor instead')
const DecideInductionApplicationResponse$json = {
  '1': 'DecideInductionApplicationResponse',
};

/// Descriptor for `DecideInductionApplicationResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List decideInductionApplicationResponseDescriptor =
    $convert.base64Decode('CiJEZWNpZGVJbmR1Y3Rpb25BcHBsaWNhdGlvblJlc3BvbnNl');

@$core.Deprecated('Use opsSocietiesRequestDescriptor instead')
const OpsSocietiesRequest$json = {
  '1': 'OpsSocietiesRequest',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `OpsSocietiesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsSocietiesRequestDescriptor =
    $convert.base64Decode(
        'ChNPcHNTb2NpZXRpZXNSZXF1ZXN0EhYKBnN0YXR1cxgBIAEoCVIGc3RhdHVz');

@$core.Deprecated('Use opsSocietiesResponseDescriptor instead')
const OpsSocietiesResponse$json = {
  '1': 'OpsSocietiesResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsSocietiesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsSocietiesResponseDescriptor = $convert
    .base64Decode('ChRPcHNTb2NpZXRpZXNSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use opsSocietyCaseRequestDescriptor instead')
const OpsSocietyCaseRequest$json = {
  '1': 'OpsSocietyCaseRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
  ],
};

/// Descriptor for `OpsSocietyCaseRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsSocietyCaseRequestDescriptor = $convert.base64Decode(
    'ChVPcHNTb2NpZXR5Q2FzZVJlcXVlc3QSHQoKc29jaWV0eV9pZBgBIAEoCVIJc29jaWV0eUlk');

@$core.Deprecated('Use opsSocietyCaseResponseDescriptor instead')
const OpsSocietyCaseResponse$json = {
  '1': 'OpsSocietyCaseResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsSocietyCaseResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsSocietyCaseResponseDescriptor =
    $convert.base64Decode(
        'ChZPcHNTb2NpZXR5Q2FzZVJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use claimSocietyRequestDescriptor instead')
const ClaimSocietyRequest$json = {
  '1': 'ClaimSocietyRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'claim', '3': 2, '4': 1, '5': 8, '10': 'claim'},
  ],
};

/// Descriptor for `ClaimSocietyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List claimSocietyRequestDescriptor = $convert.base64Decode(
    'ChNDbGFpbVNvY2lldHlSZXF1ZXN0Eh0KCnNvY2lldHlfaWQYASABKAlSCXNvY2lldHlJZBIUCg'
    'VjbGFpbRgCIAEoCFIFY2xhaW0=');

@$core.Deprecated('Use claimSocietyResponseDescriptor instead')
const ClaimSocietyResponse$json = {
  '1': 'ClaimSocietyResponse',
};

/// Descriptor for `ClaimSocietyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List claimSocietyResponseDescriptor =
    $convert.base64Decode('ChRDbGFpbVNvY2lldHlSZXNwb25zZQ==');

@$core.Deprecated('Use decideSocietyRequestDescriptor instead')
const DecideSocietyRequest$json = {
  '1': 'DecideSocietyRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'action', '3': 2, '4': 1, '5': 9, '10': 'action'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `DecideSocietyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List decideSocietyRequestDescriptor = $convert.base64Decode(
    'ChREZWNpZGVTb2NpZXR5UmVxdWVzdBIdCgpzb2NpZXR5X2lkGAEgASgJUglzb2NpZXR5SWQSFg'
    'oGYWN0aW9uGAIgASgJUgZhY3Rpb24SFgoGcmVhc29uGAMgASgJUgZyZWFzb24=');

@$core.Deprecated('Use decideSocietyResponseDescriptor instead')
const DecideSocietyResponse$json = {
  '1': 'DecideSocietyResponse',
};

/// Descriptor for `DecideSocietyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List decideSocietyResponseDescriptor =
    $convert.base64Decode('ChVEZWNpZGVTb2NpZXR5UmVzcG9uc2U=');

@$core.Deprecated('Use eventSessionDescriptor instead')
const EventSession$json = {
  '1': 'EventSession',
  '2': [
    {'1': 'title', '3': 1, '4': 1, '5': 9, '10': 'title'},
    {'1': 'starts_at', '3': 2, '4': 1, '5': 9, '10': 'startsAt'},
    {'1': 'ends_at', '3': 3, '4': 1, '5': 9, '10': 'endsAt'},
  ],
};

/// Descriptor for `EventSession`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventSessionDescriptor = $convert.base64Decode(
    'CgxFdmVudFNlc3Npb24SFAoFdGl0bGUYASABKAlSBXRpdGxlEhsKCXN0YXJ0c19hdBgCIAEoCV'
    'IIc3RhcnRzQXQSFwoHZW5kc19hdBgDIAEoCVIGZW5kc0F0');

@$core.Deprecated('Use ticketTypeInputDescriptor instead')
const TicketTypeInput$json = {
  '1': 'TicketTypeInput',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'capacity', '3': 2, '4': 1, '5': 5, '10': 'capacity'},
    {'1': 'price_pkr', '3': 3, '4': 1, '5': 5, '10': 'pricePkr'},
  ],
};

/// Descriptor for `TicketTypeInput`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ticketTypeInputDescriptor = $convert.base64Decode(
    'Cg9UaWNrZXRUeXBlSW5wdXQSEgoEbmFtZRgBIAEoCVIEbmFtZRIaCghjYXBhY2l0eRgCIAEoBV'
    'IIY2FwYWNpdHkSGwoJcHJpY2VfcGtyGAMgASgFUghwcmljZVBrcg==');

@$core.Deprecated('Use eventQuestionDescriptor instead')
const EventQuestion$json = {
  '1': 'EventQuestion',
  '2': [
    {'1': 'label', '3': 1, '4': 1, '5': 9, '10': 'label'},
    {'1': 'kind', '3': 2, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'options', '3': 3, '4': 3, '5': 9, '10': 'options'},
    {'1': 'required', '3': 4, '4': 1, '5': 8, '10': 'required'},
  ],
};

/// Descriptor for `EventQuestion`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventQuestionDescriptor = $convert.base64Decode(
    'Cg1FdmVudFF1ZXN0aW9uEhQKBWxhYmVsGAEgASgJUgVsYWJlbBISCgRraW5kGAIgASgJUgRraW'
    '5kEhgKB29wdGlvbnMYAyADKAlSB29wdGlvbnMSGgoIcmVxdWlyZWQYBCABKAhSCHJlcXVpcmVk');

@$core.Deprecated('Use eligibilityDescriptor instead')
const Eligibility$json = {
  '1': 'Eligibility',
  '2': [
    {'1': 'scope', '3': 1, '4': 1, '5': 9, '10': 'scope'},
    {'1': 'departments', '3': 2, '4': 3, '5': 9, '10': 'departments'},
    {'1': 'batches', '3': 3, '4': 3, '5': 5, '10': 'batches'},
    {'1': 'universities', '3': 4, '4': 3, '5': 9, '10': 'universities'},
  ],
};

/// Descriptor for `Eligibility`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eligibilityDescriptor = $convert.base64Decode(
    'CgtFbGlnaWJpbGl0eRIUCgVzY29wZRgBIAEoCVIFc2NvcGUSIAoLZGVwYXJ0bWVudHMYAiADKA'
    'lSC2RlcGFydG1lbnRzEhgKB2JhdGNoZXMYAyADKAVSB2JhdGNoZXMSIgoMdW5pdmVyc2l0aWVz'
    'GAQgAygJUgx1bml2ZXJzaXRpZXM=');

@$core.Deprecated('Use saveSocietyEventRequestDescriptor instead')
const SaveSocietyEventRequest$json = {
  '1': 'SaveSocietyEventRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'event_id', '3': 2, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'type', '3': 3, '4': 1, '5': 9, '10': 'type'},
    {'1': 'title', '3': 4, '4': 1, '5': 9, '10': 'title'},
    {'1': 'description', '3': 5, '4': 1, '5': 9, '10': 'description'},
    {'1': 'cover_path', '3': 6, '4': 1, '5': 9, '10': 'coverPath'},
    {'1': 'location', '3': 7, '4': 1, '5': 9, '10': 'location'},
    {'1': 'link', '3': 8, '4': 1, '5': 9, '10': 'link'},
    {
      '1': 'sessions',
      '3': 9,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.EventSession',
      '10': 'sessions'
    },
    {
      '1': 'ticket_types',
      '3': 10,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.TicketTypeInput',
      '10': 'ticketTypes'
    },
    {
      '1': 'eligibility',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.skilient.community.v1.Eligibility',
      '10': 'eligibility'
    },
    {'1': 'team_min', '3': 12, '4': 1, '5': 5, '10': 'teamMin'},
    {'1': 'team_max', '3': 13, '4': 1, '5': 5, '10': 'teamMax'},
    {'1': 'approval_mode', '3': 14, '4': 1, '5': 9, '10': 'approvalMode'},
    {
      '1': 'registration_opens_at',
      '3': 15,
      '4': 1,
      '5': 9,
      '10': 'registrationOpensAt'
    },
    {
      '1': 'registration_closes_at',
      '3': 16,
      '4': 1,
      '5': 9,
      '10': 'registrationClosesAt'
    },
    {
      '1': 'questions',
      '3': 17,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.EventQuestion',
      '10': 'questions'
    },
    {'1': 'record_kinds', '3': 18, '4': 3, '5': 9, '10': 'recordKinds'},
    {'1': 'completed_min', '3': 19, '4': 1, '5': 5, '10': 'completedMin'},
    {'1': 'volunteer_hours', '3': 20, '4': 1, '5': 8, '10': 'volunteerHours'},
    {'1': 'refund_policy', '3': 21, '4': 1, '5': 9, '10': 'refundPolicy'},
    {'1': 'refund_days', '3': 22, '4': 1, '5': 5, '10': 'refundDays'},
    {'1': 'cohosts', '3': 23, '4': 3, '5': 9, '10': 'cohosts'},
    {'1': 'as_me', '3': 24, '4': 1, '5': 8, '10': 'asMe'},
    {'1': 'cohost_usernames', '3': 25, '4': 3, '5': 9, '10': 'cohostUsernames'},
    {'1': 'org_id', '3': 26, '4': 1, '5': 9, '10': 'orgId'},
    {'1': 'fee_bearer', '3': 27, '4': 1, '5': 9, '10': 'feeBearer'},
  ],
};

/// Descriptor for `SaveSocietyEventRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveSocietyEventRequestDescriptor = $convert.base64Decode(
    'ChdTYXZlU29jaWV0eUV2ZW50UmVxdWVzdBIdCgpzb2NpZXR5X2lkGAEgASgJUglzb2NpZXR5SW'
    'QSGQoIZXZlbnRfaWQYAiABKAlSB2V2ZW50SWQSEgoEdHlwZRgDIAEoCVIEdHlwZRIUCgV0aXRs'
    'ZRgEIAEoCVIFdGl0bGUSIAoLZGVzY3JpcHRpb24YBSABKAlSC2Rlc2NyaXB0aW9uEh0KCmNvdm'
    'VyX3BhdGgYBiABKAlSCWNvdmVyUGF0aBIaCghsb2NhdGlvbhgHIAEoCVIIbG9jYXRpb24SEgoE'
    'bGluaxgIIAEoCVIEbGluaxI/CghzZXNzaW9ucxgJIAMoCzIjLnNraWxpZW50LmNvbW11bml0eS'
    '52MS5FdmVudFNlc3Npb25SCHNlc3Npb25zEkkKDHRpY2tldF90eXBlcxgKIAMoCzImLnNraWxp'
    'ZW50LmNvbW11bml0eS52MS5UaWNrZXRUeXBlSW5wdXRSC3RpY2tldFR5cGVzEkQKC2VsaWdpYm'
    'lsaXR5GAsgASgLMiIuc2tpbGllbnQuY29tbXVuaXR5LnYxLkVsaWdpYmlsaXR5UgtlbGlnaWJp'
    'bGl0eRIZCgh0ZWFtX21pbhgMIAEoBVIHdGVhbU1pbhIZCgh0ZWFtX21heBgNIAEoBVIHdGVhbU'
    '1heBIjCg1hcHByb3ZhbF9tb2RlGA4gASgJUgxhcHByb3ZhbE1vZGUSMgoVcmVnaXN0cmF0aW9u'
    'X29wZW5zX2F0GA8gASgJUhNyZWdpc3RyYXRpb25PcGVuc0F0EjQKFnJlZ2lzdHJhdGlvbl9jbG'
    '9zZXNfYXQYECABKAlSFHJlZ2lzdHJhdGlvbkNsb3Nlc0F0EkIKCXF1ZXN0aW9ucxgRIAMoCzIk'
    'LnNraWxpZW50LmNvbW11bml0eS52MS5FdmVudFF1ZXN0aW9uUglxdWVzdGlvbnMSIQoMcmVjb3'
    'JkX2tpbmRzGBIgAygJUgtyZWNvcmRLaW5kcxIjCg1jb21wbGV0ZWRfbWluGBMgASgFUgxjb21w'
    'bGV0ZWRNaW4SJwoPdm9sdW50ZWVyX2hvdXJzGBQgASgIUg52b2x1bnRlZXJIb3VycxIjCg1yZW'
    'Z1bmRfcG9saWN5GBUgASgJUgxyZWZ1bmRQb2xpY3kSHwoLcmVmdW5kX2RheXMYFiABKAVSCnJl'
    'ZnVuZERheXMSGAoHY29ob3N0cxgXIAMoCVIHY29ob3N0cxITCgVhc19tZRgYIAEoCFIEYXNNZR'
    'IpChBjb2hvc3RfdXNlcm5hbWVzGBkgAygJUg9jb2hvc3RVc2VybmFtZXMSFQoGb3JnX2lkGBog'
    'ASgJUgVvcmdJZBIdCgpmZWVfYmVhcmVyGBsgASgJUglmZWVCZWFyZXI=');

@$core.Deprecated('Use saveSocietyEventResponseDescriptor instead')
const SaveSocietyEventResponse$json = {
  '1': 'SaveSocietyEventResponse',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
  ],
};

/// Descriptor for `SaveSocietyEventResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveSocietyEventResponseDescriptor =
    $convert.base64Decode(
        'ChhTYXZlU29jaWV0eUV2ZW50UmVzcG9uc2USGQoIZXZlbnRfaWQYASABKAlSB2V2ZW50SWQ=');

@$core.Deprecated('Use publishEventRequestDescriptor instead')
const PublishEventRequest$json = {
  '1': 'PublishEventRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
  ],
};

/// Descriptor for `PublishEventRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List publishEventRequestDescriptor =
    $convert.base64Decode(
        'ChNQdWJsaXNoRXZlbnRSZXF1ZXN0EhkKCGV2ZW50X2lkGAEgASgJUgdldmVudElk');

@$core.Deprecated('Use publishEventResponseDescriptor instead')
const PublishEventResponse$json = {
  '1': 'PublishEventResponse',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
  ],
};

/// Descriptor for `PublishEventResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List publishEventResponseDescriptor =
    $convert.base64Decode(
        'ChRQdWJsaXNoRXZlbnRSZXNwb25zZRIXCgdwb3N0X2lkGAEgASgJUgZwb3N0SWQ=');

@$core.Deprecated('Use cancelSocietyEventRequestDescriptor instead')
const CancelSocietyEventRequest$json = {
  '1': 'CancelSocietyEventRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `CancelSocietyEventRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelSocietyEventRequestDescriptor =
    $convert.base64Decode(
        'ChlDYW5jZWxTb2NpZXR5RXZlbnRSZXF1ZXN0EhkKCGV2ZW50X2lkGAEgASgJUgdldmVudElkEh'
        'YKBnJlYXNvbhgCIAEoCVIGcmVhc29u');

@$core.Deprecated('Use cancelSocietyEventResponseDescriptor instead')
const CancelSocietyEventResponse$json = {
  '1': 'CancelSocietyEventResponse',
};

/// Descriptor for `CancelSocietyEventResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelSocietyEventResponseDescriptor =
    $convert.base64Decode('ChpDYW5jZWxTb2NpZXR5RXZlbnRSZXNwb25zZQ==');

@$core.Deprecated('Use eventEditPayloadRequestDescriptor instead')
const EventEditPayloadRequest$json = {
  '1': 'EventEditPayloadRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
  ],
};

/// Descriptor for `EventEditPayloadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventEditPayloadRequestDescriptor =
    $convert.base64Decode(
        'ChdFdmVudEVkaXRQYXlsb2FkUmVxdWVzdBIZCghldmVudF9pZBgBIAEoCVIHZXZlbnRJZA==');

@$core.Deprecated('Use eventEditPayloadResponseDescriptor instead')
const EventEditPayloadResponse$json = {
  '1': 'EventEditPayloadResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `EventEditPayloadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventEditPayloadResponseDescriptor =
    $convert.base64Decode(
        'ChhFdmVudEVkaXRQYXlsb2FkUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use answerCohostRequestDescriptor instead')
const AnswerCohostRequest$json = {
  '1': 'AnswerCohostRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'society_id', '3': 2, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'accept', '3': 3, '4': 1, '5': 8, '10': 'accept'},
  ],
};

/// Descriptor for `AnswerCohostRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List answerCohostRequestDescriptor = $convert.base64Decode(
    'ChNBbnN3ZXJDb2hvc3RSZXF1ZXN0EhkKCGV2ZW50X2lkGAEgASgJUgdldmVudElkEh0KCnNvY2'
    'lldHlfaWQYAiABKAlSCXNvY2lldHlJZBIWCgZhY2NlcHQYAyABKAhSBmFjY2VwdA==');

@$core.Deprecated('Use answerCohostResponseDescriptor instead')
const AnswerCohostResponse$json = {
  '1': 'AnswerCohostResponse',
};

/// Descriptor for `AnswerCohostResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List answerCohostResponseDescriptor =
    $convert.base64Decode('ChRBbnN3ZXJDb2hvc3RSZXNwb25zZQ==');

@$core.Deprecated('Use societyEventsRequestDescriptor instead')
const SocietyEventsRequest$json = {
  '1': 'SocietyEventsRequest',
  '2': [
    {'1': 'when', '3': 1, '4': 1, '5': 9, '10': 'when'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
  ],
};

/// Descriptor for `SocietyEventsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyEventsRequestDescriptor = $convert.base64Decode(
    'ChRTb2NpZXR5RXZlbnRzUmVxdWVzdBISCgR3aGVuGAEgASgJUgR3aGVuEhIKBHR5cGUYAiABKA'
    'lSBHR5cGU=');

@$core.Deprecated('Use societyEventsResponseDescriptor instead')
const SocietyEventsResponse$json = {
  '1': 'SocietyEventsResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `SocietyEventsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyEventsResponseDescriptor =
    $convert.base64Decode(
        'ChVTb2NpZXR5RXZlbnRzUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use eventPageRequestDescriptor instead')
const EventPageRequest$json = {
  '1': 'EventPageRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
  ],
};

/// Descriptor for `EventPageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventPageRequestDescriptor = $convert.base64Decode(
    'ChBFdmVudFBhZ2VSZXF1ZXN0EhkKCGV2ZW50X2lkGAEgASgJUgdldmVudElk');

@$core.Deprecated('Use eventPageResponseDescriptor instead')
const EventPageResponse$json = {
  '1': 'EventPageResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `EventPageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventPageResponseDescriptor = $convert
    .base64Decode('ChFFdmVudFBhZ2VSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use societyEventListRequestDescriptor instead')
const SocietyEventListRequest$json = {
  '1': 'SocietyEventListRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
  ],
};

/// Descriptor for `SocietyEventListRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyEventListRequestDescriptor =
    $convert.base64Decode(
        'ChdTb2NpZXR5RXZlbnRMaXN0UmVxdWVzdBIdCgpzb2NpZXR5X2lkGAEgASgJUglzb2NpZXR5SW'
        'Q=');

@$core.Deprecated('Use societyEventListResponseDescriptor instead')
const SocietyEventListResponse$json = {
  '1': 'SocietyEventListResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `SocietyEventListResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyEventListResponseDescriptor =
    $convert.base64Decode(
        'ChhTb2NpZXR5RXZlbnRMaXN0UmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use orgEventsRequestDescriptor instead')
const OrgEventsRequest$json = {
  '1': 'OrgEventsRequest',
  '2': [
    {'1': 'org_id', '3': 1, '4': 1, '5': 9, '10': 'orgId'},
  ],
};

/// Descriptor for `OrgEventsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List orgEventsRequestDescriptor = $convert
    .base64Decode('ChBPcmdFdmVudHNSZXF1ZXN0EhUKBm9yZ19pZBgBIAEoCVIFb3JnSWQ=');

@$core.Deprecated('Use orgEventsResponseDescriptor instead')
const OrgEventsResponse$json = {
  '1': 'OrgEventsResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OrgEventsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List orgEventsResponseDescriptor = $convert
    .base64Decode('ChFPcmdFdmVudHNSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use registerEventRequestDescriptor instead')
const RegisterEventRequest$json = {
  '1': 'RegisterEventRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'ticket_type_id', '3': 2, '4': 1, '5': 9, '10': 'ticketTypeId'},
    {'1': 'answers_json', '3': 3, '4': 1, '5': 9, '10': 'answersJson'},
    {'1': 'team_create', '3': 4, '4': 1, '5': 9, '10': 'teamCreate'},
    {'1': 'team_code', '3': 5, '4': 1, '5': 9, '10': 'teamCode'},
  ],
};

/// Descriptor for `RegisterEventRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List registerEventRequestDescriptor = $convert.base64Decode(
    'ChRSZWdpc3RlckV2ZW50UmVxdWVzdBIZCghldmVudF9pZBgBIAEoCVIHZXZlbnRJZBIkCg50aW'
    'NrZXRfdHlwZV9pZBgCIAEoCVIMdGlja2V0VHlwZUlkEiEKDGFuc3dlcnNfanNvbhgDIAEoCVIL'
    'YW5zd2Vyc0pzb24SHwoLdGVhbV9jcmVhdGUYBCABKAlSCnRlYW1DcmVhdGUSGwoJdGVhbV9jb2'
    'RlGAUgASgJUgh0ZWFtQ29kZQ==');

@$core.Deprecated('Use registerEventResponseDescriptor instead')
const RegisterEventResponse$json = {
  '1': 'RegisterEventResponse',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
    {
      '1': 'waitlist_position',
      '3': 2,
      '4': 1,
      '5': 5,
      '10': 'waitlistPosition'
    },
    {'1': 'registration_id', '3': 3, '4': 1, '5': 9, '10': 'registrationId'},
  ],
};

/// Descriptor for `RegisterEventResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List registerEventResponseDescriptor = $convert.base64Decode(
    'ChVSZWdpc3RlckV2ZW50UmVzcG9uc2USFgoGc3RhdHVzGAEgASgJUgZzdGF0dXMSKwoRd2FpdG'
    'xpc3RfcG9zaXRpb24YAiABKAVSEHdhaXRsaXN0UG9zaXRpb24SJwoPcmVnaXN0cmF0aW9uX2lk'
    'GAMgASgJUg5yZWdpc3RyYXRpb25JZA==');

@$core.Deprecated('Use cancelRegistrationRequestDescriptor instead')
const CancelRegistrationRequest$json = {
  '1': 'CancelRegistrationRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
  ],
};

/// Descriptor for `CancelRegistrationRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelRegistrationRequestDescriptor =
    $convert.base64Decode(
        'ChlDYW5jZWxSZWdpc3RyYXRpb25SZXF1ZXN0EhkKCGV2ZW50X2lkGAEgASgJUgdldmVudElk');

@$core.Deprecated('Use cancelRegistrationResponseDescriptor instead')
const CancelRegistrationResponse$json = {
  '1': 'CancelRegistrationResponse',
};

/// Descriptor for `CancelRegistrationResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelRegistrationResponseDescriptor =
    $convert.base64Decode('ChpDYW5jZWxSZWdpc3RyYXRpb25SZXNwb25zZQ==');

@$core.Deprecated('Use decideRegistrationRequestDescriptor instead')
const DecideRegistrationRequest$json = {
  '1': 'DecideRegistrationRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'accept', '3': 3, '4': 1, '5': 8, '10': 'accept'},
    {'1': 'registration_id', '3': 4, '4': 1, '5': 9, '10': 'registrationId'},
  ],
};

/// Descriptor for `DecideRegistrationRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List decideRegistrationRequestDescriptor = $convert.base64Decode(
    'ChlEZWNpZGVSZWdpc3RyYXRpb25SZXF1ZXN0EhkKCGV2ZW50X2lkGAEgASgJUgdldmVudElkEh'
    'cKB3VzZXJfaWQYAiABKAlSBnVzZXJJZBIWCgZhY2NlcHQYAyABKAhSBmFjY2VwdBInCg9yZWdp'
    'c3RyYXRpb25faWQYBCABKAlSDnJlZ2lzdHJhdGlvbklk');

@$core.Deprecated('Use decideRegistrationResponseDescriptor instead')
const DecideRegistrationResponse$json = {
  '1': 'DecideRegistrationResponse',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `DecideRegistrationResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List decideRegistrationResponseDescriptor =
    $convert.base64Decode(
        'ChpEZWNpZGVSZWdpc3RyYXRpb25SZXNwb25zZRIWCgZzdGF0dXMYASABKAlSBnN0YXR1cw==');

@$core.Deprecated('Use myTicketsRequestDescriptor instead')
const MyTicketsRequest$json = {
  '1': 'MyTicketsRequest',
};

/// Descriptor for `MyTicketsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myTicketsRequestDescriptor =
    $convert.base64Decode('ChBNeVRpY2tldHNSZXF1ZXN0');

@$core.Deprecated('Use myTicketsResponseDescriptor instead')
const MyTicketsResponse$json = {
  '1': 'MyTicketsResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `MyTicketsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myTicketsResponseDescriptor = $convert
    .base64Decode('ChFNeVRpY2tldHNSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use eventTicketRequestDescriptor instead')
const EventTicketRequest$json = {
  '1': 'EventTicketRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
  ],
};

/// Descriptor for `EventTicketRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventTicketRequestDescriptor =
    $convert.base64Decode(
        'ChJFdmVudFRpY2tldFJlcXVlc3QSGQoIZXZlbnRfaWQYASABKAlSB2V2ZW50SWQ=');

@$core.Deprecated('Use eventTicketResponseDescriptor instead')
const EventTicketResponse$json = {
  '1': 'EventTicketResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `EventTicketResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventTicketResponseDescriptor = $convert
    .base64Decode('ChNFdmVudFRpY2tldFJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use publicEventRequestDescriptor instead')
const PublicEventRequest$json = {
  '1': 'PublicEventRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
  ],
};

/// Descriptor for `PublicEventRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List publicEventRequestDescriptor =
    $convert.base64Decode(
        'ChJQdWJsaWNFdmVudFJlcXVlc3QSGQoIZXZlbnRfaWQYASABKAlSB2V2ZW50SWQ=');

@$core.Deprecated('Use publicEventResponseDescriptor instead')
const PublicEventResponse$json = {
  '1': 'PublicEventResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `PublicEventResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List publicEventResponseDescriptor = $convert
    .base64Decode('ChNQdWJsaWNFdmVudFJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use startGuestRegistrationRequestDescriptor instead')
const StartGuestRegistrationRequest$json = {
  '1': 'StartGuestRegistrationRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'email', '3': 3, '4': 1, '5': 9, '10': 'email'},
    {'1': 'ticket_type_id', '3': 4, '4': 1, '5': 9, '10': 'ticketTypeId'},
    {'1': 'answers_json', '3': 5, '4': 1, '5': 9, '10': 'answersJson'},
    {'1': 'captcha_token', '3': 6, '4': 1, '5': 9, '10': 'captchaToken'},
    {'1': 'ip_hash', '3': 7, '4': 1, '5': 9, '10': 'ipHash'},
  ],
};

/// Descriptor for `StartGuestRegistrationRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startGuestRegistrationRequestDescriptor = $convert.base64Decode(
    'Ch1TdGFydEd1ZXN0UmVnaXN0cmF0aW9uUmVxdWVzdBIZCghldmVudF9pZBgBIAEoCVIHZXZlbn'
    'RJZBISCgRuYW1lGAIgASgJUgRuYW1lEhQKBWVtYWlsGAMgASgJUgVlbWFpbBIkCg50aWNrZXRf'
    'dHlwZV9pZBgEIAEoCVIMdGlja2V0VHlwZUlkEiEKDGFuc3dlcnNfanNvbhgFIAEoCVILYW5zd2'
    'Vyc0pzb24SIwoNY2FwdGNoYV90b2tlbhgGIAEoCVIMY2FwdGNoYVRva2VuEhcKB2lwX2hhc2gY'
    'ByABKAlSBmlwSGFzaA==');

@$core.Deprecated('Use startGuestRegistrationResponseDescriptor instead')
const StartGuestRegistrationResponse$json = {
  '1': 'StartGuestRegistrationResponse',
  '2': [
    {'1': 'pending_id', '3': 1, '4': 1, '5': 9, '10': 'pendingId'},
    {'1': 'minutes', '3': 2, '4': 1, '5': 5, '10': 'minutes'},
  ],
};

/// Descriptor for `StartGuestRegistrationResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startGuestRegistrationResponseDescriptor =
    $convert.base64Decode(
        'Ch5TdGFydEd1ZXN0UmVnaXN0cmF0aW9uUmVzcG9uc2USHQoKcGVuZGluZ19pZBgBIAEoCVIJcG'
        'VuZGluZ0lkEhgKB21pbnV0ZXMYAiABKAVSB21pbnV0ZXM=');

@$core.Deprecated('Use confirmGuestRegistrationRequestDescriptor instead')
const ConfirmGuestRegistrationRequest$json = {
  '1': 'ConfirmGuestRegistrationRequest',
  '2': [
    {'1': 'pending_id', '3': 1, '4': 1, '5': 9, '10': 'pendingId'},
    {'1': 'code', '3': 2, '4': 1, '5': 9, '10': 'code'},
  ],
};

/// Descriptor for `ConfirmGuestRegistrationRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmGuestRegistrationRequestDescriptor =
    $convert.base64Decode(
        'Ch9Db25maXJtR3Vlc3RSZWdpc3RyYXRpb25SZXF1ZXN0Eh0KCnBlbmRpbmdfaWQYASABKAlSCX'
        'BlbmRpbmdJZBISCgRjb2RlGAIgASgJUgRjb2Rl');

@$core.Deprecated('Use confirmGuestRegistrationResponseDescriptor instead')
const ConfirmGuestRegistrationResponse$json = {
  '1': 'ConfirmGuestRegistrationResponse',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
    {
      '1': 'waitlist_position',
      '3': 2,
      '4': 1,
      '5': 5,
      '10': 'waitlistPosition'
    },
    {'1': 'event_id', '3': 3, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'token', '3': 4, '4': 1, '5': 9, '10': 'token'},
  ],
};

/// Descriptor for `ConfirmGuestRegistrationResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmGuestRegistrationResponseDescriptor =
    $convert.base64Decode(
        'CiBDb25maXJtR3Vlc3RSZWdpc3RyYXRpb25SZXNwb25zZRIWCgZzdGF0dXMYASABKAlSBnN0YX'
        'R1cxIrChF3YWl0bGlzdF9wb3NpdGlvbhgCIAEoBVIQd2FpdGxpc3RQb3NpdGlvbhIZCghldmVu'
        'dF9pZBgDIAEoCVIHZXZlbnRJZBIUCgV0b2tlbhgEIAEoCVIFdG9rZW4=');

@$core.Deprecated('Use guestTicketRequestDescriptor instead')
const GuestTicketRequest$json = {
  '1': 'GuestTicketRequest',
  '2': [
    {'1': 'token', '3': 1, '4': 1, '5': 9, '10': 'token'},
  ],
};

/// Descriptor for `GuestTicketRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List guestTicketRequestDescriptor = $convert
    .base64Decode('ChJHdWVzdFRpY2tldFJlcXVlc3QSFAoFdG9rZW4YASABKAlSBXRva2Vu');

@$core.Deprecated('Use guestTicketResponseDescriptor instead')
const GuestTicketResponse$json = {
  '1': 'GuestTicketResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `GuestTicketResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List guestTicketResponseDescriptor = $convert
    .base64Decode('ChNHdWVzdFRpY2tldFJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use updateGuestRegistrationRequestDescriptor instead')
const UpdateGuestRegistrationRequest$json = {
  '1': 'UpdateGuestRegistrationRequest',
  '2': [
    {'1': 'token', '3': 1, '4': 1, '5': 9, '10': 'token'},
    {'1': 'action', '3': 2, '4': 1, '5': 9, '10': 'action'},
  ],
};

/// Descriptor for `UpdateGuestRegistrationRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateGuestRegistrationRequestDescriptor =
    $convert.base64Decode(
        'Ch5VcGRhdGVHdWVzdFJlZ2lzdHJhdGlvblJlcXVlc3QSFAoFdG9rZW4YASABKAlSBXRva2VuEh'
        'YKBmFjdGlvbhgCIAEoCVIGYWN0aW9u');

@$core.Deprecated('Use updateGuestRegistrationResponseDescriptor instead')
const UpdateGuestRegistrationResponse$json = {
  '1': 'UpdateGuestRegistrationResponse',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `UpdateGuestRegistrationResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateGuestRegistrationResponseDescriptor =
    $convert.base64Decode(
        'Ch9VcGRhdGVHdWVzdFJlZ2lzdHJhdGlvblJlc3BvbnNlEhYKBnN0YXR1cxgBIAEoCVIGc3RhdH'
        'Vz');

@$core.Deprecated('Use eventManageRequestDescriptor instead')
const EventManageRequest$json = {
  '1': 'EventManageRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
  ],
};

/// Descriptor for `EventManageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventManageRequestDescriptor =
    $convert.base64Decode(
        'ChJFdmVudE1hbmFnZVJlcXVlc3QSGQoIZXZlbnRfaWQYASABKAlSB2V2ZW50SWQ=');

@$core.Deprecated('Use eventManageResponseDescriptor instead')
const EventManageResponse$json = {
  '1': 'EventManageResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
    {
      '1': 'tiers',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.EventManageResponse.TiersEntry',
      '10': 'tiers'
    },
  ],
  '3': [EventManageResponse_TiersEntry$json],
};

@$core.Deprecated('Use eventManageResponseDescriptor instead')
const EventManageResponse_TiersEntry$json = {
  '1': 'TiersEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `EventManageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventManageResponseDescriptor = $convert.base64Decode(
    'ChNFdmVudE1hbmFnZVJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24SSwoFdGllcnMYAiADKA'
    'syNS5za2lsaWVudC5jb21tdW5pdHkudjEuRXZlbnRNYW5hZ2VSZXNwb25zZS5UaWVyc0VudHJ5'
    'UgV0aWVycxo4CgpUaWVyc0VudHJ5EhAKA2tleRgBIAEoCVIDa2V5EhQKBXZhbHVlGAIgASgJUg'
    'V2YWx1ZToCOAE=');

@$core.Deprecated('Use addEventStaffRequestDescriptor instead')
const AddEventStaffRequest$json = {
  '1': 'AddEventStaffRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `AddEventStaffRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addEventStaffRequestDescriptor = $convert.base64Decode(
    'ChRBZGRFdmVudFN0YWZmUmVxdWVzdBIZCghldmVudF9pZBgBIAEoCVIHZXZlbnRJZBIaCgh1c2'
    'VybmFtZRgCIAEoCVIIdXNlcm5hbWU=');

@$core.Deprecated('Use addEventStaffResponseDescriptor instead')
const AddEventStaffResponse$json = {
  '1': 'AddEventStaffResponse',
};

/// Descriptor for `AddEventStaffResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addEventStaffResponseDescriptor =
    $convert.base64Decode('ChVBZGRFdmVudFN0YWZmUmVzcG9uc2U=');

@$core.Deprecated('Use removeEventStaffRequestDescriptor instead')
const RemoveEventStaffRequest$json = {
  '1': 'RemoveEventStaffRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `RemoveEventStaffRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeEventStaffRequestDescriptor =
    $convert.base64Decode(
        'ChdSZW1vdmVFdmVudFN0YWZmUmVxdWVzdBIZCghldmVudF9pZBgBIAEoCVIHZXZlbnRJZBIXCg'
        'd1c2VyX2lkGAIgASgJUgZ1c2VySWQ=');

@$core.Deprecated('Use removeEventStaffResponseDescriptor instead')
const RemoveEventStaffResponse$json = {
  '1': 'RemoveEventStaffResponse',
};

/// Descriptor for `RemoveEventStaffResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeEventStaffResponseDescriptor =
    $convert.base64Decode('ChhSZW1vdmVFdmVudFN0YWZmUmVzcG9uc2U=');

@$core.Deprecated('Use messageRegistrantsRequestDescriptor instead')
const MessageRegistrantsRequest$json = {
  '1': 'MessageRegistrantsRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'body', '3': 2, '4': 1, '5': 9, '10': 'body'},
  ],
};

/// Descriptor for `MessageRegistrantsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List messageRegistrantsRequestDescriptor =
    $convert.base64Decode(
        'ChlNZXNzYWdlUmVnaXN0cmFudHNSZXF1ZXN0EhkKCGV2ZW50X2lkGAEgASgJUgdldmVudElkEh'
        'IKBGJvZHkYAiABKAlSBGJvZHk=');

@$core.Deprecated('Use messageRegistrantsResponseDescriptor instead')
const MessageRegistrantsResponse$json = {
  '1': 'MessageRegistrantsResponse',
  '2': [
    {'1': 'sent', '3': 1, '4': 1, '5': 5, '10': 'sent'},
  ],
};

/// Descriptor for `MessageRegistrantsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List messageRegistrantsResponseDescriptor =
    $convert.base64Decode(
        'ChpNZXNzYWdlUmVnaXN0cmFudHNSZXNwb25zZRISCgRzZW50GAEgASgFUgRzZW50');

@$core.Deprecated('Use submitEventFeedbackRequestDescriptor instead')
const SubmitEventFeedbackRequest$json = {
  '1': 'SubmitEventFeedbackRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'rating', '3': 2, '4': 1, '5': 5, '10': 'rating'},
    {'1': 'comment', '3': 3, '4': 1, '5': 9, '10': 'comment'},
  ],
};

/// Descriptor for `SubmitEventFeedbackRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List submitEventFeedbackRequestDescriptor =
    $convert.base64Decode(
        'ChpTdWJtaXRFdmVudEZlZWRiYWNrUmVxdWVzdBIZCghldmVudF9pZBgBIAEoCVIHZXZlbnRJZB'
        'IWCgZyYXRpbmcYAiABKAVSBnJhdGluZxIYCgdjb21tZW50GAMgASgJUgdjb21tZW50');

@$core.Deprecated('Use submitEventFeedbackResponseDescriptor instead')
const SubmitEventFeedbackResponse$json = {
  '1': 'SubmitEventFeedbackResponse',
};

/// Descriptor for `SubmitEventFeedbackResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List submitEventFeedbackResponseDescriptor =
    $convert.base64Decode('ChtTdWJtaXRFdmVudEZlZWRiYWNrUmVzcG9uc2U=');

@$core.Deprecated('Use checkInScanRequestDescriptor instead')
const CheckInScanRequest$json = {
  '1': 'CheckInScanRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'session_id', '3': 2, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'payload', '3': 3, '4': 1, '5': 9, '10': 'payload'},
  ],
};

/// Descriptor for `CheckInScanRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkInScanRequestDescriptor = $convert.base64Decode(
    'ChJDaGVja0luU2NhblJlcXVlc3QSGQoIZXZlbnRfaWQYASABKAlSB2V2ZW50SWQSHQoKc2Vzc2'
    'lvbl9pZBgCIAEoCVIJc2Vzc2lvbklkEhgKB3BheWxvYWQYAyABKAlSB3BheWxvYWQ=');

@$core.Deprecated('Use checkInScanResponseDescriptor instead')
const CheckInScanResponse$json = {
  '1': 'CheckInScanResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `CheckInScanResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkInScanResponseDescriptor = $convert
    .base64Decode('ChNDaGVja0luU2NhblJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use checkInSearchRequestDescriptor instead')
const CheckInSearchRequest$json = {
  '1': 'CheckInSearchRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'query', '3': 2, '4': 1, '5': 9, '10': 'query'},
  ],
};

/// Descriptor for `CheckInSearchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkInSearchRequestDescriptor = $convert.base64Decode(
    'ChRDaGVja0luU2VhcmNoUmVxdWVzdBIZCghldmVudF9pZBgBIAEoCVIHZXZlbnRJZBIUCgVxdW'
    'VyeRgCIAEoCVIFcXVlcnk=');

@$core.Deprecated('Use checkInSearchResponseDescriptor instead')
const CheckInSearchResponse$json = {
  '1': 'CheckInSearchResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `CheckInSearchResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkInSearchResponseDescriptor =
    $convert.base64Decode(
        'ChVDaGVja0luU2VhcmNoUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use checkInPersonRequestDescriptor instead')
const CheckInPersonRequest$json = {
  '1': 'CheckInPersonRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'session_id', '3': 2, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'user_id', '3': 3, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `CheckInPersonRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkInPersonRequestDescriptor = $convert.base64Decode(
    'ChRDaGVja0luUGVyc29uUmVxdWVzdBIZCghldmVudF9pZBgBIAEoCVIHZXZlbnRJZBIdCgpzZX'
    'NzaW9uX2lkGAIgASgJUglzZXNzaW9uSWQSFwoHdXNlcl9pZBgDIAEoCVIGdXNlcklk');

@$core.Deprecated('Use checkInPersonResponseDescriptor instead')
const CheckInPersonResponse$json = {
  '1': 'CheckInPersonResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `CheckInPersonResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkInPersonResponseDescriptor =
    $convert.base64Decode(
        'ChVDaGVja0luUGVyc29uUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use checkInEmailRequestDescriptor instead')
const CheckInEmailRequest$json = {
  '1': 'CheckInEmailRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'session_id', '3': 2, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'email', '3': 3, '4': 1, '5': 9, '10': 'email'},
  ],
};

/// Descriptor for `CheckInEmailRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkInEmailRequestDescriptor = $convert.base64Decode(
    'ChNDaGVja0luRW1haWxSZXF1ZXN0EhkKCGV2ZW50X2lkGAEgASgJUgdldmVudElkEh0KCnNlc3'
    'Npb25faWQYAiABKAlSCXNlc3Npb25JZBIUCgVlbWFpbBgDIAEoCVIFZW1haWw=');

@$core.Deprecated('Use checkInEmailResponseDescriptor instead')
const CheckInEmailResponse$json = {
  '1': 'CheckInEmailResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `CheckInEmailResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkInEmailResponseDescriptor = $convert
    .base64Decode('ChRDaGVja0luRW1haWxSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use eventHeadcountRequestDescriptor instead')
const EventHeadcountRequest$json = {
  '1': 'EventHeadcountRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'session_id', '3': 2, '4': 1, '5': 9, '10': 'sessionId'},
  ],
};

/// Descriptor for `EventHeadcountRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventHeadcountRequestDescriptor = $convert.base64Decode(
    'ChVFdmVudEhlYWRjb3VudFJlcXVlc3QSGQoIZXZlbnRfaWQYASABKAlSB2V2ZW50SWQSHQoKc2'
    'Vzc2lvbl9pZBgCIAEoCVIJc2Vzc2lvbklk');

@$core.Deprecated('Use eventHeadcountResponseDescriptor instead')
const EventHeadcountResponse$json = {
  '1': 'EventHeadcountResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `EventHeadcountResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventHeadcountResponseDescriptor =
    $convert.base64Decode(
        'ChZFdmVudEhlYWRjb3VudFJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use societyEventCodeRequestDescriptor instead')
const SocietyEventCodeRequest$json = {
  '1': 'SocietyEventCodeRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
  ],
};

/// Descriptor for `SocietyEventCodeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyEventCodeRequestDescriptor =
    $convert.base64Decode(
        'ChdTb2NpZXR5RXZlbnRDb2RlUmVxdWVzdBIZCghldmVudF9pZBgBIAEoCVIHZXZlbnRJZA==');

@$core.Deprecated('Use societyEventCodeResponseDescriptor instead')
const SocietyEventCodeResponse$json = {
  '1': 'SocietyEventCodeResponse',
  '2': [
    {'1': 'token', '3': 1, '4': 1, '5': 9, '10': 'token'},
    {'1': 'changes_at', '3': 2, '4': 1, '5': 9, '10': 'changesAt'},
  ],
};

/// Descriptor for `SocietyEventCodeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyEventCodeResponseDescriptor =
    $convert.base64Decode(
        'ChhTb2NpZXR5RXZlbnRDb2RlUmVzcG9uc2USFAoFdG9rZW4YASABKAlSBXRva2VuEh0KCmNoYW'
        '5nZXNfYXQYAiABKAlSCWNoYW5nZXNBdA==');

@$core.Deprecated('Use selfCheckInRequestDescriptor instead')
const SelfCheckInRequest$json = {
  '1': 'SelfCheckInRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'token', '3': 2, '4': 1, '5': 9, '10': 'token'},
  ],
};

/// Descriptor for `SelfCheckInRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List selfCheckInRequestDescriptor = $convert.base64Decode(
    'ChJTZWxmQ2hlY2tJblJlcXVlc3QSGQoIZXZlbnRfaWQYASABKAlSB2V2ZW50SWQSFAoFdG9rZW'
    '4YAiABKAlSBXRva2Vu');

@$core.Deprecated('Use selfCheckInResponseDescriptor instead')
const SelfCheckInResponse$json = {
  '1': 'SelfCheckInResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `SelfCheckInResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List selfCheckInResponseDescriptor = $convert
    .base64Decode('ChNTZWxmQ2hlY2tJblJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use closeoutPageRequestDescriptor instead')
const CloseoutPageRequest$json = {
  '1': 'CloseoutPageRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
  ],
};

/// Descriptor for `CloseoutPageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List closeoutPageRequestDescriptor =
    $convert.base64Decode(
        'ChNDbG9zZW91dFBhZ2VSZXF1ZXN0EhkKCGV2ZW50X2lkGAEgASgJUgdldmVudElk');

@$core.Deprecated('Use closeoutPageResponseDescriptor instead')
const CloseoutPageResponse$json = {
  '1': 'CloseoutPageResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
    {
      '1': 'tiers',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.CloseoutPageResponse.TiersEntry',
      '10': 'tiers'
    },
  ],
  '3': [CloseoutPageResponse_TiersEntry$json],
};

@$core.Deprecated('Use closeoutPageResponseDescriptor instead')
const CloseoutPageResponse_TiersEntry$json = {
  '1': 'TiersEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `CloseoutPageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List closeoutPageResponseDescriptor = $convert.base64Decode(
    'ChRDbG9zZW91dFBhZ2VSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29uEkwKBXRpZXJzGAIgAy'
    'gLMjYuc2tpbGllbnQuY29tbXVuaXR5LnYxLkNsb3Nlb3V0UGFnZVJlc3BvbnNlLlRpZXJzRW50'
    'cnlSBXRpZXJzGjgKClRpZXJzRW50cnkSEAoDa2V5GAEgASgJUgNrZXkSFAoFdmFsdWUYAiABKA'
    'lSBXZhbHVlOgI4AQ==');

@$core.Deprecated('Use fixAttendanceRequestDescriptor instead')
const FixAttendanceRequest$json = {
  '1': 'FixAttendanceRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'session_id', '3': 2, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'user_id', '3': 3, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'present', '3': 4, '4': 1, '5': 8, '10': 'present'},
    {'1': 'reason', '3': 5, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `FixAttendanceRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fixAttendanceRequestDescriptor = $convert.base64Decode(
    'ChRGaXhBdHRlbmRhbmNlUmVxdWVzdBIZCghldmVudF9pZBgBIAEoCVIHZXZlbnRJZBIdCgpzZX'
    'NzaW9uX2lkGAIgASgJUglzZXNzaW9uSWQSFwoHdXNlcl9pZBgDIAEoCVIGdXNlcklkEhgKB3By'
    'ZXNlbnQYBCABKAhSB3ByZXNlbnQSFgoGcmVhc29uGAUgASgJUgZyZWFzb24=');

@$core.Deprecated('Use fixAttendanceResponseDescriptor instead')
const FixAttendanceResponse$json = {
  '1': 'FixAttendanceResponse',
};

/// Descriptor for `FixAttendanceResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fixAttendanceResponseDescriptor =
    $convert.base64Decode('ChVGaXhBdHRlbmRhbmNlUmVzcG9uc2U=');

@$core.Deprecated('Use setEventResultRequestDescriptor instead')
const SetEventResultRequest$json = {
  '1': 'SetEventResultRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'team_id', '3': 3, '4': 1, '5': 9, '10': 'teamId'},
    {'1': 'place', '3': 4, '4': 1, '5': 5, '10': 'place'},
    {'1': 'label', '3': 5, '4': 1, '5': 9, '10': 'label'},
  ],
};

/// Descriptor for `SetEventResultRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setEventResultRequestDescriptor = $convert.base64Decode(
    'ChVTZXRFdmVudFJlc3VsdFJlcXVlc3QSGQoIZXZlbnRfaWQYASABKAlSB2V2ZW50SWQSFwoHdX'
    'Nlcl9pZBgCIAEoCVIGdXNlcklkEhcKB3RlYW1faWQYAyABKAlSBnRlYW1JZBIUCgVwbGFjZRgE'
    'IAEoBVIFcGxhY2USFAoFbGFiZWwYBSABKAlSBWxhYmVs');

@$core.Deprecated('Use setEventResultResponseDescriptor instead')
const SetEventResultResponse$json = {
  '1': 'SetEventResultResponse',
};

/// Descriptor for `SetEventResultResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setEventResultResponseDescriptor =
    $convert.base64Decode('ChZTZXRFdmVudFJlc3VsdFJlc3BvbnNl');

@$core.Deprecated('Use logVolunteerHoursRequestDescriptor instead')
const LogVolunteerHoursRequest$json = {
  '1': 'LogVolunteerHoursRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'hours', '3': 3, '4': 1, '5': 1, '10': 'hours'},
  ],
};

/// Descriptor for `LogVolunteerHoursRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List logVolunteerHoursRequestDescriptor =
    $convert.base64Decode(
        'ChhMb2dWb2x1bnRlZXJIb3Vyc1JlcXVlc3QSGQoIZXZlbnRfaWQYASABKAlSB2V2ZW50SWQSFw'
        'oHdXNlcl9pZBgCIAEoCVIGdXNlcklkEhQKBWhvdXJzGAMgASgBUgVob3Vycw==');

@$core.Deprecated('Use logVolunteerHoursResponseDescriptor instead')
const LogVolunteerHoursResponse$json = {
  '1': 'LogVolunteerHoursResponse',
};

/// Descriptor for `LogVolunteerHoursResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List logVolunteerHoursResponseDescriptor =
    $convert.base64Decode('ChlMb2dWb2x1bnRlZXJIb3Vyc1Jlc3BvbnNl');

@$core.Deprecated('Use issueEventEntriesRequestDescriptor instead')
const IssueEventEntriesRequest$json = {
  '1': 'IssueEventEntriesRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
  ],
};

/// Descriptor for `IssueEventEntriesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List issueEventEntriesRequestDescriptor =
    $convert.base64Decode(
        'ChhJc3N1ZUV2ZW50RW50cmllc1JlcXVlc3QSGQoIZXZlbnRfaWQYASABKAlSB2V2ZW50SWQ=');

@$core.Deprecated('Use issueEventEntriesResponseDescriptor instead')
const IssueEventEntriesResponse$json = {
  '1': 'IssueEventEntriesResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `IssueEventEntriesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List issueEventEntriesResponseDescriptor =
    $convert.base64Decode(
        'ChlJc3N1ZUV2ZW50RW50cmllc1Jlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use eventAttendeesRowsRequestDescriptor instead')
const EventAttendeesRowsRequest$json = {
  '1': 'EventAttendeesRowsRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
  ],
};

/// Descriptor for `EventAttendeesRowsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventAttendeesRowsRequestDescriptor =
    $convert.base64Decode(
        'ChlFdmVudEF0dGVuZGVlc1Jvd3NSZXF1ZXN0EhkKCGV2ZW50X2lkGAEgASgJUgdldmVudElk');

@$core.Deprecated('Use eventAttendeesRowsResponseDescriptor instead')
const EventAttendeesRowsResponse$json = {
  '1': 'EventAttendeesRowsResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `EventAttendeesRowsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventAttendeesRowsResponseDescriptor =
    $convert.base64Decode(
        'ChpFdmVudEF0dGVuZGVlc1Jvd3NSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use proposePaymentMethodRequestDescriptor instead')
const ProposePaymentMethodRequest$json = {
  '1': 'ProposePaymentMethodRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'action', '3': 2, '4': 1, '5': 9, '10': 'action'},
    {'1': 'replaces_id', '3': 3, '4': 1, '5': 9, '10': 'replacesId'},
    {'1': 'kind', '3': 4, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'bank_name', '3': 5, '4': 1, '5': 9, '10': 'bankName'},
    {'1': 'account_title', '3': 6, '4': 1, '5': 9, '10': 'accountTitle'},
    {'1': 'account_number', '3': 7, '4': 1, '5': 9, '10': 'accountNumber'},
  ],
};

/// Descriptor for `ProposePaymentMethodRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List proposePaymentMethodRequestDescriptor = $convert.base64Decode(
    'ChtQcm9wb3NlUGF5bWVudE1ldGhvZFJlcXVlc3QSHQoKc29jaWV0eV9pZBgBIAEoCVIJc29jaW'
    'V0eUlkEhYKBmFjdGlvbhgCIAEoCVIGYWN0aW9uEh8KC3JlcGxhY2VzX2lkGAMgASgJUgpyZXBs'
    'YWNlc0lkEhIKBGtpbmQYBCABKAlSBGtpbmQSGwoJYmFua19uYW1lGAUgASgJUghiYW5rTmFtZR'
    'IjCg1hY2NvdW50X3RpdGxlGAYgASgJUgxhY2NvdW50VGl0bGUSJQoOYWNjb3VudF9udW1iZXIY'
    'ByABKAlSDWFjY291bnROdW1iZXI=');

@$core.Deprecated('Use proposePaymentMethodResponseDescriptor instead')
const ProposePaymentMethodResponse$json = {
  '1': 'ProposePaymentMethodResponse',
  '2': [
    {'1': 'method_id', '3': 1, '4': 1, '5': 9, '10': 'methodId'},
  ],
};

/// Descriptor for `ProposePaymentMethodResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List proposePaymentMethodResponseDescriptor =
    $convert.base64Decode(
        'ChxQcm9wb3NlUGF5bWVudE1ldGhvZFJlc3BvbnNlEhsKCW1ldGhvZF9pZBgBIAEoCVIIbWV0aG'
        '9kSWQ=');

@$core.Deprecated('Use confirmPaymentMethodRequestDescriptor instead')
const ConfirmPaymentMethodRequest$json = {
  '1': 'ConfirmPaymentMethodRequest',
  '2': [
    {'1': 'method_id', '3': 1, '4': 1, '5': 9, '10': 'methodId'},
    {'1': 'accept', '3': 2, '4': 1, '5': 8, '10': 'accept'},
  ],
};

/// Descriptor for `ConfirmPaymentMethodRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmPaymentMethodRequestDescriptor =
    $convert.base64Decode(
        'ChtDb25maXJtUGF5bWVudE1ldGhvZFJlcXVlc3QSGwoJbWV0aG9kX2lkGAEgASgJUghtZXRob2'
        'RJZBIWCgZhY2NlcHQYAiABKAhSBmFjY2VwdA==');

@$core.Deprecated('Use confirmPaymentMethodResponseDescriptor instead')
const ConfirmPaymentMethodResponse$json = {
  '1': 'ConfirmPaymentMethodResponse',
};

/// Descriptor for `ConfirmPaymentMethodResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmPaymentMethodResponseDescriptor =
    $convert.base64Decode('ChxDb25maXJtUGF5bWVudE1ldGhvZFJlc3BvbnNl');

@$core.Deprecated('Use paymentDetailsPageRequestDescriptor instead')
const PaymentDetailsPageRequest$json = {
  '1': 'PaymentDetailsPageRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
  ],
};

/// Descriptor for `PaymentDetailsPageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List paymentDetailsPageRequestDescriptor =
    $convert.base64Decode(
        'ChlQYXltZW50RGV0YWlsc1BhZ2VSZXF1ZXN0Eh0KCnNvY2lldHlfaWQYASABKAlSCXNvY2lldH'
        'lJZA==');

@$core.Deprecated('Use paymentDetailsPageResponseDescriptor instead')
const PaymentDetailsPageResponse$json = {
  '1': 'PaymentDetailsPageResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `PaymentDetailsPageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List paymentDetailsPageResponseDescriptor =
    $convert.base64Decode(
        'ChpQYXltZW50RGV0YWlsc1BhZ2VSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use ticketPaymentRequestDescriptor instead')
const TicketPaymentRequest$json = {
  '1': 'TicketPaymentRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
  ],
};

/// Descriptor for `TicketPaymentRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ticketPaymentRequestDescriptor =
    $convert.base64Decode(
        'ChRUaWNrZXRQYXltZW50UmVxdWVzdBIZCghldmVudF9pZBgBIAEoCVIHZXZlbnRJZA==');

@$core.Deprecated('Use ticketPaymentResponseDescriptor instead')
const TicketPaymentResponse$json = {
  '1': 'TicketPaymentResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `TicketPaymentResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ticketPaymentResponseDescriptor =
    $convert.base64Decode(
        'ChVUaWNrZXRQYXltZW50UmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use submitReceiptRequestDescriptor instead')
const SubmitReceiptRequest$json = {
  '1': 'SubmitReceiptRequest',
  '2': [
    {'1': 'registration_id', '3': 1, '4': 1, '5': 9, '10': 'registrationId'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'hash', '3': 3, '4': 1, '5': 9, '10': 'hash'},
    {'1': 'phash', '3': 4, '4': 1, '5': 9, '10': 'phash'},
    {'1': 'transaction_id', '3': 5, '4': 1, '5': 9, '10': 'transactionId'},
  ],
};

/// Descriptor for `SubmitReceiptRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List submitReceiptRequestDescriptor = $convert.base64Decode(
    'ChRTdWJtaXRSZWNlaXB0UmVxdWVzdBInCg9yZWdpc3RyYXRpb25faWQYASABKAlSDnJlZ2lzdH'
    'JhdGlvbklkEhIKBHBhdGgYAiABKAlSBHBhdGgSEgoEaGFzaBgDIAEoCVIEaGFzaBIUCgVwaGFz'
    'aBgEIAEoCVIFcGhhc2gSJQoOdHJhbnNhY3Rpb25faWQYBSABKAlSDXRyYW5zYWN0aW9uSWQ=');

@$core.Deprecated('Use submitReceiptResponseDescriptor instead')
const SubmitReceiptResponse$json = {
  '1': 'SubmitReceiptResponse',
};

/// Descriptor for `SubmitReceiptResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List submitReceiptResponseDescriptor =
    $convert.base64Decode('ChVTdWJtaXRSZWNlaXB0UmVzcG9uc2U=');

@$core.Deprecated('Use paymentsReviewRequestDescriptor instead')
const PaymentsReviewRequest$json = {
  '1': 'PaymentsReviewRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
  ],
};

/// Descriptor for `PaymentsReviewRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List paymentsReviewRequestDescriptor =
    $convert.base64Decode(
        'ChVQYXltZW50c1Jldmlld1JlcXVlc3QSGQoIZXZlbnRfaWQYASABKAlSB2V2ZW50SWQ=');

@$core.Deprecated('Use paymentsReviewResponseDescriptor instead')
const PaymentsReviewResponse$json = {
  '1': 'PaymentsReviewResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `PaymentsReviewResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List paymentsReviewResponseDescriptor =
    $convert.base64Decode(
        'ChZQYXltZW50c1Jldmlld1Jlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use reviewPaymentRequestDescriptor instead')
const ReviewPaymentRequest$json = {
  '1': 'ReviewPaymentRequest',
  '2': [
    {'1': 'payment_id', '3': 1, '4': 1, '5': 9, '10': 'paymentId'},
    {'1': 'approve', '3': 2, '4': 1, '5': 8, '10': 'approve'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `ReviewPaymentRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reviewPaymentRequestDescriptor = $convert.base64Decode(
    'ChRSZXZpZXdQYXltZW50UmVxdWVzdBIdCgpwYXltZW50X2lkGAEgASgJUglwYXltZW50SWQSGA'
    'oHYXBwcm92ZRgCIAEoCFIHYXBwcm92ZRIWCgZyZWFzb24YAyABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use reviewPaymentResponseDescriptor instead')
const ReviewPaymentResponse$json = {
  '1': 'ReviewPaymentResponse',
};

/// Descriptor for `ReviewPaymentResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reviewPaymentResponseDescriptor =
    $convert.base64Decode('ChVSZXZpZXdQYXltZW50UmVzcG9uc2U=');

@$core.Deprecated('Use raisePaymentIssueRequestDescriptor instead')
const RaisePaymentIssueRequest$json = {
  '1': 'RaisePaymentIssueRequest',
  '2': [
    {'1': 'registration_id', '3': 1, '4': 1, '5': 9, '10': 'registrationId'},
  ],
};

/// Descriptor for `RaisePaymentIssueRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List raisePaymentIssueRequestDescriptor =
    $convert.base64Decode(
        'ChhSYWlzZVBheW1lbnRJc3N1ZVJlcXVlc3QSJwoPcmVnaXN0cmF0aW9uX2lkGAEgASgJUg5yZW'
        'dpc3RyYXRpb25JZA==');

@$core.Deprecated('Use raisePaymentIssueResponseDescriptor instead')
const RaisePaymentIssueResponse$json = {
  '1': 'RaisePaymentIssueResponse',
};

/// Descriptor for `RaisePaymentIssueResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List raisePaymentIssueResponseDescriptor =
    $convert.base64Decode('ChlSYWlzZVBheW1lbnRJc3N1ZVJlc3BvbnNl');

@$core.Deprecated('Use markRefundSentRequestDescriptor instead')
const MarkRefundSentRequest$json = {
  '1': 'MarkRefundSentRequest',
  '2': [
    {'1': 'payment_id', '3': 1, '4': 1, '5': 9, '10': 'paymentId'},
    {'1': 'note', '3': 2, '4': 1, '5': 9, '10': 'note'},
  ],
};

/// Descriptor for `MarkRefundSentRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markRefundSentRequestDescriptor = $convert.base64Decode(
    'ChVNYXJrUmVmdW5kU2VudFJlcXVlc3QSHQoKcGF5bWVudF9pZBgBIAEoCVIJcGF5bWVudElkEh'
    'IKBG5vdGUYAiABKAlSBG5vdGU=');

@$core.Deprecated('Use markRefundSentResponseDescriptor instead')
const MarkRefundSentResponse$json = {
  '1': 'MarkRefundSentResponse',
};

/// Descriptor for `MarkRefundSentResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markRefundSentResponseDescriptor =
    $convert.base64Decode('ChZNYXJrUmVmdW5kU2VudFJlc3BvbnNl');

@$core.Deprecated('Use confirmRefundRequestDescriptor instead')
const ConfirmRefundRequest$json = {
  '1': 'ConfirmRefundRequest',
  '2': [
    {'1': 'payment_id', '3': 1, '4': 1, '5': 9, '10': 'paymentId'},
    {'1': 'received', '3': 2, '4': 1, '5': 8, '10': 'received'},
  ],
};

/// Descriptor for `ConfirmRefundRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmRefundRequestDescriptor = $convert.base64Decode(
    'ChRDb25maXJtUmVmdW5kUmVxdWVzdBIdCgpwYXltZW50X2lkGAEgASgJUglwYXltZW50SWQSGg'
    'oIcmVjZWl2ZWQYAiABKAhSCHJlY2VpdmVk');

@$core.Deprecated('Use confirmRefundResponseDescriptor instead')
const ConfirmRefundResponse$json = {
  '1': 'ConfirmRefundResponse',
};

/// Descriptor for `ConfirmRefundResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmRefundResponseDescriptor =
    $convert.base64Decode('ChVDb25maXJtUmVmdW5kUmVzcG9uc2U=');

@$core.Deprecated('Use societyCardsRequestDescriptor instead')
const SocietyCardsRequest$json = {
  '1': 'SocietyCardsRequest',
  '2': [
    {'1': 'society_ids', '3': 1, '4': 3, '5': 9, '10': 'societyIds'},
  ],
};

/// Descriptor for `SocietyCardsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyCardsRequestDescriptor = $convert.base64Decode(
    'ChNTb2NpZXR5Q2FyZHNSZXF1ZXN0Eh8KC3NvY2lldHlfaWRzGAEgAygJUgpzb2NpZXR5SWRz');

@$core.Deprecated('Use societyCardsResponseDescriptor instead')
const SocietyCardsResponse$json = {
  '1': 'SocietyCardsResponse',
  '2': [
    {
      '1': 'cards',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.SocietyCardsResponse.Card',
      '10': 'cards'
    },
  ],
  '3': [SocietyCardsResponse_Card$json],
};

@$core.Deprecated('Use societyCardsResponseDescriptor instead')
const SocietyCardsResponse_Card$json = {
  '1': 'Card',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'slug', '3': 3, '4': 1, '5': 9, '10': 'slug'},
    {'1': 'logo_path', '3': 4, '4': 1, '5': 9, '10': 'logoPath'},
    {'1': 'status', '3': 5, '4': 1, '5': 9, '10': 'status'},
    {'1': 'university_id', '3': 6, '4': 1, '5': 9, '10': 'universityId'},
  ],
};

/// Descriptor for `SocietyCardsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyCardsResponseDescriptor = $convert.base64Decode(
    'ChRTb2NpZXR5Q2FyZHNSZXNwb25zZRJGCgVjYXJkcxgBIAMoCzIwLnNraWxpZW50LmNvbW11bm'
    'l0eS52MS5Tb2NpZXR5Q2FyZHNSZXNwb25zZS5DYXJkUgVjYXJkcxqYAQoEQ2FyZBIOCgJpZBgB'
    'IAEoCVICaWQSEgoEbmFtZRgCIAEoCVIEbmFtZRISCgRzbHVnGAMgASgJUgRzbHVnEhsKCWxvZ2'
    '9fcGF0aBgEIAEoCVIIbG9nb1BhdGgSFgoGc3RhdHVzGAUgASgJUgZzdGF0dXMSIwoNdW5pdmVy'
    'c2l0eV9pZBgGIAEoCVIMdW5pdmVyc2l0eUlk');

@$core.Deprecated('Use canListenEventRequestDescriptor instead')
const CanListenEventRequest$json = {
  '1': 'CanListenEventRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'event_id', '3': 2, '4': 1, '5': 9, '10': 'eventId'},
  ],
};

/// Descriptor for `CanListenEventRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List canListenEventRequestDescriptor = $convert.base64Decode(
    'ChVDYW5MaXN0ZW5FdmVudFJlcXVlc3QSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklkEhkKCGV2ZW'
    '50X2lkGAIgASgJUgdldmVudElk');

@$core.Deprecated('Use canListenEventResponseDescriptor instead')
const CanListenEventResponse$json = {
  '1': 'CanListenEventResponse',
  '2': [
    {'1': 'allowed', '3': 1, '4': 1, '5': 8, '10': 'allowed'},
  ],
};

/// Descriptor for `CanListenEventResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List canListenEventResponseDescriptor =
    $convert.base64Decode(
        'ChZDYW5MaXN0ZW5FdmVudFJlc3BvbnNlEhgKB2FsbG93ZWQYASABKAhSB2FsbG93ZWQ=');

@$core.Deprecated('Use recordFactsRequestDescriptor instead')
const RecordFactsRequest$json = {
  '1': 'RecordFactsRequest',
  '2': [
    {'1': 'event_ids', '3': 1, '4': 3, '5': 9, '10': 'eventIds'},
    {'1': 'term_ids', '3': 2, '4': 3, '5': 9, '10': 'termIds'},
    {'1': 'attendee_ids', '3': 3, '4': 3, '5': 9, '10': 'attendeeIds'},
    {'1': 'society_ids', '3': 4, '4': 3, '5': 9, '10': 'societyIds'},
  ],
};

/// Descriptor for `RecordFactsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordFactsRequestDescriptor = $convert.base64Decode(
    'ChJSZWNvcmRGYWN0c1JlcXVlc3QSGwoJZXZlbnRfaWRzGAEgAygJUghldmVudElkcxIZCgh0ZX'
    'JtX2lkcxgCIAMoCVIHdGVybUlkcxIhCgxhdHRlbmRlZV9pZHMYAyADKAlSC2F0dGVuZGVlSWRz'
    'Eh8KC3NvY2lldHlfaWRzGAQgAygJUgpzb2NpZXR5SWRz');

@$core.Deprecated('Use recordFactsResponseDescriptor instead')
const RecordFactsResponse$json = {
  '1': 'RecordFactsResponse',
  '2': [
    {
      '1': 'events',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.RecordFactsResponse.Event',
      '10': 'events'
    },
    {
      '1': 'terms',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.RecordFactsResponse.Term',
      '10': 'terms'
    },
    {
      '1': 'labels',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.RecordFactsResponse.Label',
      '10': 'labels'
    },
    {
      '1': 'walk_ins',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.RecordFactsResponse.WalkIn',
      '10': 'walkIns'
    },
    {
      '1': 'societies',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.RecordFactsResponse.Society',
      '10': 'societies'
    },
  ],
  '3': [
    RecordFactsResponse_Event$json,
    RecordFactsResponse_Term$json,
    RecordFactsResponse_Label$json,
    RecordFactsResponse_WalkIn$json,
    RecordFactsResponse_Society$json
  ],
};

@$core.Deprecated('Use recordFactsResponseDescriptor instead')
const RecordFactsResponse_Event$json = {
  '1': 'Event',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'society_id', '3': 3, '4': 1, '5': 9, '10': 'societyId'},
  ],
};

@$core.Deprecated('Use recordFactsResponseDescriptor instead')
const RecordFactsResponse_Term$json = {
  '1': 'Term',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'society_id', '3': 3, '4': 1, '5': 9, '10': 'societyId'},
  ],
};

@$core.Deprecated('Use recordFactsResponseDescriptor instead')
const RecordFactsResponse_Label$json = {
  '1': 'Label',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'label', '3': 3, '4': 1, '5': 9, '10': 'label'},
  ],
};

@$core.Deprecated('Use recordFactsResponseDescriptor instead')
const RecordFactsResponse_WalkIn$json = {
  '1': 'WalkIn',
  '2': [
    {'1': 'attendee_id', '3': 1, '4': 1, '5': 9, '10': 'attendeeId'},
    {'1': 'email', '3': 2, '4': 1, '5': 9, '10': 'email'},
  ],
};

@$core.Deprecated('Use recordFactsResponseDescriptor instead')
const RecordFactsResponse_Society$json = {
  '1': 'Society',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'slug', '3': 3, '4': 1, '5': 9, '10': 'slug'},
    {'1': 'logo_path', '3': 4, '4': 1, '5': 9, '10': 'logoPath'},
    {'1': 'status', '3': 5, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `RecordFactsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordFactsResponseDescriptor = $convert.base64Decode(
    'ChNSZWNvcmRGYWN0c1Jlc3BvbnNlEkgKBmV2ZW50cxgBIAMoCzIwLnNraWxpZW50LmNvbW11bm'
    'l0eS52MS5SZWNvcmRGYWN0c1Jlc3BvbnNlLkV2ZW50UgZldmVudHMSRQoFdGVybXMYAiADKAsy'
    'Ly5za2lsaWVudC5jb21tdW5pdHkudjEuUmVjb3JkRmFjdHNSZXNwb25zZS5UZXJtUgV0ZXJtcx'
    'JICgZsYWJlbHMYAyADKAsyMC5za2lsaWVudC5jb21tdW5pdHkudjEuUmVjb3JkRmFjdHNSZXNw'
    'b25zZS5MYWJlbFIGbGFiZWxzEkwKCHdhbGtfaW5zGAQgAygLMjEuc2tpbGllbnQuY29tbXVuaX'
    'R5LnYxLlJlY29yZEZhY3RzUmVzcG9uc2UuV2Fsa0luUgd3YWxrSW5zElAKCXNvY2lldGllcxgF'
    'IAMoCzIyLnNraWxpZW50LmNvbW11bml0eS52MS5SZWNvcmRGYWN0c1Jlc3BvbnNlLlNvY2lldH'
    'lSCXNvY2lldGllcxpMCgVFdmVudBIOCgJpZBgBIAEoCVICaWQSFAoFdGl0bGUYAiABKAlSBXRp'
    'dGxlEh0KCnNvY2lldHlfaWQYAyABKAlSCXNvY2lldHlJZBpLCgRUZXJtEg4KAmlkGAEgASgJUg'
    'JpZBIUCgV0aXRsZRgCIAEoCVIFdGl0bGUSHQoKc29jaWV0eV9pZBgDIAEoCVIJc29jaWV0eUlk'
    'GlEKBUxhYmVsEhkKCGV2ZW50X2lkGAEgASgJUgdldmVudElkEhcKB3VzZXJfaWQYAiABKAlSBn'
    'VzZXJJZBIUCgVsYWJlbBgDIAEoCVIFbGFiZWwaPwoGV2Fsa0luEh8KC2F0dGVuZGVlX2lkGAEg'
    'ASgJUgphdHRlbmRlZUlkEhQKBWVtYWlsGAIgASgJUgVlbWFpbBp2CgdTb2NpZXR5Eg4KAmlkGA'
    'EgASgJUgJpZBISCgRuYW1lGAIgASgJUgRuYW1lEhIKBHNsdWcYAyABKAlSBHNsdWcSGwoJbG9n'
    'b19wYXRoGAQgASgJUghsb2dvUGF0aBIWCgZzdGF0dXMYBSABKAlSBnN0YXR1cw==');

@$core.Deprecated('Use guestContactsRequestDescriptor instead')
const GuestContactsRequest$json = {
  '1': 'GuestContactsRequest',
  '2': [
    {'1': 'registration_ids', '3': 1, '4': 3, '5': 9, '10': 'registrationIds'},
  ],
};

/// Descriptor for `GuestContactsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List guestContactsRequestDescriptor = $convert.base64Decode(
    'ChRHdWVzdENvbnRhY3RzUmVxdWVzdBIpChByZWdpc3RyYXRpb25faWRzGAEgAygJUg9yZWdpc3'
    'RyYXRpb25JZHM=');

@$core.Deprecated('Use guestContactsResponseDescriptor instead')
const GuestContactsResponse$json = {
  '1': 'GuestContactsResponse',
  '2': [
    {
      '1': 'guests',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.GuestContactsResponse.Guest',
      '10': 'guests'
    },
  ],
  '3': [GuestContactsResponse_Guest$json],
};

@$core.Deprecated('Use guestContactsResponseDescriptor instead')
const GuestContactsResponse_Guest$json = {
  '1': 'Guest',
  '2': [
    {'1': 'registration_id', '3': 1, '4': 1, '5': 9, '10': 'registrationId'},
    {'1': 'event_id', '3': 2, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'email', '3': 3, '4': 1, '5': 9, '10': 'email'},
    {'1': 'name', '3': 4, '4': 1, '5': 9, '10': 'name'},
    {'1': 'event_title', '3': 5, '4': 1, '5': 9, '10': 'eventTitle'},
    {'1': 'starts_at', '3': 6, '4': 1, '5': 9, '10': 'startsAt'},
    {'1': 'ends_at', '3': 7, '4': 1, '5': 9, '10': 'endsAt'},
    {'1': 'location', '3': 8, '4': 1, '5': 9, '10': 'location'},
    {'1': 'link', '3': 9, '4': 1, '5': 9, '10': 'link'},
    {'1': 'host', '3': 10, '4': 1, '5': 9, '10': 'host'},
    {'1': 'status', '3': 11, '4': 1, '5': 9, '10': 'status'},
    {
      '1': 'waitlist_position',
      '3': 12,
      '4': 1,
      '5': 5,
      '10': 'waitlistPosition'
    },
    {'1': 'token', '3': 13, '4': 1, '5': 9, '10': 'token'},
    {'1': 'emails_off', '3': 14, '4': 1, '5': 8, '10': 'emailsOff'},
    {'1': 'event_cancelled', '3': 15, '4': 1, '5': 8, '10': 'eventCancelled'},
  ],
};

/// Descriptor for `GuestContactsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List guestContactsResponseDescriptor = $convert.base64Decode(
    'ChVHdWVzdENvbnRhY3RzUmVzcG9uc2USSgoGZ3Vlc3RzGAEgAygLMjIuc2tpbGllbnQuY29tbX'
    'VuaXR5LnYxLkd1ZXN0Q29udGFjdHNSZXNwb25zZS5HdWVzdFIGZ3Vlc3RzGrMDCgVHdWVzdBIn'
    'Cg9yZWdpc3RyYXRpb25faWQYASABKAlSDnJlZ2lzdHJhdGlvbklkEhkKCGV2ZW50X2lkGAIgAS'
    'gJUgdldmVudElkEhQKBWVtYWlsGAMgASgJUgVlbWFpbBISCgRuYW1lGAQgASgJUgRuYW1lEh8K'
    'C2V2ZW50X3RpdGxlGAUgASgJUgpldmVudFRpdGxlEhsKCXN0YXJ0c19hdBgGIAEoCVIIc3Rhcn'
    'RzQXQSFwoHZW5kc19hdBgHIAEoCVIGZW5kc0F0EhoKCGxvY2F0aW9uGAggASgJUghsb2NhdGlv'
    'bhISCgRsaW5rGAkgASgJUgRsaW5rEhIKBGhvc3QYCiABKAlSBGhvc3QSFgoGc3RhdHVzGAsgAS'
    'gJUgZzdGF0dXMSKwoRd2FpdGxpc3RfcG9zaXRpb24YDCABKAVSEHdhaXRsaXN0UG9zaXRpb24S'
    'FAoFdG9rZW4YDSABKAlSBXRva2VuEh0KCmVtYWlsc19vZmYYDiABKAhSCWVtYWlsc09mZhInCg'
    '9ldmVudF9jYW5jZWxsZWQYDyABKAhSDmV2ZW50Q2FuY2VsbGVk');

@$core.Deprecated('Use noticeFactsRequestDescriptor instead')
const NoticeFactsRequest$json = {
  '1': 'NoticeFactsRequest',
  '2': [
    {'1': 'society_ids', '3': 1, '4': 3, '5': 9, '10': 'societyIds'},
    {'1': 'event_ids', '3': 2, '4': 3, '5': 9, '10': 'eventIds'},
    {'1': 'round_ids', '3': 3, '4': 3, '5': 9, '10': 'roundIds'},
    {'1': 'application_ids', '3': 4, '4': 3, '5': 9, '10': 'applicationIds'},
    {'1': 'payment_ids', '3': 5, '4': 3, '5': 9, '10': 'paymentIds'},
    {'1': 'message_ids', '3': 6, '4': 3, '5': 9, '10': 'messageIds'},
    {'1': 'invite_ids', '3': 7, '4': 3, '5': 9, '10': 'inviteIds'},
    {'1': 'registration_ids', '3': 8, '4': 3, '5': 9, '10': 'registrationIds'},
    {
      '1': 'officer_society_ids',
      '3': 9,
      '4': 3,
      '5': 9,
      '10': 'officerSocietyIds'
    },
    {
      '1': 'audience_society_ids',
      '3': 10,
      '4': 3,
      '5': 9,
      '10': 'audienceSocietyIds'
    },
    {
      '1': 'registrant_event_ids',
      '3': 11,
      '4': 3,
      '5': 9,
      '10': 'registrantEventIds'
    },
    {'1': 'term_ids', '3': 12, '4': 3, '5': 9, '10': 'termIds'},
  ],
};

/// Descriptor for `NoticeFactsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List noticeFactsRequestDescriptor = $convert.base64Decode(
    'ChJOb3RpY2VGYWN0c1JlcXVlc3QSHwoLc29jaWV0eV9pZHMYASADKAlSCnNvY2lldHlJZHMSGw'
    'oJZXZlbnRfaWRzGAIgAygJUghldmVudElkcxIbCglyb3VuZF9pZHMYAyADKAlSCHJvdW5kSWRz'
    'EicKD2FwcGxpY2F0aW9uX2lkcxgEIAMoCVIOYXBwbGljYXRpb25JZHMSHwoLcGF5bWVudF9pZH'
    'MYBSADKAlSCnBheW1lbnRJZHMSHwoLbWVzc2FnZV9pZHMYBiADKAlSCm1lc3NhZ2VJZHMSHQoK'
    'aW52aXRlX2lkcxgHIAMoCVIJaW52aXRlSWRzEikKEHJlZ2lzdHJhdGlvbl9pZHMYCCADKAlSD3'
    'JlZ2lzdHJhdGlvbklkcxIuChNvZmZpY2VyX3NvY2lldHlfaWRzGAkgAygJUhFvZmZpY2VyU29j'
    'aWV0eUlkcxIwChRhdWRpZW5jZV9zb2NpZXR5X2lkcxgKIAMoCVISYXVkaWVuY2VTb2NpZXR5SW'
    'RzEjAKFHJlZ2lzdHJhbnRfZXZlbnRfaWRzGAsgAygJUhJyZWdpc3RyYW50RXZlbnRJZHMSGQoI'
    'dGVybV9pZHMYDCADKAlSB3Rlcm1JZHM=');

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse$json = {
  '1': 'NoticeFactsResponse',
  '2': [
    {
      '1': 'societies',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.NoticeFactsResponse.Society',
      '10': 'societies'
    },
    {
      '1': 'events',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.NoticeFactsResponse.Event',
      '10': 'events'
    },
    {
      '1': 'rounds',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.NoticeFactsResponse.Round',
      '10': 'rounds'
    },
    {
      '1': 'applications',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.NoticeFactsResponse.Application',
      '10': 'applications'
    },
    {
      '1': 'payments',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.NoticeFactsResponse.Payment',
      '10': 'payments'
    },
    {
      '1': 'messages',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.NoticeFactsResponse.Text',
      '10': 'messages'
    },
    {
      '1': 'invites',
      '3': 7,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.NoticeFactsResponse.Text',
      '10': 'invites'
    },
    {
      '1': 'registrations',
      '3': 8,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.NoticeFactsResponse.Registration',
      '10': 'registrations'
    },
    {
      '1': 'officers',
      '3': 9,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.NoticeFactsResponse.People',
      '10': 'officers'
    },
    {
      '1': 'audiences',
      '3': 10,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.NoticeFactsResponse.People',
      '10': 'audiences'
    },
    {
      '1': 'registrants',
      '3': 11,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.NoticeFactsResponse.Registrants',
      '10': 'registrants'
    },
    {
      '1': 'terms',
      '3': 12,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.NoticeFactsResponse.Text',
      '10': 'terms'
    },
  ],
  '3': [
    NoticeFactsResponse_Society$json,
    NoticeFactsResponse_Event$json,
    NoticeFactsResponse_Round$json,
    NoticeFactsResponse_Application$json,
    NoticeFactsResponse_Payment$json,
    NoticeFactsResponse_Text$json,
    NoticeFactsResponse_Registration$json,
    NoticeFactsResponse_People$json,
    NoticeFactsResponse_Registrants$json
  ],
};

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse_Society$json = {
  '1': 'Society',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'slug', '3': 3, '4': 1, '5': 9, '10': 'slug'},
    {'1': 'status_reason', '3': 4, '4': 1, '5': 9, '10': 'statusReason'},
  ],
};

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse_Event$json = {
  '1': 'Event',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'starts_at', '3': 3, '4': 1, '5': 9, '10': 'startsAt'},
    {'1': 'cancel_reason', '3': 4, '4': 1, '5': 9, '10': 'cancelReason'},
    {'1': 'society_id', '3': 5, '4': 1, '5': 9, '10': 'societyId'},
  ],
};

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse_Round$json = {
  '1': 'Round',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'deadline', '3': 3, '4': 1, '5': 9, '10': 'deadline'},
  ],
};

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse_Application$json = {
  '1': 'Application',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'team', '3': 2, '4': 1, '5': 9, '10': 'team'},
    {'1': 'note', '3': 3, '4': 1, '5': 9, '10': 'note'},
  ],
};

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse_Payment$json = {
  '1': 'Payment',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'reference_code', '3': 2, '4': 1, '5': 9, '10': 'referenceCode'},
    {'1': 'reject_reason', '3': 3, '4': 1, '5': 9, '10': 'rejectReason'},
  ],
};

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse_Text$json = {
  '1': 'Text',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'text', '3': 2, '4': 1, '5': 9, '10': 'text'},
  ],
};

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse_Registration$json = {
  '1': 'Registration',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'paid', '3': 2, '4': 1, '5': 8, '10': 'paid'},
    {
      '1': 'waitlist_position',
      '3': 3,
      '4': 1,
      '5': 5,
      '10': 'waitlistPosition'
    },
  ],
};

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse_People$json = {
  '1': 'People',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'user_ids', '3': 2, '4': 3, '5': 9, '10': 'userIds'},
  ],
};

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse_Registrants$json = {
  '1': 'Registrants',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'user_ids', '3': 2, '4': 3, '5': 9, '10': 'userIds'},
    {'1': 'paid_user_ids', '3': 3, '4': 3, '5': 9, '10': 'paidUserIds'},
    {
      '1': 'guest_registration_ids',
      '3': 4,
      '4': 3,
      '5': 9,
      '10': 'guestRegistrationIds'
    },
  ],
};

/// Descriptor for `NoticeFactsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List noticeFactsResponseDescriptor = $convert.base64Decode(
    'ChNOb3RpY2VGYWN0c1Jlc3BvbnNlElAKCXNvY2lldGllcxgBIAMoCzIyLnNraWxpZW50LmNvbW'
    '11bml0eS52MS5Ob3RpY2VGYWN0c1Jlc3BvbnNlLlNvY2lldHlSCXNvY2lldGllcxJICgZldmVu'
    'dHMYAiADKAsyMC5za2lsaWVudC5jb21tdW5pdHkudjEuTm90aWNlRmFjdHNSZXNwb25zZS5Fdm'
    'VudFIGZXZlbnRzEkgKBnJvdW5kcxgDIAMoCzIwLnNraWxpZW50LmNvbW11bml0eS52MS5Ob3Rp'
    'Y2VGYWN0c1Jlc3BvbnNlLlJvdW5kUgZyb3VuZHMSWgoMYXBwbGljYXRpb25zGAQgAygLMjYuc2'
    'tpbGllbnQuY29tbXVuaXR5LnYxLk5vdGljZUZhY3RzUmVzcG9uc2UuQXBwbGljYXRpb25SDGFw'
    'cGxpY2F0aW9ucxJOCghwYXltZW50cxgFIAMoCzIyLnNraWxpZW50LmNvbW11bml0eS52MS5Ob3'
    'RpY2VGYWN0c1Jlc3BvbnNlLlBheW1lbnRSCHBheW1lbnRzEksKCG1lc3NhZ2VzGAYgAygLMi8u'
    'c2tpbGllbnQuY29tbXVuaXR5LnYxLk5vdGljZUZhY3RzUmVzcG9uc2UuVGV4dFIIbWVzc2FnZX'
    'MSSQoHaW52aXRlcxgHIAMoCzIvLnNraWxpZW50LmNvbW11bml0eS52MS5Ob3RpY2VGYWN0c1Jl'
    'c3BvbnNlLlRleHRSB2ludml0ZXMSXQoNcmVnaXN0cmF0aW9ucxgIIAMoCzI3LnNraWxpZW50Lm'
    'NvbW11bml0eS52MS5Ob3RpY2VGYWN0c1Jlc3BvbnNlLlJlZ2lzdHJhdGlvblINcmVnaXN0cmF0'
    'aW9ucxJNCghvZmZpY2VycxgJIAMoCzIxLnNraWxpZW50LmNvbW11bml0eS52MS5Ob3RpY2VGYW'
    'N0c1Jlc3BvbnNlLlBlb3BsZVIIb2ZmaWNlcnMSTwoJYXVkaWVuY2VzGAogAygLMjEuc2tpbGll'
    'bnQuY29tbXVuaXR5LnYxLk5vdGljZUZhY3RzUmVzcG9uc2UuUGVvcGxlUglhdWRpZW5jZXMSWA'
    'oLcmVnaXN0cmFudHMYCyADKAsyNi5za2lsaWVudC5jb21tdW5pdHkudjEuTm90aWNlRmFjdHNS'
    'ZXNwb25zZS5SZWdpc3RyYW50c1ILcmVnaXN0cmFudHMSRQoFdGVybXMYDCADKAsyLy5za2lsaW'
    'VudC5jb21tdW5pdHkudjEuTm90aWNlRmFjdHNSZXNwb25zZS5UZXh0UgV0ZXJtcxpmCgdTb2Np'
    'ZXR5Eg4KAmlkGAEgASgJUgJpZBISCgRuYW1lGAIgASgJUgRuYW1lEhIKBHNsdWcYAyABKAlSBH'
    'NsdWcSIwoNc3RhdHVzX3JlYXNvbhgEIAEoCVIMc3RhdHVzUmVhc29uGo4BCgVFdmVudBIOCgJp'
    'ZBgBIAEoCVICaWQSFAoFdGl0bGUYAiABKAlSBXRpdGxlEhsKCXN0YXJ0c19hdBgDIAEoCVIIc3'
    'RhcnRzQXQSIwoNY2FuY2VsX3JlYXNvbhgEIAEoCVIMY2FuY2VsUmVhc29uEh0KCnNvY2lldHlf'
    'aWQYBSABKAlSCXNvY2lldHlJZBpJCgVSb3VuZBIOCgJpZBgBIAEoCVICaWQSFAoFdGl0bGUYAi'
    'ABKAlSBXRpdGxlEhoKCGRlYWRsaW5lGAMgASgJUghkZWFkbGluZRpFCgtBcHBsaWNhdGlvbhIO'
    'CgJpZBgBIAEoCVICaWQSEgoEdGVhbRgCIAEoCVIEdGVhbRISCgRub3RlGAMgASgJUgRub3RlGm'
    'UKB1BheW1lbnQSDgoCaWQYASABKAlSAmlkEiUKDnJlZmVyZW5jZV9jb2RlGAIgASgJUg1yZWZl'
    'cmVuY2VDb2RlEiMKDXJlamVjdF9yZWFzb24YAyABKAlSDHJlamVjdFJlYXNvbhoqCgRUZXh0Eg'
    '4KAmlkGAEgASgJUgJpZBISCgR0ZXh0GAIgASgJUgR0ZXh0Gl8KDFJlZ2lzdHJhdGlvbhIOCgJp'
    'ZBgBIAEoCVICaWQSEgoEcGFpZBgCIAEoCFIEcGFpZBIrChF3YWl0bGlzdF9wb3NpdGlvbhgDIA'
    'EoBVIQd2FpdGxpc3RQb3NpdGlvbhpCCgZQZW9wbGUSHQoKc29jaWV0eV9pZBgBIAEoCVIJc29j'
    'aWV0eUlkEhkKCHVzZXJfaWRzGAIgAygJUgd1c2VySWRzGp0BCgtSZWdpc3RyYW50cxIZCghldm'
    'VudF9pZBgBIAEoCVIHZXZlbnRJZBIZCgh1c2VyX2lkcxgCIAMoCVIHdXNlcklkcxIiCg1wYWlk'
    'X3VzZXJfaWRzGAMgAygJUgtwYWlkVXNlcklkcxI0ChZndWVzdF9yZWdpc3RyYXRpb25faWRzGA'
    'QgAygJUhRndWVzdFJlZ2lzdHJhdGlvbklkcw==');

@$core.Deprecated('Use reportTargetsRequestDescriptor instead')
const ReportTargetsRequest$json = {
  '1': 'ReportTargetsRequest',
  '2': [
    {'1': 'viewer_id', '3': 1, '4': 1, '5': 9, '10': 'viewerId'},
    {
      '1': 'targets',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.ReportTargetsRequest.Target',
      '10': 'targets'
    },
  ],
  '3': [ReportTargetsRequest_Target$json],
};

@$core.Deprecated('Use reportTargetsRequestDescriptor instead')
const ReportTargetsRequest_Target$json = {
  '1': 'Target',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 9, '10': 'type'},
    {'1': 'id', '3': 2, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `ReportTargetsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reportTargetsRequestDescriptor = $convert.base64Decode(
    'ChRSZXBvcnRUYXJnZXRzUmVxdWVzdBIbCgl2aWV3ZXJfaWQYASABKAlSCHZpZXdlcklkEkwKB3'
    'RhcmdldHMYAiADKAsyMi5za2lsaWVudC5jb21tdW5pdHkudjEuUmVwb3J0VGFyZ2V0c1JlcXVl'
    'c3QuVGFyZ2V0Ugd0YXJnZXRzGiwKBlRhcmdldBISCgR0eXBlGAEgASgJUgR0eXBlEg4KAmlkGA'
    'IgASgJUgJpZA==');

@$core.Deprecated('Use reportTargetsResponseDescriptor instead')
const ReportTargetsResponse$json = {
  '1': 'ReportTargetsResponse',
  '2': [
    {
      '1': 'facts',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.community.v1.ReportTargetsResponse.Fact',
      '10': 'facts'
    },
  ],
  '3': [ReportTargetsResponse_Fact$json],
};

@$core.Deprecated('Use reportTargetsResponseDescriptor instead')
const ReportTargetsResponse_Fact$json = {
  '1': 'Fact',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 9, '10': 'type'},
    {'1': 'id', '3': 2, '4': 1, '5': 9, '10': 'id'},
    {'1': 'reportable', '3': 3, '4': 1, '5': 8, '10': 'reportable'},
    {'1': 'owner_id', '3': 4, '4': 1, '5': 9, '10': 'ownerId'},
    {'1': 'snapshot_json', '3': 5, '4': 1, '5': 9, '10': 'snapshotJson'},
    {'1': 'author_id', '3': 6, '4': 1, '5': 9, '10': 'authorId'},
  ],
};

/// Descriptor for `ReportTargetsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reportTargetsResponseDescriptor = $convert.base64Decode(
    'ChVSZXBvcnRUYXJnZXRzUmVzcG9uc2USRwoFZmFjdHMYASADKAsyMS5za2lsaWVudC5jb21tdW'
    '5pdHkudjEuUmVwb3J0VGFyZ2V0c1Jlc3BvbnNlLkZhY3RSBWZhY3RzGqcBCgRGYWN0EhIKBHR5'
    'cGUYASABKAlSBHR5cGUSDgoCaWQYAiABKAlSAmlkEh4KCnJlcG9ydGFibGUYAyABKAhSCnJlcG'
    '9ydGFibGUSGQoIb3duZXJfaWQYBCABKAlSB293bmVySWQSIwoNc25hcHNob3RfanNvbhgFIAEo'
    'CVIMc25hcHNob3RKc29uEhsKCWF1dGhvcl9pZBgGIAEoCVIIYXV0aG9ySWQ=');

@$core.Deprecated('Use startPaidTicketCheckoutRequestDescriptor instead')
const StartPaidTicketCheckoutRequest$json = {
  '1': 'StartPaidTicketCheckoutRequest',
  '2': [
    {'1': 'registration_id', '3': 1, '4': 1, '5': 9, '10': 'registrationId'},
    {'1': 'origin', '3': 2, '4': 1, '5': 9, '10': 'origin'},
  ],
};

/// Descriptor for `StartPaidTicketCheckoutRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startPaidTicketCheckoutRequestDescriptor =
    $convert.base64Decode(
        'Ch5TdGFydFBhaWRUaWNrZXRDaGVja291dFJlcXVlc3QSJwoPcmVnaXN0cmF0aW9uX2lkGAEgAS'
        'gJUg5yZWdpc3RyYXRpb25JZBIWCgZvcmlnaW4YAiABKAlSBm9yaWdpbg==');

@$core.Deprecated('Use startPaidTicketCheckoutResponseDescriptor instead')
const StartPaidTicketCheckoutResponse$json = {
  '1': 'StartPaidTicketCheckoutResponse',
  '2': [
    {'1': 'checkout_id', '3': 1, '4': 1, '5': 9, '10': 'checkoutId'},
    {'1': 'redirect_url', '3': 2, '4': 1, '5': 9, '10': 'redirectUrl'},
    {'1': 'total_pkr', '3': 3, '4': 1, '5': 5, '10': 'totalPkr'},
    {'1': 'skilient_fee_pkr', '3': 4, '4': 1, '5': 5, '10': 'skilientFeePkr'},
    {'1': 'gateway_fee_pkr', '3': 5, '4': 1, '5': 5, '10': 'gatewayFeePkr'},
    {'1': 'expires_at', '3': 6, '4': 1, '5': 9, '10': 'expiresAt'},
  ],
};

/// Descriptor for `StartPaidTicketCheckoutResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startPaidTicketCheckoutResponseDescriptor = $convert.base64Decode(
    'Ch9TdGFydFBhaWRUaWNrZXRDaGVja291dFJlc3BvbnNlEh8KC2NoZWNrb3V0X2lkGAEgASgJUg'
    'pjaGVja291dElkEiEKDHJlZGlyZWN0X3VybBgCIAEoCVILcmVkaXJlY3RVcmwSGwoJdG90YWxf'
    'cGtyGAMgASgFUgh0b3RhbFBrchIoChBza2lsaWVudF9mZWVfcGtyGAQgASgFUg5za2lsaWVudE'
    'ZlZVBrchImCg9nYXRld2F5X2ZlZV9wa3IYBSABKAVSDWdhdGV3YXlGZWVQa3ISHQoKZXhwaXJl'
    'c19hdBgGIAEoCVIJZXhwaXJlc0F0');

const $core.Map<$core.String, $core.dynamic> CommunityServiceBase$json = {
  '1': 'CommunityService',
  '2': [
    {
      '1': 'SocietyNameCheck',
      '2': '.skilient.community.v1.SocietyNameCheckRequest',
      '3': '.skilient.community.v1.SocietyNameCheckResponse'
    },
    {
      '1': 'RequestSociety',
      '2': '.skilient.community.v1.RequestSocietyRequest',
      '3': '.skilient.community.v1.RequestSocietyResponse'
    },
    {
      '1': 'ResubmitSociety',
      '2': '.skilient.community.v1.ResubmitSocietyRequest',
      '3': '.skilient.community.v1.ResubmitSocietyResponse'
    },
    {
      '1': 'MySocietyRequests',
      '2': '.skilient.community.v1.MySocietyRequestsRequest',
      '3': '.skilient.community.v1.MySocietyRequestsResponse'
    },
    {
      '1': 'SetSocietyImages',
      '2': '.skilient.community.v1.SetSocietyImagesRequest',
      '3': '.skilient.community.v1.SetSocietyImagesResponse'
    },
    {
      '1': 'UpdateSociety',
      '2': '.skilient.community.v1.UpdateSocietyRequest',
      '3': '.skilient.community.v1.UpdateSocietyResponse'
    },
    {
      '1': 'SetMembershipMode',
      '2': '.skilient.community.v1.SetMembershipModeRequest',
      '3': '.skilient.community.v1.SetMembershipModeResponse'
    },
    {
      '1': 'SocietiesDirectory',
      '2': '.skilient.community.v1.SocietiesDirectoryRequest',
      '3': '.skilient.community.v1.SocietiesDirectoryResponse'
    },
    {
      '1': 'SocietyPage',
      '2': '.skilient.community.v1.SocietyPageRequest',
      '3': '.skilient.community.v1.SocietyPageResponse'
    },
    {
      '1': 'SocietyManage',
      '2': '.skilient.community.v1.SocietyManageRequest',
      '3': '.skilient.community.v1.SocietyManageResponse'
    },
    {
      '1': 'FollowSociety',
      '2': '.skilient.community.v1.FollowSocietyRequest',
      '3': '.skilient.community.v1.FollowSocietyResponse'
    },
    {
      '1': 'JoinSociety',
      '2': '.skilient.community.v1.JoinSocietyRequest',
      '3': '.skilient.community.v1.JoinSocietyResponse'
    },
    {
      '1': 'DecideJoinRequest',
      '2': '.skilient.community.v1.DecideJoinRequestRequest',
      '3': '.skilient.community.v1.DecideJoinRequestResponse'
    },
    {
      '1': 'LeaveSociety',
      '2': '.skilient.community.v1.LeaveSocietyRequest',
      '3': '.skilient.community.v1.LeaveSocietyResponse'
    },
    {
      '1': 'InviteOfficer',
      '2': '.skilient.community.v1.InviteOfficerRequest',
      '3': '.skilient.community.v1.InviteOfficerResponse'
    },
    {
      '1': 'OfferHandover',
      '2': '.skilient.community.v1.OfferHandoverRequest',
      '3': '.skilient.community.v1.OfferHandoverResponse'
    },
    {
      '1': 'AnswerSocietyInvite',
      '2': '.skilient.community.v1.AnswerSocietyInviteRequest',
      '3': '.skilient.community.v1.AnswerSocietyInviteResponse'
    },
    {
      '1': 'MySocietyInvites',
      '2': '.skilient.community.v1.MySocietyInvitesRequest',
      '3': '.skilient.community.v1.MySocietyInvitesResponse'
    },
    {
      '1': 'RemoveOfficer',
      '2': '.skilient.community.v1.RemoveOfficerRequest',
      '3': '.skilient.community.v1.RemoveOfficerResponse'
    },
    {
      '1': 'ConfirmTerm',
      '2': '.skilient.community.v1.ConfirmTermRequest',
      '3': '.skilient.community.v1.ConfirmTermResponse'
    },
    {
      '1': 'MyOfficerSocieties',
      '2': '.skilient.community.v1.MyOfficerSocietiesRequest',
      '3': '.skilient.community.v1.MyOfficerSocietiesResponse'
    },
    {
      '1': 'SaveInductionRound',
      '2': '.skilient.community.v1.SaveInductionRoundRequest',
      '3': '.skilient.community.v1.SaveInductionRoundResponse'
    },
    {
      '1': 'PublishInductionRound',
      '2': '.skilient.community.v1.PublishInductionRoundRequest',
      '3': '.skilient.community.v1.PublishInductionRoundResponse'
    },
    {
      '1': 'InductionRoundPage',
      '2': '.skilient.community.v1.InductionRoundPageRequest',
      '3': '.skilient.community.v1.InductionRoundPageResponse'
    },
    {
      '1': 'ApplyInduction',
      '2': '.skilient.community.v1.ApplyInductionRequest',
      '3': '.skilient.community.v1.ApplyInductionResponse'
    },
    {
      '1': 'DecideInductionApplication',
      '2': '.skilient.community.v1.DecideInductionApplicationRequest',
      '3': '.skilient.community.v1.DecideInductionApplicationResponse'
    },
    {
      '1': 'OpsSocieties',
      '2': '.skilient.community.v1.OpsSocietiesRequest',
      '3': '.skilient.community.v1.OpsSocietiesResponse'
    },
    {
      '1': 'OpsSocietyCase',
      '2': '.skilient.community.v1.OpsSocietyCaseRequest',
      '3': '.skilient.community.v1.OpsSocietyCaseResponse'
    },
    {
      '1': 'ClaimSociety',
      '2': '.skilient.community.v1.ClaimSocietyRequest',
      '3': '.skilient.community.v1.ClaimSocietyResponse'
    },
    {
      '1': 'DecideSociety',
      '2': '.skilient.community.v1.DecideSocietyRequest',
      '3': '.skilient.community.v1.DecideSocietyResponse'
    },
    {
      '1': 'SaveSocietyEvent',
      '2': '.skilient.community.v1.SaveSocietyEventRequest',
      '3': '.skilient.community.v1.SaveSocietyEventResponse'
    },
    {
      '1': 'PublishEvent',
      '2': '.skilient.community.v1.PublishEventRequest',
      '3': '.skilient.community.v1.PublishEventResponse'
    },
    {
      '1': 'CancelSocietyEvent',
      '2': '.skilient.community.v1.CancelSocietyEventRequest',
      '3': '.skilient.community.v1.CancelSocietyEventResponse'
    },
    {
      '1': 'EventEditPayload',
      '2': '.skilient.community.v1.EventEditPayloadRequest',
      '3': '.skilient.community.v1.EventEditPayloadResponse'
    },
    {
      '1': 'AnswerCohost',
      '2': '.skilient.community.v1.AnswerCohostRequest',
      '3': '.skilient.community.v1.AnswerCohostResponse'
    },
    {
      '1': 'SocietyEvents',
      '2': '.skilient.community.v1.SocietyEventsRequest',
      '3': '.skilient.community.v1.SocietyEventsResponse'
    },
    {
      '1': 'OrgEvents',
      '2': '.skilient.community.v1.OrgEventsRequest',
      '3': '.skilient.community.v1.OrgEventsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'EventPage',
      '2': '.skilient.community.v1.EventPageRequest',
      '3': '.skilient.community.v1.EventPageResponse'
    },
    {
      '1': 'SocietyEventList',
      '2': '.skilient.community.v1.SocietyEventListRequest',
      '3': '.skilient.community.v1.SocietyEventListResponse'
    },
    {
      '1': 'RegisterEvent',
      '2': '.skilient.community.v1.RegisterEventRequest',
      '3': '.skilient.community.v1.RegisterEventResponse'
    },
    {
      '1': 'CancelRegistration',
      '2': '.skilient.community.v1.CancelRegistrationRequest',
      '3': '.skilient.community.v1.CancelRegistrationResponse'
    },
    {
      '1': 'DecideRegistration',
      '2': '.skilient.community.v1.DecideRegistrationRequest',
      '3': '.skilient.community.v1.DecideRegistrationResponse'
    },
    {
      '1': 'MyTickets',
      '2': '.skilient.community.v1.MyTicketsRequest',
      '3': '.skilient.community.v1.MyTicketsResponse'
    },
    {
      '1': 'EventTicket',
      '2': '.skilient.community.v1.EventTicketRequest',
      '3': '.skilient.community.v1.EventTicketResponse'
    },
    {
      '1': 'PublicEvent',
      '2': '.skilient.community.v1.PublicEventRequest',
      '3': '.skilient.community.v1.PublicEventResponse',
      '4': {'34': 1},
    },
    {
      '1': 'StartGuestRegistration',
      '2': '.skilient.community.v1.StartGuestRegistrationRequest',
      '3': '.skilient.community.v1.StartGuestRegistrationResponse'
    },
    {
      '1': 'ConfirmGuestRegistration',
      '2': '.skilient.community.v1.ConfirmGuestRegistrationRequest',
      '3': '.skilient.community.v1.ConfirmGuestRegistrationResponse'
    },
    {
      '1': 'GuestTicket',
      '2': '.skilient.community.v1.GuestTicketRequest',
      '3': '.skilient.community.v1.GuestTicketResponse',
      '4': {'34': 1},
    },
    {
      '1': 'UpdateGuestRegistration',
      '2': '.skilient.community.v1.UpdateGuestRegistrationRequest',
      '3': '.skilient.community.v1.UpdateGuestRegistrationResponse'
    },
    {
      '1': 'EventManage',
      '2': '.skilient.community.v1.EventManageRequest',
      '3': '.skilient.community.v1.EventManageResponse'
    },
    {
      '1': 'AddEventStaff',
      '2': '.skilient.community.v1.AddEventStaffRequest',
      '3': '.skilient.community.v1.AddEventStaffResponse'
    },
    {
      '1': 'RemoveEventStaff',
      '2': '.skilient.community.v1.RemoveEventStaffRequest',
      '3': '.skilient.community.v1.RemoveEventStaffResponse'
    },
    {
      '1': 'MessageRegistrants',
      '2': '.skilient.community.v1.MessageRegistrantsRequest',
      '3': '.skilient.community.v1.MessageRegistrantsResponse'
    },
    {
      '1': 'SubmitEventFeedback',
      '2': '.skilient.community.v1.SubmitEventFeedbackRequest',
      '3': '.skilient.community.v1.SubmitEventFeedbackResponse'
    },
    {
      '1': 'CheckInScan',
      '2': '.skilient.community.v1.CheckInScanRequest',
      '3': '.skilient.community.v1.CheckInScanResponse'
    },
    {
      '1': 'CheckInSearch',
      '2': '.skilient.community.v1.CheckInSearchRequest',
      '3': '.skilient.community.v1.CheckInSearchResponse'
    },
    {
      '1': 'CheckInPerson',
      '2': '.skilient.community.v1.CheckInPersonRequest',
      '3': '.skilient.community.v1.CheckInPersonResponse'
    },
    {
      '1': 'CheckInEmail',
      '2': '.skilient.community.v1.CheckInEmailRequest',
      '3': '.skilient.community.v1.CheckInEmailResponse'
    },
    {
      '1': 'EventHeadcount',
      '2': '.skilient.community.v1.EventHeadcountRequest',
      '3': '.skilient.community.v1.EventHeadcountResponse'
    },
    {
      '1': 'SocietyEventCode',
      '2': '.skilient.community.v1.SocietyEventCodeRequest',
      '3': '.skilient.community.v1.SocietyEventCodeResponse'
    },
    {
      '1': 'SelfCheckIn',
      '2': '.skilient.community.v1.SelfCheckInRequest',
      '3': '.skilient.community.v1.SelfCheckInResponse'
    },
    {
      '1': 'CloseoutPage',
      '2': '.skilient.community.v1.CloseoutPageRequest',
      '3': '.skilient.community.v1.CloseoutPageResponse'
    },
    {
      '1': 'FixAttendance',
      '2': '.skilient.community.v1.FixAttendanceRequest',
      '3': '.skilient.community.v1.FixAttendanceResponse'
    },
    {
      '1': 'SetEventResult',
      '2': '.skilient.community.v1.SetEventResultRequest',
      '3': '.skilient.community.v1.SetEventResultResponse'
    },
    {
      '1': 'LogVolunteerHours',
      '2': '.skilient.community.v1.LogVolunteerHoursRequest',
      '3': '.skilient.community.v1.LogVolunteerHoursResponse'
    },
    {
      '1': 'IssueEventEntries',
      '2': '.skilient.community.v1.IssueEventEntriesRequest',
      '3': '.skilient.community.v1.IssueEventEntriesResponse'
    },
    {
      '1': 'EventAttendeesRows',
      '2': '.skilient.community.v1.EventAttendeesRowsRequest',
      '3': '.skilient.community.v1.EventAttendeesRowsResponse'
    },
    {
      '1': 'ProposePaymentMethod',
      '2': '.skilient.community.v1.ProposePaymentMethodRequest',
      '3': '.skilient.community.v1.ProposePaymentMethodResponse'
    },
    {
      '1': 'ConfirmPaymentMethod',
      '2': '.skilient.community.v1.ConfirmPaymentMethodRequest',
      '3': '.skilient.community.v1.ConfirmPaymentMethodResponse'
    },
    {
      '1': 'PaymentDetailsPage',
      '2': '.skilient.community.v1.PaymentDetailsPageRequest',
      '3': '.skilient.community.v1.PaymentDetailsPageResponse'
    },
    {
      '1': 'TicketPayment',
      '2': '.skilient.community.v1.TicketPaymentRequest',
      '3': '.skilient.community.v1.TicketPaymentResponse'
    },
    {
      '1': 'SubmitReceipt',
      '2': '.skilient.community.v1.SubmitReceiptRequest',
      '3': '.skilient.community.v1.SubmitReceiptResponse'
    },
    {
      '1': 'PaymentsReview',
      '2': '.skilient.community.v1.PaymentsReviewRequest',
      '3': '.skilient.community.v1.PaymentsReviewResponse'
    },
    {
      '1': 'ReviewPayment',
      '2': '.skilient.community.v1.ReviewPaymentRequest',
      '3': '.skilient.community.v1.ReviewPaymentResponse'
    },
    {
      '1': 'RaisePaymentIssue',
      '2': '.skilient.community.v1.RaisePaymentIssueRequest',
      '3': '.skilient.community.v1.RaisePaymentIssueResponse'
    },
    {
      '1': 'MarkRefundSent',
      '2': '.skilient.community.v1.MarkRefundSentRequest',
      '3': '.skilient.community.v1.MarkRefundSentResponse'
    },
    {
      '1': 'ConfirmRefund',
      '2': '.skilient.community.v1.ConfirmRefundRequest',
      '3': '.skilient.community.v1.ConfirmRefundResponse'
    },
    {
      '1': 'SocietyCards',
      '2': '.skilient.community.v1.SocietyCardsRequest',
      '3': '.skilient.community.v1.SocietyCardsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'CanListenEvent',
      '2': '.skilient.community.v1.CanListenEventRequest',
      '3': '.skilient.community.v1.CanListenEventResponse',
      '4': {'34': 1},
    },
    {
      '1': 'RecordFacts',
      '2': '.skilient.community.v1.RecordFactsRequest',
      '3': '.skilient.community.v1.RecordFactsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'NoticeFacts',
      '2': '.skilient.community.v1.NoticeFactsRequest',
      '3': '.skilient.community.v1.NoticeFactsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'GuestContacts',
      '2': '.skilient.community.v1.GuestContactsRequest',
      '3': '.skilient.community.v1.GuestContactsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ReportTargets',
      '2': '.skilient.community.v1.ReportTargetsRequest',
      '3': '.skilient.community.v1.ReportTargetsResponse'
    },
    {
      '1': 'StartPaidTicketCheckout',
      '2': '.skilient.community.v1.StartPaidTicketCheckoutRequest',
      '3': '.skilient.community.v1.StartPaidTicketCheckoutResponse'
    },
  ],
};

@$core.Deprecated('Use communityServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    CommunityServiceBase$messageJson = {
  '.skilient.community.v1.SocietyNameCheckRequest':
      SocietyNameCheckRequest$json,
  '.skilient.community.v1.SocietyNameCheckResponse':
      SocietyNameCheckResponse$json,
  '.skilient.community.v1.RequestSocietyRequest': RequestSocietyRequest$json,
  '.skilient.community.v1.RequestSocietyResponse': RequestSocietyResponse$json,
  '.skilient.community.v1.ResubmitSocietyRequest': ResubmitSocietyRequest$json,
  '.skilient.community.v1.ResubmitSocietyResponse':
      ResubmitSocietyResponse$json,
  '.skilient.community.v1.MySocietyRequestsRequest':
      MySocietyRequestsRequest$json,
  '.skilient.community.v1.MySocietyRequestsResponse':
      MySocietyRequestsResponse$json,
  '.skilient.community.v1.SetSocietyImagesRequest':
      SetSocietyImagesRequest$json,
  '.skilient.community.v1.SetSocietyImagesResponse':
      SetSocietyImagesResponse$json,
  '.skilient.community.v1.UpdateSocietyRequest': UpdateSocietyRequest$json,
  '.skilient.community.v1.UpdateSocietyResponse': UpdateSocietyResponse$json,
  '.skilient.community.v1.SetMembershipModeRequest':
      SetMembershipModeRequest$json,
  '.skilient.community.v1.SetMembershipModeResponse':
      SetMembershipModeResponse$json,
  '.skilient.community.v1.SocietiesDirectoryRequest':
      SocietiesDirectoryRequest$json,
  '.skilient.community.v1.SocietiesDirectoryResponse':
      SocietiesDirectoryResponse$json,
  '.skilient.community.v1.SocietyPageRequest': SocietyPageRequest$json,
  '.skilient.community.v1.SocietyPageResponse': SocietyPageResponse$json,
  '.skilient.community.v1.SocietyPageResponse.TiersEntry':
      SocietyPageResponse_TiersEntry$json,
  '.skilient.community.v1.SocietyManageRequest': SocietyManageRequest$json,
  '.skilient.community.v1.SocietyManageResponse': SocietyManageResponse$json,
  '.skilient.community.v1.SocietyManageResponse.TiersEntry':
      SocietyManageResponse_TiersEntry$json,
  '.skilient.community.v1.FollowSocietyRequest': FollowSocietyRequest$json,
  '.skilient.community.v1.FollowSocietyResponse': FollowSocietyResponse$json,
  '.skilient.community.v1.JoinSocietyRequest': JoinSocietyRequest$json,
  '.skilient.community.v1.JoinSocietyResponse': JoinSocietyResponse$json,
  '.skilient.community.v1.DecideJoinRequestRequest':
      DecideJoinRequestRequest$json,
  '.skilient.community.v1.DecideJoinRequestResponse':
      DecideJoinRequestResponse$json,
  '.skilient.community.v1.LeaveSocietyRequest': LeaveSocietyRequest$json,
  '.skilient.community.v1.LeaveSocietyResponse': LeaveSocietyResponse$json,
  '.skilient.community.v1.InviteOfficerRequest': InviteOfficerRequest$json,
  '.skilient.community.v1.InviteOfficerResponse': InviteOfficerResponse$json,
  '.skilient.community.v1.OfferHandoverRequest': OfferHandoverRequest$json,
  '.skilient.community.v1.OfferHandoverResponse': OfferHandoverResponse$json,
  '.skilient.community.v1.AnswerSocietyInviteRequest':
      AnswerSocietyInviteRequest$json,
  '.skilient.community.v1.AnswerSocietyInviteResponse':
      AnswerSocietyInviteResponse$json,
  '.skilient.community.v1.MySocietyInvitesRequest':
      MySocietyInvitesRequest$json,
  '.skilient.community.v1.MySocietyInvitesResponse':
      MySocietyInvitesResponse$json,
  '.skilient.community.v1.RemoveOfficerRequest': RemoveOfficerRequest$json,
  '.skilient.community.v1.RemoveOfficerResponse': RemoveOfficerResponse$json,
  '.skilient.community.v1.ConfirmTermRequest': ConfirmTermRequest$json,
  '.skilient.community.v1.ConfirmTermResponse': ConfirmTermResponse$json,
  '.skilient.community.v1.MyOfficerSocietiesRequest':
      MyOfficerSocietiesRequest$json,
  '.skilient.community.v1.MyOfficerSocietiesResponse':
      MyOfficerSocietiesResponse$json,
  '.skilient.community.v1.SaveInductionRoundRequest':
      SaveInductionRoundRequest$json,
  '.skilient.community.v1.InductionRole': InductionRole$json,
  '.skilient.community.v1.SaveInductionRoundResponse':
      SaveInductionRoundResponse$json,
  '.skilient.community.v1.PublishInductionRoundRequest':
      PublishInductionRoundRequest$json,
  '.skilient.community.v1.PublishInductionRoundResponse':
      PublishInductionRoundResponse$json,
  '.skilient.community.v1.InductionRoundPageRequest':
      InductionRoundPageRequest$json,
  '.skilient.community.v1.InductionRoundPageResponse':
      InductionRoundPageResponse$json,
  '.skilient.community.v1.ApplyInductionRequest': ApplyInductionRequest$json,
  '.skilient.community.v1.ApplyInductionResponse': ApplyInductionResponse$json,
  '.skilient.community.v1.DecideInductionApplicationRequest':
      DecideInductionApplicationRequest$json,
  '.skilient.community.v1.DecideInductionApplicationResponse':
      DecideInductionApplicationResponse$json,
  '.skilient.community.v1.OpsSocietiesRequest': OpsSocietiesRequest$json,
  '.skilient.community.v1.OpsSocietiesResponse': OpsSocietiesResponse$json,
  '.skilient.community.v1.OpsSocietyCaseRequest': OpsSocietyCaseRequest$json,
  '.skilient.community.v1.OpsSocietyCaseResponse': OpsSocietyCaseResponse$json,
  '.skilient.community.v1.ClaimSocietyRequest': ClaimSocietyRequest$json,
  '.skilient.community.v1.ClaimSocietyResponse': ClaimSocietyResponse$json,
  '.skilient.community.v1.DecideSocietyRequest': DecideSocietyRequest$json,
  '.skilient.community.v1.DecideSocietyResponse': DecideSocietyResponse$json,
  '.skilient.community.v1.SaveSocietyEventRequest':
      SaveSocietyEventRequest$json,
  '.skilient.community.v1.EventSession': EventSession$json,
  '.skilient.community.v1.TicketTypeInput': TicketTypeInput$json,
  '.skilient.community.v1.Eligibility': Eligibility$json,
  '.skilient.community.v1.EventQuestion': EventQuestion$json,
  '.skilient.community.v1.SaveSocietyEventResponse':
      SaveSocietyEventResponse$json,
  '.skilient.community.v1.PublishEventRequest': PublishEventRequest$json,
  '.skilient.community.v1.PublishEventResponse': PublishEventResponse$json,
  '.skilient.community.v1.CancelSocietyEventRequest':
      CancelSocietyEventRequest$json,
  '.skilient.community.v1.CancelSocietyEventResponse':
      CancelSocietyEventResponse$json,
  '.skilient.community.v1.EventEditPayloadRequest':
      EventEditPayloadRequest$json,
  '.skilient.community.v1.EventEditPayloadResponse':
      EventEditPayloadResponse$json,
  '.skilient.community.v1.AnswerCohostRequest': AnswerCohostRequest$json,
  '.skilient.community.v1.AnswerCohostResponse': AnswerCohostResponse$json,
  '.skilient.community.v1.SocietyEventsRequest': SocietyEventsRequest$json,
  '.skilient.community.v1.SocietyEventsResponse': SocietyEventsResponse$json,
  '.skilient.community.v1.OrgEventsRequest': OrgEventsRequest$json,
  '.skilient.community.v1.OrgEventsResponse': OrgEventsResponse$json,
  '.skilient.community.v1.EventPageRequest': EventPageRequest$json,
  '.skilient.community.v1.EventPageResponse': EventPageResponse$json,
  '.skilient.community.v1.SocietyEventListRequest':
      SocietyEventListRequest$json,
  '.skilient.community.v1.SocietyEventListResponse':
      SocietyEventListResponse$json,
  '.skilient.community.v1.RegisterEventRequest': RegisterEventRequest$json,
  '.skilient.community.v1.RegisterEventResponse': RegisterEventResponse$json,
  '.skilient.community.v1.CancelRegistrationRequest':
      CancelRegistrationRequest$json,
  '.skilient.community.v1.CancelRegistrationResponse':
      CancelRegistrationResponse$json,
  '.skilient.community.v1.DecideRegistrationRequest':
      DecideRegistrationRequest$json,
  '.skilient.community.v1.DecideRegistrationResponse':
      DecideRegistrationResponse$json,
  '.skilient.community.v1.MyTicketsRequest': MyTicketsRequest$json,
  '.skilient.community.v1.MyTicketsResponse': MyTicketsResponse$json,
  '.skilient.community.v1.EventTicketRequest': EventTicketRequest$json,
  '.skilient.community.v1.EventTicketResponse': EventTicketResponse$json,
  '.skilient.community.v1.PublicEventRequest': PublicEventRequest$json,
  '.skilient.community.v1.PublicEventResponse': PublicEventResponse$json,
  '.skilient.community.v1.StartGuestRegistrationRequest':
      StartGuestRegistrationRequest$json,
  '.skilient.community.v1.StartGuestRegistrationResponse':
      StartGuestRegistrationResponse$json,
  '.skilient.community.v1.ConfirmGuestRegistrationRequest':
      ConfirmGuestRegistrationRequest$json,
  '.skilient.community.v1.ConfirmGuestRegistrationResponse':
      ConfirmGuestRegistrationResponse$json,
  '.skilient.community.v1.GuestTicketRequest': GuestTicketRequest$json,
  '.skilient.community.v1.GuestTicketResponse': GuestTicketResponse$json,
  '.skilient.community.v1.UpdateGuestRegistrationRequest':
      UpdateGuestRegistrationRequest$json,
  '.skilient.community.v1.UpdateGuestRegistrationResponse':
      UpdateGuestRegistrationResponse$json,
  '.skilient.community.v1.EventManageRequest': EventManageRequest$json,
  '.skilient.community.v1.EventManageResponse': EventManageResponse$json,
  '.skilient.community.v1.EventManageResponse.TiersEntry':
      EventManageResponse_TiersEntry$json,
  '.skilient.community.v1.AddEventStaffRequest': AddEventStaffRequest$json,
  '.skilient.community.v1.AddEventStaffResponse': AddEventStaffResponse$json,
  '.skilient.community.v1.RemoveEventStaffRequest':
      RemoveEventStaffRequest$json,
  '.skilient.community.v1.RemoveEventStaffResponse':
      RemoveEventStaffResponse$json,
  '.skilient.community.v1.MessageRegistrantsRequest':
      MessageRegistrantsRequest$json,
  '.skilient.community.v1.MessageRegistrantsResponse':
      MessageRegistrantsResponse$json,
  '.skilient.community.v1.SubmitEventFeedbackRequest':
      SubmitEventFeedbackRequest$json,
  '.skilient.community.v1.SubmitEventFeedbackResponse':
      SubmitEventFeedbackResponse$json,
  '.skilient.community.v1.CheckInScanRequest': CheckInScanRequest$json,
  '.skilient.community.v1.CheckInScanResponse': CheckInScanResponse$json,
  '.skilient.community.v1.CheckInSearchRequest': CheckInSearchRequest$json,
  '.skilient.community.v1.CheckInSearchResponse': CheckInSearchResponse$json,
  '.skilient.community.v1.CheckInPersonRequest': CheckInPersonRequest$json,
  '.skilient.community.v1.CheckInPersonResponse': CheckInPersonResponse$json,
  '.skilient.community.v1.CheckInEmailRequest': CheckInEmailRequest$json,
  '.skilient.community.v1.CheckInEmailResponse': CheckInEmailResponse$json,
  '.skilient.community.v1.EventHeadcountRequest': EventHeadcountRequest$json,
  '.skilient.community.v1.EventHeadcountResponse': EventHeadcountResponse$json,
  '.skilient.community.v1.SocietyEventCodeRequest':
      SocietyEventCodeRequest$json,
  '.skilient.community.v1.SocietyEventCodeResponse':
      SocietyEventCodeResponse$json,
  '.skilient.community.v1.SelfCheckInRequest': SelfCheckInRequest$json,
  '.skilient.community.v1.SelfCheckInResponse': SelfCheckInResponse$json,
  '.skilient.community.v1.CloseoutPageRequest': CloseoutPageRequest$json,
  '.skilient.community.v1.CloseoutPageResponse': CloseoutPageResponse$json,
  '.skilient.community.v1.CloseoutPageResponse.TiersEntry':
      CloseoutPageResponse_TiersEntry$json,
  '.skilient.community.v1.FixAttendanceRequest': FixAttendanceRequest$json,
  '.skilient.community.v1.FixAttendanceResponse': FixAttendanceResponse$json,
  '.skilient.community.v1.SetEventResultRequest': SetEventResultRequest$json,
  '.skilient.community.v1.SetEventResultResponse': SetEventResultResponse$json,
  '.skilient.community.v1.LogVolunteerHoursRequest':
      LogVolunteerHoursRequest$json,
  '.skilient.community.v1.LogVolunteerHoursResponse':
      LogVolunteerHoursResponse$json,
  '.skilient.community.v1.IssueEventEntriesRequest':
      IssueEventEntriesRequest$json,
  '.skilient.community.v1.IssueEventEntriesResponse':
      IssueEventEntriesResponse$json,
  '.skilient.community.v1.EventAttendeesRowsRequest':
      EventAttendeesRowsRequest$json,
  '.skilient.community.v1.EventAttendeesRowsResponse':
      EventAttendeesRowsResponse$json,
  '.skilient.community.v1.ProposePaymentMethodRequest':
      ProposePaymentMethodRequest$json,
  '.skilient.community.v1.ProposePaymentMethodResponse':
      ProposePaymentMethodResponse$json,
  '.skilient.community.v1.ConfirmPaymentMethodRequest':
      ConfirmPaymentMethodRequest$json,
  '.skilient.community.v1.ConfirmPaymentMethodResponse':
      ConfirmPaymentMethodResponse$json,
  '.skilient.community.v1.PaymentDetailsPageRequest':
      PaymentDetailsPageRequest$json,
  '.skilient.community.v1.PaymentDetailsPageResponse':
      PaymentDetailsPageResponse$json,
  '.skilient.community.v1.TicketPaymentRequest': TicketPaymentRequest$json,
  '.skilient.community.v1.TicketPaymentResponse': TicketPaymentResponse$json,
  '.skilient.community.v1.SubmitReceiptRequest': SubmitReceiptRequest$json,
  '.skilient.community.v1.SubmitReceiptResponse': SubmitReceiptResponse$json,
  '.skilient.community.v1.PaymentsReviewRequest': PaymentsReviewRequest$json,
  '.skilient.community.v1.PaymentsReviewResponse': PaymentsReviewResponse$json,
  '.skilient.community.v1.ReviewPaymentRequest': ReviewPaymentRequest$json,
  '.skilient.community.v1.ReviewPaymentResponse': ReviewPaymentResponse$json,
  '.skilient.community.v1.RaisePaymentIssueRequest':
      RaisePaymentIssueRequest$json,
  '.skilient.community.v1.RaisePaymentIssueResponse':
      RaisePaymentIssueResponse$json,
  '.skilient.community.v1.MarkRefundSentRequest': MarkRefundSentRequest$json,
  '.skilient.community.v1.MarkRefundSentResponse': MarkRefundSentResponse$json,
  '.skilient.community.v1.ConfirmRefundRequest': ConfirmRefundRequest$json,
  '.skilient.community.v1.ConfirmRefundResponse': ConfirmRefundResponse$json,
  '.skilient.community.v1.SocietyCardsRequest': SocietyCardsRequest$json,
  '.skilient.community.v1.SocietyCardsResponse': SocietyCardsResponse$json,
  '.skilient.community.v1.SocietyCardsResponse.Card':
      SocietyCardsResponse_Card$json,
  '.skilient.community.v1.CanListenEventRequest': CanListenEventRequest$json,
  '.skilient.community.v1.CanListenEventResponse': CanListenEventResponse$json,
  '.skilient.community.v1.RecordFactsRequest': RecordFactsRequest$json,
  '.skilient.community.v1.RecordFactsResponse': RecordFactsResponse$json,
  '.skilient.community.v1.RecordFactsResponse.Event':
      RecordFactsResponse_Event$json,
  '.skilient.community.v1.RecordFactsResponse.Term':
      RecordFactsResponse_Term$json,
  '.skilient.community.v1.RecordFactsResponse.Label':
      RecordFactsResponse_Label$json,
  '.skilient.community.v1.RecordFactsResponse.WalkIn':
      RecordFactsResponse_WalkIn$json,
  '.skilient.community.v1.RecordFactsResponse.Society':
      RecordFactsResponse_Society$json,
  '.skilient.community.v1.NoticeFactsRequest': NoticeFactsRequest$json,
  '.skilient.community.v1.NoticeFactsResponse': NoticeFactsResponse$json,
  '.skilient.community.v1.NoticeFactsResponse.Society':
      NoticeFactsResponse_Society$json,
  '.skilient.community.v1.NoticeFactsResponse.Event':
      NoticeFactsResponse_Event$json,
  '.skilient.community.v1.NoticeFactsResponse.Round':
      NoticeFactsResponse_Round$json,
  '.skilient.community.v1.NoticeFactsResponse.Application':
      NoticeFactsResponse_Application$json,
  '.skilient.community.v1.NoticeFactsResponse.Payment':
      NoticeFactsResponse_Payment$json,
  '.skilient.community.v1.NoticeFactsResponse.Text':
      NoticeFactsResponse_Text$json,
  '.skilient.community.v1.NoticeFactsResponse.Registration':
      NoticeFactsResponse_Registration$json,
  '.skilient.community.v1.NoticeFactsResponse.People':
      NoticeFactsResponse_People$json,
  '.skilient.community.v1.NoticeFactsResponse.Registrants':
      NoticeFactsResponse_Registrants$json,
  '.skilient.community.v1.GuestContactsRequest': GuestContactsRequest$json,
  '.skilient.community.v1.GuestContactsResponse': GuestContactsResponse$json,
  '.skilient.community.v1.GuestContactsResponse.Guest':
      GuestContactsResponse_Guest$json,
  '.skilient.community.v1.ReportTargetsRequest': ReportTargetsRequest$json,
  '.skilient.community.v1.ReportTargetsRequest.Target':
      ReportTargetsRequest_Target$json,
  '.skilient.community.v1.ReportTargetsResponse': ReportTargetsResponse$json,
  '.skilient.community.v1.ReportTargetsResponse.Fact':
      ReportTargetsResponse_Fact$json,
  '.skilient.community.v1.StartPaidTicketCheckoutRequest':
      StartPaidTicketCheckoutRequest$json,
  '.skilient.community.v1.StartPaidTicketCheckoutResponse':
      StartPaidTicketCheckoutResponse$json,
};

/// Descriptor for `CommunityService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List communityServiceDescriptor = $convert.base64Decode(
    'ChBDb21tdW5pdHlTZXJ2aWNlEnMKEFNvY2lldHlOYW1lQ2hlY2sSLi5za2lsaWVudC5jb21tdW'
    '5pdHkudjEuU29jaWV0eU5hbWVDaGVja1JlcXVlc3QaLy5za2lsaWVudC5jb21tdW5pdHkudjEu'
    'U29jaWV0eU5hbWVDaGVja1Jlc3BvbnNlEm0KDlJlcXVlc3RTb2NpZXR5Eiwuc2tpbGllbnQuY2'
    '9tbXVuaXR5LnYxLlJlcXVlc3RTb2NpZXR5UmVxdWVzdBotLnNraWxpZW50LmNvbW11bml0eS52'
    'MS5SZXF1ZXN0U29jaWV0eVJlc3BvbnNlEnAKD1Jlc3VibWl0U29jaWV0eRItLnNraWxpZW50Lm'
    'NvbW11bml0eS52MS5SZXN1Ym1pdFNvY2lldHlSZXF1ZXN0Gi4uc2tpbGllbnQuY29tbXVuaXR5'
    'LnYxLlJlc3VibWl0U29jaWV0eVJlc3BvbnNlEnYKEU15U29jaWV0eVJlcXVlc3RzEi8uc2tpbG'
    'llbnQuY29tbXVuaXR5LnYxLk15U29jaWV0eVJlcXVlc3RzUmVxdWVzdBowLnNraWxpZW50LmNv'
    'bW11bml0eS52MS5NeVNvY2lldHlSZXF1ZXN0c1Jlc3BvbnNlEnMKEFNldFNvY2lldHlJbWFnZX'
    'MSLi5za2lsaWVudC5jb21tdW5pdHkudjEuU2V0U29jaWV0eUltYWdlc1JlcXVlc3QaLy5za2ls'
    'aWVudC5jb21tdW5pdHkudjEuU2V0U29jaWV0eUltYWdlc1Jlc3BvbnNlEmoKDVVwZGF0ZVNvY2'
    'lldHkSKy5za2lsaWVudC5jb21tdW5pdHkudjEuVXBkYXRlU29jaWV0eVJlcXVlc3QaLC5za2ls'
    'aWVudC5jb21tdW5pdHkudjEuVXBkYXRlU29jaWV0eVJlc3BvbnNlEnYKEVNldE1lbWJlcnNoaX'
    'BNb2RlEi8uc2tpbGllbnQuY29tbXVuaXR5LnYxLlNldE1lbWJlcnNoaXBNb2RlUmVxdWVzdBow'
    'LnNraWxpZW50LmNvbW11bml0eS52MS5TZXRNZW1iZXJzaGlwTW9kZVJlc3BvbnNlEnkKElNvY2'
    'lldGllc0RpcmVjdG9yeRIwLnNraWxpZW50LmNvbW11bml0eS52MS5Tb2NpZXRpZXNEaXJlY3Rv'
    'cnlSZXF1ZXN0GjEuc2tpbGllbnQuY29tbXVuaXR5LnYxLlNvY2lldGllc0RpcmVjdG9yeVJlc3'
    'BvbnNlEmQKC1NvY2lldHlQYWdlEikuc2tpbGllbnQuY29tbXVuaXR5LnYxLlNvY2lldHlQYWdl'
    'UmVxdWVzdBoqLnNraWxpZW50LmNvbW11bml0eS52MS5Tb2NpZXR5UGFnZVJlc3BvbnNlEmoKDV'
    'NvY2lldHlNYW5hZ2USKy5za2lsaWVudC5jb21tdW5pdHkudjEuU29jaWV0eU1hbmFnZVJlcXVl'
    'c3QaLC5za2lsaWVudC5jb21tdW5pdHkudjEuU29jaWV0eU1hbmFnZVJlc3BvbnNlEmoKDUZvbG'
    'xvd1NvY2lldHkSKy5za2lsaWVudC5jb21tdW5pdHkudjEuRm9sbG93U29jaWV0eVJlcXVlc3Qa'
    'LC5za2lsaWVudC5jb21tdW5pdHkudjEuRm9sbG93U29jaWV0eVJlc3BvbnNlEmQKC0pvaW5Tb2'
    'NpZXR5Eikuc2tpbGllbnQuY29tbXVuaXR5LnYxLkpvaW5Tb2NpZXR5UmVxdWVzdBoqLnNraWxp'
    'ZW50LmNvbW11bml0eS52MS5Kb2luU29jaWV0eVJlc3BvbnNlEnYKEURlY2lkZUpvaW5SZXF1ZX'
    'N0Ei8uc2tpbGllbnQuY29tbXVuaXR5LnYxLkRlY2lkZUpvaW5SZXF1ZXN0UmVxdWVzdBowLnNr'
    'aWxpZW50LmNvbW11bml0eS52MS5EZWNpZGVKb2luUmVxdWVzdFJlc3BvbnNlEmcKDExlYXZlU2'
    '9jaWV0eRIqLnNraWxpZW50LmNvbW11bml0eS52MS5MZWF2ZVNvY2lldHlSZXF1ZXN0Gisuc2tp'
    'bGllbnQuY29tbXVuaXR5LnYxLkxlYXZlU29jaWV0eVJlc3BvbnNlEmoKDUludml0ZU9mZmljZX'
    'ISKy5za2lsaWVudC5jb21tdW5pdHkudjEuSW52aXRlT2ZmaWNlclJlcXVlc3QaLC5za2lsaWVu'
    'dC5jb21tdW5pdHkudjEuSW52aXRlT2ZmaWNlclJlc3BvbnNlEmoKDU9mZmVySGFuZG92ZXISKy'
    '5za2lsaWVudC5jb21tdW5pdHkudjEuT2ZmZXJIYW5kb3ZlclJlcXVlc3QaLC5za2lsaWVudC5j'
    'b21tdW5pdHkudjEuT2ZmZXJIYW5kb3ZlclJlc3BvbnNlEnwKE0Fuc3dlclNvY2lldHlJbnZpdG'
    'USMS5za2lsaWVudC5jb21tdW5pdHkudjEuQW5zd2VyU29jaWV0eUludml0ZVJlcXVlc3QaMi5z'
    'a2lsaWVudC5jb21tdW5pdHkudjEuQW5zd2VyU29jaWV0eUludml0ZVJlc3BvbnNlEnMKEE15U2'
    '9jaWV0eUludml0ZXMSLi5za2lsaWVudC5jb21tdW5pdHkudjEuTXlTb2NpZXR5SW52aXRlc1Jl'
    'cXVlc3QaLy5za2lsaWVudC5jb21tdW5pdHkudjEuTXlTb2NpZXR5SW52aXRlc1Jlc3BvbnNlEm'
    'oKDVJlbW92ZU9mZmljZXISKy5za2lsaWVudC5jb21tdW5pdHkudjEuUmVtb3ZlT2ZmaWNlclJl'
    'cXVlc3QaLC5za2lsaWVudC5jb21tdW5pdHkudjEuUmVtb3ZlT2ZmaWNlclJlc3BvbnNlEmQKC0'
    'NvbmZpcm1UZXJtEikuc2tpbGllbnQuY29tbXVuaXR5LnYxLkNvbmZpcm1UZXJtUmVxdWVzdBoq'
    'LnNraWxpZW50LmNvbW11bml0eS52MS5Db25maXJtVGVybVJlc3BvbnNlEnkKEk15T2ZmaWNlcl'
    'NvY2lldGllcxIwLnNraWxpZW50LmNvbW11bml0eS52MS5NeU9mZmljZXJTb2NpZXRpZXNSZXF1'
    'ZXN0GjEuc2tpbGllbnQuY29tbXVuaXR5LnYxLk15T2ZmaWNlclNvY2lldGllc1Jlc3BvbnNlEn'
    'kKElNhdmVJbmR1Y3Rpb25Sb3VuZBIwLnNraWxpZW50LmNvbW11bml0eS52MS5TYXZlSW5kdWN0'
    'aW9uUm91bmRSZXF1ZXN0GjEuc2tpbGllbnQuY29tbXVuaXR5LnYxLlNhdmVJbmR1Y3Rpb25Sb3'
    'VuZFJlc3BvbnNlEoIBChVQdWJsaXNoSW5kdWN0aW9uUm91bmQSMy5za2lsaWVudC5jb21tdW5p'
    'dHkudjEuUHVibGlzaEluZHVjdGlvblJvdW5kUmVxdWVzdBo0LnNraWxpZW50LmNvbW11bml0eS'
    '52MS5QdWJsaXNoSW5kdWN0aW9uUm91bmRSZXNwb25zZRJ5ChJJbmR1Y3Rpb25Sb3VuZFBhZ2US'
    'MC5za2lsaWVudC5jb21tdW5pdHkudjEuSW5kdWN0aW9uUm91bmRQYWdlUmVxdWVzdBoxLnNraW'
    'xpZW50LmNvbW11bml0eS52MS5JbmR1Y3Rpb25Sb3VuZFBhZ2VSZXNwb25zZRJtCg5BcHBseUlu'
    'ZHVjdGlvbhIsLnNraWxpZW50LmNvbW11bml0eS52MS5BcHBseUluZHVjdGlvblJlcXVlc3QaLS'
    '5za2lsaWVudC5jb21tdW5pdHkudjEuQXBwbHlJbmR1Y3Rpb25SZXNwb25zZRKRAQoaRGVjaWRl'
    'SW5kdWN0aW9uQXBwbGljYXRpb24SOC5za2lsaWVudC5jb21tdW5pdHkudjEuRGVjaWRlSW5kdW'
    'N0aW9uQXBwbGljYXRpb25SZXF1ZXN0Gjkuc2tpbGllbnQuY29tbXVuaXR5LnYxLkRlY2lkZUlu'
    'ZHVjdGlvbkFwcGxpY2F0aW9uUmVzcG9uc2USZwoMT3BzU29jaWV0aWVzEiouc2tpbGllbnQuY2'
    '9tbXVuaXR5LnYxLk9wc1NvY2lldGllc1JlcXVlc3QaKy5za2lsaWVudC5jb21tdW5pdHkudjEu'
    'T3BzU29jaWV0aWVzUmVzcG9uc2USbQoOT3BzU29jaWV0eUNhc2USLC5za2lsaWVudC5jb21tdW'
    '5pdHkudjEuT3BzU29jaWV0eUNhc2VSZXF1ZXN0Gi0uc2tpbGllbnQuY29tbXVuaXR5LnYxLk9w'
    'c1NvY2lldHlDYXNlUmVzcG9uc2USZwoMQ2xhaW1Tb2NpZXR5Eiouc2tpbGllbnQuY29tbXVuaX'
    'R5LnYxLkNsYWltU29jaWV0eVJlcXVlc3QaKy5za2lsaWVudC5jb21tdW5pdHkudjEuQ2xhaW1T'
    'b2NpZXR5UmVzcG9uc2USagoNRGVjaWRlU29jaWV0eRIrLnNraWxpZW50LmNvbW11bml0eS52MS'
    '5EZWNpZGVTb2NpZXR5UmVxdWVzdBosLnNraWxpZW50LmNvbW11bml0eS52MS5EZWNpZGVTb2Np'
    'ZXR5UmVzcG9uc2UScwoQU2F2ZVNvY2lldHlFdmVudBIuLnNraWxpZW50LmNvbW11bml0eS52MS'
    '5TYXZlU29jaWV0eUV2ZW50UmVxdWVzdBovLnNraWxpZW50LmNvbW11bml0eS52MS5TYXZlU29j'
    'aWV0eUV2ZW50UmVzcG9uc2USZwoMUHVibGlzaEV2ZW50Eiouc2tpbGllbnQuY29tbXVuaXR5Ln'
    'YxLlB1Ymxpc2hFdmVudFJlcXVlc3QaKy5za2lsaWVudC5jb21tdW5pdHkudjEuUHVibGlzaEV2'
    'ZW50UmVzcG9uc2USeQoSQ2FuY2VsU29jaWV0eUV2ZW50EjAuc2tpbGllbnQuY29tbXVuaXR5Ln'
    'YxLkNhbmNlbFNvY2lldHlFdmVudFJlcXVlc3QaMS5za2lsaWVudC5jb21tdW5pdHkudjEuQ2Fu'
    'Y2VsU29jaWV0eUV2ZW50UmVzcG9uc2UScwoQRXZlbnRFZGl0UGF5bG9hZBIuLnNraWxpZW50Lm'
    'NvbW11bml0eS52MS5FdmVudEVkaXRQYXlsb2FkUmVxdWVzdBovLnNraWxpZW50LmNvbW11bml0'
    'eS52MS5FdmVudEVkaXRQYXlsb2FkUmVzcG9uc2USZwoMQW5zd2VyQ29ob3N0Eiouc2tpbGllbn'
    'QuY29tbXVuaXR5LnYxLkFuc3dlckNvaG9zdFJlcXVlc3QaKy5za2lsaWVudC5jb21tdW5pdHku'
    'djEuQW5zd2VyQ29ob3N0UmVzcG9uc2USagoNU29jaWV0eUV2ZW50cxIrLnNraWxpZW50LmNvbW'
    '11bml0eS52MS5Tb2NpZXR5RXZlbnRzUmVxdWVzdBosLnNraWxpZW50LmNvbW11bml0eS52MS5T'
    'b2NpZXR5RXZlbnRzUmVzcG9uc2USYwoJT3JnRXZlbnRzEicuc2tpbGllbnQuY29tbXVuaXR5Ln'
    'YxLk9yZ0V2ZW50c1JlcXVlc3QaKC5za2lsaWVudC5jb21tdW5pdHkudjEuT3JnRXZlbnRzUmVz'
    'cG9uc2UiA5ACARJeCglFdmVudFBhZ2USJy5za2lsaWVudC5jb21tdW5pdHkudjEuRXZlbnRQYW'
    'dlUmVxdWVzdBooLnNraWxpZW50LmNvbW11bml0eS52MS5FdmVudFBhZ2VSZXNwb25zZRJzChBT'
    'b2NpZXR5RXZlbnRMaXN0Ei4uc2tpbGllbnQuY29tbXVuaXR5LnYxLlNvY2lldHlFdmVudExpc3'
    'RSZXF1ZXN0Gi8uc2tpbGllbnQuY29tbXVuaXR5LnYxLlNvY2lldHlFdmVudExpc3RSZXNwb25z'
    'ZRJqCg1SZWdpc3RlckV2ZW50Eisuc2tpbGllbnQuY29tbXVuaXR5LnYxLlJlZ2lzdGVyRXZlbn'
    'RSZXF1ZXN0Giwuc2tpbGllbnQuY29tbXVuaXR5LnYxLlJlZ2lzdGVyRXZlbnRSZXNwb25zZRJ5'
    'ChJDYW5jZWxSZWdpc3RyYXRpb24SMC5za2lsaWVudC5jb21tdW5pdHkudjEuQ2FuY2VsUmVnaX'
    'N0cmF0aW9uUmVxdWVzdBoxLnNraWxpZW50LmNvbW11bml0eS52MS5DYW5jZWxSZWdpc3RyYXRp'
    'b25SZXNwb25zZRJ5ChJEZWNpZGVSZWdpc3RyYXRpb24SMC5za2lsaWVudC5jb21tdW5pdHkudj'
    'EuRGVjaWRlUmVnaXN0cmF0aW9uUmVxdWVzdBoxLnNraWxpZW50LmNvbW11bml0eS52MS5EZWNp'
    'ZGVSZWdpc3RyYXRpb25SZXNwb25zZRJeCglNeVRpY2tldHMSJy5za2lsaWVudC5jb21tdW5pdH'
    'kudjEuTXlUaWNrZXRzUmVxdWVzdBooLnNraWxpZW50LmNvbW11bml0eS52MS5NeVRpY2tldHNS'
    'ZXNwb25zZRJkCgtFdmVudFRpY2tldBIpLnNraWxpZW50LmNvbW11bml0eS52MS5FdmVudFRpY2'
    'tldFJlcXVlc3QaKi5za2lsaWVudC5jb21tdW5pdHkudjEuRXZlbnRUaWNrZXRSZXNwb25zZRJp'
    'CgtQdWJsaWNFdmVudBIpLnNraWxpZW50LmNvbW11bml0eS52MS5QdWJsaWNFdmVudFJlcXVlc3'
    'QaKi5za2lsaWVudC5jb21tdW5pdHkudjEuUHVibGljRXZlbnRSZXNwb25zZSIDkAIBEoUBChZT'
    'dGFydEd1ZXN0UmVnaXN0cmF0aW9uEjQuc2tpbGllbnQuY29tbXVuaXR5LnYxLlN0YXJ0R3Vlc3'
    'RSZWdpc3RyYXRpb25SZXF1ZXN0GjUuc2tpbGllbnQuY29tbXVuaXR5LnYxLlN0YXJ0R3Vlc3RS'
    'ZWdpc3RyYXRpb25SZXNwb25zZRKLAQoYQ29uZmlybUd1ZXN0UmVnaXN0cmF0aW9uEjYuc2tpbG'
    'llbnQuY29tbXVuaXR5LnYxLkNvbmZpcm1HdWVzdFJlZ2lzdHJhdGlvblJlcXVlc3QaNy5za2ls'
    'aWVudC5jb21tdW5pdHkudjEuQ29uZmlybUd1ZXN0UmVnaXN0cmF0aW9uUmVzcG9uc2USaQoLR3'
    'Vlc3RUaWNrZXQSKS5za2lsaWVudC5jb21tdW5pdHkudjEuR3Vlc3RUaWNrZXRSZXF1ZXN0Giou'
    'c2tpbGllbnQuY29tbXVuaXR5LnYxLkd1ZXN0VGlja2V0UmVzcG9uc2UiA5ACARKIAQoXVXBkYX'
    'RlR3Vlc3RSZWdpc3RyYXRpb24SNS5za2lsaWVudC5jb21tdW5pdHkudjEuVXBkYXRlR3Vlc3RS'
    'ZWdpc3RyYXRpb25SZXF1ZXN0GjYuc2tpbGllbnQuY29tbXVuaXR5LnYxLlVwZGF0ZUd1ZXN0Um'
    'VnaXN0cmF0aW9uUmVzcG9uc2USZAoLRXZlbnRNYW5hZ2USKS5za2lsaWVudC5jb21tdW5pdHku'
    'djEuRXZlbnRNYW5hZ2VSZXF1ZXN0Giouc2tpbGllbnQuY29tbXVuaXR5LnYxLkV2ZW50TWFuYW'
    'dlUmVzcG9uc2USagoNQWRkRXZlbnRTdGFmZhIrLnNraWxpZW50LmNvbW11bml0eS52MS5BZGRF'
    'dmVudFN0YWZmUmVxdWVzdBosLnNraWxpZW50LmNvbW11bml0eS52MS5BZGRFdmVudFN0YWZmUm'
    'VzcG9uc2UScwoQUmVtb3ZlRXZlbnRTdGFmZhIuLnNraWxpZW50LmNvbW11bml0eS52MS5SZW1v'
    'dmVFdmVudFN0YWZmUmVxdWVzdBovLnNraWxpZW50LmNvbW11bml0eS52MS5SZW1vdmVFdmVudF'
    'N0YWZmUmVzcG9uc2USeQoSTWVzc2FnZVJlZ2lzdHJhbnRzEjAuc2tpbGllbnQuY29tbXVuaXR5'
    'LnYxLk1lc3NhZ2VSZWdpc3RyYW50c1JlcXVlc3QaMS5za2lsaWVudC5jb21tdW5pdHkudjEuTW'
    'Vzc2FnZVJlZ2lzdHJhbnRzUmVzcG9uc2USfAoTU3VibWl0RXZlbnRGZWVkYmFjaxIxLnNraWxp'
    'ZW50LmNvbW11bml0eS52MS5TdWJtaXRFdmVudEZlZWRiYWNrUmVxdWVzdBoyLnNraWxpZW50Lm'
    'NvbW11bml0eS52MS5TdWJtaXRFdmVudEZlZWRiYWNrUmVzcG9uc2USZAoLQ2hlY2tJblNjYW4S'
    'KS5za2lsaWVudC5jb21tdW5pdHkudjEuQ2hlY2tJblNjYW5SZXF1ZXN0Giouc2tpbGllbnQuY2'
    '9tbXVuaXR5LnYxLkNoZWNrSW5TY2FuUmVzcG9uc2USagoNQ2hlY2tJblNlYXJjaBIrLnNraWxp'
    'ZW50LmNvbW11bml0eS52MS5DaGVja0luU2VhcmNoUmVxdWVzdBosLnNraWxpZW50LmNvbW11bm'
    'l0eS52MS5DaGVja0luU2VhcmNoUmVzcG9uc2USagoNQ2hlY2tJblBlcnNvbhIrLnNraWxpZW50'
    'LmNvbW11bml0eS52MS5DaGVja0luUGVyc29uUmVxdWVzdBosLnNraWxpZW50LmNvbW11bml0eS'
    '52MS5DaGVja0luUGVyc29uUmVzcG9uc2USZwoMQ2hlY2tJbkVtYWlsEiouc2tpbGllbnQuY29t'
    'bXVuaXR5LnYxLkNoZWNrSW5FbWFpbFJlcXVlc3QaKy5za2lsaWVudC5jb21tdW5pdHkudjEuQ2'
    'hlY2tJbkVtYWlsUmVzcG9uc2USbQoORXZlbnRIZWFkY291bnQSLC5za2lsaWVudC5jb21tdW5p'
    'dHkudjEuRXZlbnRIZWFkY291bnRSZXF1ZXN0Gi0uc2tpbGllbnQuY29tbXVuaXR5LnYxLkV2ZW'
    '50SGVhZGNvdW50UmVzcG9uc2UScwoQU29jaWV0eUV2ZW50Q29kZRIuLnNraWxpZW50LmNvbW11'
    'bml0eS52MS5Tb2NpZXR5RXZlbnRDb2RlUmVxdWVzdBovLnNraWxpZW50LmNvbW11bml0eS52MS'
    '5Tb2NpZXR5RXZlbnRDb2RlUmVzcG9uc2USZAoLU2VsZkNoZWNrSW4SKS5za2lsaWVudC5jb21t'
    'dW5pdHkudjEuU2VsZkNoZWNrSW5SZXF1ZXN0Giouc2tpbGllbnQuY29tbXVuaXR5LnYxLlNlbG'
    'ZDaGVja0luUmVzcG9uc2USZwoMQ2xvc2VvdXRQYWdlEiouc2tpbGllbnQuY29tbXVuaXR5LnYx'
    'LkNsb3Nlb3V0UGFnZVJlcXVlc3QaKy5za2lsaWVudC5jb21tdW5pdHkudjEuQ2xvc2VvdXRQYW'
    'dlUmVzcG9uc2USagoNRml4QXR0ZW5kYW5jZRIrLnNraWxpZW50LmNvbW11bml0eS52MS5GaXhB'
    'dHRlbmRhbmNlUmVxdWVzdBosLnNraWxpZW50LmNvbW11bml0eS52MS5GaXhBdHRlbmRhbmNlUm'
    'VzcG9uc2USbQoOU2V0RXZlbnRSZXN1bHQSLC5za2lsaWVudC5jb21tdW5pdHkudjEuU2V0RXZl'
    'bnRSZXN1bHRSZXF1ZXN0Gi0uc2tpbGllbnQuY29tbXVuaXR5LnYxLlNldEV2ZW50UmVzdWx0Um'
    'VzcG9uc2USdgoRTG9nVm9sdW50ZWVySG91cnMSLy5za2lsaWVudC5jb21tdW5pdHkudjEuTG9n'
    'Vm9sdW50ZWVySG91cnNSZXF1ZXN0GjAuc2tpbGllbnQuY29tbXVuaXR5LnYxLkxvZ1ZvbHVudG'
    'VlckhvdXJzUmVzcG9uc2USdgoRSXNzdWVFdmVudEVudHJpZXMSLy5za2lsaWVudC5jb21tdW5p'
    'dHkudjEuSXNzdWVFdmVudEVudHJpZXNSZXF1ZXN0GjAuc2tpbGllbnQuY29tbXVuaXR5LnYxLk'
    'lzc3VlRXZlbnRFbnRyaWVzUmVzcG9uc2USeQoSRXZlbnRBdHRlbmRlZXNSb3dzEjAuc2tpbGll'
    'bnQuY29tbXVuaXR5LnYxLkV2ZW50QXR0ZW5kZWVzUm93c1JlcXVlc3QaMS5za2lsaWVudC5jb2'
    '1tdW5pdHkudjEuRXZlbnRBdHRlbmRlZXNSb3dzUmVzcG9uc2USfwoUUHJvcG9zZVBheW1lbnRN'
    'ZXRob2QSMi5za2lsaWVudC5jb21tdW5pdHkudjEuUHJvcG9zZVBheW1lbnRNZXRob2RSZXF1ZX'
    'N0GjMuc2tpbGllbnQuY29tbXVuaXR5LnYxLlByb3Bvc2VQYXltZW50TWV0aG9kUmVzcG9uc2US'
    'fwoUQ29uZmlybVBheW1lbnRNZXRob2QSMi5za2lsaWVudC5jb21tdW5pdHkudjEuQ29uZmlybV'
    'BheW1lbnRNZXRob2RSZXF1ZXN0GjMuc2tpbGllbnQuY29tbXVuaXR5LnYxLkNvbmZpcm1QYXlt'
    'ZW50TWV0aG9kUmVzcG9uc2USeQoSUGF5bWVudERldGFpbHNQYWdlEjAuc2tpbGllbnQuY29tbX'
    'VuaXR5LnYxLlBheW1lbnREZXRhaWxzUGFnZVJlcXVlc3QaMS5za2lsaWVudC5jb21tdW5pdHku'
    'djEuUGF5bWVudERldGFpbHNQYWdlUmVzcG9uc2USagoNVGlja2V0UGF5bWVudBIrLnNraWxpZW'
    '50LmNvbW11bml0eS52MS5UaWNrZXRQYXltZW50UmVxdWVzdBosLnNraWxpZW50LmNvbW11bml0'
    'eS52MS5UaWNrZXRQYXltZW50UmVzcG9uc2USagoNU3VibWl0UmVjZWlwdBIrLnNraWxpZW50Lm'
    'NvbW11bml0eS52MS5TdWJtaXRSZWNlaXB0UmVxdWVzdBosLnNraWxpZW50LmNvbW11bml0eS52'
    'MS5TdWJtaXRSZWNlaXB0UmVzcG9uc2USbQoOUGF5bWVudHNSZXZpZXcSLC5za2lsaWVudC5jb2'
    '1tdW5pdHkudjEuUGF5bWVudHNSZXZpZXdSZXF1ZXN0Gi0uc2tpbGllbnQuY29tbXVuaXR5LnYx'
    'LlBheW1lbnRzUmV2aWV3UmVzcG9uc2USagoNUmV2aWV3UGF5bWVudBIrLnNraWxpZW50LmNvbW'
    '11bml0eS52MS5SZXZpZXdQYXltZW50UmVxdWVzdBosLnNraWxpZW50LmNvbW11bml0eS52MS5S'
    'ZXZpZXdQYXltZW50UmVzcG9uc2USdgoRUmFpc2VQYXltZW50SXNzdWUSLy5za2lsaWVudC5jb2'
    '1tdW5pdHkudjEuUmFpc2VQYXltZW50SXNzdWVSZXF1ZXN0GjAuc2tpbGllbnQuY29tbXVuaXR5'
    'LnYxLlJhaXNlUGF5bWVudElzc3VlUmVzcG9uc2USbQoOTWFya1JlZnVuZFNlbnQSLC5za2lsaW'
    'VudC5jb21tdW5pdHkudjEuTWFya1JlZnVuZFNlbnRSZXF1ZXN0Gi0uc2tpbGllbnQuY29tbXVu'
    'aXR5LnYxLk1hcmtSZWZ1bmRTZW50UmVzcG9uc2USagoNQ29uZmlybVJlZnVuZBIrLnNraWxpZW'
    '50LmNvbW11bml0eS52MS5Db25maXJtUmVmdW5kUmVxdWVzdBosLnNraWxpZW50LmNvbW11bml0'
    'eS52MS5Db25maXJtUmVmdW5kUmVzcG9uc2USbAoMU29jaWV0eUNhcmRzEiouc2tpbGllbnQuY2'
    '9tbXVuaXR5LnYxLlNvY2lldHlDYXJkc1JlcXVlc3QaKy5za2lsaWVudC5jb21tdW5pdHkudjEu'
    'U29jaWV0eUNhcmRzUmVzcG9uc2UiA5ACARJyCg5DYW5MaXN0ZW5FdmVudBIsLnNraWxpZW50Lm'
    'NvbW11bml0eS52MS5DYW5MaXN0ZW5FdmVudFJlcXVlc3QaLS5za2lsaWVudC5jb21tdW5pdHku'
    'djEuQ2FuTGlzdGVuRXZlbnRSZXNwb25zZSIDkAIBEmkKC1JlY29yZEZhY3RzEikuc2tpbGllbn'
    'QuY29tbXVuaXR5LnYxLlJlY29yZEZhY3RzUmVxdWVzdBoqLnNraWxpZW50LmNvbW11bml0eS52'
    'MS5SZWNvcmRGYWN0c1Jlc3BvbnNlIgOQAgESaQoLTm90aWNlRmFjdHMSKS5za2lsaWVudC5jb2'
    '1tdW5pdHkudjEuTm90aWNlRmFjdHNSZXF1ZXN0Giouc2tpbGllbnQuY29tbXVuaXR5LnYxLk5v'
    'dGljZUZhY3RzUmVzcG9uc2UiA5ACARJvCg1HdWVzdENvbnRhY3RzEisuc2tpbGllbnQuY29tbX'
    'VuaXR5LnYxLkd1ZXN0Q29udGFjdHNSZXF1ZXN0Giwuc2tpbGllbnQuY29tbXVuaXR5LnYxLkd1'
    'ZXN0Q29udGFjdHNSZXNwb25zZSIDkAIBEmoKDVJlcG9ydFRhcmdldHMSKy5za2lsaWVudC5jb2'
    '1tdW5pdHkudjEuUmVwb3J0VGFyZ2V0c1JlcXVlc3QaLC5za2lsaWVudC5jb21tdW5pdHkudjEu'
    'UmVwb3J0VGFyZ2V0c1Jlc3BvbnNlEogBChdTdGFydFBhaWRUaWNrZXRDaGVja291dBI1LnNraW'
    'xpZW50LmNvbW11bml0eS52MS5TdGFydFBhaWRUaWNrZXRDaGVja291dFJlcXVlc3QaNi5za2ls'
    'aWVudC5jb21tdW5pdHkudjEuU3RhcnRQYWlkVGlja2V0Q2hlY2tvdXRSZXNwb25zZQ==');
