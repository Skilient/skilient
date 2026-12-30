// This is a generated file - do not edit.
//
// Generated from skilient/people/v1/people.proto.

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

@$core.Deprecated('Use personCardDescriptor instead')
const PersonCard$json = {
  '1': 'PersonCard',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
    {'1': 'full_name', '3': 3, '4': 1, '5': 9, '10': 'fullName'},
    {'1': 'avatar_path', '3': 4, '4': 1, '5': 9, '10': 'avatarPath'},
    {'1': 'department', '3': 5, '4': 1, '5': 9, '10': 'department'},
    {'1': 'graduation_year', '3': 6, '4': 1, '5': 5, '10': 'graduationYear'},
  ],
};

/// Descriptor for `PersonCard`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List personCardDescriptor = $convert.base64Decode(
    'CgpQZXJzb25DYXJkEhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBIaCgh1c2VybmFtZRgCIAEoCV'
    'IIdXNlcm5hbWUSGwoJZnVsbF9uYW1lGAMgASgJUghmdWxsTmFtZRIfCgthdmF0YXJfcGF0aBgE'
    'IAEoCVIKYXZhdGFyUGF0aBIeCgpkZXBhcnRtZW50GAUgASgJUgpkZXBhcnRtZW50EicKD2dyYW'
    'R1YXRpb25feWVhchgGIAEoBVIOZ3JhZHVhdGlvblllYXI=');

@$core.Deprecated('Use tourProgressDescriptor instead')
const TourProgress$json = {
  '1': 'TourProgress',
  '2': [
    {'1': 'started', '3': 1, '4': 1, '5': 8, '10': 'started'},
    {'1': 'step', '3': 2, '4': 1, '5': 5, '10': 'step'},
    {'1': 'completed', '3': 3, '4': 1, '5': 8, '10': 'completed'},
    {'1': 'skipped', '3': 4, '4': 1, '5': 8, '10': 'skipped'},
  ],
};

/// Descriptor for `TourProgress`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List tourProgressDescriptor = $convert.base64Decode(
    'CgxUb3VyUHJvZ3Jlc3MSGAoHc3RhcnRlZBgBIAEoCFIHc3RhcnRlZBISCgRzdGVwGAIgASgFUg'
    'RzdGVwEhwKCWNvbXBsZXRlZBgDIAEoCFIJY29tcGxldGVkEhgKB3NraXBwZWQYBCABKAhSB3Nr'
    'aXBwZWQ=');

@$core.Deprecated('Use departmentDescriptor instead')
const Department$json = {
  '1': 'Department',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'programmes', '3': 3, '4': 3, '5': 9, '10': 'programmes'},
  ],
};

/// Descriptor for `Department`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List departmentDescriptor = $convert.base64Decode(
    'CgpEZXBhcnRtZW50Eg4KAmlkGAEgASgJUgJpZBISCgRuYW1lGAIgASgJUgRuYW1lEh4KCnByb2'
    'dyYW1tZXMYAyADKAlSCnByb2dyYW1tZXM=');

@$core.Deprecated('Use universityDescriptor instead')
const University$json = {
  '1': 'University',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'slug', '3': 3, '4': 1, '5': 9, '10': 'slug'},
    {'1': 'live', '3': 4, '4': 1, '5': 8, '10': 'live'},
  ],
};

/// Descriptor for `University`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List universityDescriptor = $convert.base64Decode(
    'CgpVbml2ZXJzaXR5Eg4KAmlkGAEgASgJUgJpZBISCgRuYW1lGAIgASgJUgRuYW1lEhIKBHNsdW'
    'cYAyABKAlSBHNsdWcSEgoEbGl2ZRgEIAEoCFIEbGl2ZQ==');

@$core.Deprecated('Use getShellRequestDescriptor instead')
const GetShellRequest$json = {
  '1': 'GetShellRequest',
};

/// Descriptor for `GetShellRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getShellRequestDescriptor =
    $convert.base64Decode('Cg9HZXRTaGVsbFJlcXVlc3Q=');

@$core.Deprecated('Use getShellResponseDescriptor instead')
const GetShellResponse$json = {
  '1': 'GetShellResponse',
  '2': [
    {
      '1': 'me',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.skilient.people.v1.GetShellResponse.Me',
      '10': 'me'
    },
    {
      '1': 'tour',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.skilient.people.v1.TourProgress',
      '10': 'tour'
    },
    {
      '1': 'badges',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.skilient.people.v1.GetShellResponse.Badges',
      '10': 'badges'
    },
  ],
  '3': [GetShellResponse_Me$json, GetShellResponse_Badges$json],
};

@$core.Deprecated('Use getShellResponseDescriptor instead')
const GetShellResponse_Me$json = {
  '1': 'Me',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'full_name', '3': 2, '4': 1, '5': 9, '10': 'fullName'},
    {'1': 'username', '3': 3, '4': 1, '5': 9, '10': 'username'},
    {'1': 'avatar_path', '3': 4, '4': 1, '5': 9, '10': 'avatarPath'},
    {'1': 'university_id', '3': 5, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'university_name', '3': 6, '4': 1, '5': 9, '10': 'universityName'},
    {'1': 'role', '3': 7, '4': 1, '5': 9, '10': 'role'},
    {'1': 'status', '3': 8, '4': 1, '5': 9, '10': 'status'},
    {
      '1': 'onboarding_complete',
      '3': 9,
      '4': 1,
      '5': 8,
      '10': 'onboardingComplete'
    },
  ],
};

@$core.Deprecated('Use getShellResponseDescriptor instead')
const GetShellResponse_Badges$json = {
  '1': 'Badges',
  '2': [
    {'1': 'chat', '3': 1, '4': 1, '5': 5, '10': 'chat'},
    {'1': 'notifications', '3': 2, '4': 1, '5': 5, '10': 'notifications'},
    {'1': 'friends', '3': 3, '4': 1, '5': 5, '10': 'friends'},
    {'1': 'ventures', '3': 4, '4': 1, '5': 5, '10': 'ventures'},
    {'1': 'openings', '3': 5, '4': 1, '5': 5, '10': 'openings'},
  ],
};

/// Descriptor for `GetShellResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getShellResponseDescriptor = $convert.base64Decode(
    'ChBHZXRTaGVsbFJlc3BvbnNlEjcKAm1lGAEgASgLMicuc2tpbGllbnQucGVvcGxlLnYxLkdldF'
    'NoZWxsUmVzcG9uc2UuTWVSAm1lEjQKBHRvdXIYAiABKAsyIC5za2lsaWVudC5wZW9wbGUudjEu'
    'VG91clByb2dyZXNzUgR0b3VyEkMKBmJhZGdlcxgDIAEoCzIrLnNraWxpZW50LnBlb3BsZS52MS'
    '5HZXRTaGVsbFJlc3BvbnNlLkJhZGdlc1IGYmFkZ2VzGqICCgJNZRIXCgd1c2VyX2lkGAEgASgJ'
    'UgZ1c2VySWQSGwoJZnVsbF9uYW1lGAIgASgJUghmdWxsTmFtZRIaCgh1c2VybmFtZRgDIAEoCV'
    'IIdXNlcm5hbWUSHwoLYXZhdGFyX3BhdGgYBCABKAlSCmF2YXRhclBhdGgSIwoNdW5pdmVyc2l0'
    'eV9pZBgFIAEoCVIMdW5pdmVyc2l0eUlkEicKD3VuaXZlcnNpdHlfbmFtZRgGIAEoCVIOdW5pdm'
    'Vyc2l0eU5hbWUSEgoEcm9sZRgHIAEoCVIEcm9sZRIWCgZzdGF0dXMYCCABKAlSBnN0YXR1cxIv'
    'ChNvbmJvYXJkaW5nX2NvbXBsZXRlGAkgASgIUhJvbmJvYXJkaW5nQ29tcGxldGUalAEKBkJhZG'
    'dlcxISCgRjaGF0GAEgASgFUgRjaGF0EiQKDW5vdGlmaWNhdGlvbnMYAiABKAVSDW5vdGlmaWNh'
    'dGlvbnMSGAoHZnJpZW5kcxgDIAEoBVIHZnJpZW5kcxIaCgh2ZW50dXJlcxgEIAEoBVIIdmVudH'
    'VyZXMSGgoIb3BlbmluZ3MYBSABKAVSCG9wZW5pbmdz');

@$core.Deprecated('Use todoCountsRequestDescriptor instead')
const TodoCountsRequest$json = {
  '1': 'TodoCountsRequest',
};

/// Descriptor for `TodoCountsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List todoCountsRequestDescriptor =
    $convert.base64Decode('ChFUb2RvQ291bnRzUmVxdWVzdA==');

@$core.Deprecated('Use todoCountsResponseDescriptor instead')
const TodoCountsResponse$json = {
  '1': 'TodoCountsResponse',
  '2': [
    {'1': 'total', '3': 1, '4': 1, '5': 5, '10': 'total'},
    {'1': 'requests', '3': 2, '4': 1, '5': 5, '10': 'requests'},
    {'1': 'applications', '3': 3, '4': 1, '5': 5, '10': 'applications'},
    {'1': 'invites', '3': 4, '4': 1, '5': 5, '10': 'invites'},
    {'1': 'confirm', '3': 5, '4': 1, '5': 5, '10': 'confirm'},
    {'1': 'endorse', '3': 6, '4': 1, '5': 5, '10': 'endorse'},
  ],
};

/// Descriptor for `TodoCountsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List todoCountsResponseDescriptor = $convert.base64Decode(
    'ChJUb2RvQ291bnRzUmVzcG9uc2USFAoFdG90YWwYASABKAVSBXRvdGFsEhoKCHJlcXVlc3RzGA'
    'IgASgFUghyZXF1ZXN0cxIiCgxhcHBsaWNhdGlvbnMYAyABKAVSDGFwcGxpY2F0aW9ucxIYCgdp'
    'bnZpdGVzGAQgASgFUgdpbnZpdGVzEhgKB2NvbmZpcm0YBSABKAVSB2NvbmZpcm0SGAoHZW5kb3'
    'JzZRgGIAEoBVIHZW5kb3JzZQ==');

@$core.Deprecated('Use nextBestActionRequestDescriptor instead')
const NextBestActionRequest$json = {
  '1': 'NextBestActionRequest',
};

/// Descriptor for `NextBestActionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List nextBestActionRequestDescriptor =
    $convert.base64Decode('ChVOZXh0QmVzdEFjdGlvblJlcXVlc3Q=');

@$core.Deprecated('Use nextBestActionResponseDescriptor instead')
const NextBestActionResponse$json = {
  '1': 'NextBestActionResponse',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'body', '3': 3, '4': 1, '5': 9, '10': 'body'},
    {'1': 'href', '3': 4, '4': 1, '5': 9, '10': 'href'},
  ],
};

/// Descriptor for `NextBestActionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List nextBestActionResponseDescriptor =
    $convert.base64Decode(
        'ChZOZXh0QmVzdEFjdGlvblJlc3BvbnNlEhAKA2tleRgBIAEoCVIDa2V5EhQKBXRpdGxlGAIgAS'
        'gJUgV0aXRsZRISCgRib2R5GAMgASgJUgRib2R5EhIKBGhyZWYYBCABKAlSBGhyZWY=');

@$core.Deprecated('Use gettingStartedRequestDescriptor instead')
const GettingStartedRequest$json = {
  '1': 'GettingStartedRequest',
};

/// Descriptor for `GettingStartedRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List gettingStartedRequestDescriptor =
    $convert.base64Decode('ChVHZXR0aW5nU3RhcnRlZFJlcXVlc3Q=');

@$core.Deprecated('Use gettingStartedResponseDescriptor instead')
const GettingStartedResponse$json = {
  '1': 'GettingStartedResponse',
  '2': [
    {
      '1': 'items',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.GettingStartedResponse.Item',
      '10': 'items'
    },
    {'1': 'done', '3': 2, '4': 1, '5': 5, '10': 'done'},
    {'1': 'total', '3': 3, '4': 1, '5': 5, '10': 'total'},
  ],
  '3': [GettingStartedResponse_Item$json],
};

@$core.Deprecated('Use gettingStartedResponseDescriptor instead')
const GettingStartedResponse_Item$json = {
  '1': 'Item',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'label', '3': 2, '4': 1, '5': 9, '10': 'label'},
    {'1': 'href', '3': 3, '4': 1, '5': 9, '10': 'href'},
    {'1': 'points', '3': 4, '4': 1, '5': 1, '10': 'points'},
    {'1': 'has_points', '3': 5, '4': 1, '5': 8, '10': 'hasPoints'},
    {'1': 'note', '3': 6, '4': 1, '5': 9, '10': 'note'},
    {'1': 'done', '3': 7, '4': 1, '5': 8, '10': 'done'},
  ],
};

/// Descriptor for `GettingStartedResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List gettingStartedResponseDescriptor = $convert.base64Decode(
    'ChZHZXR0aW5nU3RhcnRlZFJlc3BvbnNlEkUKBWl0ZW1zGAEgAygLMi8uc2tpbGllbnQucGVvcG'
    'xlLnYxLkdldHRpbmdTdGFydGVkUmVzcG9uc2UuSXRlbVIFaXRlbXMSEgoEZG9uZRgCIAEoBVIE'
    'ZG9uZRIUCgV0b3RhbBgDIAEoBVIFdG90YWwaoQEKBEl0ZW0SEAoDa2V5GAEgASgJUgNrZXkSFA'
    'oFbGFiZWwYAiABKAlSBWxhYmVsEhIKBGhyZWYYAyABKAlSBGhyZWYSFgoGcG9pbnRzGAQgASgB'
    'UgZwb2ludHMSHQoKaGFzX3BvaW50cxgFIAEoCFIJaGFzUG9pbnRzEhIKBG5vdGUYBiABKAlSBG'
    '5vdGUSEgoEZG9uZRgHIAEoCFIEZG9uZQ==');

@$core.Deprecated('Use learnStateRequestDescriptor instead')
const LearnStateRequest$json = {
  '1': 'LearnStateRequest',
  '2': [
    {'1': 'tour', '3': 1, '4': 1, '5': 9, '10': 'tour'},
  ],
};

/// Descriptor for `LearnStateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List learnStateRequestDescriptor = $convert
    .base64Decode('ChFMZWFyblN0YXRlUmVxdWVzdBISCgR0b3VyGAEgASgJUgR0b3Vy');

@$core.Deprecated('Use learnStateResponseDescriptor instead')
const LearnStateResponse$json = {
  '1': 'LearnStateResponse',
  '2': [
    {
      '1': 'ui',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.LearnStateResponse.UiValue',
      '10': 'ui'
    },
    {'1': 'tips_seen', '3': 2, '4': 3, '5': 9, '10': 'tipsSeen'},
    {
      '1': 'tour',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.skilient.people.v1.TourProgress',
      '10': 'tour'
    },
  ],
  '3': [LearnStateResponse_UiValue$json],
};

@$core.Deprecated('Use learnStateResponseDescriptor instead')
const LearnStateResponse_UiValue$json = {
  '1': 'UiValue',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value_json', '3': 2, '4': 1, '5': 9, '10': 'valueJson'},
  ],
};

/// Descriptor for `LearnStateResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List learnStateResponseDescriptor = $convert.base64Decode(
    'ChJMZWFyblN0YXRlUmVzcG9uc2USPgoCdWkYASADKAsyLi5za2lsaWVudC5wZW9wbGUudjEuTG'
    'Vhcm5TdGF0ZVJlc3BvbnNlLlVpVmFsdWVSAnVpEhsKCXRpcHNfc2VlbhgCIAMoCVIIdGlwc1Nl'
    'ZW4SNAoEdG91chgDIAEoCzIgLnNraWxpZW50LnBlb3BsZS52MS5Ub3VyUHJvZ3Jlc3NSBHRvdX'
    'IaOgoHVWlWYWx1ZRIQCgNrZXkYASABKAlSA2tleRIdCgp2YWx1ZV9qc29uGAIgASgJUgl2YWx1'
    'ZUpzb24=');

@$core.Deprecated('Use getMyProfileRequestDescriptor instead')
const GetMyProfileRequest$json = {
  '1': 'GetMyProfileRequest',
};

/// Descriptor for `GetMyProfileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMyProfileRequestDescriptor =
    $convert.base64Decode('ChNHZXRNeVByb2ZpbGVSZXF1ZXN0');

@$core.Deprecated('Use getMyProfileResponseDescriptor instead')
const GetMyProfileResponse$json = {
  '1': 'GetMyProfileResponse',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'role', '3': 2, '4': 1, '5': 9, '10': 'role'},
    {'1': 'university_id', '3': 3, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'university_name', '3': 4, '4': 1, '5': 9, '10': 'universityName'},
    {'1': 'full_name', '3': 5, '4': 1, '5': 9, '10': 'fullName'},
    {'1': 'username', '3': 6, '4': 1, '5': 9, '10': 'username'},
    {'1': 'department', '3': 7, '4': 1, '5': 9, '10': 'department'},
    {'1': 'department_id', '3': 8, '4': 1, '5': 9, '10': 'departmentId'},
    {'1': 'programme', '3': 9, '4': 1, '5': 9, '10': 'programme'},
    {'1': 'graduation_year', '3': 10, '4': 1, '5': 5, '10': 'graduationYear'},
    {'1': 'campus', '3': 11, '4': 1, '5': 9, '10': 'campus'},
    {'1': 'bio', '3': 12, '4': 1, '5': 9, '10': 'bio'},
    {'1': 'avatar_path', '3': 13, '4': 1, '5': 9, '10': 'avatarPath'},
    {'1': 'cover_path', '3': 14, '4': 1, '5': 9, '10': 'coverPath'},
    {'1': 'visibility', '3': 15, '4': 1, '5': 9, '10': 'visibility'},
    {
      '1': 'recruiter_visible',
      '3': 16,
      '4': 1,
      '5': 8,
      '10': 'recruiterVisible'
    },
    {'1': 'looking_for', '3': 17, '4': 3, '5': 9, '10': 'lookingFor'},
    {
      '1': 'onboarding_complete',
      '3': 18,
      '4': 1,
      '5': 8,
      '10': 'onboardingComplete'
    },
    {'1': 'read_receipts', '3': 19, '4': 1, '5': 8, '10': 'readReceipts'},
    {
      '1': 'leaderboard_opt_out',
      '3': 20,
      '4': 1,
      '5': 8,
      '10': 'leaderboardOptOut'
    },
    {'1': 'status', '3': 21, '4': 1, '5': 9, '10': 'status'},
    {'1': 'delete_after', '3': 22, '4': 1, '5': 9, '10': 'deleteAfter'},
    {'1': 'dm_policy', '3': 23, '4': 1, '5': 9, '10': 'dmPolicy'},
    {'1': 'show_active', '3': 24, '4': 1, '5': 8, '10': 'showActive'},
  ],
};

/// Descriptor for `GetMyProfileResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMyProfileResponseDescriptor = $convert.base64Decode(
    'ChRHZXRNeVByb2ZpbGVSZXNwb25zZRIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQSEgoEcm9sZR'
    'gCIAEoCVIEcm9sZRIjCg11bml2ZXJzaXR5X2lkGAMgASgJUgx1bml2ZXJzaXR5SWQSJwoPdW5p'
    'dmVyc2l0eV9uYW1lGAQgASgJUg51bml2ZXJzaXR5TmFtZRIbCglmdWxsX25hbWUYBSABKAlSCG'
    'Z1bGxOYW1lEhoKCHVzZXJuYW1lGAYgASgJUgh1c2VybmFtZRIeCgpkZXBhcnRtZW50GAcgASgJ'
    'UgpkZXBhcnRtZW50EiMKDWRlcGFydG1lbnRfaWQYCCABKAlSDGRlcGFydG1lbnRJZBIcCglwcm'
    '9ncmFtbWUYCSABKAlSCXByb2dyYW1tZRInCg9ncmFkdWF0aW9uX3llYXIYCiABKAVSDmdyYWR1'
    'YXRpb25ZZWFyEhYKBmNhbXB1cxgLIAEoCVIGY2FtcHVzEhAKA2JpbxgMIAEoCVIDYmlvEh8KC2'
    'F2YXRhcl9wYXRoGA0gASgJUgphdmF0YXJQYXRoEh0KCmNvdmVyX3BhdGgYDiABKAlSCWNvdmVy'
    'UGF0aBIeCgp2aXNpYmlsaXR5GA8gASgJUgp2aXNpYmlsaXR5EisKEXJlY3J1aXRlcl92aXNpYm'
    'xlGBAgASgIUhByZWNydWl0ZXJWaXNpYmxlEh8KC2xvb2tpbmdfZm9yGBEgAygJUgpsb29raW5n'
    'Rm9yEi8KE29uYm9hcmRpbmdfY29tcGxldGUYEiABKAhSEm9uYm9hcmRpbmdDb21wbGV0ZRIjCg'
    '1yZWFkX3JlY2VpcHRzGBMgASgIUgxyZWFkUmVjZWlwdHMSLgoTbGVhZGVyYm9hcmRfb3B0X291'
    'dBgUIAEoCFIRbGVhZGVyYm9hcmRPcHRPdXQSFgoGc3RhdHVzGBUgASgJUgZzdGF0dXMSIQoMZG'
    'VsZXRlX2FmdGVyGBYgASgJUgtkZWxldGVBZnRlchIbCglkbV9wb2xpY3kYFyABKAlSCGRtUG9s'
    'aWN5Eh8KC3Nob3dfYWN0aXZlGBggASgIUgpzaG93QWN0aXZl');

@$core.Deprecated('Use getProfileRequestDescriptor instead')
const GetProfileRequest$json = {
  '1': 'GetProfileRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `GetProfileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getProfileRequestDescriptor = $convert.base64Decode(
    'ChFHZXRQcm9maWxlUmVxdWVzdBIaCgh1c2VybmFtZRgBIAEoCVIIdXNlcm5hbWU=');

@$core.Deprecated('Use getProfileResponseDescriptor instead')
const GetProfileResponse$json = {
  '1': 'GetProfileResponse',
  '2': [
    {
      '1': 'full',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.skilient.people.v1.GetProfileResponse.Full',
      '9': 0,
      '10': 'full'
    },
    {
      '1': 'card',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.skilient.people.v1.GetProfileResponse.Card',
      '9': 0,
      '10': 'card'
    },
    {'1': 'not_found', '3': 3, '4': 1, '5': 8, '9': 0, '10': 'notFound'},
  ],
  '3': [GetProfileResponse_Full$json, GetProfileResponse_Card$json],
  '8': [
    {'1': 'result'},
  ],
};

@$core.Deprecated('Use getProfileResponseDescriptor instead')
const GetProfileResponse_Full$json = {
  '1': 'Full',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
    {'1': 'full_name', '3': 3, '4': 1, '5': 9, '10': 'fullName'},
    {'1': 'university_name', '3': 4, '4': 1, '5': 9, '10': 'universityName'},
    {'1': 'department', '3': 5, '4': 1, '5': 9, '10': 'department'},
    {'1': 'programme', '3': 6, '4': 1, '5': 9, '10': 'programme'},
    {'1': 'graduation_year', '3': 7, '4': 1, '5': 5, '10': 'graduationYear'},
    {'1': 'campus', '3': 8, '4': 1, '5': 9, '10': 'campus'},
    {'1': 'bio', '3': 9, '4': 1, '5': 9, '10': 'bio'},
    {'1': 'avatar_path', '3': 10, '4': 1, '5': 9, '10': 'avatarPath'},
    {'1': 'cover_path', '3': 11, '4': 1, '5': 9, '10': 'coverPath'},
    {'1': 'visibility', '3': 12, '4': 1, '5': 9, '10': 'visibility'},
    {'1': 'looking_for', '3': 13, '4': 3, '5': 9, '10': 'lookingFor'},
    {'1': 'is_owner', '3': 14, '4': 1, '5': 8, '10': 'isOwner'},
  ],
};

@$core.Deprecated('Use getProfileResponseDescriptor instead')
const GetProfileResponse_Card$json = {
  '1': 'Card',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
    {'1': 'full_name', '3': 3, '4': 1, '5': 9, '10': 'fullName'},
    {'1': 'department', '3': 4, '4': 1, '5': 9, '10': 'department'},
    {'1': 'graduation_year', '3': 5, '4': 1, '5': 5, '10': 'graduationYear'},
    {'1': 'visibility', '3': 6, '4': 1, '5': 9, '10': 'visibility'},
  ],
};

/// Descriptor for `GetProfileResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getProfileResponseDescriptor = $convert.base64Decode(
    'ChJHZXRQcm9maWxlUmVzcG9uc2USQQoEZnVsbBgBIAEoCzIrLnNraWxpZW50LnBlb3BsZS52MS'
    '5HZXRQcm9maWxlUmVzcG9uc2UuRnVsbEgAUgRmdWxsEkEKBGNhcmQYAiABKAsyKy5za2lsaWVu'
    'dC5wZW9wbGUudjEuR2V0UHJvZmlsZVJlc3BvbnNlLkNhcmRIAFIEY2FyZBIdCglub3RfZm91bm'
    'QYAyABKAhIAFIIbm90Rm91bmQargMKBEZ1bGwSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklkEhoK'
    'CHVzZXJuYW1lGAIgASgJUgh1c2VybmFtZRIbCglmdWxsX25hbWUYAyABKAlSCGZ1bGxOYW1lEi'
    'cKD3VuaXZlcnNpdHlfbmFtZRgEIAEoCVIOdW5pdmVyc2l0eU5hbWUSHgoKZGVwYXJ0bWVudBgF'
    'IAEoCVIKZGVwYXJ0bWVudBIcCglwcm9ncmFtbWUYBiABKAlSCXByb2dyYW1tZRInCg9ncmFkdW'
    'F0aW9uX3llYXIYByABKAVSDmdyYWR1YXRpb25ZZWFyEhYKBmNhbXB1cxgIIAEoCVIGY2FtcHVz'
    'EhAKA2JpbxgJIAEoCVIDYmlvEh8KC2F2YXRhcl9wYXRoGAogASgJUgphdmF0YXJQYXRoEh0KCm'
    'NvdmVyX3BhdGgYCyABKAlSCWNvdmVyUGF0aBIeCgp2aXNpYmlsaXR5GAwgASgJUgp2aXNpYmls'
    'aXR5Eh8KC2xvb2tpbmdfZm9yGA0gAygJUgpsb29raW5nRm9yEhkKCGlzX293bmVyGA4gASgIUg'
    'dpc093bmVyGsEBCgRDYXJkEhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBIaCgh1c2VybmFtZRgC'
    'IAEoCVIIdXNlcm5hbWUSGwoJZnVsbF9uYW1lGAMgASgJUghmdWxsTmFtZRIeCgpkZXBhcnRtZW'
    '50GAQgASgJUgpkZXBhcnRtZW50EicKD2dyYWR1YXRpb25feWVhchgFIAEoBVIOZ3JhZHVhdGlv'
    'blllYXISHgoKdmlzaWJpbGl0eRgGIAEoCVIKdmlzaWJpbGl0eUIICgZyZXN1bHQ=');

@$core.Deprecated('Use profileCardsRequestDescriptor instead')
const ProfileCardsRequest$json = {
  '1': 'ProfileCardsRequest',
  '2': [
    {'1': 'user_ids', '3': 1, '4': 3, '5': 9, '10': 'userIds'},
  ],
};

/// Descriptor for `ProfileCardsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List profileCardsRequestDescriptor =
    $convert.base64Decode(
        'ChNQcm9maWxlQ2FyZHNSZXF1ZXN0EhkKCHVzZXJfaWRzGAEgAygJUgd1c2VySWRz');

@$core.Deprecated('Use profileCardsResponseDescriptor instead')
const ProfileCardsResponse$json = {
  '1': 'ProfileCardsResponse',
  '2': [
    {
      '1': 'users',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.ProfileCardsResponse.Entry',
      '10': 'users'
    },
  ],
  '3': [ProfileCardsResponse_Entry$json],
};

@$core.Deprecated('Use profileCardsResponseDescriptor instead')
const ProfileCardsResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
    {'1': 'full_name', '3': 3, '4': 1, '5': 9, '10': 'fullName'},
    {'1': 'avatar_path', '3': 4, '4': 1, '5': 9, '10': 'avatarPath'},
    {'1': 'department', '3': 5, '4': 1, '5': 9, '10': 'department'},
    {'1': 'graduation_year', '3': 6, '4': 1, '5': 5, '10': 'graduationYear'},
    {'1': 'university_id', '3': 7, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'university_name', '3': 8, '4': 1, '5': 9, '10': 'universityName'},
    {'1': 'role', '3': 9, '4': 1, '5': 9, '10': 'role'},
    {'1': 'status', '3': 10, '4': 1, '5': 9, '10': 'status'},
    {'1': 'visibility', '3': 11, '4': 1, '5': 9, '10': 'visibility'},
    {
      '1': 'onboarding_complete',
      '3': 12,
      '4': 1,
      '5': 8,
      '10': 'onboardingComplete'
    },
    {
      '1': 'leaderboard_opt_out',
      '3': 13,
      '4': 1,
      '5': 8,
      '10': 'leaderboardOptOut'
    },
  ],
};

/// Descriptor for `ProfileCardsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List profileCardsResponseDescriptor = $convert.base64Decode(
    'ChRQcm9maWxlQ2FyZHNSZXNwb25zZRJECgV1c2VycxgBIAMoCzIuLnNraWxpZW50LnBlb3BsZS'
    '52MS5Qcm9maWxlQ2FyZHNSZXNwb25zZS5FbnRyeVIFdXNlcnMavgMKBUVudHJ5EhcKB3VzZXJf'
    'aWQYASABKAlSBnVzZXJJZBIaCgh1c2VybmFtZRgCIAEoCVIIdXNlcm5hbWUSGwoJZnVsbF9uYW'
    '1lGAMgASgJUghmdWxsTmFtZRIfCgthdmF0YXJfcGF0aBgEIAEoCVIKYXZhdGFyUGF0aBIeCgpk'
    'ZXBhcnRtZW50GAUgASgJUgpkZXBhcnRtZW50EicKD2dyYWR1YXRpb25feWVhchgGIAEoBVIOZ3'
    'JhZHVhdGlvblllYXISIwoNdW5pdmVyc2l0eV9pZBgHIAEoCVIMdW5pdmVyc2l0eUlkEicKD3Vu'
    'aXZlcnNpdHlfbmFtZRgIIAEoCVIOdW5pdmVyc2l0eU5hbWUSEgoEcm9sZRgJIAEoCVIEcm9sZR'
    'IWCgZzdGF0dXMYCiABKAlSBnN0YXR1cxIeCgp2aXNpYmlsaXR5GAsgASgJUgp2aXNpYmlsaXR5'
    'Ei8KE29uYm9hcmRpbmdfY29tcGxldGUYDCABKAhSEm9uYm9hcmRpbmdDb21wbGV0ZRIuChNsZW'
    'FkZXJib2FyZF9vcHRfb3V0GA0gASgIUhFsZWFkZXJib2FyZE9wdE91dA==');

@$core.Deprecated('Use filterByNameRequestDescriptor instead')
const FilterByNameRequest$json = {
  '1': 'FilterByNameRequest',
  '2': [
    {'1': 'user_ids', '3': 1, '4': 3, '5': 9, '10': 'userIds'},
    {'1': 'query', '3': 2, '4': 1, '5': 9, '10': 'query'},
    {'1': 'limit', '3': 3, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `FilterByNameRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List filterByNameRequestDescriptor = $convert.base64Decode(
    'ChNGaWx0ZXJCeU5hbWVSZXF1ZXN0EhkKCHVzZXJfaWRzGAEgAygJUgd1c2VySWRzEhQKBXF1ZX'
    'J5GAIgASgJUgVxdWVyeRIUCgVsaW1pdBgDIAEoBVIFbGltaXQ=');

@$core.Deprecated('Use filterByNameResponseDescriptor instead')
const FilterByNameResponse$json = {
  '1': 'FilterByNameResponse',
  '2': [
    {'1': 'user_ids', '3': 1, '4': 3, '5': 9, '10': 'userIds'},
  ],
};

/// Descriptor for `FilterByNameResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List filterByNameResponseDescriptor =
    $convert.base64Decode(
        'ChRGaWx0ZXJCeU5hbWVSZXNwb25zZRIZCgh1c2VyX2lkcxgBIAMoCVIHdXNlcklkcw==');

@$core.Deprecated('Use resolveUsernamesRequestDescriptor instead')
const ResolveUsernamesRequest$json = {
  '1': 'ResolveUsernamesRequest',
  '2': [
    {'1': 'usernames', '3': 1, '4': 3, '5': 9, '10': 'usernames'},
  ],
};

/// Descriptor for `ResolveUsernamesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resolveUsernamesRequestDescriptor =
    $convert.base64Decode(
        'ChdSZXNvbHZlVXNlcm5hbWVzUmVxdWVzdBIcCgl1c2VybmFtZXMYASADKAlSCXVzZXJuYW1lcw'
        '==');

@$core.Deprecated('Use resolveUsernamesResponseDescriptor instead')
const ResolveUsernamesResponse$json = {
  '1': 'ResolveUsernamesResponse',
  '2': [
    {
      '1': 'users',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.ResolveUsernamesResponse.Entry',
      '10': 'users'
    },
  ],
  '3': [ResolveUsernamesResponse_Entry$json],
};

@$core.Deprecated('Use resolveUsernamesResponseDescriptor instead')
const ResolveUsernamesResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `ResolveUsernamesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resolveUsernamesResponseDescriptor = $convert.base64Decode(
    'ChhSZXNvbHZlVXNlcm5hbWVzUmVzcG9uc2USSAoFdXNlcnMYASADKAsyMi5za2lsaWVudC5wZW'
    '9wbGUudjEuUmVzb2x2ZVVzZXJuYW1lc1Jlc3BvbnNlLkVudHJ5UgV1c2Vycxo8CgVFbnRyeRIa'
    'Cgh1c2VybmFtZRgBIAEoCVIIdXNlcm5hbWUSFwoHdXNlcl9pZBgCIAEoCVIGdXNlcklk');

@$core.Deprecated('Use relationsRequestDescriptor instead')
const RelationsRequest$json = {
  '1': 'RelationsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'other_ids', '3': 2, '4': 3, '5': 9, '10': 'otherIds'},
  ],
};

/// Descriptor for `RelationsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List relationsRequestDescriptor = $convert.base64Decode(
    'ChBSZWxhdGlvbnNSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBIbCglvdGhlcl9pZH'
    'MYAiADKAlSCG90aGVySWRz');

@$core.Deprecated('Use relationsResponseDescriptor instead')
const RelationsResponse$json = {
  '1': 'RelationsResponse',
  '2': [
    {
      '1': 'others',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.RelationsResponse.Entry',
      '10': 'others'
    },
  ],
  '3': [RelationsResponse_Entry$json],
};

@$core.Deprecated('Use relationsResponseDescriptor instead')
const RelationsResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'other_id', '3': 1, '4': 1, '5': 9, '10': 'otherId'},
    {'1': 'friends', '3': 2, '4': 1, '5': 8, '10': 'friends'},
    {'1': 'blocked', '3': 3, '4': 1, '5': 8, '10': 'blocked'},
    {'1': 'muted', '3': 4, '4': 1, '5': 8, '10': 'muted'},
  ],
};

/// Descriptor for `RelationsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List relationsResponseDescriptor = $convert.base64Decode(
    'ChFSZWxhdGlvbnNSZXNwb25zZRJDCgZvdGhlcnMYASADKAsyKy5za2lsaWVudC5wZW9wbGUudj'
    'EuUmVsYXRpb25zUmVzcG9uc2UuRW50cnlSBm90aGVycxpsCgVFbnRyeRIZCghvdGhlcl9pZBgB'
    'IAEoCVIHb3RoZXJJZBIYCgdmcmllbmRzGAIgASgIUgdmcmllbmRzEhgKB2Jsb2NrZWQYAyABKA'
    'hSB2Jsb2NrZWQSFAoFbXV0ZWQYBCABKAhSBW11dGVk');

@$core.Deprecated('Use usernameAvailableRequestDescriptor instead')
const UsernameAvailableRequest$json = {
  '1': 'UsernameAvailableRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `UsernameAvailableRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List usernameAvailableRequestDescriptor =
    $convert.base64Decode(
        'ChhVc2VybmFtZUF2YWlsYWJsZVJlcXVlc3QSGgoIdXNlcm5hbWUYASABKAlSCHVzZXJuYW1l');

@$core.Deprecated('Use usernameAvailableResponseDescriptor instead')
const UsernameAvailableResponse$json = {
  '1': 'UsernameAvailableResponse',
  '2': [
    {'1': 'available', '3': 1, '4': 1, '5': 8, '10': 'available'},
  ],
};

/// Descriptor for `UsernameAvailableResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List usernameAvailableResponseDescriptor =
    $convert.base64Decode(
        'ChlVc2VybmFtZUF2YWlsYWJsZVJlc3BvbnNlEhwKCWF2YWlsYWJsZRgBIAEoCFIJYXZhaWxhYm'
        'xl');

@$core.Deprecated('Use updateProfileRequestDescriptor instead')
const UpdateProfileRequest$json = {
  '1': 'UpdateProfileRequest',
  '2': [
    {
      '1': 'full_name',
      '3': 1,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'fullName',
      '17': true
    },
    {
      '1': 'username',
      '3': 2,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'username',
      '17': true
    },
    {'1': 'bio', '3': 3, '4': 1, '5': 9, '9': 2, '10': 'bio', '17': true},
    {'1': 'campus', '3': 4, '4': 1, '5': 9, '9': 3, '10': 'campus', '17': true},
    {
      '1': 'programme',
      '3': 5,
      '4': 1,
      '5': 9,
      '9': 4,
      '10': 'programme',
      '17': true
    },
    {
      '1': 'department',
      '3': 6,
      '4': 1,
      '5': 9,
      '9': 5,
      '10': 'department',
      '17': true
    },
    {
      '1': 'graduation_year',
      '3': 7,
      '4': 1,
      '5': 5,
      '9': 6,
      '10': 'graduationYear',
      '17': true
    },
    {
      '1': 'visibility',
      '3': 8,
      '4': 1,
      '5': 9,
      '9': 7,
      '10': 'visibility',
      '17': true
    },
    {'1': 'looking_for', '3': 9, '4': 3, '5': 9, '10': 'lookingFor'},
    {'1': 'looking_for_set', '3': 10, '4': 1, '5': 8, '10': 'lookingForSet'},
    {
      '1': 'recruiter_visible',
      '3': 11,
      '4': 1,
      '5': 8,
      '9': 8,
      '10': 'recruiterVisible',
      '17': true
    },
  ],
  '8': [
    {'1': '_full_name'},
    {'1': '_username'},
    {'1': '_bio'},
    {'1': '_campus'},
    {'1': '_programme'},
    {'1': '_department'},
    {'1': '_graduation_year'},
    {'1': '_visibility'},
    {'1': '_recruiter_visible'},
  ],
};

/// Descriptor for `UpdateProfileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateProfileRequestDescriptor = $convert.base64Decode(
    'ChRVcGRhdGVQcm9maWxlUmVxdWVzdBIgCglmdWxsX25hbWUYASABKAlIAFIIZnVsbE5hbWWIAQ'
    'ESHwoIdXNlcm5hbWUYAiABKAlIAVIIdXNlcm5hbWWIAQESFQoDYmlvGAMgASgJSAJSA2Jpb4gB'
    'ARIbCgZjYW1wdXMYBCABKAlIA1IGY2FtcHVziAEBEiEKCXByb2dyYW1tZRgFIAEoCUgEUglwcm'
    '9ncmFtbWWIAQESIwoKZGVwYXJ0bWVudBgGIAEoCUgFUgpkZXBhcnRtZW50iAEBEiwKD2dyYWR1'
    'YXRpb25feWVhchgHIAEoBUgGUg5ncmFkdWF0aW9uWWVhcogBARIjCgp2aXNpYmlsaXR5GAggAS'
    'gJSAdSCnZpc2liaWxpdHmIAQESHwoLbG9va2luZ19mb3IYCSADKAlSCmxvb2tpbmdGb3ISJgoP'
    'bG9va2luZ19mb3Jfc2V0GAogASgIUg1sb29raW5nRm9yU2V0EjAKEXJlY3J1aXRlcl92aXNpYm'
    'xlGAsgASgISAhSEHJlY3J1aXRlclZpc2libGWIAQFCDAoKX2Z1bGxfbmFtZUILCglfdXNlcm5h'
    'bWVCBgoEX2Jpb0IJCgdfY2FtcHVzQgwKCl9wcm9ncmFtbWVCDQoLX2RlcGFydG1lbnRCEgoQX2'
    'dyYWR1YXRpb25feWVhckINCgtfdmlzaWJpbGl0eUIUChJfcmVjcnVpdGVyX3Zpc2libGU=');

@$core.Deprecated('Use updateProfileResponseDescriptor instead')
const UpdateProfileResponse$json = {
  '1': 'UpdateProfileResponse',
};

/// Descriptor for `UpdateProfileResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateProfileResponseDescriptor =
    $convert.base64Decode('ChVVcGRhdGVQcm9maWxlUmVzcG9uc2U=');

@$core.Deprecated('Use setProfileImageRequestDescriptor instead')
const SetProfileImageRequest$json = {
  '1': 'SetProfileImageRequest',
  '2': [
    {'1': 'kind', '3': 1, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
  ],
};

/// Descriptor for `SetProfileImageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setProfileImageRequestDescriptor =
    $convert.base64Decode(
        'ChZTZXRQcm9maWxlSW1hZ2VSZXF1ZXN0EhIKBGtpbmQYASABKAlSBGtpbmQSEgoEcGF0aBgCIA'
        'EoCVIEcGF0aA==');

@$core.Deprecated('Use setProfileImageResponseDescriptor instead')
const SetProfileImageResponse$json = {
  '1': 'SetProfileImageResponse',
};

/// Descriptor for `SetProfileImageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setProfileImageResponseDescriptor =
    $convert.base64Decode('ChdTZXRQcm9maWxlSW1hZ2VSZXNwb25zZQ==');

@$core.Deprecated('Use setReadReceiptsRequestDescriptor instead')
const SetReadReceiptsRequest$json = {
  '1': 'SetReadReceiptsRequest',
  '2': [
    {'1': 'on', '3': 1, '4': 1, '5': 8, '10': 'on'},
  ],
};

/// Descriptor for `SetReadReceiptsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setReadReceiptsRequestDescriptor = $convert
    .base64Decode('ChZTZXRSZWFkUmVjZWlwdHNSZXF1ZXN0Eg4KAm9uGAEgASgIUgJvbg==');

@$core.Deprecated('Use setReadReceiptsResponseDescriptor instead')
const SetReadReceiptsResponse$json = {
  '1': 'SetReadReceiptsResponse',
};

/// Descriptor for `SetReadReceiptsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setReadReceiptsResponseDescriptor =
    $convert.base64Decode('ChdTZXRSZWFkUmVjZWlwdHNSZXNwb25zZQ==');

@$core.Deprecated('Use setChatPrefsRequestDescriptor instead')
const SetChatPrefsRequest$json = {
  '1': 'SetChatPrefsRequest',
  '2': [
    {'1': 'dm_policy', '3': 1, '4': 1, '5': 9, '10': 'dmPolicy'},
    {
      '1': 'show_active',
      '3': 2,
      '4': 1,
      '5': 8,
      '9': 0,
      '10': 'showActive',
      '17': true
    },
    {
      '1': 'read_receipts',
      '3': 3,
      '4': 1,
      '5': 8,
      '9': 1,
      '10': 'readReceipts',
      '17': true
    },
  ],
  '8': [
    {'1': '_show_active'},
    {'1': '_read_receipts'},
  ],
};

/// Descriptor for `SetChatPrefsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setChatPrefsRequestDescriptor = $convert.base64Decode(
    'ChNTZXRDaGF0UHJlZnNSZXF1ZXN0EhsKCWRtX3BvbGljeRgBIAEoCVIIZG1Qb2xpY3kSJAoLc2'
    'hvd19hY3RpdmUYAiABKAhIAFIKc2hvd0FjdGl2ZYgBARIoCg1yZWFkX3JlY2VpcHRzGAMgASgI'
    'SAFSDHJlYWRSZWNlaXB0c4gBAUIOCgxfc2hvd19hY3RpdmVCEAoOX3JlYWRfcmVjZWlwdHM=');

@$core.Deprecated('Use setChatPrefsResponseDescriptor instead')
const SetChatPrefsResponse$json = {
  '1': 'SetChatPrefsResponse',
};

/// Descriptor for `SetChatPrefsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setChatPrefsResponseDescriptor =
    $convert.base64Decode('ChRTZXRDaGF0UHJlZnNSZXNwb25zZQ==');

@$core.Deprecated('Use setLeaderboardOptOutRequestDescriptor instead')
const SetLeaderboardOptOutRequest$json = {
  '1': 'SetLeaderboardOptOutRequest',
  '2': [
    {'1': 'out', '3': 1, '4': 1, '5': 8, '10': 'out'},
  ],
};

/// Descriptor for `SetLeaderboardOptOutRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setLeaderboardOptOutRequestDescriptor =
    $convert.base64Decode(
        'ChtTZXRMZWFkZXJib2FyZE9wdE91dFJlcXVlc3QSEAoDb3V0GAEgASgIUgNvdXQ=');

@$core.Deprecated('Use setLeaderboardOptOutResponseDescriptor instead')
const SetLeaderboardOptOutResponse$json = {
  '1': 'SetLeaderboardOptOutResponse',
  '2': [
    {'1': 'out', '3': 1, '4': 1, '5': 8, '10': 'out'},
  ],
};

/// Descriptor for `SetLeaderboardOptOutResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setLeaderboardOptOutResponseDescriptor =
    $convert.base64Decode(
        'ChxTZXRMZWFkZXJib2FyZE9wdE91dFJlc3BvbnNlEhAKA291dBgBIAEoCFIDb3V0');

@$core.Deprecated('Use getOnboardingRequestDescriptor instead')
const GetOnboardingRequest$json = {
  '1': 'GetOnboardingRequest',
};

/// Descriptor for `GetOnboardingRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getOnboardingRequestDescriptor =
    $convert.base64Decode('ChRHZXRPbmJvYXJkaW5nUmVxdWVzdA==');

@$core.Deprecated('Use getOnboardingResponseDescriptor instead')
const GetOnboardingResponse$json = {
  '1': 'GetOnboardingResponse',
  '2': [
    {'1': 'step', '3': 1, '4': 1, '5': 5, '10': 'step'},
    {'1': 'data_json', '3': 2, '4': 1, '5': 9, '10': 'dataJson'},
    {'1': 'completed', '3': 3, '4': 1, '5': 8, '10': 'completed'},
    {
      '1': 'profile',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.skilient.people.v1.GetMyProfileResponse',
      '10': 'profile'
    },
    {
      '1': 'universities',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.University',
      '10': 'universities'
    },
    {'1': 'own_list', '3': 6, '4': 1, '5': 8, '10': 'ownList'},
    {
      '1': 'departments',
      '3': 7,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.Department',
      '10': 'departments'
    },
  ],
};

/// Descriptor for `GetOnboardingResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getOnboardingResponseDescriptor = $convert.base64Decode(
    'ChVHZXRPbmJvYXJkaW5nUmVzcG9uc2USEgoEc3RlcBgBIAEoBVIEc3RlcBIbCglkYXRhX2pzb2'
    '4YAiABKAlSCGRhdGFKc29uEhwKCWNvbXBsZXRlZBgDIAEoCFIJY29tcGxldGVkEkIKB3Byb2Zp'
    'bGUYBCABKAsyKC5za2lsaWVudC5wZW9wbGUudjEuR2V0TXlQcm9maWxlUmVzcG9uc2VSB3Byb2'
    'ZpbGUSQgoMdW5pdmVyc2l0aWVzGAUgAygLMh4uc2tpbGllbnQucGVvcGxlLnYxLlVuaXZlcnNp'
    'dHlSDHVuaXZlcnNpdGllcxIZCghvd25fbGlzdBgGIAEoCFIHb3duTGlzdBJACgtkZXBhcnRtZW'
    '50cxgHIAMoCzIeLnNraWxpZW50LnBlb3BsZS52MS5EZXBhcnRtZW50UgtkZXBhcnRtZW50cw==');

@$core.Deprecated('Use departmentOptionsRequestDescriptor instead')
const DepartmentOptionsRequest$json = {
  '1': 'DepartmentOptionsRequest',
};

/// Descriptor for `DepartmentOptionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List departmentOptionsRequestDescriptor =
    $convert.base64Decode('ChhEZXBhcnRtZW50T3B0aW9uc1JlcXVlc3Q=');

@$core.Deprecated('Use departmentOptionsResponseDescriptor instead')
const DepartmentOptionsResponse$json = {
  '1': 'DepartmentOptionsResponse',
  '2': [
    {'1': 'own_list', '3': 1, '4': 1, '5': 8, '10': 'ownList'},
    {'1': 'department_id', '3': 2, '4': 1, '5': 9, '10': 'departmentId'},
    {
      '1': 'departments',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.Department',
      '10': 'departments'
    },
    {'1': 'used_departments', '3': 4, '4': 3, '5': 9, '10': 'usedDepartments'},
  ],
};

/// Descriptor for `DepartmentOptionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List departmentOptionsResponseDescriptor = $convert.base64Decode(
    'ChlEZXBhcnRtZW50T3B0aW9uc1Jlc3BvbnNlEhkKCG93bl9saXN0GAEgASgIUgdvd25MaXN0Ei'
    'MKDWRlcGFydG1lbnRfaWQYAiABKAlSDGRlcGFydG1lbnRJZBJACgtkZXBhcnRtZW50cxgDIAMo'
    'CzIeLnNraWxpZW50LnBlb3BsZS52MS5EZXBhcnRtZW50UgtkZXBhcnRtZW50cxIpChB1c2VkX2'
    'RlcGFydG1lbnRzGAQgAygJUg91c2VkRGVwYXJ0bWVudHM=');

@$core.Deprecated('Use classmatesRequestDescriptor instead')
const ClassmatesRequest$json = {
  '1': 'ClassmatesRequest',
  '2': [
    {'1': 'limit', '3': 1, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `ClassmatesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List classmatesRequestDescriptor = $convert
    .base64Decode('ChFDbGFzc21hdGVzUmVxdWVzdBIUCgVsaW1pdBgBIAEoBVIFbGltaXQ=');

@$core.Deprecated('Use classmatesResponseDescriptor instead')
const ClassmatesResponse$json = {
  '1': 'ClassmatesResponse',
  '2': [
    {
      '1': 'people',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.PersonCard',
      '10': 'people'
    },
  ],
};

/// Descriptor for `ClassmatesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List classmatesResponseDescriptor = $convert.base64Decode(
    'ChJDbGFzc21hdGVzUmVzcG9uc2USNgoGcGVvcGxlGAEgAygLMh4uc2tpbGllbnQucGVvcGxlLn'
    'YxLlBlcnNvbkNhcmRSBnBlb3BsZQ==');

@$core.Deprecated('Use setMyUniversityRequestDescriptor instead')
const SetMyUniversityRequest$json = {
  '1': 'SetMyUniversityRequest',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
  ],
};

/// Descriptor for `SetMyUniversityRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setMyUniversityRequestDescriptor =
    $convert.base64Decode(
        'ChZTZXRNeVVuaXZlcnNpdHlSZXF1ZXN0EiMKDXVuaXZlcnNpdHlfaWQYASABKAlSDHVuaXZlcn'
        'NpdHlJZA==');

@$core.Deprecated('Use setMyUniversityResponseDescriptor instead')
const SetMyUniversityResponse$json = {
  '1': 'SetMyUniversityResponse',
  '2': [
    {'1': 'set', '3': 1, '4': 1, '5': 8, '10': 'set'},
  ],
};

/// Descriptor for `SetMyUniversityResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setMyUniversityResponseDescriptor =
    $convert.base64Decode(
        'ChdTZXRNeVVuaXZlcnNpdHlSZXNwb25zZRIQCgNzZXQYASABKAhSA3NldA==');

@$core.Deprecated('Use saveUniversityStepRequestDescriptor instead')
const SaveUniversityStepRequest$json = {
  '1': 'SaveUniversityStepRequest',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'department', '3': 2, '4': 1, '5': 9, '10': 'department'},
    {'1': 'programme', '3': 3, '4': 1, '5': 9, '10': 'programme'},
    {'1': 'graduation_year', '3': 4, '4': 1, '5': 5, '10': 'graduationYear'},
    {'1': 'campus', '3': 5, '4': 1, '5': 9, '10': 'campus'},
  ],
};

/// Descriptor for `SaveUniversityStepRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveUniversityStepRequestDescriptor = $convert.base64Decode(
    'ChlTYXZlVW5pdmVyc2l0eVN0ZXBSZXF1ZXN0EiMKDXVuaXZlcnNpdHlfaWQYASABKAlSDHVuaX'
    'ZlcnNpdHlJZBIeCgpkZXBhcnRtZW50GAIgASgJUgpkZXBhcnRtZW50EhwKCXByb2dyYW1tZRgD'
    'IAEoCVIJcHJvZ3JhbW1lEicKD2dyYWR1YXRpb25feWVhchgEIAEoBVIOZ3JhZHVhdGlvblllYX'
    'ISFgoGY2FtcHVzGAUgASgJUgZjYW1wdXM=');

@$core.Deprecated('Use saveProfileStepRequestDescriptor instead')
const SaveProfileStepRequest$json = {
  '1': 'SaveProfileStepRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'bio', '3': 2, '4': 1, '5': 9, '10': 'bio'},
  ],
};

/// Descriptor for `SaveProfileStepRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveProfileStepRequestDescriptor =
    $convert.base64Decode(
        'ChZTYXZlUHJvZmlsZVN0ZXBSZXF1ZXN0EhoKCHVzZXJuYW1lGAEgASgJUgh1c2VybmFtZRIQCg'
        'NiaW8YAiABKAlSA2Jpbw==');

@$core.Deprecated('Use saveGithubStepRequestDescriptor instead')
const SaveGithubStepRequest$json = {
  '1': 'SaveGithubStepRequest',
  '2': [
    {'1': 'choice', '3': 1, '4': 1, '5': 9, '10': 'choice'},
  ],
};

/// Descriptor for `SaveGithubStepRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveGithubStepRequestDescriptor =
    $convert.base64Decode(
        'ChVTYXZlR2l0aHViU3RlcFJlcXVlc3QSFgoGY2hvaWNlGAEgASgJUgZjaG9pY2U=');

@$core.Deprecated('Use saveSkillsStepRequestDescriptor instead')
const SaveSkillsStepRequest$json = {
  '1': 'SaveSkillsStepRequest',
};

/// Descriptor for `SaveSkillsStepRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveSkillsStepRequestDescriptor =
    $convert.base64Decode('ChVTYXZlU2tpbGxzU3RlcFJlcXVlc3Q=');

@$core.Deprecated('Use saveLookingForStepRequestDescriptor instead')
const SaveLookingForStepRequest$json = {
  '1': 'SaveLookingForStepRequest',
  '2': [
    {'1': 'looking_for', '3': 1, '4': 3, '5': 9, '10': 'lookingFor'},
    {
      '1': 'recruiter_visible',
      '3': 2,
      '4': 1,
      '5': 8,
      '10': 'recruiterVisible'
    },
  ],
};

/// Descriptor for `SaveLookingForStepRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveLookingForStepRequestDescriptor =
    $convert.base64Decode(
        'ChlTYXZlTG9va2luZ0ZvclN0ZXBSZXF1ZXN0Eh8KC2xvb2tpbmdfZm9yGAEgAygJUgpsb29raW'
        '5nRm9yEisKEXJlY3J1aXRlcl92aXNpYmxlGAIgASgIUhByZWNydWl0ZXJWaXNpYmxl');

@$core.Deprecated('Use saveUniversityStepResponseDescriptor instead')
const SaveUniversityStepResponse$json = {
  '1': 'SaveUniversityStepResponse',
  '2': [
    {'1': 'next_step', '3': 1, '4': 1, '5': 5, '10': 'nextStep'},
  ],
};

/// Descriptor for `SaveUniversityStepResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveUniversityStepResponseDescriptor =
    $convert.base64Decode(
        'ChpTYXZlVW5pdmVyc2l0eVN0ZXBSZXNwb25zZRIbCgluZXh0X3N0ZXAYASABKAVSCG5leHRTdG'
        'Vw');

@$core.Deprecated('Use saveProfileStepResponseDescriptor instead')
const SaveProfileStepResponse$json = {
  '1': 'SaveProfileStepResponse',
  '2': [
    {'1': 'next_step', '3': 1, '4': 1, '5': 5, '10': 'nextStep'},
  ],
};

/// Descriptor for `SaveProfileStepResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveProfileStepResponseDescriptor =
    $convert.base64Decode(
        'ChdTYXZlUHJvZmlsZVN0ZXBSZXNwb25zZRIbCgluZXh0X3N0ZXAYASABKAVSCG5leHRTdGVw');

@$core.Deprecated('Use saveGithubStepResponseDescriptor instead')
const SaveGithubStepResponse$json = {
  '1': 'SaveGithubStepResponse',
  '2': [
    {'1': 'next_step', '3': 1, '4': 1, '5': 5, '10': 'nextStep'},
  ],
};

/// Descriptor for `SaveGithubStepResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveGithubStepResponseDescriptor =
    $convert.base64Decode(
        'ChZTYXZlR2l0aHViU3RlcFJlc3BvbnNlEhsKCW5leHRfc3RlcBgBIAEoBVIIbmV4dFN0ZXA=');

@$core.Deprecated('Use saveSkillsStepResponseDescriptor instead')
const SaveSkillsStepResponse$json = {
  '1': 'SaveSkillsStepResponse',
  '2': [
    {'1': 'next_step', '3': 1, '4': 1, '5': 5, '10': 'nextStep'},
  ],
};

/// Descriptor for `SaveSkillsStepResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveSkillsStepResponseDescriptor =
    $convert.base64Decode(
        'ChZTYXZlU2tpbGxzU3RlcFJlc3BvbnNlEhsKCW5leHRfc3RlcBgBIAEoBVIIbmV4dFN0ZXA=');

@$core.Deprecated('Use saveLookingForStepResponseDescriptor instead')
const SaveLookingForStepResponse$json = {
  '1': 'SaveLookingForStepResponse',
  '2': [
    {'1': 'next_step', '3': 1, '4': 1, '5': 5, '10': 'nextStep'},
  ],
};

/// Descriptor for `SaveLookingForStepResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveLookingForStepResponseDescriptor =
    $convert.base64Decode(
        'ChpTYXZlTG9va2luZ0ZvclN0ZXBSZXNwb25zZRIbCgluZXh0X3N0ZXAYASABKAVSCG5leHRTdG'
        'Vw');

@$core.Deprecated('Use completeOnboardingRequestDescriptor instead')
const CompleteOnboardingRequest$json = {
  '1': 'CompleteOnboardingRequest',
};

/// Descriptor for `CompleteOnboardingRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List completeOnboardingRequestDescriptor =
    $convert.base64Decode('ChlDb21wbGV0ZU9uYm9hcmRpbmdSZXF1ZXN0');

@$core.Deprecated('Use completeOnboardingResponseDescriptor instead')
const CompleteOnboardingResponse$json = {
  '1': 'CompleteOnboardingResponse',
  '2': [
    {'1': 'completed', '3': 1, '4': 1, '5': 8, '10': 'completed'},
  ],
};

/// Descriptor for `CompleteOnboardingResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List completeOnboardingResponseDescriptor =
    $convert.base64Decode(
        'ChpDb21wbGV0ZU9uYm9hcmRpbmdSZXNwb25zZRIcCgljb21wbGV0ZWQYASABKAhSCWNvbXBsZX'
        'RlZA==');

@$core.Deprecated('Use listFriendsRequestDescriptor instead')
const ListFriendsRequest$json = {
  '1': 'ListFriendsRequest',
};

/// Descriptor for `ListFriendsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listFriendsRequestDescriptor =
    $convert.base64Decode('ChJMaXN0RnJpZW5kc1JlcXVlc3Q=');

@$core.Deprecated('Use listFriendsResponseDescriptor instead')
const ListFriendsResponse$json = {
  '1': 'ListFriendsResponse',
  '2': [
    {
      '1': 'friends',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.ListFriendsResponse.Friend',
      '10': 'friends'
    },
  ],
  '3': [ListFriendsResponse_Friend$json],
};

@$core.Deprecated('Use listFriendsResponseDescriptor instead')
const ListFriendsResponse_Friend$json = {
  '1': 'Friend',
  '2': [
    {
      '1': 'person',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.skilient.people.v1.PersonCard',
      '10': 'person'
    },
    {'1': 'since', '3': 2, '4': 1, '5': 9, '10': 'since'},
  ],
};

/// Descriptor for `ListFriendsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listFriendsResponseDescriptor = $convert.base64Decode(
    'ChNMaXN0RnJpZW5kc1Jlc3BvbnNlEkgKB2ZyaWVuZHMYASADKAsyLi5za2lsaWVudC5wZW9wbG'
    'UudjEuTGlzdEZyaWVuZHNSZXNwb25zZS5GcmllbmRSB2ZyaWVuZHMaVgoGRnJpZW5kEjYKBnBl'
    'cnNvbhgBIAEoCzIeLnNraWxpZW50LnBlb3BsZS52MS5QZXJzb25DYXJkUgZwZXJzb24SFAoFc2'
    'luY2UYAiABKAlSBXNpbmNl');

@$core.Deprecated('Use listFriendRequestsRequestDescriptor instead')
const ListFriendRequestsRequest$json = {
  '1': 'ListFriendRequestsRequest',
};

/// Descriptor for `ListFriendRequestsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listFriendRequestsRequestDescriptor =
    $convert.base64Decode('ChlMaXN0RnJpZW5kUmVxdWVzdHNSZXF1ZXN0');

@$core.Deprecated('Use listFriendRequestsResponseDescriptor instead')
const ListFriendRequestsResponse$json = {
  '1': 'ListFriendRequestsResponse',
  '2': [
    {
      '1': 'requests',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.ListFriendRequestsResponse.Request',
      '10': 'requests'
    },
  ],
  '3': [ListFriendRequestsResponse_Request$json],
};

@$core.Deprecated('Use listFriendRequestsResponseDescriptor instead')
const ListFriendRequestsResponse_Request$json = {
  '1': 'Request',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'direction', '3': 2, '4': 1, '5': 9, '10': 'direction'},
    {
      '1': 'person',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.skilient.people.v1.PersonCard',
      '10': 'person'
    },
    {'1': 'created_at', '3': 4, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `ListFriendRequestsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listFriendRequestsResponseDescriptor = $convert.base64Decode(
    'ChpMaXN0RnJpZW5kUmVxdWVzdHNSZXNwb25zZRJSCghyZXF1ZXN0cxgBIAMoCzI2LnNraWxpZW'
    '50LnBlb3BsZS52MS5MaXN0RnJpZW5kUmVxdWVzdHNSZXNwb25zZS5SZXF1ZXN0UghyZXF1ZXN0'
    'cxqOAQoHUmVxdWVzdBIOCgJpZBgBIAEoCVICaWQSHAoJZGlyZWN0aW9uGAIgASgJUglkaXJlY3'
    'Rpb24SNgoGcGVyc29uGAMgASgLMh4uc2tpbGllbnQucGVvcGxlLnYxLlBlcnNvbkNhcmRSBnBl'
    'cnNvbhIdCgpjcmVhdGVkX2F0GAQgASgJUgljcmVhdGVkQXQ=');

@$core.Deprecated('Use listBlocksRequestDescriptor instead')
const ListBlocksRequest$json = {
  '1': 'ListBlocksRequest',
};

/// Descriptor for `ListBlocksRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listBlocksRequestDescriptor =
    $convert.base64Decode('ChFMaXN0QmxvY2tzUmVxdWVzdA==');

@$core.Deprecated('Use listBlocksResponseDescriptor instead')
const ListBlocksResponse$json = {
  '1': 'ListBlocksResponse',
  '2': [
    {
      '1': 'blocked',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.ListBlocksResponse.Blocked',
      '10': 'blocked'
    },
  ],
  '3': [ListBlocksResponse_Blocked$json],
};

@$core.Deprecated('Use listBlocksResponseDescriptor instead')
const ListBlocksResponse_Blocked$json = {
  '1': 'Blocked',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'full_name', '3': 2, '4': 1, '5': 9, '10': 'fullName'},
    {'1': 'created_at', '3': 3, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `ListBlocksResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listBlocksResponseDescriptor = $convert.base64Decode(
    'ChJMaXN0QmxvY2tzUmVzcG9uc2USSAoHYmxvY2tlZBgBIAMoCzIuLnNraWxpZW50LnBlb3BsZS'
    '52MS5MaXN0QmxvY2tzUmVzcG9uc2UuQmxvY2tlZFIHYmxvY2tlZBphCgdCbG9ja2VkEhoKCHVz'
    'ZXJuYW1lGAEgASgJUgh1c2VybmFtZRIbCglmdWxsX25hbWUYAiABKAlSCGZ1bGxOYW1lEh0KCm'
    'NyZWF0ZWRfYXQYAyABKAlSCWNyZWF0ZWRBdA==');

@$core.Deprecated('Use listMutesRequestDescriptor instead')
const ListMutesRequest$json = {
  '1': 'ListMutesRequest',
};

/// Descriptor for `ListMutesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listMutesRequestDescriptor =
    $convert.base64Decode('ChBMaXN0TXV0ZXNSZXF1ZXN0');

@$core.Deprecated('Use listMutesResponseDescriptor instead')
const ListMutesResponse$json = {
  '1': 'ListMutesResponse',
  '2': [
    {
      '1': 'muted',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.ListMutesResponse.Muted',
      '10': 'muted'
    },
  ],
  '3': [ListMutesResponse_Muted$json],
};

@$core.Deprecated('Use listMutesResponseDescriptor instead')
const ListMutesResponse_Muted$json = {
  '1': 'Muted',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'full_name', '3': 2, '4': 1, '5': 9, '10': 'fullName'},
    {'1': 'created_at', '3': 3, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `ListMutesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listMutesResponseDescriptor = $convert.base64Decode(
    'ChFMaXN0TXV0ZXNSZXNwb25zZRJBCgVtdXRlZBgBIAMoCzIrLnNraWxpZW50LnBlb3BsZS52MS'
    '5MaXN0TXV0ZXNSZXNwb25zZS5NdXRlZFIFbXV0ZWQaXwoFTXV0ZWQSGgoIdXNlcm5hbWUYASAB'
    'KAlSCHVzZXJuYW1lEhsKCWZ1bGxfbmFtZRgCIAEoCVIIZnVsbE5hbWUSHQoKY3JlYXRlZF9hdB'
    'gDIAEoCVIJY3JlYXRlZEF0');

@$core.Deprecated('Use friendshipStateRequestDescriptor instead')
const FriendshipStateRequest$json = {
  '1': 'FriendshipStateRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `FriendshipStateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List friendshipStateRequestDescriptor =
    $convert.base64Decode(
        'ChZGcmllbmRzaGlwU3RhdGVSZXF1ZXN0EhoKCHVzZXJuYW1lGAEgASgJUgh1c2VybmFtZQ==');

@$core.Deprecated('Use friendshipStateResponseDescriptor instead')
const FriendshipStateResponse$json = {
  '1': 'FriendshipStateResponse',
  '2': [
    {'1': 'state', '3': 1, '4': 1, '5': 9, '10': 'state'},
    {'1': 'request_id', '3': 2, '4': 1, '5': 9, '10': 'requestId'},
  ],
};

/// Descriptor for `FriendshipStateResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List friendshipStateResponseDescriptor =
    $convert.base64Decode(
        'ChdGcmllbmRzaGlwU3RhdGVSZXNwb25zZRIUCgVzdGF0ZRgBIAEoCVIFc3RhdGUSHQoKcmVxdW'
        'VzdF9pZBgCIAEoCVIJcmVxdWVzdElk');

@$core.Deprecated('Use pendingFriendRequestCountRequestDescriptor instead')
const PendingFriendRequestCountRequest$json = {
  '1': 'PendingFriendRequestCountRequest',
};

/// Descriptor for `PendingFriendRequestCountRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pendingFriendRequestCountRequestDescriptor =
    $convert.base64Decode('CiBQZW5kaW5nRnJpZW5kUmVxdWVzdENvdW50UmVxdWVzdA==');

@$core.Deprecated('Use pendingFriendRequestCountResponseDescriptor instead')
const PendingFriendRequestCountResponse$json = {
  '1': 'PendingFriendRequestCountResponse',
  '2': [
    {'1': 'count', '3': 1, '4': 1, '5': 5, '10': 'count'},
  ],
};

/// Descriptor for `PendingFriendRequestCountResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pendingFriendRequestCountResponseDescriptor =
    $convert.base64Decode(
        'CiFQZW5kaW5nRnJpZW5kUmVxdWVzdENvdW50UmVzcG9uc2USFAoFY291bnQYASABKAVSBWNvdW'
        '50');

@$core.Deprecated('Use sendFriendRequestRequestDescriptor instead')
const SendFriendRequestRequest$json = {
  '1': 'SendFriendRequestRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `SendFriendRequestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendFriendRequestRequestDescriptor =
    $convert.base64Decode(
        'ChhTZW5kRnJpZW5kUmVxdWVzdFJlcXVlc3QSGgoIdXNlcm5hbWUYASABKAlSCHVzZXJuYW1l');

@$core.Deprecated('Use sendFriendRequestResponseDescriptor instead')
const SendFriendRequestResponse$json = {
  '1': 'SendFriendRequestResponse',
  '2': [
    {'1': 'request_id', '3': 1, '4': 1, '5': 9, '10': 'requestId'},
    {'1': 'status', '3': 2, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `SendFriendRequestResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendFriendRequestResponseDescriptor =
    $convert.base64Decode(
        'ChlTZW5kRnJpZW5kUmVxdWVzdFJlc3BvbnNlEh0KCnJlcXVlc3RfaWQYASABKAlSCXJlcXVlc3'
        'RJZBIWCgZzdGF0dXMYAiABKAlSBnN0YXR1cw==');

@$core.Deprecated('Use respondFriendRequestRequestDescriptor instead')
const RespondFriendRequestRequest$json = {
  '1': 'RespondFriendRequestRequest',
  '2': [
    {'1': 'request_id', '3': 1, '4': 1, '5': 9, '10': 'requestId'},
    {'1': 'accept', '3': 2, '4': 1, '5': 8, '10': 'accept'},
  ],
};

/// Descriptor for `RespondFriendRequestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List respondFriendRequestRequestDescriptor =
    $convert.base64Decode(
        'ChtSZXNwb25kRnJpZW5kUmVxdWVzdFJlcXVlc3QSHQoKcmVxdWVzdF9pZBgBIAEoCVIJcmVxdW'
        'VzdElkEhYKBmFjY2VwdBgCIAEoCFIGYWNjZXB0');

@$core.Deprecated('Use respondFriendRequestResponseDescriptor instead')
const RespondFriendRequestResponse$json = {
  '1': 'RespondFriendRequestResponse',
};

/// Descriptor for `RespondFriendRequestResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List respondFriendRequestResponseDescriptor =
    $convert.base64Decode('ChxSZXNwb25kRnJpZW5kUmVxdWVzdFJlc3BvbnNl');

@$core.Deprecated('Use cancelFriendRequestRequestDescriptor instead')
const CancelFriendRequestRequest$json = {
  '1': 'CancelFriendRequestRequest',
  '2': [
    {'1': 'request_id', '3': 1, '4': 1, '5': 9, '10': 'requestId'},
  ],
};

/// Descriptor for `CancelFriendRequestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelFriendRequestRequestDescriptor =
    $convert.base64Decode(
        'ChpDYW5jZWxGcmllbmRSZXF1ZXN0UmVxdWVzdBIdCgpyZXF1ZXN0X2lkGAEgASgJUglyZXF1ZX'
        'N0SWQ=');

@$core.Deprecated('Use cancelFriendRequestResponseDescriptor instead')
const CancelFriendRequestResponse$json = {
  '1': 'CancelFriendRequestResponse',
};

/// Descriptor for `CancelFriendRequestResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelFriendRequestResponseDescriptor =
    $convert.base64Decode('ChtDYW5jZWxGcmllbmRSZXF1ZXN0UmVzcG9uc2U=');

@$core.Deprecated('Use markFriendRequestsSeenRequestDescriptor instead')
const MarkFriendRequestsSeenRequest$json = {
  '1': 'MarkFriendRequestsSeenRequest',
};

/// Descriptor for `MarkFriendRequestsSeenRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markFriendRequestsSeenRequestDescriptor =
    $convert.base64Decode('Ch1NYXJrRnJpZW5kUmVxdWVzdHNTZWVuUmVxdWVzdA==');

@$core.Deprecated('Use markFriendRequestsSeenResponseDescriptor instead')
const MarkFriendRequestsSeenResponse$json = {
  '1': 'MarkFriendRequestsSeenResponse',
};

/// Descriptor for `MarkFriendRequestsSeenResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markFriendRequestsSeenResponseDescriptor =
    $convert.base64Decode('Ch5NYXJrRnJpZW5kUmVxdWVzdHNTZWVuUmVzcG9uc2U=');

@$core.Deprecated('Use unfriendRequestDescriptor instead')
const UnfriendRequest$json = {
  '1': 'UnfriendRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `UnfriendRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List unfriendRequestDescriptor = $convert.base64Decode(
    'Cg9VbmZyaWVuZFJlcXVlc3QSGgoIdXNlcm5hbWUYASABKAlSCHVzZXJuYW1l');

@$core.Deprecated('Use unfriendResponseDescriptor instead')
const UnfriendResponse$json = {
  '1': 'UnfriendResponse',
};

/// Descriptor for `UnfriendResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List unfriendResponseDescriptor =
    $convert.base64Decode('ChBVbmZyaWVuZFJlc3BvbnNl');

@$core.Deprecated('Use blockUserRequestDescriptor instead')
const BlockUserRequest$json = {
  '1': 'BlockUserRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `BlockUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List blockUserRequestDescriptor = $convert.base64Decode(
    'ChBCbG9ja1VzZXJSZXF1ZXN0EhoKCHVzZXJuYW1lGAEgASgJUgh1c2VybmFtZQ==');

@$core.Deprecated('Use blockUserResponseDescriptor instead')
const BlockUserResponse$json = {
  '1': 'BlockUserResponse',
};

/// Descriptor for `BlockUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List blockUserResponseDescriptor =
    $convert.base64Decode('ChFCbG9ja1VzZXJSZXNwb25zZQ==');

@$core.Deprecated('Use unblockUserRequestDescriptor instead')
const UnblockUserRequest$json = {
  '1': 'UnblockUserRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `UnblockUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List unblockUserRequestDescriptor =
    $convert.base64Decode(
        'ChJVbmJsb2NrVXNlclJlcXVlc3QSGgoIdXNlcm5hbWUYASABKAlSCHVzZXJuYW1l');

@$core.Deprecated('Use unblockUserResponseDescriptor instead')
const UnblockUserResponse$json = {
  '1': 'UnblockUserResponse',
};

/// Descriptor for `UnblockUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List unblockUserResponseDescriptor =
    $convert.base64Decode('ChNVbmJsb2NrVXNlclJlc3BvbnNl');

@$core.Deprecated('Use muteUserRequestDescriptor instead')
const MuteUserRequest$json = {
  '1': 'MuteUserRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'mute', '3': 2, '4': 1, '5': 8, '10': 'mute'},
  ],
};

/// Descriptor for `MuteUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List muteUserRequestDescriptor = $convert.base64Decode(
    'Cg9NdXRlVXNlclJlcXVlc3QSGgoIdXNlcm5hbWUYASABKAlSCHVzZXJuYW1lEhIKBG11dGUYAi'
    'ABKAhSBG11dGU=');

@$core.Deprecated('Use muteUserResponseDescriptor instead')
const MuteUserResponse$json = {
  '1': 'MuteUserResponse',
};

/// Descriptor for `MuteUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List muteUserResponseDescriptor =
    $convert.base64Decode('ChBNdXRlVXNlclJlc3BvbnNl');

@$core.Deprecated('Use searchPeopleRequestDescriptor instead')
const SearchPeopleRequest$json = {
  '1': 'SearchPeopleRequest',
  '2': [
    {'1': 'q', '3': 1, '4': 1, '5': 9, '10': 'q'},
    {'1': 'department', '3': 2, '4': 1, '5': 9, '10': 'department'},
    {'1': 'skill', '3': 3, '4': 1, '5': 9, '10': 'skill'},
    {'1': 'university', '3': 4, '4': 1, '5': 9, '10': 'university'},
    {'1': 'offset', '3': 5, '4': 1, '5': 5, '10': 'offset'},
    {'1': 'batch', '3': 6, '4': 1, '5': 5, '10': 'batch'},
  ],
};

/// Descriptor for `SearchPeopleRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchPeopleRequestDescriptor = $convert.base64Decode(
    'ChNTZWFyY2hQZW9wbGVSZXF1ZXN0EgwKAXEYASABKAlSAXESHgoKZGVwYXJ0bWVudBgCIAEoCV'
    'IKZGVwYXJ0bWVudBIUCgVza2lsbBgDIAEoCVIFc2tpbGwSHgoKdW5pdmVyc2l0eRgEIAEoCVIK'
    'dW5pdmVyc2l0eRIWCgZvZmZzZXQYBSABKAVSBm9mZnNldBIUCgViYXRjaBgGIAEoBVIFYmF0Y2'
    'g=');

@$core.Deprecated('Use searchPeopleResponseDescriptor instead')
const SearchPeopleResponse$json = {
  '1': 'SearchPeopleResponse',
  '2': [
    {
      '1': 'results',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.SearchPeopleResponse.Result',
      '10': 'results'
    },
  ],
  '3': [SearchPeopleResponse_Result$json],
};

@$core.Deprecated('Use searchPeopleResponseDescriptor instead')
const SearchPeopleResponse_Result$json = {
  '1': 'Result',
  '2': [
    {
      '1': 'person',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.skilient.people.v1.PersonCard',
      '10': 'person'
    },
    {'1': 'university', '3': 2, '4': 1, '5': 9, '10': 'university'},
    {'1': 'skills', '3': 3, '4': 3, '5': 9, '10': 'skills'},
    {'1': 'friendship', '3': 4, '4': 1, '5': 9, '10': 'friendship'},
  ],
};

/// Descriptor for `SearchPeopleResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchPeopleResponseDescriptor = $convert.base64Decode(
    'ChRTZWFyY2hQZW9wbGVSZXNwb25zZRJJCgdyZXN1bHRzGAEgAygLMi8uc2tpbGllbnQucGVvcG'
    'xlLnYxLlNlYXJjaFBlb3BsZVJlc3BvbnNlLlJlc3VsdFIHcmVzdWx0cxqYAQoGUmVzdWx0EjYK'
    'BnBlcnNvbhgBIAEoCzIeLnNraWxpZW50LnBlb3BsZS52MS5QZXJzb25DYXJkUgZwZXJzb24SHg'
    'oKdW5pdmVyc2l0eRgCIAEoCVIKdW5pdmVyc2l0eRIWCgZza2lsbHMYAyADKAlSBnNraWxscxIe'
    'CgpmcmllbmRzaGlwGAQgASgJUgpmcmllbmRzaGlw');

@$core.Deprecated('Use peopleYouMayKnowRequestDescriptor instead')
const PeopleYouMayKnowRequest$json = {
  '1': 'PeopleYouMayKnowRequest',
  '2': [
    {'1': 'limit', '3': 1, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `PeopleYouMayKnowRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List peopleYouMayKnowRequestDescriptor =
    $convert.base64Decode(
        'ChdQZW9wbGVZb3VNYXlLbm93UmVxdWVzdBIUCgVsaW1pdBgBIAEoBVIFbGltaXQ=');

@$core.Deprecated('Use peopleYouMayKnowResponseDescriptor instead')
const PeopleYouMayKnowResponse$json = {
  '1': 'PeopleYouMayKnowResponse',
  '2': [
    {
      '1': 'suggestions',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.PeopleYouMayKnowResponse.Suggestion',
      '10': 'suggestions'
    },
  ],
  '3': [PeopleYouMayKnowResponse_Suggestion$json],
};

@$core.Deprecated('Use peopleYouMayKnowResponseDescriptor instead')
const PeopleYouMayKnowResponse_Suggestion$json = {
  '1': 'Suggestion',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
    {'1': 'full_name', '3': 2, '4': 1, '5': 9, '10': 'fullName'},
    {'1': 'avatar_path', '3': 3, '4': 1, '5': 9, '10': 'avatarPath'},
    {'1': 'department', '3': 4, '4': 1, '5': 9, '10': 'department'},
    {'1': 'graduation_year', '3': 5, '4': 1, '5': 5, '10': 'graduationYear'},
    {'1': 'reason', '3': 6, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `PeopleYouMayKnowResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List peopleYouMayKnowResponseDescriptor = $convert.base64Decode(
    'ChhQZW9wbGVZb3VNYXlLbm93UmVzcG9uc2USWQoLc3VnZ2VzdGlvbnMYASADKAsyNy5za2lsaW'
    'VudC5wZW9wbGUudjEuUGVvcGxlWW91TWF5S25vd1Jlc3BvbnNlLlN1Z2dlc3Rpb25SC3N1Z2dl'
    'c3Rpb25zGscBCgpTdWdnZXN0aW9uEhoKCHVzZXJuYW1lGAEgASgJUgh1c2VybmFtZRIbCglmdW'
    'xsX25hbWUYAiABKAlSCGZ1bGxOYW1lEh8KC2F2YXRhcl9wYXRoGAMgASgJUgphdmF0YXJQYXRo'
    'Eh4KCmRlcGFydG1lbnQYBCABKAlSCmRlcGFydG1lbnQSJwoPZ3JhZHVhdGlvbl95ZWFyGAUgAS'
    'gFUg5ncmFkdWF0aW9uWWVhchIWCgZyZWFzb24YBiABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use dismissSuggestionRequestDescriptor instead')
const DismissSuggestionRequest$json = {
  '1': 'DismissSuggestionRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `DismissSuggestionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dismissSuggestionRequestDescriptor =
    $convert.base64Decode(
        'ChhEaXNtaXNzU3VnZ2VzdGlvblJlcXVlc3QSGgoIdXNlcm5hbWUYASABKAlSCHVzZXJuYW1l');

@$core.Deprecated('Use dismissSuggestionResponseDescriptor instead')
const DismissSuggestionResponse$json = {
  '1': 'DismissSuggestionResponse',
};

/// Descriptor for `DismissSuggestionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dismissSuggestionResponseDescriptor =
    $convert.base64Decode('ChlEaXNtaXNzU3VnZ2VzdGlvblJlc3BvbnNl');

@$core.Deprecated('Use setUiStateRequestDescriptor instead')
const SetUiStateRequest$json = {
  '1': 'SetUiStateRequest',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value_json', '3': 2, '4': 1, '5': 9, '10': 'valueJson'},
  ],
};

/// Descriptor for `SetUiStateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setUiStateRequestDescriptor = $convert.base64Decode(
    'ChFTZXRVaVN0YXRlUmVxdWVzdBIQCgNrZXkYASABKAlSA2tleRIdCgp2YWx1ZV9qc29uGAIgAS'
    'gJUgl2YWx1ZUpzb24=');

@$core.Deprecated('Use setUiStateResponseDescriptor instead')
const SetUiStateResponse$json = {
  '1': 'SetUiStateResponse',
};

/// Descriptor for `SetUiStateResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setUiStateResponseDescriptor =
    $convert.base64Decode('ChJTZXRVaVN0YXRlUmVzcG9uc2U=');

@$core.Deprecated('Use saveTourRequestDescriptor instead')
const SaveTourRequest$json = {
  '1': 'SaveTourRequest',
  '2': [
    {'1': 'tour', '3': 1, '4': 1, '5': 9, '10': 'tour'},
    {'1': 'step', '3': 2, '4': 1, '5': 5, '10': 'step'},
    {'1': 'outcome', '3': 3, '4': 1, '5': 9, '10': 'outcome'},
  ],
};

/// Descriptor for `SaveTourRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveTourRequestDescriptor = $convert.base64Decode(
    'Cg9TYXZlVG91clJlcXVlc3QSEgoEdG91chgBIAEoCVIEdG91chISCgRzdGVwGAIgASgFUgRzdG'
    'VwEhgKB291dGNvbWUYAyABKAlSB291dGNvbWU=');

@$core.Deprecated('Use saveTourResponseDescriptor instead')
const SaveTourResponse$json = {
  '1': 'SaveTourResponse',
};

/// Descriptor for `SaveTourResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveTourResponseDescriptor =
    $convert.base64Decode('ChBTYXZlVG91clJlc3BvbnNl');

@$core.Deprecated('Use restartTourRequestDescriptor instead')
const RestartTourRequest$json = {
  '1': 'RestartTourRequest',
  '2': [
    {'1': 'tour', '3': 1, '4': 1, '5': 9, '10': 'tour'},
  ],
};

/// Descriptor for `RestartTourRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List restartTourRequestDescriptor = $convert
    .base64Decode('ChJSZXN0YXJ0VG91clJlcXVlc3QSEgoEdG91chgBIAEoCVIEdG91cg==');

@$core.Deprecated('Use restartTourResponseDescriptor instead')
const RestartTourResponse$json = {
  '1': 'RestartTourResponse',
};

/// Descriptor for `RestartTourResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List restartTourResponseDescriptor =
    $convert.base64Decode('ChNSZXN0YXJ0VG91clJlc3BvbnNl');

@$core.Deprecated('Use seeTipRequestDescriptor instead')
const SeeTipRequest$json = {
  '1': 'SeeTipRequest',
  '2': [
    {'1': 'tip', '3': 1, '4': 1, '5': 9, '10': 'tip'},
  ],
};

/// Descriptor for `SeeTipRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List seeTipRequestDescriptor =
    $convert.base64Decode('Cg1TZWVUaXBSZXF1ZXN0EhAKA3RpcBgBIAEoCVIDdGlw');

@$core.Deprecated('Use seeTipResponseDescriptor instead')
const SeeTipResponse$json = {
  '1': 'SeeTipResponse',
};

/// Descriptor for `SeeTipResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List seeTipResponseDescriptor =
    $convert.base64Decode('Cg5TZWVUaXBSZXNwb25zZQ==');

@$core.Deprecated('Use listUniversitiesRequestDescriptor instead')
const ListUniversitiesRequest$json = {
  '1': 'ListUniversitiesRequest',
  '2': [
    {'1': 'domain', '3': 1, '4': 1, '5': 9, '10': 'domain'},
  ],
};

/// Descriptor for `ListUniversitiesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listUniversitiesRequestDescriptor =
    $convert.base64Decode(
        'ChdMaXN0VW5pdmVyc2l0aWVzUmVxdWVzdBIWCgZkb21haW4YASABKAlSBmRvbWFpbg==');

@$core.Deprecated('Use listUniversitiesResponseDescriptor instead')
const ListUniversitiesResponse$json = {
  '1': 'ListUniversitiesResponse',
  '2': [
    {
      '1': 'universities',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.University',
      '10': 'universities'
    },
  ],
};

/// Descriptor for `ListUniversitiesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listUniversitiesResponseDescriptor =
    $convert.base64Decode(
        'ChhMaXN0VW5pdmVyc2l0aWVzUmVzcG9uc2USQgoMdW5pdmVyc2l0aWVzGAEgAygLMh4uc2tpbG'
        'llbnQucGVvcGxlLnYxLlVuaXZlcnNpdHlSDHVuaXZlcnNpdGllcw==');

@$core.Deprecated('Use domainDirectoryRequestDescriptor instead')
const DomainDirectoryRequest$json = {
  '1': 'DomainDirectoryRequest',
};

/// Descriptor for `DomainDirectoryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List domainDirectoryRequestDescriptor =
    $convert.base64Decode('ChZEb21haW5EaXJlY3RvcnlSZXF1ZXN0');

@$core.Deprecated('Use domainDirectoryResponseDescriptor instead')
const DomainDirectoryResponse$json = {
  '1': 'DomainDirectoryResponse',
  '2': [
    {
      '1': 'entries',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.DomainDirectoryResponse.Entry',
      '10': 'entries'
    },
  ],
  '3': [DomainDirectoryResponse_Entry$json],
};

@$core.Deprecated('Use domainDirectoryResponseDescriptor instead')
const DomainDirectoryResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'domain', '3': 1, '4': 1, '5': 9, '10': 'domain'},
    {
      '1': 'university',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.skilient.people.v1.University',
      '10': 'university'
    },
  ],
};

/// Descriptor for `DomainDirectoryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List domainDirectoryResponseDescriptor = $convert.base64Decode(
    'ChdEb21haW5EaXJlY3RvcnlSZXNwb25zZRJLCgdlbnRyaWVzGAEgAygLMjEuc2tpbGllbnQucG'
    'VvcGxlLnYxLkRvbWFpbkRpcmVjdG9yeVJlc3BvbnNlLkVudHJ5UgdlbnRyaWVzGl8KBUVudHJ5'
    'EhYKBmRvbWFpbhgBIAEoCVIGZG9tYWluEj4KCnVuaXZlcnNpdHkYAiABKAsyHi5za2lsaWVudC'
    '5wZW9wbGUudjEuVW5pdmVyc2l0eVIKdW5pdmVyc2l0eQ==');

@$core.Deprecated('Use requestUniversityRequestDescriptor instead')
const RequestUniversityRequest$json = {
  '1': 'RequestUniversityRequest',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
    {'1': 'university_name', '3': 2, '4': 1, '5': 9, '10': 'universityName'},
    {'1': 'consent', '3': 3, '4': 1, '5': 8, '10': 'consent'},
    {'1': 'token', '3': 4, '4': 1, '5': 9, '10': 'token'},
    {'1': 'ip_hash', '3': 5, '4': 1, '5': 9, '10': 'ipHash'},
    {'1': 'captcha_token', '3': 6, '4': 1, '5': 9, '10': 'captchaToken'},
  ],
};

/// Descriptor for `RequestUniversityRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestUniversityRequestDescriptor = $convert.base64Decode(
    'ChhSZXF1ZXN0VW5pdmVyc2l0eVJlcXVlc3QSFAoFZW1haWwYASABKAlSBWVtYWlsEicKD3VuaX'
    'ZlcnNpdHlfbmFtZRgCIAEoCVIOdW5pdmVyc2l0eU5hbWUSGAoHY29uc2VudBgDIAEoCFIHY29u'
    'c2VudBIUCgV0b2tlbhgEIAEoCVIFdG9rZW4SFwoHaXBfaGFzaBgFIAEoCVIGaXBIYXNoEiMKDW'
    'NhcHRjaGFfdG9rZW4YBiABKAlSDGNhcHRjaGFUb2tlbg==');

@$core.Deprecated('Use requestUniversityResponseDescriptor instead')
const RequestUniversityResponse$json = {
  '1': 'RequestUniversityResponse',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
    {'1': 'university', '3': 2, '4': 1, '5': 9, '10': 'university'},
  ],
};

/// Descriptor for `RequestUniversityResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestUniversityResponseDescriptor =
    $convert.base64Decode(
        'ChlSZXF1ZXN0VW5pdmVyc2l0eVJlc3BvbnNlEhYKBnN0YXR1cxgBIAEoCVIGc3RhdHVzEh4KCn'
        'VuaXZlcnNpdHkYAiABKAlSCnVuaXZlcnNpdHk=');

@$core.Deprecated('Use confirmUniversityRequestRequestDescriptor instead')
const ConfirmUniversityRequestRequest$json = {
  '1': 'ConfirmUniversityRequestRequest',
  '2': [
    {'1': 'token', '3': 1, '4': 1, '5': 9, '10': 'token'},
  ],
};

/// Descriptor for `ConfirmUniversityRequestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmUniversityRequestRequestDescriptor =
    $convert.base64Decode(
        'Ch9Db25maXJtVW5pdmVyc2l0eVJlcXVlc3RSZXF1ZXN0EhQKBXRva2VuGAEgASgJUgV0b2tlbg'
        '==');

@$core.Deprecated('Use confirmUniversityRequestResponseDescriptor instead')
const ConfirmUniversityRequestResponse$json = {
  '1': 'ConfirmUniversityRequestResponse',
  '2': [
    {'1': 'university', '3': 1, '4': 1, '5': 9, '10': 'university'},
  ],
};

/// Descriptor for `ConfirmUniversityRequestResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmUniversityRequestResponseDescriptor =
    $convert.base64Decode(
        'CiBDb25maXJtVW5pdmVyc2l0eVJlcXVlc3RSZXNwb25zZRIeCgp1bml2ZXJzaXR5GAEgASgJUg'
        'p1bml2ZXJzaXR5');

@$core.Deprecated('Use unsubscribeUniversityRequestRequestDescriptor instead')
const UnsubscribeUniversityRequestRequest$json = {
  '1': 'UnsubscribeUniversityRequestRequest',
  '2': [
    {'1': 'token', '3': 1, '4': 1, '5': 9, '10': 'token'},
  ],
};

/// Descriptor for `UnsubscribeUniversityRequestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List unsubscribeUniversityRequestRequestDescriptor =
    $convert.base64Decode(
        'CiNVbnN1YnNjcmliZVVuaXZlcnNpdHlSZXF1ZXN0UmVxdWVzdBIUCgV0b2tlbhgBIAEoCVIFdG'
        '9rZW4=');

@$core.Deprecated('Use unsubscribeUniversityRequestResponseDescriptor instead')
const UnsubscribeUniversityRequestResponse$json = {
  '1': 'UnsubscribeUniversityRequestResponse',
  '2': [
    {'1': 'unsubscribed', '3': 1, '4': 1, '5': 8, '10': 'unsubscribed'},
  ],
};

/// Descriptor for `UnsubscribeUniversityRequestResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List unsubscribeUniversityRequestResponseDescriptor =
    $convert.base64Decode(
        'CiRVbnN1YnNjcmliZVVuaXZlcnNpdHlSZXF1ZXN0UmVzcG9uc2USIgoMdW5zdWJzY3JpYmVkGA'
        'EgASgIUgx1bnN1YnNjcmliZWQ=');

@$core.Deprecated('Use opsUniversityRequestsRequestDescriptor instead')
const OpsUniversityRequestsRequest$json = {
  '1': 'OpsUniversityRequestsRequest',
};

/// Descriptor for `OpsUniversityRequestsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsUniversityRequestsRequestDescriptor =
    $convert.base64Decode('ChxPcHNVbml2ZXJzaXR5UmVxdWVzdHNSZXF1ZXN0');

@$core.Deprecated('Use opsUniversityRequestsResponseDescriptor instead')
const OpsUniversityRequestsResponse$json = {
  '1': 'OpsUniversityRequestsResponse',
  '2': [
    {
      '1': 'groups',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.OpsUniversityRequestsResponse.Group',
      '10': 'groups'
    },
  ],
  '3': [OpsUniversityRequestsResponse_Group$json],
};

@$core.Deprecated('Use opsUniversityRequestsResponseDescriptor instead')
const OpsUniversityRequestsResponse_Group$json = {
  '1': 'Group',
  '2': [
    {'1': 'domain', '3': 1, '4': 1, '5': 9, '10': 'domain'},
    {'1': 'university_id', '3': 2, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'university', '3': 3, '4': 1, '5': 9, '10': 'university'},
    {'1': 'live', '3': 4, '4': 1, '5': 8, '10': 'live'},
    {'1': 'requests', '3': 5, '4': 1, '5': 5, '10': 'requests'},
    {'1': 'confirmed', '3': 6, '4': 1, '5': 5, '10': 'confirmed'},
    {'1': 'notified', '3': 7, '4': 1, '5': 5, '10': 'notified'},
    {'1': 'latest', '3': 8, '4': 1, '5': 9, '10': 'latest'},
  ],
};

/// Descriptor for `OpsUniversityRequestsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsUniversityRequestsResponseDescriptor = $convert.base64Decode(
    'Ch1PcHNVbml2ZXJzaXR5UmVxdWVzdHNSZXNwb25zZRJPCgZncm91cHMYASADKAsyNy5za2lsaW'
    'VudC5wZW9wbGUudjEuT3BzVW5pdmVyc2l0eVJlcXVlc3RzUmVzcG9uc2UuR3JvdXBSBmdyb3Vw'
    'cxrmAQoFR3JvdXASFgoGZG9tYWluGAEgASgJUgZkb21haW4SIwoNdW5pdmVyc2l0eV9pZBgCIA'
    'EoCVIMdW5pdmVyc2l0eUlkEh4KCnVuaXZlcnNpdHkYAyABKAlSCnVuaXZlcnNpdHkSEgoEbGl2'
    'ZRgEIAEoCFIEbGl2ZRIaCghyZXF1ZXN0cxgFIAEoBVIIcmVxdWVzdHMSHAoJY29uZmlybWVkGA'
    'YgASgFUgljb25maXJtZWQSGgoIbm90aWZpZWQYByABKAVSCG5vdGlmaWVkEhYKBmxhdGVzdBgI'
    'IAEoCVIGbGF0ZXN0');

@$core.Deprecated('Use opsBatchesRequestDescriptor instead')
const OpsBatchesRequest$json = {
  '1': 'OpsBatchesRequest',
};

/// Descriptor for `OpsBatchesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsBatchesRequestDescriptor =
    $convert.base64Decode('ChFPcHNCYXRjaGVzUmVxdWVzdA==');

@$core.Deprecated('Use opsBatchesResponseDescriptor instead')
const OpsBatchesResponse$json = {
  '1': 'OpsBatchesResponse',
  '2': [
    {
      '1': 'universities',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.OpsBatchesResponse.University',
      '10': 'universities'
    },
  ],
  '3': [OpsBatchesResponse_University$json],
};

@$core.Deprecated('Use opsBatchesResponseDescriptor instead')
const OpsBatchesResponse_University$json = {
  '1': 'University',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'final_year_batch', '3': 3, '4': 1, '5': 5, '10': 'finalYearBatch'},
    {'1': 'students', '3': 4, '4': 1, '5': 5, '10': 'students'},
    {'1': 'graduates', '3': 5, '4': 1, '5': 5, '10': 'graduates'},
  ],
};

/// Descriptor for `OpsBatchesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsBatchesResponseDescriptor = $convert.base64Decode(
    'ChJPcHNCYXRjaGVzUmVzcG9uc2USVQoMdW5pdmVyc2l0aWVzGAEgAygLMjEuc2tpbGllbnQucG'
    'VvcGxlLnYxLk9wc0JhdGNoZXNSZXNwb25zZS5Vbml2ZXJzaXR5Ugx1bml2ZXJzaXRpZXMaqQEK'
    'ClVuaXZlcnNpdHkSIwoNdW5pdmVyc2l0eV9pZBgBIAEoCVIMdW5pdmVyc2l0eUlkEhIKBG5hbW'
    'UYAiABKAlSBG5hbWUSKAoQZmluYWxfeWVhcl9iYXRjaBgDIAEoBVIOZmluYWxZZWFyQmF0Y2gS'
    'GgoIc3R1ZGVudHMYBCABKAVSCHN0dWRlbnRzEhwKCWdyYWR1YXRlcxgFIAEoBVIJZ3JhZHVhdG'
    'Vz');

@$core.Deprecated('Use opsSetUniversityLiveRequestDescriptor instead')
const OpsSetUniversityLiveRequest$json = {
  '1': 'OpsSetUniversityLiveRequest',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'live', '3': 2, '4': 1, '5': 8, '10': 'live'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `OpsSetUniversityLiveRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsSetUniversityLiveRequestDescriptor =
    $convert.base64Decode(
        'ChtPcHNTZXRVbml2ZXJzaXR5TGl2ZVJlcXVlc3QSIwoNdW5pdmVyc2l0eV9pZBgBIAEoCVIMdW'
        '5pdmVyc2l0eUlkEhIKBGxpdmUYAiABKAhSBGxpdmUSFgoGcmVhc29uGAMgASgJUgZyZWFzb24=');

@$core.Deprecated('Use opsSetUniversityLiveResponseDescriptor instead')
const OpsSetUniversityLiveResponse$json = {
  '1': 'OpsSetUniversityLiveResponse',
  '2': [
    {'1': 'live_at', '3': 1, '4': 1, '5': 9, '10': 'liveAt'},
  ],
};

/// Descriptor for `OpsSetUniversityLiveResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsSetUniversityLiveResponseDescriptor =
    $convert.base64Decode(
        'ChxPcHNTZXRVbml2ZXJzaXR5TGl2ZVJlc3BvbnNlEhcKB2xpdmVfYXQYASABKAlSBmxpdmVBdA'
        '==');

@$core.Deprecated('Use opsOpenAllUniversitiesRequestDescriptor instead')
const OpsOpenAllUniversitiesRequest$json = {
  '1': 'OpsOpenAllUniversitiesRequest',
  '2': [
    {'1': 'reason', '3': 1, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `OpsOpenAllUniversitiesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsOpenAllUniversitiesRequestDescriptor =
    $convert.base64Decode(
        'Ch1PcHNPcGVuQWxsVW5pdmVyc2l0aWVzUmVxdWVzdBIWCgZyZWFzb24YASABKAlSBnJlYXNvbg'
        '==');

@$core.Deprecated('Use opsOpenAllUniversitiesResponseDescriptor instead')
const OpsOpenAllUniversitiesResponse$json = {
  '1': 'OpsOpenAllUniversitiesResponse',
  '2': [
    {'1': 'opened', '3': 1, '4': 1, '5': 5, '10': 'opened'},
  ],
};

/// Descriptor for `OpsOpenAllUniversitiesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsOpenAllUniversitiesResponseDescriptor =
    $convert.base64Decode(
        'Ch5PcHNPcGVuQWxsVW5pdmVyc2l0aWVzUmVzcG9uc2USFgoGb3BlbmVkGAEgASgFUgZvcGVuZW'
        'Q=');

@$core.Deprecated('Use opsAddUniDomainRequestDescriptor instead')
const OpsAddUniDomainRequest$json = {
  '1': 'OpsAddUniDomainRequest',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'domain', '3': 2, '4': 1, '5': 9, '10': 'domain'},
    {'1': 'kind', '3': 3, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'reason', '3': 4, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `OpsAddUniDomainRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsAddUniDomainRequestDescriptor = $convert.base64Decode(
    'ChZPcHNBZGRVbmlEb21haW5SZXF1ZXN0EiMKDXVuaXZlcnNpdHlfaWQYASABKAlSDHVuaXZlcn'
    'NpdHlJZBIWCgZkb21haW4YAiABKAlSBmRvbWFpbhISCgRraW5kGAMgASgJUgRraW5kEhYKBnJl'
    'YXNvbhgEIAEoCVIGcmVhc29u');

@$core.Deprecated('Use opsAddUniDomainResponseDescriptor instead')
const OpsAddUniDomainResponse$json = {
  '1': 'OpsAddUniDomainResponse',
};

/// Descriptor for `OpsAddUniDomainResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsAddUniDomainResponseDescriptor =
    $convert.base64Decode('ChdPcHNBZGRVbmlEb21haW5SZXNwb25zZQ==');

@$core.Deprecated('Use opsSetFinalYearBatchRequestDescriptor instead')
const OpsSetFinalYearBatchRequest$json = {
  '1': 'OpsSetFinalYearBatchRequest',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'batch', '3': 2, '4': 1, '5': 5, '10': 'batch'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `OpsSetFinalYearBatchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsSetFinalYearBatchRequestDescriptor =
    $convert.base64Decode(
        'ChtPcHNTZXRGaW5hbFllYXJCYXRjaFJlcXVlc3QSIwoNdW5pdmVyc2l0eV9pZBgBIAEoCVIMdW'
        '5pdmVyc2l0eUlkEhQKBWJhdGNoGAIgASgFUgViYXRjaBIWCgZyZWFzb24YAyABKAlSBnJlYXNv'
        'bg==');

@$core.Deprecated('Use opsSetFinalYearBatchResponseDescriptor instead')
const OpsSetFinalYearBatchResponse$json = {
  '1': 'OpsSetFinalYearBatchResponse',
};

/// Descriptor for `OpsSetFinalYearBatchResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsSetFinalYearBatchResponseDescriptor =
    $convert.base64Decode('ChxPcHNTZXRGaW5hbFllYXJCYXRjaFJlc3BvbnNl');

@$core.Deprecated('Use saveDepartmentRequestDescriptor instead')
const SaveDepartmentRequest$json = {
  '1': 'SaveDepartmentRequest',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'id', '3': 2, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `SaveDepartmentRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveDepartmentRequestDescriptor = $convert.base64Decode(
    'ChVTYXZlRGVwYXJ0bWVudFJlcXVlc3QSIwoNdW5pdmVyc2l0eV9pZBgBIAEoCVIMdW5pdmVyc2'
    'l0eUlkEg4KAmlkGAIgASgJUgJpZBISCgRuYW1lGAMgASgJUgRuYW1l');

@$core.Deprecated('Use saveDepartmentResponseDescriptor instead')
const SaveDepartmentResponse$json = {
  '1': 'SaveDepartmentResponse',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `SaveDepartmentResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveDepartmentResponseDescriptor = $convert
    .base64Decode('ChZTYXZlRGVwYXJ0bWVudFJlc3BvbnNlEg4KAmlkGAEgASgJUgJpZA==');

@$core.Deprecated('Use deleteDepartmentRequestDescriptor instead')
const DeleteDepartmentRequest$json = {
  '1': 'DeleteDepartmentRequest',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'id', '3': 2, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `DeleteDepartmentRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteDepartmentRequestDescriptor =
    $convert.base64Decode(
        'ChdEZWxldGVEZXBhcnRtZW50UmVxdWVzdBIjCg11bml2ZXJzaXR5X2lkGAEgASgJUgx1bml2ZX'
        'JzaXR5SWQSDgoCaWQYAiABKAlSAmlk');

@$core.Deprecated('Use deleteDepartmentResponseDescriptor instead')
const DeleteDepartmentResponse$json = {
  '1': 'DeleteDepartmentResponse',
};

/// Descriptor for `DeleteDepartmentResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteDepartmentResponseDescriptor =
    $convert.base64Decode('ChhEZWxldGVEZXBhcnRtZW50UmVzcG9uc2U=');

@$core.Deprecated('Use saveProgrammeRequestDescriptor instead')
const SaveProgrammeRequest$json = {
  '1': 'SaveProgrammeRequest',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'department_id', '3': 2, '4': 1, '5': 9, '10': 'departmentId'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `SaveProgrammeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveProgrammeRequestDescriptor = $convert.base64Decode(
    'ChRTYXZlUHJvZ3JhbW1lUmVxdWVzdBIjCg11bml2ZXJzaXR5X2lkGAEgASgJUgx1bml2ZXJzaX'
    'R5SWQSIwoNZGVwYXJ0bWVudF9pZBgCIAEoCVIMZGVwYXJ0bWVudElkEhIKBG5hbWUYAyABKAlS'
    'BG5hbWU=');

@$core.Deprecated('Use saveProgrammeResponseDescriptor instead')
const SaveProgrammeResponse$json = {
  '1': 'SaveProgrammeResponse',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `SaveProgrammeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveProgrammeResponseDescriptor = $convert
    .base64Decode('ChVTYXZlUHJvZ3JhbW1lUmVzcG9uc2USDgoCaWQYASABKAlSAmlk');

@$core.Deprecated('Use deleteProgrammeRequestDescriptor instead')
const DeleteProgrammeRequest$json = {
  '1': 'DeleteProgrammeRequest',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'id', '3': 2, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `DeleteProgrammeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteProgrammeRequestDescriptor =
    $convert.base64Decode(
        'ChZEZWxldGVQcm9ncmFtbWVSZXF1ZXN0EiMKDXVuaXZlcnNpdHlfaWQYASABKAlSDHVuaXZlcn'
        'NpdHlJZBIOCgJpZBgCIAEoCVICaWQ=');

@$core.Deprecated('Use deleteProgrammeResponseDescriptor instead')
const DeleteProgrammeResponse$json = {
  '1': 'DeleteProgrammeResponse',
};

/// Descriptor for `DeleteProgrammeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteProgrammeResponseDescriptor =
    $convert.base64Decode('ChdEZWxldGVQcm9ncmFtbWVSZXNwb25zZQ==');

@$core.Deprecated('Use claimLaunchRecipientsRequestDescriptor instead')
const ClaimLaunchRecipientsRequest$json = {
  '1': 'ClaimLaunchRecipientsRequest',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
  ],
};

/// Descriptor for `ClaimLaunchRecipientsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List claimLaunchRecipientsRequestDescriptor =
    $convert.base64Decode(
        'ChxDbGFpbUxhdW5jaFJlY2lwaWVudHNSZXF1ZXN0EiMKDXVuaXZlcnNpdHlfaWQYASABKAlSDH'
        'VuaXZlcnNpdHlJZA==');

@$core.Deprecated('Use claimLaunchRecipientsResponseDescriptor instead')
const ClaimLaunchRecipientsResponse$json = {
  '1': 'ClaimLaunchRecipientsResponse',
  '2': [
    {'1': 'university_name', '3': 1, '4': 1, '5': 9, '10': 'universityName'},
    {
      '1': 'recipients',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.ClaimLaunchRecipientsResponse.Recipient',
      '10': 'recipients'
    },
  ],
  '3': [ClaimLaunchRecipientsResponse_Recipient$json],
};

@$core.Deprecated('Use claimLaunchRecipientsResponseDescriptor instead')
const ClaimLaunchRecipientsResponse_Recipient$json = {
  '1': 'Recipient',
  '2': [
    {'1': 'request_id', '3': 1, '4': 1, '5': 9, '10': 'requestId'},
    {'1': 'email', '3': 2, '4': 1, '5': 9, '10': 'email'},
  ],
};

/// Descriptor for `ClaimLaunchRecipientsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List claimLaunchRecipientsResponseDescriptor = $convert.base64Decode(
    'Ch1DbGFpbUxhdW5jaFJlY2lwaWVudHNSZXNwb25zZRInCg91bml2ZXJzaXR5X25hbWUYASABKA'
    'lSDnVuaXZlcnNpdHlOYW1lElsKCnJlY2lwaWVudHMYAiADKAsyOy5za2lsaWVudC5wZW9wbGUu'
    'djEuQ2xhaW1MYXVuY2hSZWNpcGllbnRzUmVzcG9uc2UuUmVjaXBpZW50UgpyZWNpcGllbnRzGk'
    'AKCVJlY2lwaWVudBIdCgpyZXF1ZXN0X2lkGAEgASgJUglyZXF1ZXN0SWQSFAoFZW1haWwYAiAB'
    'KAlSBWVtYWls');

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
      '6': '.skilient.people.v1.ReportTargetsRequest.Target',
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
    'ChRSZXBvcnRUYXJnZXRzUmVxdWVzdBIbCgl2aWV3ZXJfaWQYASABKAlSCHZpZXdlcklkEkkKB3'
    'RhcmdldHMYAiADKAsyLy5za2lsaWVudC5wZW9wbGUudjEuUmVwb3J0VGFyZ2V0c1JlcXVlc3Qu'
    'VGFyZ2V0Ugd0YXJnZXRzGiwKBlRhcmdldBISCgR0eXBlGAEgASgJUgR0eXBlEg4KAmlkGAIgAS'
    'gJUgJpZA==');

@$core.Deprecated('Use reportTargetsResponseDescriptor instead')
const ReportTargetsResponse$json = {
  '1': 'ReportTargetsResponse',
  '2': [
    {
      '1': 'facts',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.ReportTargetsResponse.Fact',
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
    'ChVSZXBvcnRUYXJnZXRzUmVzcG9uc2USRAoFZmFjdHMYASADKAsyLi5za2lsaWVudC5wZW9wbG'
    'UudjEuUmVwb3J0VGFyZ2V0c1Jlc3BvbnNlLkZhY3RSBWZhY3RzGqcBCgRGYWN0EhIKBHR5cGUY'
    'ASABKAlSBHR5cGUSDgoCaWQYAiABKAlSAmlkEh4KCnJlcG9ydGFibGUYAyABKAhSCnJlcG9ydG'
    'FibGUSGQoIb3duZXJfaWQYBCABKAlSB293bmVySWQSIwoNc25hcHNob3RfanNvbhgFIAEoCVIM'
    'c25hcHNob3RKc29uEhsKCWF1dGhvcl9pZBgGIAEoCVIIYXV0aG9ySWQ=');

@$core.Deprecated('Use universityFactsRequestDescriptor instead')
const UniversityFactsRequest$json = {
  '1': 'UniversityFactsRequest',
  '2': [
    {'1': 'university_ids', '3': 1, '4': 3, '5': 9, '10': 'universityIds'},
  ],
};

/// Descriptor for `UniversityFactsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List universityFactsRequestDescriptor =
    $convert.base64Decode(
        'ChZVbml2ZXJzaXR5RmFjdHNSZXF1ZXN0EiUKDnVuaXZlcnNpdHlfaWRzGAEgAygJUg11bml2ZX'
        'JzaXR5SWRz');

@$core.Deprecated('Use universityFactsResponseDescriptor instead')
const UniversityFactsResponse$json = {
  '1': 'UniversityFactsResponse',
  '2': [
    {
      '1': 'universities',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.UniversityFactsResponse.University',
      '10': 'universities'
    },
  ],
  '3': [
    UniversityFactsResponse_Domain$json,
    UniversityFactsResponse_Programme$json,
    UniversityFactsResponse_Department$json,
    UniversityFactsResponse_University$json
  ],
};

@$core.Deprecated('Use universityFactsResponseDescriptor instead')
const UniversityFactsResponse_Domain$json = {
  '1': 'Domain',
  '2': [
    {'1': 'domain', '3': 1, '4': 1, '5': 9, '10': 'domain'},
    {'1': 'kind', '3': 2, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'source', '3': 3, '4': 1, '5': 9, '10': 'source'},
  ],
};

@$core.Deprecated('Use universityFactsResponseDescriptor instead')
const UniversityFactsResponse_Programme$json = {
  '1': 'Programme',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
  ],
};

@$core.Deprecated('Use universityFactsResponseDescriptor instead')
const UniversityFactsResponse_Department$json = {
  '1': 'Department',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'students', '3': 3, '4': 1, '5': 5, '10': 'students'},
    {
      '1': 'programmes',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.UniversityFactsResponse.Programme',
      '10': 'programmes'
    },
  ],
};

@$core.Deprecated('Use universityFactsResponseDescriptor instead')
const UniversityFactsResponse_University$json = {
  '1': 'University',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'slug', '3': 3, '4': 1, '5': 9, '10': 'slug'},
    {'1': 'live', '3': 4, '4': 1, '5': 8, '10': 'live'},
    {'1': 'city', '3': 5, '4': 1, '5': 9, '10': 'city'},
    {'1': 'final_year_batch', '3': 6, '4': 1, '5': 5, '10': 'finalYearBatch'},
    {
      '1': 'domains',
      '3': 7,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.UniversityFactsResponse.Domain',
      '10': 'domains'
    },
    {
      '1': 'departments',
      '3': 8,
      '4': 3,
      '5': 11,
      '6': '.skilient.people.v1.UniversityFactsResponse.Department',
      '10': 'departments'
    },
    {'1': 'unassigned', '3': 9, '4': 1, '5': 5, '10': 'unassigned'},
    {'1': 'students', '3': 10, '4': 1, '5': 5, '10': 'students'},
  ],
};

/// Descriptor for `UniversityFactsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List universityFactsResponseDescriptor = $convert.base64Decode(
    'ChdVbml2ZXJzaXR5RmFjdHNSZXNwb25zZRJaCgx1bml2ZXJzaXRpZXMYASADKAsyNi5za2lsaW'
    'VudC5wZW9wbGUudjEuVW5pdmVyc2l0eUZhY3RzUmVzcG9uc2UuVW5pdmVyc2l0eVIMdW5pdmVy'
    'c2l0aWVzGkwKBkRvbWFpbhIWCgZkb21haW4YASABKAlSBmRvbWFpbhISCgRraW5kGAIgASgJUg'
    'RraW5kEhYKBnNvdXJjZRgDIAEoCVIGc291cmNlGi8KCVByb2dyYW1tZRIOCgJpZBgBIAEoCVIC'
    'aWQSEgoEbmFtZRgCIAEoCVIEbmFtZRqjAQoKRGVwYXJ0bWVudBIOCgJpZBgBIAEoCVICaWQSEg'
    'oEbmFtZRgCIAEoCVIEbmFtZRIaCghzdHVkZW50cxgDIAEoBVIIc3R1ZGVudHMSVQoKcHJvZ3Jh'
    'bW1lcxgEIAMoCzI1LnNraWxpZW50LnBlb3BsZS52MS5Vbml2ZXJzaXR5RmFjdHNSZXNwb25zZS'
    '5Qcm9ncmFtbWVSCnByb2dyYW1tZXMa+gIKClVuaXZlcnNpdHkSDgoCaWQYASABKAlSAmlkEhIK'
    'BG5hbWUYAiABKAlSBG5hbWUSEgoEc2x1ZxgDIAEoCVIEc2x1ZxISCgRsaXZlGAQgASgIUgRsaX'
    'ZlEhIKBGNpdHkYBSABKAlSBGNpdHkSKAoQZmluYWxfeWVhcl9iYXRjaBgGIAEoBVIOZmluYWxZ'
    'ZWFyQmF0Y2gSTAoHZG9tYWlucxgHIAMoCzIyLnNraWxpZW50LnBlb3BsZS52MS5Vbml2ZXJzaX'
    'R5RmFjdHNSZXNwb25zZS5Eb21haW5SB2RvbWFpbnMSWAoLZGVwYXJ0bWVudHMYCCADKAsyNi5z'
    'a2lsaWVudC5wZW9wbGUudjEuVW5pdmVyc2l0eUZhY3RzUmVzcG9uc2UuRGVwYXJ0bWVudFILZG'
    'VwYXJ0bWVudHMSHgoKdW5hc3NpZ25lZBgJIAEoBVIKdW5hc3NpZ25lZBIaCghzdHVkZW50cxgK'
    'IAEoBVIIc3R1ZGVudHM=');

@$core.Deprecated('Use studentsByNameRequestDescriptor instead')
const StudentsByNameRequest$json = {
  '1': 'StudentsByNameRequest',
  '2': [
    {'1': 'query', '3': 1, '4': 1, '5': 9, '10': 'query'},
    {'1': 'limit', '3': 2, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `StudentsByNameRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List studentsByNameRequestDescriptor = $convert.base64Decode(
    'ChVTdHVkZW50c0J5TmFtZVJlcXVlc3QSFAoFcXVlcnkYASABKAlSBXF1ZXJ5EhQKBWxpbWl0GA'
    'IgASgFUgVsaW1pdA==');

@$core.Deprecated('Use studentsByNameResponseDescriptor instead')
const StudentsByNameResponse$json = {
  '1': 'StudentsByNameResponse',
  '2': [
    {'1': 'user_ids', '3': 1, '4': 3, '5': 9, '10': 'userIds'},
  ],
};

/// Descriptor for `StudentsByNameResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List studentsByNameResponseDescriptor =
    $convert.base64Decode(
        'ChZTdHVkZW50c0J5TmFtZVJlc3BvbnNlEhkKCHVzZXJfaWRzGAEgAygJUgd1c2VySWRz');

const $core.Map<$core.String, $core.dynamic> PeopleServiceBase$json = {
  '1': 'PeopleService',
  '2': [
    {
      '1': 'GetShell',
      '2': '.skilient.people.v1.GetShellRequest',
      '3': '.skilient.people.v1.GetShellResponse',
      '4': {'34': 1},
    },
    {
      '1': 'TodoCounts',
      '2': '.skilient.people.v1.TodoCountsRequest',
      '3': '.skilient.people.v1.TodoCountsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'NextBestAction',
      '2': '.skilient.people.v1.NextBestActionRequest',
      '3': '.skilient.people.v1.NextBestActionResponse',
      '4': {'34': 1},
    },
    {
      '1': 'GettingStarted',
      '2': '.skilient.people.v1.GettingStartedRequest',
      '3': '.skilient.people.v1.GettingStartedResponse',
      '4': {'34': 1},
    },
    {
      '1': 'LearnState',
      '2': '.skilient.people.v1.LearnStateRequest',
      '3': '.skilient.people.v1.LearnStateResponse',
      '4': {'34': 1},
    },
    {
      '1': 'GetMyProfile',
      '2': '.skilient.people.v1.GetMyProfileRequest',
      '3': '.skilient.people.v1.GetMyProfileResponse',
      '4': {'34': 1},
    },
    {
      '1': 'GetProfile',
      '2': '.skilient.people.v1.GetProfileRequest',
      '3': '.skilient.people.v1.GetProfileResponse'
    },
    {
      '1': 'ProfileCards',
      '2': '.skilient.people.v1.ProfileCardsRequest',
      '3': '.skilient.people.v1.ProfileCardsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ResolveUsernames',
      '2': '.skilient.people.v1.ResolveUsernamesRequest',
      '3': '.skilient.people.v1.ResolveUsernamesResponse',
      '4': {'34': 1},
    },
    {
      '1': 'FilterByName',
      '2': '.skilient.people.v1.FilterByNameRequest',
      '3': '.skilient.people.v1.FilterByNameResponse',
      '4': {'34': 1},
    },
    {
      '1': 'StudentsByName',
      '2': '.skilient.people.v1.StudentsByNameRequest',
      '3': '.skilient.people.v1.StudentsByNameResponse',
      '4': {'34': 1},
    },
    {
      '1': 'Relations',
      '2': '.skilient.people.v1.RelationsRequest',
      '3': '.skilient.people.v1.RelationsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'UsernameAvailable',
      '2': '.skilient.people.v1.UsernameAvailableRequest',
      '3': '.skilient.people.v1.UsernameAvailableResponse'
    },
    {
      '1': 'UpdateProfile',
      '2': '.skilient.people.v1.UpdateProfileRequest',
      '3': '.skilient.people.v1.UpdateProfileResponse'
    },
    {
      '1': 'SetProfileImage',
      '2': '.skilient.people.v1.SetProfileImageRequest',
      '3': '.skilient.people.v1.SetProfileImageResponse'
    },
    {
      '1': 'SetReadReceipts',
      '2': '.skilient.people.v1.SetReadReceiptsRequest',
      '3': '.skilient.people.v1.SetReadReceiptsResponse'
    },
    {
      '1': 'SetChatPrefs',
      '2': '.skilient.people.v1.SetChatPrefsRequest',
      '3': '.skilient.people.v1.SetChatPrefsResponse'
    },
    {
      '1': 'SetLeaderboardOptOut',
      '2': '.skilient.people.v1.SetLeaderboardOptOutRequest',
      '3': '.skilient.people.v1.SetLeaderboardOptOutResponse'
    },
    {
      '1': 'GetOnboarding',
      '2': '.skilient.people.v1.GetOnboardingRequest',
      '3': '.skilient.people.v1.GetOnboardingResponse',
      '4': {'34': 1},
    },
    {
      '1': 'DepartmentOptions',
      '2': '.skilient.people.v1.DepartmentOptionsRequest',
      '3': '.skilient.people.v1.DepartmentOptionsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'Classmates',
      '2': '.skilient.people.v1.ClassmatesRequest',
      '3': '.skilient.people.v1.ClassmatesResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SetMyUniversity',
      '2': '.skilient.people.v1.SetMyUniversityRequest',
      '3': '.skilient.people.v1.SetMyUniversityResponse'
    },
    {
      '1': 'SaveUniversityStep',
      '2': '.skilient.people.v1.SaveUniversityStepRequest',
      '3': '.skilient.people.v1.SaveUniversityStepResponse'
    },
    {
      '1': 'SaveProfileStep',
      '2': '.skilient.people.v1.SaveProfileStepRequest',
      '3': '.skilient.people.v1.SaveProfileStepResponse'
    },
    {
      '1': 'SaveGithubStep',
      '2': '.skilient.people.v1.SaveGithubStepRequest',
      '3': '.skilient.people.v1.SaveGithubStepResponse'
    },
    {
      '1': 'SaveSkillsStep',
      '2': '.skilient.people.v1.SaveSkillsStepRequest',
      '3': '.skilient.people.v1.SaveSkillsStepResponse'
    },
    {
      '1': 'SaveLookingForStep',
      '2': '.skilient.people.v1.SaveLookingForStepRequest',
      '3': '.skilient.people.v1.SaveLookingForStepResponse'
    },
    {
      '1': 'CompleteOnboarding',
      '2': '.skilient.people.v1.CompleteOnboardingRequest',
      '3': '.skilient.people.v1.CompleteOnboardingResponse'
    },
    {
      '1': 'ListFriends',
      '2': '.skilient.people.v1.ListFriendsRequest',
      '3': '.skilient.people.v1.ListFriendsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ListFriendRequests',
      '2': '.skilient.people.v1.ListFriendRequestsRequest',
      '3': '.skilient.people.v1.ListFriendRequestsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ListBlocks',
      '2': '.skilient.people.v1.ListBlocksRequest',
      '3': '.skilient.people.v1.ListBlocksResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ListMutes',
      '2': '.skilient.people.v1.ListMutesRequest',
      '3': '.skilient.people.v1.ListMutesResponse',
      '4': {'34': 1},
    },
    {
      '1': 'FriendshipState',
      '2': '.skilient.people.v1.FriendshipStateRequest',
      '3': '.skilient.people.v1.FriendshipStateResponse',
      '4': {'34': 1},
    },
    {
      '1': 'PendingFriendRequestCount',
      '2': '.skilient.people.v1.PendingFriendRequestCountRequest',
      '3': '.skilient.people.v1.PendingFriendRequestCountResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SendFriendRequest',
      '2': '.skilient.people.v1.SendFriendRequestRequest',
      '3': '.skilient.people.v1.SendFriendRequestResponse'
    },
    {
      '1': 'RespondFriendRequest',
      '2': '.skilient.people.v1.RespondFriendRequestRequest',
      '3': '.skilient.people.v1.RespondFriendRequestResponse'
    },
    {
      '1': 'CancelFriendRequest',
      '2': '.skilient.people.v1.CancelFriendRequestRequest',
      '3': '.skilient.people.v1.CancelFriendRequestResponse'
    },
    {
      '1': 'MarkFriendRequestsSeen',
      '2': '.skilient.people.v1.MarkFriendRequestsSeenRequest',
      '3': '.skilient.people.v1.MarkFriendRequestsSeenResponse'
    },
    {
      '1': 'Unfriend',
      '2': '.skilient.people.v1.UnfriendRequest',
      '3': '.skilient.people.v1.UnfriendResponse'
    },
    {
      '1': 'BlockUser',
      '2': '.skilient.people.v1.BlockUserRequest',
      '3': '.skilient.people.v1.BlockUserResponse'
    },
    {
      '1': 'UnblockUser',
      '2': '.skilient.people.v1.UnblockUserRequest',
      '3': '.skilient.people.v1.UnblockUserResponse'
    },
    {
      '1': 'MuteUser',
      '2': '.skilient.people.v1.MuteUserRequest',
      '3': '.skilient.people.v1.MuteUserResponse'
    },
    {
      '1': 'SearchPeople',
      '2': '.skilient.people.v1.SearchPeopleRequest',
      '3': '.skilient.people.v1.SearchPeopleResponse'
    },
    {
      '1': 'PeopleYouMayKnow',
      '2': '.skilient.people.v1.PeopleYouMayKnowRequest',
      '3': '.skilient.people.v1.PeopleYouMayKnowResponse',
      '4': {'34': 1},
    },
    {
      '1': 'DismissSuggestion',
      '2': '.skilient.people.v1.DismissSuggestionRequest',
      '3': '.skilient.people.v1.DismissSuggestionResponse'
    },
    {
      '1': 'SetUiState',
      '2': '.skilient.people.v1.SetUiStateRequest',
      '3': '.skilient.people.v1.SetUiStateResponse'
    },
    {
      '1': 'SaveTour',
      '2': '.skilient.people.v1.SaveTourRequest',
      '3': '.skilient.people.v1.SaveTourResponse'
    },
    {
      '1': 'RestartTour',
      '2': '.skilient.people.v1.RestartTourRequest',
      '3': '.skilient.people.v1.RestartTourResponse'
    },
    {
      '1': 'SeeTip',
      '2': '.skilient.people.v1.SeeTipRequest',
      '3': '.skilient.people.v1.SeeTipResponse'
    },
    {
      '1': 'ListUniversities',
      '2': '.skilient.people.v1.ListUniversitiesRequest',
      '3': '.skilient.people.v1.ListUniversitiesResponse',
      '4': {'34': 1},
    },
    {
      '1': 'DomainDirectory',
      '2': '.skilient.people.v1.DomainDirectoryRequest',
      '3': '.skilient.people.v1.DomainDirectoryResponse',
      '4': {'34': 1},
    },
    {
      '1': 'RequestUniversity',
      '2': '.skilient.people.v1.RequestUniversityRequest',
      '3': '.skilient.people.v1.RequestUniversityResponse'
    },
    {
      '1': 'ConfirmUniversityRequest',
      '2': '.skilient.people.v1.ConfirmUniversityRequestRequest',
      '3': '.skilient.people.v1.ConfirmUniversityRequestResponse'
    },
    {
      '1': 'UnsubscribeUniversityRequest',
      '2': '.skilient.people.v1.UnsubscribeUniversityRequestRequest',
      '3': '.skilient.people.v1.UnsubscribeUniversityRequestResponse'
    },
    {
      '1': 'OpsUniversityRequests',
      '2': '.skilient.people.v1.OpsUniversityRequestsRequest',
      '3': '.skilient.people.v1.OpsUniversityRequestsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'OpsBatches',
      '2': '.skilient.people.v1.OpsBatchesRequest',
      '3': '.skilient.people.v1.OpsBatchesResponse',
      '4': {'34': 1},
    },
    {
      '1': 'OpsSetUniversityLive',
      '2': '.skilient.people.v1.OpsSetUniversityLiveRequest',
      '3': '.skilient.people.v1.OpsSetUniversityLiveResponse'
    },
    {
      '1': 'OpsOpenAllUniversities',
      '2': '.skilient.people.v1.OpsOpenAllUniversitiesRequest',
      '3': '.skilient.people.v1.OpsOpenAllUniversitiesResponse'
    },
    {
      '1': 'OpsAddUniDomain',
      '2': '.skilient.people.v1.OpsAddUniDomainRequest',
      '3': '.skilient.people.v1.OpsAddUniDomainResponse'
    },
    {
      '1': 'OpsSetFinalYearBatch',
      '2': '.skilient.people.v1.OpsSetFinalYearBatchRequest',
      '3': '.skilient.people.v1.OpsSetFinalYearBatchResponse'
    },
    {
      '1': 'SaveDepartment',
      '2': '.skilient.people.v1.SaveDepartmentRequest',
      '3': '.skilient.people.v1.SaveDepartmentResponse'
    },
    {
      '1': 'DeleteDepartment',
      '2': '.skilient.people.v1.DeleteDepartmentRequest',
      '3': '.skilient.people.v1.DeleteDepartmentResponse'
    },
    {
      '1': 'SaveProgramme',
      '2': '.skilient.people.v1.SaveProgrammeRequest',
      '3': '.skilient.people.v1.SaveProgrammeResponse'
    },
    {
      '1': 'DeleteProgramme',
      '2': '.skilient.people.v1.DeleteProgrammeRequest',
      '3': '.skilient.people.v1.DeleteProgrammeResponse'
    },
    {
      '1': 'ClaimLaunchRecipients',
      '2': '.skilient.people.v1.ClaimLaunchRecipientsRequest',
      '3': '.skilient.people.v1.ClaimLaunchRecipientsResponse'
    },
    {
      '1': 'ReportTargets',
      '2': '.skilient.people.v1.ReportTargetsRequest',
      '3': '.skilient.people.v1.ReportTargetsResponse'
    },
    {
      '1': 'UniversityFacts',
      '2': '.skilient.people.v1.UniversityFactsRequest',
      '3': '.skilient.people.v1.UniversityFactsResponse'
    },
  ],
};

@$core.Deprecated('Use peopleServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    PeopleServiceBase$messageJson = {
  '.skilient.people.v1.GetShellRequest': GetShellRequest$json,
  '.skilient.people.v1.GetShellResponse': GetShellResponse$json,
  '.skilient.people.v1.GetShellResponse.Me': GetShellResponse_Me$json,
  '.skilient.people.v1.TourProgress': TourProgress$json,
  '.skilient.people.v1.GetShellResponse.Badges': GetShellResponse_Badges$json,
  '.skilient.people.v1.TodoCountsRequest': TodoCountsRequest$json,
  '.skilient.people.v1.TodoCountsResponse': TodoCountsResponse$json,
  '.skilient.people.v1.NextBestActionRequest': NextBestActionRequest$json,
  '.skilient.people.v1.NextBestActionResponse': NextBestActionResponse$json,
  '.skilient.people.v1.GettingStartedRequest': GettingStartedRequest$json,
  '.skilient.people.v1.GettingStartedResponse': GettingStartedResponse$json,
  '.skilient.people.v1.GettingStartedResponse.Item':
      GettingStartedResponse_Item$json,
  '.skilient.people.v1.LearnStateRequest': LearnStateRequest$json,
  '.skilient.people.v1.LearnStateResponse': LearnStateResponse$json,
  '.skilient.people.v1.LearnStateResponse.UiValue':
      LearnStateResponse_UiValue$json,
  '.skilient.people.v1.GetMyProfileRequest': GetMyProfileRequest$json,
  '.skilient.people.v1.GetMyProfileResponse': GetMyProfileResponse$json,
  '.skilient.people.v1.GetProfileRequest': GetProfileRequest$json,
  '.skilient.people.v1.GetProfileResponse': GetProfileResponse$json,
  '.skilient.people.v1.GetProfileResponse.Full': GetProfileResponse_Full$json,
  '.skilient.people.v1.GetProfileResponse.Card': GetProfileResponse_Card$json,
  '.skilient.people.v1.ProfileCardsRequest': ProfileCardsRequest$json,
  '.skilient.people.v1.ProfileCardsResponse': ProfileCardsResponse$json,
  '.skilient.people.v1.ProfileCardsResponse.Entry':
      ProfileCardsResponse_Entry$json,
  '.skilient.people.v1.ResolveUsernamesRequest': ResolveUsernamesRequest$json,
  '.skilient.people.v1.ResolveUsernamesResponse': ResolveUsernamesResponse$json,
  '.skilient.people.v1.ResolveUsernamesResponse.Entry':
      ResolveUsernamesResponse_Entry$json,
  '.skilient.people.v1.FilterByNameRequest': FilterByNameRequest$json,
  '.skilient.people.v1.FilterByNameResponse': FilterByNameResponse$json,
  '.skilient.people.v1.StudentsByNameRequest': StudentsByNameRequest$json,
  '.skilient.people.v1.StudentsByNameResponse': StudentsByNameResponse$json,
  '.skilient.people.v1.RelationsRequest': RelationsRequest$json,
  '.skilient.people.v1.RelationsResponse': RelationsResponse$json,
  '.skilient.people.v1.RelationsResponse.Entry': RelationsResponse_Entry$json,
  '.skilient.people.v1.UsernameAvailableRequest': UsernameAvailableRequest$json,
  '.skilient.people.v1.UsernameAvailableResponse':
      UsernameAvailableResponse$json,
  '.skilient.people.v1.UpdateProfileRequest': UpdateProfileRequest$json,
  '.skilient.people.v1.UpdateProfileResponse': UpdateProfileResponse$json,
  '.skilient.people.v1.SetProfileImageRequest': SetProfileImageRequest$json,
  '.skilient.people.v1.SetProfileImageResponse': SetProfileImageResponse$json,
  '.skilient.people.v1.SetReadReceiptsRequest': SetReadReceiptsRequest$json,
  '.skilient.people.v1.SetReadReceiptsResponse': SetReadReceiptsResponse$json,
  '.skilient.people.v1.SetChatPrefsRequest': SetChatPrefsRequest$json,
  '.skilient.people.v1.SetChatPrefsResponse': SetChatPrefsResponse$json,
  '.skilient.people.v1.SetLeaderboardOptOutRequest':
      SetLeaderboardOptOutRequest$json,
  '.skilient.people.v1.SetLeaderboardOptOutResponse':
      SetLeaderboardOptOutResponse$json,
  '.skilient.people.v1.GetOnboardingRequest': GetOnboardingRequest$json,
  '.skilient.people.v1.GetOnboardingResponse': GetOnboardingResponse$json,
  '.skilient.people.v1.University': University$json,
  '.skilient.people.v1.Department': Department$json,
  '.skilient.people.v1.DepartmentOptionsRequest': DepartmentOptionsRequest$json,
  '.skilient.people.v1.DepartmentOptionsResponse':
      DepartmentOptionsResponse$json,
  '.skilient.people.v1.ClassmatesRequest': ClassmatesRequest$json,
  '.skilient.people.v1.ClassmatesResponse': ClassmatesResponse$json,
  '.skilient.people.v1.PersonCard': PersonCard$json,
  '.skilient.people.v1.SetMyUniversityRequest': SetMyUniversityRequest$json,
  '.skilient.people.v1.SetMyUniversityResponse': SetMyUniversityResponse$json,
  '.skilient.people.v1.SaveUniversityStepRequest':
      SaveUniversityStepRequest$json,
  '.skilient.people.v1.SaveUniversityStepResponse':
      SaveUniversityStepResponse$json,
  '.skilient.people.v1.SaveProfileStepRequest': SaveProfileStepRequest$json,
  '.skilient.people.v1.SaveProfileStepResponse': SaveProfileStepResponse$json,
  '.skilient.people.v1.SaveGithubStepRequest': SaveGithubStepRequest$json,
  '.skilient.people.v1.SaveGithubStepResponse': SaveGithubStepResponse$json,
  '.skilient.people.v1.SaveSkillsStepRequest': SaveSkillsStepRequest$json,
  '.skilient.people.v1.SaveSkillsStepResponse': SaveSkillsStepResponse$json,
  '.skilient.people.v1.SaveLookingForStepRequest':
      SaveLookingForStepRequest$json,
  '.skilient.people.v1.SaveLookingForStepResponse':
      SaveLookingForStepResponse$json,
  '.skilient.people.v1.CompleteOnboardingRequest':
      CompleteOnboardingRequest$json,
  '.skilient.people.v1.CompleteOnboardingResponse':
      CompleteOnboardingResponse$json,
  '.skilient.people.v1.ListFriendsRequest': ListFriendsRequest$json,
  '.skilient.people.v1.ListFriendsResponse': ListFriendsResponse$json,
  '.skilient.people.v1.ListFriendsResponse.Friend':
      ListFriendsResponse_Friend$json,
  '.skilient.people.v1.ListFriendRequestsRequest':
      ListFriendRequestsRequest$json,
  '.skilient.people.v1.ListFriendRequestsResponse':
      ListFriendRequestsResponse$json,
  '.skilient.people.v1.ListFriendRequestsResponse.Request':
      ListFriendRequestsResponse_Request$json,
  '.skilient.people.v1.ListBlocksRequest': ListBlocksRequest$json,
  '.skilient.people.v1.ListBlocksResponse': ListBlocksResponse$json,
  '.skilient.people.v1.ListBlocksResponse.Blocked':
      ListBlocksResponse_Blocked$json,
  '.skilient.people.v1.ListMutesRequest': ListMutesRequest$json,
  '.skilient.people.v1.ListMutesResponse': ListMutesResponse$json,
  '.skilient.people.v1.ListMutesResponse.Muted': ListMutesResponse_Muted$json,
  '.skilient.people.v1.FriendshipStateRequest': FriendshipStateRequest$json,
  '.skilient.people.v1.FriendshipStateResponse': FriendshipStateResponse$json,
  '.skilient.people.v1.PendingFriendRequestCountRequest':
      PendingFriendRequestCountRequest$json,
  '.skilient.people.v1.PendingFriendRequestCountResponse':
      PendingFriendRequestCountResponse$json,
  '.skilient.people.v1.SendFriendRequestRequest': SendFriendRequestRequest$json,
  '.skilient.people.v1.SendFriendRequestResponse':
      SendFriendRequestResponse$json,
  '.skilient.people.v1.RespondFriendRequestRequest':
      RespondFriendRequestRequest$json,
  '.skilient.people.v1.RespondFriendRequestResponse':
      RespondFriendRequestResponse$json,
  '.skilient.people.v1.CancelFriendRequestRequest':
      CancelFriendRequestRequest$json,
  '.skilient.people.v1.CancelFriendRequestResponse':
      CancelFriendRequestResponse$json,
  '.skilient.people.v1.MarkFriendRequestsSeenRequest':
      MarkFriendRequestsSeenRequest$json,
  '.skilient.people.v1.MarkFriendRequestsSeenResponse':
      MarkFriendRequestsSeenResponse$json,
  '.skilient.people.v1.UnfriendRequest': UnfriendRequest$json,
  '.skilient.people.v1.UnfriendResponse': UnfriendResponse$json,
  '.skilient.people.v1.BlockUserRequest': BlockUserRequest$json,
  '.skilient.people.v1.BlockUserResponse': BlockUserResponse$json,
  '.skilient.people.v1.UnblockUserRequest': UnblockUserRequest$json,
  '.skilient.people.v1.UnblockUserResponse': UnblockUserResponse$json,
  '.skilient.people.v1.MuteUserRequest': MuteUserRequest$json,
  '.skilient.people.v1.MuteUserResponse': MuteUserResponse$json,
  '.skilient.people.v1.SearchPeopleRequest': SearchPeopleRequest$json,
  '.skilient.people.v1.SearchPeopleResponse': SearchPeopleResponse$json,
  '.skilient.people.v1.SearchPeopleResponse.Result':
      SearchPeopleResponse_Result$json,
  '.skilient.people.v1.PeopleYouMayKnowRequest': PeopleYouMayKnowRequest$json,
  '.skilient.people.v1.PeopleYouMayKnowResponse': PeopleYouMayKnowResponse$json,
  '.skilient.people.v1.PeopleYouMayKnowResponse.Suggestion':
      PeopleYouMayKnowResponse_Suggestion$json,
  '.skilient.people.v1.DismissSuggestionRequest': DismissSuggestionRequest$json,
  '.skilient.people.v1.DismissSuggestionResponse':
      DismissSuggestionResponse$json,
  '.skilient.people.v1.SetUiStateRequest': SetUiStateRequest$json,
  '.skilient.people.v1.SetUiStateResponse': SetUiStateResponse$json,
  '.skilient.people.v1.SaveTourRequest': SaveTourRequest$json,
  '.skilient.people.v1.SaveTourResponse': SaveTourResponse$json,
  '.skilient.people.v1.RestartTourRequest': RestartTourRequest$json,
  '.skilient.people.v1.RestartTourResponse': RestartTourResponse$json,
  '.skilient.people.v1.SeeTipRequest': SeeTipRequest$json,
  '.skilient.people.v1.SeeTipResponse': SeeTipResponse$json,
  '.skilient.people.v1.ListUniversitiesRequest': ListUniversitiesRequest$json,
  '.skilient.people.v1.ListUniversitiesResponse': ListUniversitiesResponse$json,
  '.skilient.people.v1.DomainDirectoryRequest': DomainDirectoryRequest$json,
  '.skilient.people.v1.DomainDirectoryResponse': DomainDirectoryResponse$json,
  '.skilient.people.v1.DomainDirectoryResponse.Entry':
      DomainDirectoryResponse_Entry$json,
  '.skilient.people.v1.RequestUniversityRequest': RequestUniversityRequest$json,
  '.skilient.people.v1.RequestUniversityResponse':
      RequestUniversityResponse$json,
  '.skilient.people.v1.ConfirmUniversityRequestRequest':
      ConfirmUniversityRequestRequest$json,
  '.skilient.people.v1.ConfirmUniversityRequestResponse':
      ConfirmUniversityRequestResponse$json,
  '.skilient.people.v1.UnsubscribeUniversityRequestRequest':
      UnsubscribeUniversityRequestRequest$json,
  '.skilient.people.v1.UnsubscribeUniversityRequestResponse':
      UnsubscribeUniversityRequestResponse$json,
  '.skilient.people.v1.OpsUniversityRequestsRequest':
      OpsUniversityRequestsRequest$json,
  '.skilient.people.v1.OpsUniversityRequestsResponse':
      OpsUniversityRequestsResponse$json,
  '.skilient.people.v1.OpsUniversityRequestsResponse.Group':
      OpsUniversityRequestsResponse_Group$json,
  '.skilient.people.v1.OpsBatchesRequest': OpsBatchesRequest$json,
  '.skilient.people.v1.OpsBatchesResponse': OpsBatchesResponse$json,
  '.skilient.people.v1.OpsBatchesResponse.University':
      OpsBatchesResponse_University$json,
  '.skilient.people.v1.OpsSetUniversityLiveRequest':
      OpsSetUniversityLiveRequest$json,
  '.skilient.people.v1.OpsSetUniversityLiveResponse':
      OpsSetUniversityLiveResponse$json,
  '.skilient.people.v1.OpsOpenAllUniversitiesRequest':
      OpsOpenAllUniversitiesRequest$json,
  '.skilient.people.v1.OpsOpenAllUniversitiesResponse':
      OpsOpenAllUniversitiesResponse$json,
  '.skilient.people.v1.OpsAddUniDomainRequest': OpsAddUniDomainRequest$json,
  '.skilient.people.v1.OpsAddUniDomainResponse': OpsAddUniDomainResponse$json,
  '.skilient.people.v1.OpsSetFinalYearBatchRequest':
      OpsSetFinalYearBatchRequest$json,
  '.skilient.people.v1.OpsSetFinalYearBatchResponse':
      OpsSetFinalYearBatchResponse$json,
  '.skilient.people.v1.SaveDepartmentRequest': SaveDepartmentRequest$json,
  '.skilient.people.v1.SaveDepartmentResponse': SaveDepartmentResponse$json,
  '.skilient.people.v1.DeleteDepartmentRequest': DeleteDepartmentRequest$json,
  '.skilient.people.v1.DeleteDepartmentResponse': DeleteDepartmentResponse$json,
  '.skilient.people.v1.SaveProgrammeRequest': SaveProgrammeRequest$json,
  '.skilient.people.v1.SaveProgrammeResponse': SaveProgrammeResponse$json,
  '.skilient.people.v1.DeleteProgrammeRequest': DeleteProgrammeRequest$json,
  '.skilient.people.v1.DeleteProgrammeResponse': DeleteProgrammeResponse$json,
  '.skilient.people.v1.ClaimLaunchRecipientsRequest':
      ClaimLaunchRecipientsRequest$json,
  '.skilient.people.v1.ClaimLaunchRecipientsResponse':
      ClaimLaunchRecipientsResponse$json,
  '.skilient.people.v1.ClaimLaunchRecipientsResponse.Recipient':
      ClaimLaunchRecipientsResponse_Recipient$json,
  '.skilient.people.v1.ReportTargetsRequest': ReportTargetsRequest$json,
  '.skilient.people.v1.ReportTargetsRequest.Target':
      ReportTargetsRequest_Target$json,
  '.skilient.people.v1.ReportTargetsResponse': ReportTargetsResponse$json,
  '.skilient.people.v1.ReportTargetsResponse.Fact':
      ReportTargetsResponse_Fact$json,
  '.skilient.people.v1.UniversityFactsRequest': UniversityFactsRequest$json,
  '.skilient.people.v1.UniversityFactsResponse': UniversityFactsResponse$json,
  '.skilient.people.v1.UniversityFactsResponse.University':
      UniversityFactsResponse_University$json,
  '.skilient.people.v1.UniversityFactsResponse.Domain':
      UniversityFactsResponse_Domain$json,
  '.skilient.people.v1.UniversityFactsResponse.Department':
      UniversityFactsResponse_Department$json,
  '.skilient.people.v1.UniversityFactsResponse.Programme':
      UniversityFactsResponse_Programme$json,
};

/// Descriptor for `PeopleService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List peopleServiceDescriptor = $convert.base64Decode(
    'Cg1QZW9wbGVTZXJ2aWNlEloKCEdldFNoZWxsEiMuc2tpbGllbnQucGVvcGxlLnYxLkdldFNoZW'
    'xsUmVxdWVzdBokLnNraWxpZW50LnBlb3BsZS52MS5HZXRTaGVsbFJlc3BvbnNlIgOQAgESYAoK'
    'VG9kb0NvdW50cxIlLnNraWxpZW50LnBlb3BsZS52MS5Ub2RvQ291bnRzUmVxdWVzdBomLnNraW'
    'xpZW50LnBlb3BsZS52MS5Ub2RvQ291bnRzUmVzcG9uc2UiA5ACARJsCg5OZXh0QmVzdEFjdGlv'
    'bhIpLnNraWxpZW50LnBlb3BsZS52MS5OZXh0QmVzdEFjdGlvblJlcXVlc3QaKi5za2lsaWVudC'
    '5wZW9wbGUudjEuTmV4dEJlc3RBY3Rpb25SZXNwb25zZSIDkAIBEmwKDkdldHRpbmdTdGFydGVk'
    'Eikuc2tpbGllbnQucGVvcGxlLnYxLkdldHRpbmdTdGFydGVkUmVxdWVzdBoqLnNraWxpZW50Ln'
    'Blb3BsZS52MS5HZXR0aW5nU3RhcnRlZFJlc3BvbnNlIgOQAgESYAoKTGVhcm5TdGF0ZRIlLnNr'
    'aWxpZW50LnBlb3BsZS52MS5MZWFyblN0YXRlUmVxdWVzdBomLnNraWxpZW50LnBlb3BsZS52MS'
    '5MZWFyblN0YXRlUmVzcG9uc2UiA5ACARJmCgxHZXRNeVByb2ZpbGUSJy5za2lsaWVudC5wZW9w'
    'bGUudjEuR2V0TXlQcm9maWxlUmVxdWVzdBooLnNraWxpZW50LnBlb3BsZS52MS5HZXRNeVByb2'
    'ZpbGVSZXNwb25zZSIDkAIBElsKCkdldFByb2ZpbGUSJS5za2lsaWVudC5wZW9wbGUudjEuR2V0'
    'UHJvZmlsZVJlcXVlc3QaJi5za2lsaWVudC5wZW9wbGUudjEuR2V0UHJvZmlsZVJlc3BvbnNlEm'
    'YKDFByb2ZpbGVDYXJkcxInLnNraWxpZW50LnBlb3BsZS52MS5Qcm9maWxlQ2FyZHNSZXF1ZXN0'
    'Giguc2tpbGllbnQucGVvcGxlLnYxLlByb2ZpbGVDYXJkc1Jlc3BvbnNlIgOQAgEScgoQUmVzb2'
    'x2ZVVzZXJuYW1lcxIrLnNraWxpZW50LnBlb3BsZS52MS5SZXNvbHZlVXNlcm5hbWVzUmVxdWVz'
    'dBosLnNraWxpZW50LnBlb3BsZS52MS5SZXNvbHZlVXNlcm5hbWVzUmVzcG9uc2UiA5ACARJmCg'
    'xGaWx0ZXJCeU5hbWUSJy5za2lsaWVudC5wZW9wbGUudjEuRmlsdGVyQnlOYW1lUmVxdWVzdBoo'
    'LnNraWxpZW50LnBlb3BsZS52MS5GaWx0ZXJCeU5hbWVSZXNwb25zZSIDkAIBEmwKDlN0dWRlbn'
    'RzQnlOYW1lEikuc2tpbGllbnQucGVvcGxlLnYxLlN0dWRlbnRzQnlOYW1lUmVxdWVzdBoqLnNr'
    'aWxpZW50LnBlb3BsZS52MS5TdHVkZW50c0J5TmFtZVJlc3BvbnNlIgOQAgESXQoJUmVsYXRpb2'
    '5zEiQuc2tpbGllbnQucGVvcGxlLnYxLlJlbGF0aW9uc1JlcXVlc3QaJS5za2lsaWVudC5wZW9w'
    'bGUudjEuUmVsYXRpb25zUmVzcG9uc2UiA5ACARJwChFVc2VybmFtZUF2YWlsYWJsZRIsLnNraW'
    'xpZW50LnBlb3BsZS52MS5Vc2VybmFtZUF2YWlsYWJsZVJlcXVlc3QaLS5za2lsaWVudC5wZW9w'
    'bGUudjEuVXNlcm5hbWVBdmFpbGFibGVSZXNwb25zZRJkCg1VcGRhdGVQcm9maWxlEiguc2tpbG'
    'llbnQucGVvcGxlLnYxLlVwZGF0ZVByb2ZpbGVSZXF1ZXN0Gikuc2tpbGllbnQucGVvcGxlLnYx'
    'LlVwZGF0ZVByb2ZpbGVSZXNwb25zZRJqCg9TZXRQcm9maWxlSW1hZ2USKi5za2lsaWVudC5wZW'
    '9wbGUudjEuU2V0UHJvZmlsZUltYWdlUmVxdWVzdBorLnNraWxpZW50LnBlb3BsZS52MS5TZXRQ'
    'cm9maWxlSW1hZ2VSZXNwb25zZRJqCg9TZXRSZWFkUmVjZWlwdHMSKi5za2lsaWVudC5wZW9wbG'
    'UudjEuU2V0UmVhZFJlY2VpcHRzUmVxdWVzdBorLnNraWxpZW50LnBlb3BsZS52MS5TZXRSZWFk'
    'UmVjZWlwdHNSZXNwb25zZRJhCgxTZXRDaGF0UHJlZnMSJy5za2lsaWVudC5wZW9wbGUudjEuU2'
    'V0Q2hhdFByZWZzUmVxdWVzdBooLnNraWxpZW50LnBlb3BsZS52MS5TZXRDaGF0UHJlZnNSZXNw'
    'b25zZRJ5ChRTZXRMZWFkZXJib2FyZE9wdE91dBIvLnNraWxpZW50LnBlb3BsZS52MS5TZXRMZW'
    'FkZXJib2FyZE9wdE91dFJlcXVlc3QaMC5za2lsaWVudC5wZW9wbGUudjEuU2V0TGVhZGVyYm9h'
    'cmRPcHRPdXRSZXNwb25zZRJpCg1HZXRPbmJvYXJkaW5nEiguc2tpbGllbnQucGVvcGxlLnYxLk'
    'dldE9uYm9hcmRpbmdSZXF1ZXN0Gikuc2tpbGllbnQucGVvcGxlLnYxLkdldE9uYm9hcmRpbmdS'
    'ZXNwb25zZSIDkAIBEnUKEURlcGFydG1lbnRPcHRpb25zEiwuc2tpbGllbnQucGVvcGxlLnYxLk'
    'RlcGFydG1lbnRPcHRpb25zUmVxdWVzdBotLnNraWxpZW50LnBlb3BsZS52MS5EZXBhcnRtZW50'
    'T3B0aW9uc1Jlc3BvbnNlIgOQAgESYAoKQ2xhc3NtYXRlcxIlLnNraWxpZW50LnBlb3BsZS52MS'
    '5DbGFzc21hdGVzUmVxdWVzdBomLnNraWxpZW50LnBlb3BsZS52MS5DbGFzc21hdGVzUmVzcG9u'
    'c2UiA5ACARJqCg9TZXRNeVVuaXZlcnNpdHkSKi5za2lsaWVudC5wZW9wbGUudjEuU2V0TXlVbm'
    'l2ZXJzaXR5UmVxdWVzdBorLnNraWxpZW50LnBlb3BsZS52MS5TZXRNeVVuaXZlcnNpdHlSZXNw'
    'b25zZRJzChJTYXZlVW5pdmVyc2l0eVN0ZXASLS5za2lsaWVudC5wZW9wbGUudjEuU2F2ZVVuaX'
    'ZlcnNpdHlTdGVwUmVxdWVzdBouLnNraWxpZW50LnBlb3BsZS52MS5TYXZlVW5pdmVyc2l0eVN0'
    'ZXBSZXNwb25zZRJqCg9TYXZlUHJvZmlsZVN0ZXASKi5za2lsaWVudC5wZW9wbGUudjEuU2F2ZV'
    'Byb2ZpbGVTdGVwUmVxdWVzdBorLnNraWxpZW50LnBlb3BsZS52MS5TYXZlUHJvZmlsZVN0ZXBS'
    'ZXNwb25zZRJnCg5TYXZlR2l0aHViU3RlcBIpLnNraWxpZW50LnBlb3BsZS52MS5TYXZlR2l0aH'
    'ViU3RlcFJlcXVlc3QaKi5za2lsaWVudC5wZW9wbGUudjEuU2F2ZUdpdGh1YlN0ZXBSZXNwb25z'
    'ZRJnCg5TYXZlU2tpbGxzU3RlcBIpLnNraWxpZW50LnBlb3BsZS52MS5TYXZlU2tpbGxzU3RlcF'
    'JlcXVlc3QaKi5za2lsaWVudC5wZW9wbGUudjEuU2F2ZVNraWxsc1N0ZXBSZXNwb25zZRJzChJT'
    'YXZlTG9va2luZ0ZvclN0ZXASLS5za2lsaWVudC5wZW9wbGUudjEuU2F2ZUxvb2tpbmdGb3JTdG'
    'VwUmVxdWVzdBouLnNraWxpZW50LnBlb3BsZS52MS5TYXZlTG9va2luZ0ZvclN0ZXBSZXNwb25z'
    'ZRJzChJDb21wbGV0ZU9uYm9hcmRpbmcSLS5za2lsaWVudC5wZW9wbGUudjEuQ29tcGxldGVPbm'
    'JvYXJkaW5nUmVxdWVzdBouLnNraWxpZW50LnBlb3BsZS52MS5Db21wbGV0ZU9uYm9hcmRpbmdS'
    'ZXNwb25zZRJjCgtMaXN0RnJpZW5kcxImLnNraWxpZW50LnBlb3BsZS52MS5MaXN0RnJpZW5kc1'
    'JlcXVlc3QaJy5za2lsaWVudC5wZW9wbGUudjEuTGlzdEZyaWVuZHNSZXNwb25zZSIDkAIBEngK'
    'Ekxpc3RGcmllbmRSZXF1ZXN0cxItLnNraWxpZW50LnBlb3BsZS52MS5MaXN0RnJpZW5kUmVxdW'
    'VzdHNSZXF1ZXN0Gi4uc2tpbGllbnQucGVvcGxlLnYxLkxpc3RGcmllbmRSZXF1ZXN0c1Jlc3Bv'
    'bnNlIgOQAgESYAoKTGlzdEJsb2NrcxIlLnNraWxpZW50LnBlb3BsZS52MS5MaXN0QmxvY2tzUm'
    'VxdWVzdBomLnNraWxpZW50LnBlb3BsZS52MS5MaXN0QmxvY2tzUmVzcG9uc2UiA5ACARJdCglM'
    'aXN0TXV0ZXMSJC5za2lsaWVudC5wZW9wbGUudjEuTGlzdE11dGVzUmVxdWVzdBolLnNraWxpZW'
    '50LnBlb3BsZS52MS5MaXN0TXV0ZXNSZXNwb25zZSIDkAIBEm8KD0ZyaWVuZHNoaXBTdGF0ZRIq'
    'LnNraWxpZW50LnBlb3BsZS52MS5GcmllbmRzaGlwU3RhdGVSZXF1ZXN0Gisuc2tpbGllbnQucG'
    'VvcGxlLnYxLkZyaWVuZHNoaXBTdGF0ZVJlc3BvbnNlIgOQAgESjQEKGVBlbmRpbmdGcmllbmRS'
    'ZXF1ZXN0Q291bnQSNC5za2lsaWVudC5wZW9wbGUudjEuUGVuZGluZ0ZyaWVuZFJlcXVlc3RDb3'
    'VudFJlcXVlc3QaNS5za2lsaWVudC5wZW9wbGUudjEuUGVuZGluZ0ZyaWVuZFJlcXVlc3RDb3Vu'
    'dFJlc3BvbnNlIgOQAgEScAoRU2VuZEZyaWVuZFJlcXVlc3QSLC5za2lsaWVudC5wZW9wbGUudj'
    'EuU2VuZEZyaWVuZFJlcXVlc3RSZXF1ZXN0Gi0uc2tpbGllbnQucGVvcGxlLnYxLlNlbmRGcmll'
    'bmRSZXF1ZXN0UmVzcG9uc2USeQoUUmVzcG9uZEZyaWVuZFJlcXVlc3QSLy5za2lsaWVudC5wZW'
    '9wbGUudjEuUmVzcG9uZEZyaWVuZFJlcXVlc3RSZXF1ZXN0GjAuc2tpbGllbnQucGVvcGxlLnYx'
    'LlJlc3BvbmRGcmllbmRSZXF1ZXN0UmVzcG9uc2USdgoTQ2FuY2VsRnJpZW5kUmVxdWVzdBIuLn'
    'NraWxpZW50LnBlb3BsZS52MS5DYW5jZWxGcmllbmRSZXF1ZXN0UmVxdWVzdBovLnNraWxpZW50'
    'LnBlb3BsZS52MS5DYW5jZWxGcmllbmRSZXF1ZXN0UmVzcG9uc2USfwoWTWFya0ZyaWVuZFJlcX'
    'Vlc3RzU2VlbhIxLnNraWxpZW50LnBlb3BsZS52MS5NYXJrRnJpZW5kUmVxdWVzdHNTZWVuUmVx'
    'dWVzdBoyLnNraWxpZW50LnBlb3BsZS52MS5NYXJrRnJpZW5kUmVxdWVzdHNTZWVuUmVzcG9uc2'
    'USVQoIVW5mcmllbmQSIy5za2lsaWVudC5wZW9wbGUudjEuVW5mcmllbmRSZXF1ZXN0GiQuc2tp'
    'bGllbnQucGVvcGxlLnYxLlVuZnJpZW5kUmVzcG9uc2USWAoJQmxvY2tVc2VyEiQuc2tpbGllbn'
    'QucGVvcGxlLnYxLkJsb2NrVXNlclJlcXVlc3QaJS5za2lsaWVudC5wZW9wbGUudjEuQmxvY2tV'
    'c2VyUmVzcG9uc2USXgoLVW5ibG9ja1VzZXISJi5za2lsaWVudC5wZW9wbGUudjEuVW5ibG9ja1'
    'VzZXJSZXF1ZXN0Gicuc2tpbGllbnQucGVvcGxlLnYxLlVuYmxvY2tVc2VyUmVzcG9uc2USVQoI'
    'TXV0ZVVzZXISIy5za2lsaWVudC5wZW9wbGUudjEuTXV0ZVVzZXJSZXF1ZXN0GiQuc2tpbGllbn'
    'QucGVvcGxlLnYxLk11dGVVc2VyUmVzcG9uc2USYQoMU2VhcmNoUGVvcGxlEicuc2tpbGllbnQu'
    'cGVvcGxlLnYxLlNlYXJjaFBlb3BsZVJlcXVlc3QaKC5za2lsaWVudC5wZW9wbGUudjEuU2Vhcm'
    'NoUGVvcGxlUmVzcG9uc2UScgoQUGVvcGxlWW91TWF5S25vdxIrLnNraWxpZW50LnBlb3BsZS52'
    'MS5QZW9wbGVZb3VNYXlLbm93UmVxdWVzdBosLnNraWxpZW50LnBlb3BsZS52MS5QZW9wbGVZb3'
    'VNYXlLbm93UmVzcG9uc2UiA5ACARJwChFEaXNtaXNzU3VnZ2VzdGlvbhIsLnNraWxpZW50LnBl'
    'b3BsZS52MS5EaXNtaXNzU3VnZ2VzdGlvblJlcXVlc3QaLS5za2lsaWVudC5wZW9wbGUudjEuRG'
    'lzbWlzc1N1Z2dlc3Rpb25SZXNwb25zZRJbCgpTZXRVaVN0YXRlEiUuc2tpbGllbnQucGVvcGxl'
    'LnYxLlNldFVpU3RhdGVSZXF1ZXN0GiYuc2tpbGllbnQucGVvcGxlLnYxLlNldFVpU3RhdGVSZX'
    'Nwb25zZRJVCghTYXZlVG91chIjLnNraWxpZW50LnBlb3BsZS52MS5TYXZlVG91clJlcXVlc3Qa'
    'JC5za2lsaWVudC5wZW9wbGUudjEuU2F2ZVRvdXJSZXNwb25zZRJeCgtSZXN0YXJ0VG91chImLn'
    'NraWxpZW50LnBlb3BsZS52MS5SZXN0YXJ0VG91clJlcXVlc3QaJy5za2lsaWVudC5wZW9wbGUu'
    'djEuUmVzdGFydFRvdXJSZXNwb25zZRJPCgZTZWVUaXASIS5za2lsaWVudC5wZW9wbGUudjEuU2'
    'VlVGlwUmVxdWVzdBoiLnNraWxpZW50LnBlb3BsZS52MS5TZWVUaXBSZXNwb25zZRJyChBMaXN0'
    'VW5pdmVyc2l0aWVzEisuc2tpbGllbnQucGVvcGxlLnYxLkxpc3RVbml2ZXJzaXRpZXNSZXF1ZX'
    'N0Giwuc2tpbGllbnQucGVvcGxlLnYxLkxpc3RVbml2ZXJzaXRpZXNSZXNwb25zZSIDkAIBEm8K'
    'D0RvbWFpbkRpcmVjdG9yeRIqLnNraWxpZW50LnBlb3BsZS52MS5Eb21haW5EaXJlY3RvcnlSZX'
    'F1ZXN0Gisuc2tpbGllbnQucGVvcGxlLnYxLkRvbWFpbkRpcmVjdG9yeVJlc3BvbnNlIgOQAgES'
    'cAoRUmVxdWVzdFVuaXZlcnNpdHkSLC5za2lsaWVudC5wZW9wbGUudjEuUmVxdWVzdFVuaXZlcn'
    'NpdHlSZXF1ZXN0Gi0uc2tpbGllbnQucGVvcGxlLnYxLlJlcXVlc3RVbml2ZXJzaXR5UmVzcG9u'
    'c2UShQEKGENvbmZpcm1Vbml2ZXJzaXR5UmVxdWVzdBIzLnNraWxpZW50LnBlb3BsZS52MS5Db2'
    '5maXJtVW5pdmVyc2l0eVJlcXVlc3RSZXF1ZXN0GjQuc2tpbGllbnQucGVvcGxlLnYxLkNvbmZp'
    'cm1Vbml2ZXJzaXR5UmVxdWVzdFJlc3BvbnNlEpEBChxVbnN1YnNjcmliZVVuaXZlcnNpdHlSZX'
    'F1ZXN0Ejcuc2tpbGllbnQucGVvcGxlLnYxLlVuc3Vic2NyaWJlVW5pdmVyc2l0eVJlcXVlc3RS'
    'ZXF1ZXN0Gjguc2tpbGllbnQucGVvcGxlLnYxLlVuc3Vic2NyaWJlVW5pdmVyc2l0eVJlcXVlc3'
    'RSZXNwb25zZRKBAQoVT3BzVW5pdmVyc2l0eVJlcXVlc3RzEjAuc2tpbGllbnQucGVvcGxlLnYx'
    'Lk9wc1VuaXZlcnNpdHlSZXF1ZXN0c1JlcXVlc3QaMS5za2lsaWVudC5wZW9wbGUudjEuT3BzVW'
    '5pdmVyc2l0eVJlcXVlc3RzUmVzcG9uc2UiA5ACARJgCgpPcHNCYXRjaGVzEiUuc2tpbGllbnQu'
    'cGVvcGxlLnYxLk9wc0JhdGNoZXNSZXF1ZXN0GiYuc2tpbGllbnQucGVvcGxlLnYxLk9wc0JhdG'
    'NoZXNSZXNwb25zZSIDkAIBEnkKFE9wc1NldFVuaXZlcnNpdHlMaXZlEi8uc2tpbGllbnQucGVv'
    'cGxlLnYxLk9wc1NldFVuaXZlcnNpdHlMaXZlUmVxdWVzdBowLnNraWxpZW50LnBlb3BsZS52MS'
    '5PcHNTZXRVbml2ZXJzaXR5TGl2ZVJlc3BvbnNlEn8KFk9wc09wZW5BbGxVbml2ZXJzaXRpZXMS'
    'MS5za2lsaWVudC5wZW9wbGUudjEuT3BzT3BlbkFsbFVuaXZlcnNpdGllc1JlcXVlc3QaMi5za2'
    'lsaWVudC5wZW9wbGUudjEuT3BzT3BlbkFsbFVuaXZlcnNpdGllc1Jlc3BvbnNlEmoKD09wc0Fk'
    'ZFVuaURvbWFpbhIqLnNraWxpZW50LnBlb3BsZS52MS5PcHNBZGRVbmlEb21haW5SZXF1ZXN0Gi'
    'suc2tpbGllbnQucGVvcGxlLnYxLk9wc0FkZFVuaURvbWFpblJlc3BvbnNlEnkKFE9wc1NldEZp'
    'bmFsWWVhckJhdGNoEi8uc2tpbGllbnQucGVvcGxlLnYxLk9wc1NldEZpbmFsWWVhckJhdGNoUm'
    'VxdWVzdBowLnNraWxpZW50LnBlb3BsZS52MS5PcHNTZXRGaW5hbFllYXJCYXRjaFJlc3BvbnNl'
    'EmcKDlNhdmVEZXBhcnRtZW50Eikuc2tpbGllbnQucGVvcGxlLnYxLlNhdmVEZXBhcnRtZW50Um'
    'VxdWVzdBoqLnNraWxpZW50LnBlb3BsZS52MS5TYXZlRGVwYXJ0bWVudFJlc3BvbnNlEm0KEERl'
    'bGV0ZURlcGFydG1lbnQSKy5za2lsaWVudC5wZW9wbGUudjEuRGVsZXRlRGVwYXJ0bWVudFJlcX'
    'Vlc3QaLC5za2lsaWVudC5wZW9wbGUudjEuRGVsZXRlRGVwYXJ0bWVudFJlc3BvbnNlEmQKDVNh'
    'dmVQcm9ncmFtbWUSKC5za2lsaWVudC5wZW9wbGUudjEuU2F2ZVByb2dyYW1tZVJlcXVlc3QaKS'
    '5za2lsaWVudC5wZW9wbGUudjEuU2F2ZVByb2dyYW1tZVJlc3BvbnNlEmoKD0RlbGV0ZVByb2dy'
    'YW1tZRIqLnNraWxpZW50LnBlb3BsZS52MS5EZWxldGVQcm9ncmFtbWVSZXF1ZXN0Gisuc2tpbG'
    'llbnQucGVvcGxlLnYxLkRlbGV0ZVByb2dyYW1tZVJlc3BvbnNlEnwKFUNsYWltTGF1bmNoUmVj'
    'aXBpZW50cxIwLnNraWxpZW50LnBlb3BsZS52MS5DbGFpbUxhdW5jaFJlY2lwaWVudHNSZXF1ZX'
    'N0GjEuc2tpbGllbnQucGVvcGxlLnYxLkNsYWltTGF1bmNoUmVjaXBpZW50c1Jlc3BvbnNlEmQK'
    'DVJlcG9ydFRhcmdldHMSKC5za2lsaWVudC5wZW9wbGUudjEuUmVwb3J0VGFyZ2V0c1JlcXVlc3'
    'QaKS5za2lsaWVudC5wZW9wbGUudjEuUmVwb3J0VGFyZ2V0c1Jlc3BvbnNlEmoKD1VuaXZlcnNp'
    'dHlGYWN0cxIqLnNraWxpZW50LnBlb3BsZS52MS5Vbml2ZXJzaXR5RmFjdHNSZXF1ZXN0Gisuc2'
    'tpbGllbnQucGVvcGxlLnYxLlVuaXZlcnNpdHlGYWN0c1Jlc3BvbnNl');
