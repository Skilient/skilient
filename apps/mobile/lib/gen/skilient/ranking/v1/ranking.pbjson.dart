// This is a generated file - do not edit.
//
// Generated from skilient/ranking/v1/ranking.proto.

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

@$core.Deprecated('Use leaderboardRequestDescriptor instead')
const LeaderboardRequest$json = {
  '1': 'LeaderboardRequest',
  '2': [
    {'1': 'scope', '3': 1, '4': 1, '5': 9, '10': 'scope'},
    {
      '1': 'department',
      '3': 2,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'department',
      '17': true
    },
    {'1': 'batch', '3': 3, '4': 1, '5': 5, '9': 1, '10': 'batch', '17': true},
    {'1': 'after', '3': 4, '4': 1, '5': 5, '10': 'after'},
  ],
  '8': [
    {'1': '_department'},
    {'1': '_batch'},
  ],
};

/// Descriptor for `LeaderboardRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List leaderboardRequestDescriptor = $convert.base64Decode(
    'ChJMZWFkZXJib2FyZFJlcXVlc3QSFAoFc2NvcGUYASABKAlSBXNjb3BlEiMKCmRlcGFydG1lbn'
    'QYAiABKAlIAFIKZGVwYXJ0bWVudIgBARIZCgViYXRjaBgDIAEoBUgBUgViYXRjaIgBARIUCgVh'
    'ZnRlchgEIAEoBVIFYWZ0ZXJCDQoLX2RlcGFydG1lbnRCCAoGX2JhdGNo');

@$core.Deprecated('Use boardRowDescriptor instead')
const BoardRow$json = {
  '1': 'BoardRow',
  '2': [
    {'1': 'place', '3': 1, '4': 1, '5': 3, '10': 'place'},
    {'1': 'rank', '3': 2, '4': 1, '5': 3, '10': 'rank'},
    {
      '1': 'weekly_change',
      '3': 3,
      '4': 1,
      '5': 3,
      '9': 0,
      '10': 'weeklyChange',
      '17': true
    },
    {'1': 'user_id', '3': 4, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'university_id', '3': 5, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'tier', '3': 6, '4': 1, '5': 9, '10': 'tier'},
    {'1': 'is_me', '3': 7, '4': 1, '5': 8, '10': 'isMe'},
  ],
  '8': [
    {'1': '_weekly_change'},
  ],
};

/// Descriptor for `BoardRow`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List boardRowDescriptor = $convert.base64Decode(
    'CghCb2FyZFJvdxIUCgVwbGFjZRgBIAEoA1IFcGxhY2USEgoEcmFuaxgCIAEoA1IEcmFuaxIoCg'
    '13ZWVrbHlfY2hhbmdlGAMgASgDSABSDHdlZWtseUNoYW5nZYgBARIXCgd1c2VyX2lkGAQgASgJ'
    'UgZ1c2VySWQSIwoNdW5pdmVyc2l0eV9pZBgFIAEoCVIMdW5pdmVyc2l0eUlkEhIKBHRpZXIYBi'
    'ABKAlSBHRpZXISEwoFaXNfbWUYByABKAhSBGlzTWVCEAoOX3dlZWtseV9jaGFuZ2U=');

@$core.Deprecated('Use leaderboardResponseDescriptor instead')
const LeaderboardResponse$json = {
  '1': 'LeaderboardResponse',
  '2': [
    {
      '1': 'rows',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.ranking.v1.BoardRow',
      '10': 'rows'
    },
  ],
};

/// Descriptor for `LeaderboardResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List leaderboardResponseDescriptor = $convert.base64Decode(
    'ChNMZWFkZXJib2FyZFJlc3BvbnNlEjEKBHJvd3MYASADKAsyHS5za2lsaWVudC5yYW5raW5nLn'
    'YxLkJvYXJkUm93UgRyb3dz');

@$core.Deprecated('Use leaderboardMeRequestDescriptor instead')
const LeaderboardMeRequest$json = {
  '1': 'LeaderboardMeRequest',
  '2': [
    {'1': 'scope', '3': 1, '4': 1, '5': 9, '10': 'scope'},
    {
      '1': 'department',
      '3': 2,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'department',
      '17': true
    },
    {'1': 'batch', '3': 3, '4': 1, '5': 5, '9': 1, '10': 'batch', '17': true},
  ],
  '8': [
    {'1': '_department'},
    {'1': '_batch'},
  ],
};

/// Descriptor for `LeaderboardMeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List leaderboardMeRequestDescriptor = $convert.base64Decode(
    'ChRMZWFkZXJib2FyZE1lUmVxdWVzdBIUCgVzY29wZRgBIAEoCVIFc2NvcGUSIwoKZGVwYXJ0bW'
    'VudBgCIAEoCUgAUgpkZXBhcnRtZW50iAEBEhkKBWJhdGNoGAMgASgFSAFSBWJhdGNoiAEBQg0K'
    'C19kZXBhcnRtZW50QggKBl9iYXRjaA==');

@$core.Deprecated('Use leaderboardMeResponseDescriptor instead')
const LeaderboardMeResponse$json = {
  '1': 'LeaderboardMeResponse',
  '2': [
    {'1': 'opted_out', '3': 1, '4': 1, '5': 8, '10': 'optedOut'},
    {'1': 'ranked', '3': 2, '4': 1, '5': 8, '10': 'ranked'},
    {'1': 'scored', '3': 3, '4': 1, '5': 8, '10': 'scored'},
    {'1': 'total', '3': 4, '4': 1, '5': 1, '9': 0, '10': 'total', '17': true},
    {'1': 'tier', '3': 5, '4': 1, '5': 9, '10': 'tier'},
    {'1': 'held', '3': 6, '4': 1, '5': 8, '10': 'held'},
    {'1': 'rank', '3': 7, '4': 1, '5': 3, '9': 1, '10': 'rank', '17': true},
    {'1': 'place', '3': 8, '4': 1, '5': 3, '9': 2, '10': 'place', '17': true},
    {
      '1': 'weekly_change',
      '3': 9,
      '4': 1,
      '5': 3,
      '9': 3,
      '10': 'weeklyChange',
      '17': true
    },
    {'1': 'size', '3': 10, '4': 1, '5': 3, '10': 'size'},
  ],
  '8': [
    {'1': '_total'},
    {'1': '_rank'},
    {'1': '_place'},
    {'1': '_weekly_change'},
  ],
};

/// Descriptor for `LeaderboardMeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List leaderboardMeResponseDescriptor = $convert.base64Decode(
    'ChVMZWFkZXJib2FyZE1lUmVzcG9uc2USGwoJb3B0ZWRfb3V0GAEgASgIUghvcHRlZE91dBIWCg'
    'ZyYW5rZWQYAiABKAhSBnJhbmtlZBIWCgZzY29yZWQYAyABKAhSBnNjb3JlZBIZCgV0b3RhbBgE'
    'IAEoAUgAUgV0b3RhbIgBARISCgR0aWVyGAUgASgJUgR0aWVyEhIKBGhlbGQYBiABKAhSBGhlbG'
    'QSFwoEcmFuaxgHIAEoA0gBUgRyYW5riAEBEhkKBXBsYWNlGAggASgDSAJSBXBsYWNliAEBEigK'
    'DXdlZWtseV9jaGFuZ2UYCSABKANIA1IMd2Vla2x5Q2hhbmdliAEBEhIKBHNpemUYCiABKANSBH'
    'NpemVCCAoGX3RvdGFsQgcKBV9yYW5rQggKBl9wbGFjZUIQCg5fd2Vla2x5X2NoYW5nZQ==');

@$core.Deprecated('Use leaderboardFiltersRequestDescriptor instead')
const LeaderboardFiltersRequest$json = {
  '1': 'LeaderboardFiltersRequest',
};

/// Descriptor for `LeaderboardFiltersRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List leaderboardFiltersRequestDescriptor =
    $convert.base64Decode('ChlMZWFkZXJib2FyZEZpbHRlcnNSZXF1ZXN0');

@$core.Deprecated('Use leaderboardFiltersResponseDescriptor instead')
const LeaderboardFiltersResponse$json = {
  '1': 'LeaderboardFiltersResponse',
  '2': [
    {
      '1': 'department_hashes',
      '3': 1,
      '4': 3,
      '5': 9,
      '10': 'departmentHashes'
    },
    {'1': 'batches', '3': 2, '4': 3, '5': 5, '10': 'batches'},
  ],
};

/// Descriptor for `LeaderboardFiltersResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List leaderboardFiltersResponseDescriptor =
    $convert.base64Decode(
        'ChpMZWFkZXJib2FyZEZpbHRlcnNSZXNwb25zZRIrChFkZXBhcnRtZW50X2hhc2hlcxgBIAMoCV'
        'IQZGVwYXJ0bWVudEhhc2hlcxIYCgdiYXRjaGVzGAIgAygFUgdiYXRjaGVz');

@$core.Deprecated('Use myScoreRequestDescriptor instead')
const MyScoreRequest$json = {
  '1': 'MyScoreRequest',
};

/// Descriptor for `MyScoreRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myScoreRequestDescriptor =
    $convert.base64Decode('Cg5NeVNjb3JlUmVxdWVzdA==');

@$core.Deprecated('Use myScoreResponseDescriptor instead')
const MyScoreResponse$json = {
  '1': 'MyScoreResponse',
  '2': [
    {'1': 'score_json', '3': 1, '4': 1, '5': 9, '10': 'scoreJson'},
  ],
};

/// Descriptor for `MyScoreResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myScoreResponseDescriptor = $convert.base64Decode(
    'Cg9NeVNjb3JlUmVzcG9uc2USHQoKc2NvcmVfanNvbhgBIAEoCVIJc2NvcmVKc29u');

@$core.Deprecated('Use tiersForRequestDescriptor instead')
const TiersForRequest$json = {
  '1': 'TiersForRequest',
  '2': [
    {'1': 'user_ids', '3': 1, '4': 3, '5': 9, '10': 'userIds'},
  ],
};

/// Descriptor for `TiersForRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List tiersForRequestDescriptor = $convert.base64Decode(
    'Cg9UaWVyc0ZvclJlcXVlc3QSGQoIdXNlcl9pZHMYASADKAlSB3VzZXJJZHM=');

@$core.Deprecated('Use userTierDescriptor instead')
const UserTier$json = {
  '1': 'UserTier',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'tier', '3': 2, '4': 1, '5': 9, '10': 'tier'},
  ],
};

/// Descriptor for `UserTier`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List userTierDescriptor = $convert.base64Decode(
    'CghVc2VyVGllchIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQSEgoEdGllchgCIAEoCVIEdGllcg'
    '==');

@$core.Deprecated('Use tiersForResponseDescriptor instead')
const TiersForResponse$json = {
  '1': 'TiersForResponse',
  '2': [
    {
      '1': 'tiers',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.ranking.v1.UserTier',
      '10': 'tiers'
    },
  ],
};

/// Descriptor for `TiersForResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List tiersForResponseDescriptor = $convert.base64Decode(
    'ChBUaWVyc0ZvclJlc3BvbnNlEjMKBXRpZXJzGAEgAygLMh0uc2tpbGllbnQucmFua2luZy52MS'
    '5Vc2VyVGllclIFdGllcnM=');

@$core.Deprecated('Use tiersOfRequestDescriptor instead')
const TiersOfRequest$json = {
  '1': 'TiersOfRequest',
  '2': [
    {'1': 'user_ids', '3': 1, '4': 3, '5': 9, '10': 'userIds'},
  ],
};

/// Descriptor for `TiersOfRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List tiersOfRequestDescriptor = $convert.base64Decode(
    'Cg5UaWVyc09mUmVxdWVzdBIZCgh1c2VyX2lkcxgBIAMoCVIHdXNlcklkcw==');

@$core.Deprecated('Use publishedTierDescriptor instead')
const PublishedTier$json = {
  '1': 'PublishedTier',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'tier', '3': 2, '4': 1, '5': 9, '10': 'tier'},
    {'1': 'ranked', '3': 3, '4': 1, '5': 8, '10': 'ranked'},
    {
      '1': 'percentile',
      '3': 4,
      '4': 1,
      '5': 1,
      '9': 0,
      '10': 'percentile',
      '17': true
    },
  ],
  '8': [
    {'1': '_percentile'},
  ],
};

/// Descriptor for `PublishedTier`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List publishedTierDescriptor = $convert.base64Decode(
    'Cg1QdWJsaXNoZWRUaWVyEhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBISCgR0aWVyGAIgASgJUg'
    'R0aWVyEhYKBnJhbmtlZBgDIAEoCFIGcmFua2VkEiMKCnBlcmNlbnRpbGUYBCABKAFIAFIKcGVy'
    'Y2VudGlsZYgBAUINCgtfcGVyY2VudGlsZQ==');

@$core.Deprecated('Use tiersOfResponseDescriptor instead')
const TiersOfResponse$json = {
  '1': 'TiersOfResponse',
  '2': [
    {
      '1': 'tiers',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.ranking.v1.PublishedTier',
      '10': 'tiers'
    },
  ],
};

/// Descriptor for `TiersOfResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List tiersOfResponseDescriptor = $convert.base64Decode(
    'Cg9UaWVyc09mUmVzcG9uc2USOAoFdGllcnMYASADKAsyIi5za2lsaWVudC5yYW5raW5nLnYxLl'
    'B1Ymxpc2hlZFRpZXJSBXRpZXJz');

@$core.Deprecated('Use rankingFlagQueueRequestDescriptor instead')
const RankingFlagQueueRequest$json = {
  '1': 'RankingFlagQueueRequest',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `RankingFlagQueueRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List rankingFlagQueueRequestDescriptor =
    $convert.base64Decode(
        'ChdSYW5raW5nRmxhZ1F1ZXVlUmVxdWVzdBIWCgZzdGF0dXMYASABKAlSBnN0YXR1cw==');

@$core.Deprecated('Use rankingFlagDescriptor instead')
const RankingFlag$json = {
  '1': 'RankingFlag',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'kind', '3': 2, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'member_ids', '3': 3, '4': 3, '5': 9, '10': 'memberIds'},
    {'1': 'gain', '3': 4, '4': 1, '5': 1, '9': 0, '10': 'gain', '17': true},
    {
      '1': 'from_total',
      '3': 5,
      '4': 1,
      '5': 1,
      '9': 1,
      '10': 'fromTotal',
      '17': true
    },
    {
      '1': 'to_total',
      '3': 6,
      '4': 1,
      '5': 1,
      '9': 2,
      '10': 'toTotal',
      '17': true
    },
    {'1': 'endorsements', '3': 7, '4': 1, '5': 5, '10': 'endorsements'},
    {'1': 'status', '3': 8, '4': 1, '5': 9, '10': 'status'},
    {'1': 'claimed_by', '3': 9, '4': 1, '5': 9, '10': 'claimedBy'},
    {'1': 'claimed_by_me', '3': 10, '4': 1, '5': 8, '10': 'claimedByMe'},
    {'1': 'created_at', '3': 11, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'reviewed_at', '3': 12, '4': 1, '5': 9, '10': 'reviewedAt'},
  ],
  '8': [
    {'1': '_gain'},
    {'1': '_from_total'},
    {'1': '_to_total'},
  ],
};

/// Descriptor for `RankingFlag`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List rankingFlagDescriptor = $convert.base64Decode(
    'CgtSYW5raW5nRmxhZxIOCgJpZBgBIAEoCVICaWQSEgoEa2luZBgCIAEoCVIEa2luZBIdCgptZW'
    '1iZXJfaWRzGAMgAygJUgltZW1iZXJJZHMSFwoEZ2FpbhgEIAEoAUgAUgRnYWluiAEBEiIKCmZy'
    'b21fdG90YWwYBSABKAFIAVIJZnJvbVRvdGFsiAEBEh4KCHRvX3RvdGFsGAYgASgBSAJSB3RvVG'
    '90YWyIAQESIgoMZW5kb3JzZW1lbnRzGAcgASgFUgxlbmRvcnNlbWVudHMSFgoGc3RhdHVzGAgg'
    'ASgJUgZzdGF0dXMSHQoKY2xhaW1lZF9ieRgJIAEoCVIJY2xhaW1lZEJ5EiIKDWNsYWltZWRfYn'
    'lfbWUYCiABKAhSC2NsYWltZWRCeU1lEh0KCmNyZWF0ZWRfYXQYCyABKAlSCWNyZWF0ZWRBdBIf'
    'CgtyZXZpZXdlZF9hdBgMIAEoCVIKcmV2aWV3ZWRBdEIHCgVfZ2FpbkINCgtfZnJvbV90b3RhbE'
    'ILCglfdG9fdG90YWw=');

@$core.Deprecated('Use rankingFlagQueueResponseDescriptor instead')
const RankingFlagQueueResponse$json = {
  '1': 'RankingFlagQueueResponse',
  '2': [
    {
      '1': 'flags',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.ranking.v1.RankingFlag',
      '10': 'flags'
    },
  ],
};

/// Descriptor for `RankingFlagQueueResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List rankingFlagQueueResponseDescriptor =
    $convert.base64Decode(
        'ChhSYW5raW5nRmxhZ1F1ZXVlUmVzcG9uc2USNgoFZmxhZ3MYASADKAsyIC5za2lsaWVudC5yYW'
        '5raW5nLnYxLlJhbmtpbmdGbGFnUgVmbGFncw==');

@$core.Deprecated('Use rankingFlagCaseRequestDescriptor instead')
const RankingFlagCaseRequest$json = {
  '1': 'RankingFlagCaseRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `RankingFlagCaseRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List rankingFlagCaseRequestDescriptor = $convert
    .base64Decode('ChZSYW5raW5nRmxhZ0Nhc2VSZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZA==');

@$core.Deprecated('Use rankingFlagCaseResponseDescriptor instead')
const RankingFlagCaseResponse$json = {
  '1': 'RankingFlagCaseResponse',
  '2': [
    {'1': 'found', '3': 1, '4': 1, '5': 8, '10': 'found'},
    {'1': 'case_json', '3': 2, '4': 1, '5': 9, '10': 'caseJson'},
  ],
};

/// Descriptor for `RankingFlagCaseResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List rankingFlagCaseResponseDescriptor =
    $convert.base64Decode(
        'ChdSYW5raW5nRmxhZ0Nhc2VSZXNwb25zZRIUCgVmb3VuZBgBIAEoCFIFZm91bmQSGwoJY2FzZV'
        '9qc29uGAIgASgJUghjYXNlSnNvbg==');

@$core.Deprecated('Use claimRankingFlagRequestDescriptor instead')
const ClaimRankingFlagRequest$json = {
  '1': 'ClaimRankingFlagRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'claim', '3': 2, '4': 1, '5': 8, '10': 'claim'},
  ],
};

/// Descriptor for `ClaimRankingFlagRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List claimRankingFlagRequestDescriptor =
    $convert.base64Decode(
        'ChdDbGFpbVJhbmtpbmdGbGFnUmVxdWVzdBIOCgJpZBgBIAEoCVICaWQSFAoFY2xhaW0YAiABKA'
        'hSBWNsYWlt');

@$core.Deprecated('Use claimRankingFlagResponseDescriptor instead')
const ClaimRankingFlagResponse$json = {
  '1': 'ClaimRankingFlagResponse',
};

/// Descriptor for `ClaimRankingFlagResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List claimRankingFlagResponseDescriptor =
    $convert.base64Decode('ChhDbGFpbVJhbmtpbmdGbGFnUmVzcG9uc2U=');

@$core.Deprecated('Use reviewRankingFlagRequestDescriptor instead')
const ReviewRankingFlagRequest$json = {
  '1': 'ReviewRankingFlagRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'uphold', '3': 2, '4': 1, '5': 8, '10': 'uphold'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `ReviewRankingFlagRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reviewRankingFlagRequestDescriptor =
    $convert.base64Decode(
        'ChhSZXZpZXdSYW5raW5nRmxhZ1JlcXVlc3QSDgoCaWQYASABKAlSAmlkEhYKBnVwaG9sZBgCIA'
        'EoCFIGdXBob2xkEhYKBnJlYXNvbhgDIAEoCVIGcmVhc29u');

@$core.Deprecated('Use reviewRankingFlagResponseDescriptor instead')
const ReviewRankingFlagResponse$json = {
  '1': 'ReviewRankingFlagResponse',
};

/// Descriptor for `ReviewRankingFlagResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reviewRankingFlagResponseDescriptor =
    $convert.base64Decode('ChlSZXZpZXdSYW5raW5nRmxhZ1Jlc3BvbnNl');

@$core.Deprecated('Use examPeriodDescriptor instead')
const ExamPeriod$json = {
  '1': 'ExamPeriod',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'university_id', '3': 2, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'starts_on', '3': 3, '4': 1, '5': 9, '10': 'startsOn'},
    {'1': 'ends_on', '3': 4, '4': 1, '5': 9, '10': 'endsOn'},
    {'1': 'reason', '3': 5, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'created_by', '3': 6, '4': 1, '5': 9, '10': 'createdBy'},
    {'1': 'created_at', '3': 7, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `ExamPeriod`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List examPeriodDescriptor = $convert.base64Decode(
    'CgpFeGFtUGVyaW9kEg4KAmlkGAEgASgJUgJpZBIjCg11bml2ZXJzaXR5X2lkGAIgASgJUgx1bm'
    'l2ZXJzaXR5SWQSGwoJc3RhcnRzX29uGAMgASgJUghzdGFydHNPbhIXCgdlbmRzX29uGAQgASgJ'
    'UgZlbmRzT24SFgoGcmVhc29uGAUgASgJUgZyZWFzb24SHQoKY3JlYXRlZF9ieRgGIAEoCVIJY3'
    'JlYXRlZEJ5Eh0KCmNyZWF0ZWRfYXQYByABKAlSCWNyZWF0ZWRBdA==');

@$core.Deprecated('Use examPeriodListRequestDescriptor instead')
const ExamPeriodListRequest$json = {
  '1': 'ExamPeriodListRequest',
};

/// Descriptor for `ExamPeriodListRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List examPeriodListRequestDescriptor =
    $convert.base64Decode('ChVFeGFtUGVyaW9kTGlzdFJlcXVlc3Q=');

@$core.Deprecated('Use examPeriodListResponseDescriptor instead')
const ExamPeriodListResponse$json = {
  '1': 'ExamPeriodListResponse',
  '2': [
    {
      '1': 'periods',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.ranking.v1.ExamPeriod',
      '10': 'periods'
    },
  ],
};

/// Descriptor for `ExamPeriodListResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List examPeriodListResponseDescriptor =
    $convert.base64Decode(
        'ChZFeGFtUGVyaW9kTGlzdFJlc3BvbnNlEjkKB3BlcmlvZHMYASADKAsyHy5za2lsaWVudC5yYW'
        '5raW5nLnYxLkV4YW1QZXJpb2RSB3BlcmlvZHM=');

@$core.Deprecated('Use addExamPeriodRequestDescriptor instead')
const AddExamPeriodRequest$json = {
  '1': 'AddExamPeriodRequest',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'starts_on', '3': 2, '4': 1, '5': 9, '10': 'startsOn'},
    {'1': 'ends_on', '3': 3, '4': 1, '5': 9, '10': 'endsOn'},
    {'1': 'reason', '3': 4, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `AddExamPeriodRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addExamPeriodRequestDescriptor = $convert.base64Decode(
    'ChRBZGRFeGFtUGVyaW9kUmVxdWVzdBIjCg11bml2ZXJzaXR5X2lkGAEgASgJUgx1bml2ZXJzaX'
    'R5SWQSGwoJc3RhcnRzX29uGAIgASgJUghzdGFydHNPbhIXCgdlbmRzX29uGAMgASgJUgZlbmRz'
    'T24SFgoGcmVhc29uGAQgASgJUgZyZWFzb24=');

@$core.Deprecated('Use addExamPeriodResponseDescriptor instead')
const AddExamPeriodResponse$json = {
  '1': 'AddExamPeriodResponse',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `AddExamPeriodResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addExamPeriodResponseDescriptor = $convert
    .base64Decode('ChVBZGRFeGFtUGVyaW9kUmVzcG9uc2USDgoCaWQYASABKAlSAmlk');

@$core.Deprecated('Use removeExamPeriodRequestDescriptor instead')
const RemoveExamPeriodRequest$json = {
  '1': 'RemoveExamPeriodRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `RemoveExamPeriodRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeExamPeriodRequestDescriptor =
    $convert.base64Decode(
        'ChdSZW1vdmVFeGFtUGVyaW9kUmVxdWVzdBIOCgJpZBgBIAEoCVICaWQSFgoGcmVhc29uGAIgAS'
        'gJUgZyZWFzb24=');

@$core.Deprecated('Use removeExamPeriodResponseDescriptor instead')
const RemoveExamPeriodResponse$json = {
  '1': 'RemoveExamPeriodResponse',
};

/// Descriptor for `RemoveExamPeriodResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeExamPeriodResponseDescriptor =
    $convert.base64Decode('ChhSZW1vdmVFeGFtUGVyaW9kUmVzcG9uc2U=');

@$core.Deprecated('Use uniExamPeriodsRequestDescriptor instead')
const UniExamPeriodsRequest$json = {
  '1': 'UniExamPeriodsRequest',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
  ],
};

/// Descriptor for `UniExamPeriodsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List uniExamPeriodsRequestDescriptor = $convert.base64Decode(
    'ChVVbmlFeGFtUGVyaW9kc1JlcXVlc3QSIwoNdW5pdmVyc2l0eV9pZBgBIAEoCVIMdW5pdmVyc2'
    'l0eUlk');

@$core.Deprecated('Use uniExamPeriodsResponseDescriptor instead')
const UniExamPeriodsResponse$json = {
  '1': 'UniExamPeriodsResponse',
  '2': [
    {
      '1': 'periods',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.ranking.v1.ExamPeriod',
      '10': 'periods'
    },
  ],
};

/// Descriptor for `UniExamPeriodsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List uniExamPeriodsResponseDescriptor =
    $convert.base64Decode(
        'ChZVbmlFeGFtUGVyaW9kc1Jlc3BvbnNlEjkKB3BlcmlvZHMYASADKAsyHy5za2lsaWVudC5yYW'
        '5raW5nLnYxLkV4YW1QZXJpb2RSB3BlcmlvZHM=');

@$core.Deprecated('Use uniAddExamPeriodRequestDescriptor instead')
const UniAddExamPeriodRequest$json = {
  '1': 'UniAddExamPeriodRequest',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'actor_id', '3': 2, '4': 1, '5': 9, '10': 'actorId'},
    {'1': 'starts_on', '3': 3, '4': 1, '5': 9, '10': 'startsOn'},
    {'1': 'ends_on', '3': 4, '4': 1, '5': 9, '10': 'endsOn'},
    {'1': 'reason', '3': 5, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `UniAddExamPeriodRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List uniAddExamPeriodRequestDescriptor = $convert.base64Decode(
    'ChdVbmlBZGRFeGFtUGVyaW9kUmVxdWVzdBIjCg11bml2ZXJzaXR5X2lkGAEgASgJUgx1bml2ZX'
    'JzaXR5SWQSGQoIYWN0b3JfaWQYAiABKAlSB2FjdG9ySWQSGwoJc3RhcnRzX29uGAMgASgJUghz'
    'dGFydHNPbhIXCgdlbmRzX29uGAQgASgJUgZlbmRzT24SFgoGcmVhc29uGAUgASgJUgZyZWFzb2'
    '4=');

@$core.Deprecated('Use uniAddExamPeriodResponseDescriptor instead')
const UniAddExamPeriodResponse$json = {
  '1': 'UniAddExamPeriodResponse',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `UniAddExamPeriodResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List uniAddExamPeriodResponseDescriptor = $convert
    .base64Decode('ChhVbmlBZGRFeGFtUGVyaW9kUmVzcG9uc2USDgoCaWQYASABKAlSAmlk');

@$core.Deprecated('Use uniRemoveExamPeriodRequestDescriptor instead')
const UniRemoveExamPeriodRequest$json = {
  '1': 'UniRemoveExamPeriodRequest',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'id', '3': 2, '4': 1, '5': 9, '10': 'id'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `UniRemoveExamPeriodRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List uniRemoveExamPeriodRequestDescriptor =
    $convert.base64Decode(
        'ChpVbmlSZW1vdmVFeGFtUGVyaW9kUmVxdWVzdBIjCg11bml2ZXJzaXR5X2lkGAEgASgJUgx1bm'
        'l2ZXJzaXR5SWQSDgoCaWQYAiABKAlSAmlkEhYKBnJlYXNvbhgDIAEoCVIGcmVhc29u');

@$core.Deprecated('Use uniRemoveExamPeriodResponseDescriptor instead')
const UniRemoveExamPeriodResponse$json = {
  '1': 'UniRemoveExamPeriodResponse',
  '2': [
    {'1': 'starts_on', '3': 1, '4': 1, '5': 9, '10': 'startsOn'},
    {'1': 'ends_on', '3': 2, '4': 1, '5': 9, '10': 'endsOn'},
  ],
};

/// Descriptor for `UniRemoveExamPeriodResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List uniRemoveExamPeriodResponseDescriptor =
    $convert.base64Decode(
        'ChtVbmlSZW1vdmVFeGFtUGVyaW9kUmVzcG9uc2USGwoJc3RhcnRzX29uGAEgASgJUghzdGFydH'
        'NPbhIXCgdlbmRzX29uGAIgASgJUgZlbmRzT24=');

@$core.Deprecated('Use scoredStudentsRequestDescriptor instead')
const ScoredStudentsRequest$json = {
  '1': 'ScoredStudentsRequest',
  '2': [
    {'1': 'after_user_id', '3': 1, '4': 1, '5': 9, '10': 'afterUserId'},
    {'1': 'limit', '3': 2, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `ScoredStudentsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List scoredStudentsRequestDescriptor = $convert.base64Decode(
    'ChVTY29yZWRTdHVkZW50c1JlcXVlc3QSIgoNYWZ0ZXJfdXNlcl9pZBgBIAEoCVILYWZ0ZXJVc2'
    'VySWQSFAoFbGltaXQYAiABKAVSBWxpbWl0');

@$core.Deprecated('Use scoredStudentsResponseDescriptor instead')
const ScoredStudentsResponse$json = {
  '1': 'ScoredStudentsResponse',
  '2': [
    {'1': 'user_ids', '3': 1, '4': 3, '5': 9, '10': 'userIds'},
  ],
};

/// Descriptor for `ScoredStudentsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List scoredStudentsResponseDescriptor =
    $convert.base64Decode(
        'ChZTY29yZWRTdHVkZW50c1Jlc3BvbnNlEhkKCHVzZXJfaWRzGAEgAygJUgd1c2VySWRz');

const $core.Map<$core.String, $core.dynamic> RankingServiceBase$json = {
  '1': 'RankingService',
  '2': [
    {
      '1': 'Leaderboard',
      '2': '.skilient.ranking.v1.LeaderboardRequest',
      '3': '.skilient.ranking.v1.LeaderboardResponse'
    },
    {
      '1': 'LeaderboardMe',
      '2': '.skilient.ranking.v1.LeaderboardMeRequest',
      '3': '.skilient.ranking.v1.LeaderboardMeResponse'
    },
    {
      '1': 'LeaderboardFilters',
      '2': '.skilient.ranking.v1.LeaderboardFiltersRequest',
      '3': '.skilient.ranking.v1.LeaderboardFiltersResponse',
      '4': {'34': 1},
    },
    {
      '1': 'MyScore',
      '2': '.skilient.ranking.v1.MyScoreRequest',
      '3': '.skilient.ranking.v1.MyScoreResponse'
    },
    {
      '1': 'TiersFor',
      '2': '.skilient.ranking.v1.TiersForRequest',
      '3': '.skilient.ranking.v1.TiersForResponse'
    },
    {
      '1': 'TiersOf',
      '2': '.skilient.ranking.v1.TiersOfRequest',
      '3': '.skilient.ranking.v1.TiersOfResponse',
      '4': {'34': 1},
    },
    {
      '1': 'RankingFlagQueue',
      '2': '.skilient.ranking.v1.RankingFlagQueueRequest',
      '3': '.skilient.ranking.v1.RankingFlagQueueResponse',
      '4': {'34': 1},
    },
    {
      '1': 'RankingFlagCase',
      '2': '.skilient.ranking.v1.RankingFlagCaseRequest',
      '3': '.skilient.ranking.v1.RankingFlagCaseResponse'
    },
    {
      '1': 'ClaimRankingFlag',
      '2': '.skilient.ranking.v1.ClaimRankingFlagRequest',
      '3': '.skilient.ranking.v1.ClaimRankingFlagResponse'
    },
    {
      '1': 'ReviewRankingFlag',
      '2': '.skilient.ranking.v1.ReviewRankingFlagRequest',
      '3': '.skilient.ranking.v1.ReviewRankingFlagResponse'
    },
    {
      '1': 'ExamPeriodList',
      '2': '.skilient.ranking.v1.ExamPeriodListRequest',
      '3': '.skilient.ranking.v1.ExamPeriodListResponse',
      '4': {'34': 1},
    },
    {
      '1': 'AddExamPeriod',
      '2': '.skilient.ranking.v1.AddExamPeriodRequest',
      '3': '.skilient.ranking.v1.AddExamPeriodResponse'
    },
    {
      '1': 'RemoveExamPeriod',
      '2': '.skilient.ranking.v1.RemoveExamPeriodRequest',
      '3': '.skilient.ranking.v1.RemoveExamPeriodResponse'
    },
    {
      '1': 'UniExamPeriods',
      '2': '.skilient.ranking.v1.UniExamPeriodsRequest',
      '3': '.skilient.ranking.v1.UniExamPeriodsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'UniAddExamPeriod',
      '2': '.skilient.ranking.v1.UniAddExamPeriodRequest',
      '3': '.skilient.ranking.v1.UniAddExamPeriodResponse'
    },
    {
      '1': 'UniRemoveExamPeriod',
      '2': '.skilient.ranking.v1.UniRemoveExamPeriodRequest',
      '3': '.skilient.ranking.v1.UniRemoveExamPeriodResponse'
    },
    {
      '1': 'ScoredStudents',
      '2': '.skilient.ranking.v1.ScoredStudentsRequest',
      '3': '.skilient.ranking.v1.ScoredStudentsResponse',
      '4': {'34': 1},
    },
  ],
};

@$core.Deprecated('Use rankingServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    RankingServiceBase$messageJson = {
  '.skilient.ranking.v1.LeaderboardRequest': LeaderboardRequest$json,
  '.skilient.ranking.v1.LeaderboardResponse': LeaderboardResponse$json,
  '.skilient.ranking.v1.BoardRow': BoardRow$json,
  '.skilient.ranking.v1.LeaderboardMeRequest': LeaderboardMeRequest$json,
  '.skilient.ranking.v1.LeaderboardMeResponse': LeaderboardMeResponse$json,
  '.skilient.ranking.v1.LeaderboardFiltersRequest':
      LeaderboardFiltersRequest$json,
  '.skilient.ranking.v1.LeaderboardFiltersResponse':
      LeaderboardFiltersResponse$json,
  '.skilient.ranking.v1.MyScoreRequest': MyScoreRequest$json,
  '.skilient.ranking.v1.MyScoreResponse': MyScoreResponse$json,
  '.skilient.ranking.v1.TiersForRequest': TiersForRequest$json,
  '.skilient.ranking.v1.TiersForResponse': TiersForResponse$json,
  '.skilient.ranking.v1.UserTier': UserTier$json,
  '.skilient.ranking.v1.TiersOfRequest': TiersOfRequest$json,
  '.skilient.ranking.v1.TiersOfResponse': TiersOfResponse$json,
  '.skilient.ranking.v1.PublishedTier': PublishedTier$json,
  '.skilient.ranking.v1.RankingFlagQueueRequest': RankingFlagQueueRequest$json,
  '.skilient.ranking.v1.RankingFlagQueueResponse':
      RankingFlagQueueResponse$json,
  '.skilient.ranking.v1.RankingFlag': RankingFlag$json,
  '.skilient.ranking.v1.RankingFlagCaseRequest': RankingFlagCaseRequest$json,
  '.skilient.ranking.v1.RankingFlagCaseResponse': RankingFlagCaseResponse$json,
  '.skilient.ranking.v1.ClaimRankingFlagRequest': ClaimRankingFlagRequest$json,
  '.skilient.ranking.v1.ClaimRankingFlagResponse':
      ClaimRankingFlagResponse$json,
  '.skilient.ranking.v1.ReviewRankingFlagRequest':
      ReviewRankingFlagRequest$json,
  '.skilient.ranking.v1.ReviewRankingFlagResponse':
      ReviewRankingFlagResponse$json,
  '.skilient.ranking.v1.ExamPeriodListRequest': ExamPeriodListRequest$json,
  '.skilient.ranking.v1.ExamPeriodListResponse': ExamPeriodListResponse$json,
  '.skilient.ranking.v1.ExamPeriod': ExamPeriod$json,
  '.skilient.ranking.v1.AddExamPeriodRequest': AddExamPeriodRequest$json,
  '.skilient.ranking.v1.AddExamPeriodResponse': AddExamPeriodResponse$json,
  '.skilient.ranking.v1.RemoveExamPeriodRequest': RemoveExamPeriodRequest$json,
  '.skilient.ranking.v1.RemoveExamPeriodResponse':
      RemoveExamPeriodResponse$json,
  '.skilient.ranking.v1.UniExamPeriodsRequest': UniExamPeriodsRequest$json,
  '.skilient.ranking.v1.UniExamPeriodsResponse': UniExamPeriodsResponse$json,
  '.skilient.ranking.v1.UniAddExamPeriodRequest': UniAddExamPeriodRequest$json,
  '.skilient.ranking.v1.UniAddExamPeriodResponse':
      UniAddExamPeriodResponse$json,
  '.skilient.ranking.v1.UniRemoveExamPeriodRequest':
      UniRemoveExamPeriodRequest$json,
  '.skilient.ranking.v1.UniRemoveExamPeriodResponse':
      UniRemoveExamPeriodResponse$json,
  '.skilient.ranking.v1.ScoredStudentsRequest': ScoredStudentsRequest$json,
  '.skilient.ranking.v1.ScoredStudentsResponse': ScoredStudentsResponse$json,
};

/// Descriptor for `RankingService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List rankingServiceDescriptor = $convert.base64Decode(
    'Cg5SYW5raW5nU2VydmljZRJgCgtMZWFkZXJib2FyZBInLnNraWxpZW50LnJhbmtpbmcudjEuTG'
    'VhZGVyYm9hcmRSZXF1ZXN0Giguc2tpbGllbnQucmFua2luZy52MS5MZWFkZXJib2FyZFJlc3Bv'
    'bnNlEmYKDUxlYWRlcmJvYXJkTWUSKS5za2lsaWVudC5yYW5raW5nLnYxLkxlYWRlcmJvYXJkTW'
    'VSZXF1ZXN0Giouc2tpbGllbnQucmFua2luZy52MS5MZWFkZXJib2FyZE1lUmVzcG9uc2USegoS'
    'TGVhZGVyYm9hcmRGaWx0ZXJzEi4uc2tpbGllbnQucmFua2luZy52MS5MZWFkZXJib2FyZEZpbH'
    'RlcnNSZXF1ZXN0Gi8uc2tpbGllbnQucmFua2luZy52MS5MZWFkZXJib2FyZEZpbHRlcnNSZXNw'
    'b25zZSIDkAIBElQKB015U2NvcmUSIy5za2lsaWVudC5yYW5raW5nLnYxLk15U2NvcmVSZXF1ZX'
    'N0GiQuc2tpbGllbnQucmFua2luZy52MS5NeVNjb3JlUmVzcG9uc2USVwoIVGllcnNGb3ISJC5z'
    'a2lsaWVudC5yYW5raW5nLnYxLlRpZXJzRm9yUmVxdWVzdBolLnNraWxpZW50LnJhbmtpbmcudj'
    'EuVGllcnNGb3JSZXNwb25zZRJZCgdUaWVyc09mEiMuc2tpbGllbnQucmFua2luZy52MS5UaWVy'
    'c09mUmVxdWVzdBokLnNraWxpZW50LnJhbmtpbmcudjEuVGllcnNPZlJlc3BvbnNlIgOQAgESdA'
    'oQUmFua2luZ0ZsYWdRdWV1ZRIsLnNraWxpZW50LnJhbmtpbmcudjEuUmFua2luZ0ZsYWdRdWV1'
    'ZVJlcXVlc3QaLS5za2lsaWVudC5yYW5raW5nLnYxLlJhbmtpbmdGbGFnUXVldWVSZXNwb25zZS'
    'IDkAIBEmwKD1JhbmtpbmdGbGFnQ2FzZRIrLnNraWxpZW50LnJhbmtpbmcudjEuUmFua2luZ0Zs'
    'YWdDYXNlUmVxdWVzdBosLnNraWxpZW50LnJhbmtpbmcudjEuUmFua2luZ0ZsYWdDYXNlUmVzcG'
    '9uc2USbwoQQ2xhaW1SYW5raW5nRmxhZxIsLnNraWxpZW50LnJhbmtpbmcudjEuQ2xhaW1SYW5r'
    'aW5nRmxhZ1JlcXVlc3QaLS5za2lsaWVudC5yYW5raW5nLnYxLkNsYWltUmFua2luZ0ZsYWdSZX'
    'Nwb25zZRJyChFSZXZpZXdSYW5raW5nRmxhZxItLnNraWxpZW50LnJhbmtpbmcudjEuUmV2aWV3'
    'UmFua2luZ0ZsYWdSZXF1ZXN0Gi4uc2tpbGllbnQucmFua2luZy52MS5SZXZpZXdSYW5raW5nRm'
    'xhZ1Jlc3BvbnNlEm4KDkV4YW1QZXJpb2RMaXN0Eiouc2tpbGllbnQucmFua2luZy52MS5FeGFt'
    'UGVyaW9kTGlzdFJlcXVlc3QaKy5za2lsaWVudC5yYW5raW5nLnYxLkV4YW1QZXJpb2RMaXN0Um'
    'VzcG9uc2UiA5ACARJmCg1BZGRFeGFtUGVyaW9kEikuc2tpbGllbnQucmFua2luZy52MS5BZGRF'
    'eGFtUGVyaW9kUmVxdWVzdBoqLnNraWxpZW50LnJhbmtpbmcudjEuQWRkRXhhbVBlcmlvZFJlc3'
    'BvbnNlEm8KEFJlbW92ZUV4YW1QZXJpb2QSLC5za2lsaWVudC5yYW5raW5nLnYxLlJlbW92ZUV4'
    'YW1QZXJpb2RSZXF1ZXN0Gi0uc2tpbGllbnQucmFua2luZy52MS5SZW1vdmVFeGFtUGVyaW9kUm'
    'VzcG9uc2USbgoOVW5pRXhhbVBlcmlvZHMSKi5za2lsaWVudC5yYW5raW5nLnYxLlVuaUV4YW1Q'
    'ZXJpb2RzUmVxdWVzdBorLnNraWxpZW50LnJhbmtpbmcudjEuVW5pRXhhbVBlcmlvZHNSZXNwb2'
    '5zZSIDkAIBEm8KEFVuaUFkZEV4YW1QZXJpb2QSLC5za2lsaWVudC5yYW5raW5nLnYxLlVuaUFk'
    'ZEV4YW1QZXJpb2RSZXF1ZXN0Gi0uc2tpbGllbnQucmFua2luZy52MS5VbmlBZGRFeGFtUGVyaW'
    '9kUmVzcG9uc2USeAoTVW5pUmVtb3ZlRXhhbVBlcmlvZBIvLnNraWxpZW50LnJhbmtpbmcudjEu'
    'VW5pUmVtb3ZlRXhhbVBlcmlvZFJlcXVlc3QaMC5za2lsaWVudC5yYW5raW5nLnYxLlVuaVJlbW'
    '92ZUV4YW1QZXJpb2RSZXNwb25zZRJuCg5TY29yZWRTdHVkZW50cxIqLnNraWxpZW50LnJhbmtp'
    'bmcudjEuU2NvcmVkU3R1ZGVudHNSZXF1ZXN0Gisuc2tpbGllbnQucmFua2luZy52MS5TY29yZW'
    'RTdHVkZW50c1Jlc3BvbnNlIgOQAgE=');
