// This is a generated file - do not edit.
//
// Generated from skilient/content/v1/content.proto.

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

@$core.Deprecated('Use mediaDescriptor instead')
const Media$json = {
  '1': 'Media',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'width', '3': 2, '4': 1, '5': 5, '10': 'width'},
    {'1': 'height', '3': 3, '4': 1, '5': 5, '10': 'height'},
  ],
};

/// Descriptor for `Media`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List mediaDescriptor = $convert.base64Decode(
    'CgVNZWRpYRISCgRwYXRoGAEgASgJUgRwYXRoEhQKBXdpZHRoGAIgASgFUgV3aWR0aBIWCgZoZW'
    'lnaHQYAyABKAVSBmhlaWdodA==');

@$core.Deprecated('Use eventDetailsDescriptor instead')
const EventDetails$json = {
  '1': 'EventDetails',
  '2': [
    {'1': 'starts_at', '3': 1, '4': 1, '5': 9, '10': 'startsAt'},
    {'1': 'place', '3': 2, '4': 1, '5': 9, '10': 'place'},
    {'1': 'url', '3': 3, '4': 1, '5': 9, '10': 'url'},
  ],
};

/// Descriptor for `EventDetails`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventDetailsDescriptor = $convert.base64Decode(
    'CgxFdmVudERldGFpbHMSGwoJc3RhcnRzX2F0GAEgASgJUghzdGFydHNBdBIUCgVwbGFjZRgCIA'
    'EoCVIFcGxhY2USEAoDdXJsGAMgASgJUgN1cmw=');

@$core.Deprecated('Use pollDetailsDescriptor instead')
const PollDetails$json = {
  '1': 'PollDetails',
  '2': [
    {'1': 'options', '3': 1, '4': 3, '5': 9, '10': 'options'},
    {'1': 'days', '3': 2, '4': 1, '5': 5, '10': 'days'},
  ],
};

/// Descriptor for `PollDetails`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pollDetailsDescriptor = $convert.base64Decode(
    'CgtQb2xsRGV0YWlscxIYCgdvcHRpb25zGAEgAygJUgdvcHRpb25zEhIKBGRheXMYAiABKAVSBG'
    'RheXM=');

@$core.Deprecated('Use createPostRequestDescriptor instead')
const CreatePostRequest$json = {
  '1': 'CreatePostRequest',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 9, '10': 'type'},
    {'1': 'audience', '3': 2, '4': 1, '5': 9, '10': 'audience'},
    {'1': 'body', '3': 3, '4': 1, '5': 9, '10': 'body'},
    {
      '1': 'media',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.skilient.content.v1.Media',
      '10': 'media'
    },
    {'1': 'venture_id', '3': 5, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'society_id', '3': 6, '4': 1, '5': 9, '10': 'societyId'},
    {
      '1': 'event',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.skilient.content.v1.EventDetails',
      '10': 'event'
    },
    {
      '1': 'poll',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.skilient.content.v1.PollDetails',
      '10': 'poll'
    },
    {'1': 'pin_days', '3': 9, '4': 1, '5': 5, '10': 'pinDays'},
  ],
};

/// Descriptor for `CreatePostRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createPostRequestDescriptor = $convert.base64Decode(
    'ChFDcmVhdGVQb3N0UmVxdWVzdBISCgR0eXBlGAEgASgJUgR0eXBlEhoKCGF1ZGllbmNlGAIgAS'
    'gJUghhdWRpZW5jZRISCgRib2R5GAMgASgJUgRib2R5EjAKBW1lZGlhGAQgAygLMhouc2tpbGll'
    'bnQuY29udGVudC52MS5NZWRpYVIFbWVkaWESHQoKdmVudHVyZV9pZBgFIAEoCVIJdmVudHVyZU'
    'lkEh0KCnNvY2lldHlfaWQYBiABKAlSCXNvY2lldHlJZBI3CgVldmVudBgHIAEoCzIhLnNraWxp'
    'ZW50LmNvbnRlbnQudjEuRXZlbnREZXRhaWxzUgVldmVudBI0CgRwb2xsGAggASgLMiAuc2tpbG'
    'llbnQuY29udGVudC52MS5Qb2xsRGV0YWlsc1IEcG9sbBIZCghwaW5fZGF5cxgJIAEoBVIHcGlu'
    'RGF5cw==');

@$core.Deprecated('Use createPostResponseDescriptor instead')
const CreatePostResponse$json = {
  '1': 'CreatePostResponse',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
  ],
};

/// Descriptor for `CreatePostResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createPostResponseDescriptor =
    $convert.base64Decode(
        'ChJDcmVhdGVQb3N0UmVzcG9uc2USFwoHcG9zdF9pZBgBIAEoCVIGcG9zdElk');

@$core.Deprecated('Use editPostRequestDescriptor instead')
const EditPostRequest$json = {
  '1': 'EditPostRequest',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
    {'1': 'body', '3': 2, '4': 1, '5': 9, '10': 'body'},
  ],
};

/// Descriptor for `EditPostRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List editPostRequestDescriptor = $convert.base64Decode(
    'Cg9FZGl0UG9zdFJlcXVlc3QSFwoHcG9zdF9pZBgBIAEoCVIGcG9zdElkEhIKBGJvZHkYAiABKA'
    'lSBGJvZHk=');

@$core.Deprecated('Use editPostResponseDescriptor instead')
const EditPostResponse$json = {
  '1': 'EditPostResponse',
};

/// Descriptor for `EditPostResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List editPostResponseDescriptor =
    $convert.base64Decode('ChBFZGl0UG9zdFJlc3BvbnNl');

@$core.Deprecated('Use deletePostRequestDescriptor instead')
const DeletePostRequest$json = {
  '1': 'DeletePostRequest',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
  ],
};

/// Descriptor for `DeletePostRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deletePostRequestDescriptor = $convert.base64Decode(
    'ChFEZWxldGVQb3N0UmVxdWVzdBIXCgdwb3N0X2lkGAEgASgJUgZwb3N0SWQ=');

@$core.Deprecated('Use deletePostResponseDescriptor instead')
const DeletePostResponse$json = {
  '1': 'DeletePostResponse',
  '2': [
    {'1': 'media_paths', '3': 1, '4': 3, '5': 9, '10': 'mediaPaths'},
  ],
};

/// Descriptor for `DeletePostResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deletePostResponseDescriptor = $convert.base64Decode(
    'ChJEZWxldGVQb3N0UmVzcG9uc2USHwoLbWVkaWFfcGF0aHMYASADKAlSCm1lZGlhUGF0aHM=');

@$core.Deprecated('Use votePollRequestDescriptor instead')
const VotePollRequest$json = {
  '1': 'VotePollRequest',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
    {'1': 'position', '3': 2, '4': 1, '5': 5, '10': 'position'},
  ],
};

/// Descriptor for `VotePollRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List votePollRequestDescriptor = $convert.base64Decode(
    'Cg9Wb3RlUG9sbFJlcXVlc3QSFwoHcG9zdF9pZBgBIAEoCVIGcG9zdElkEhoKCHBvc2l0aW9uGA'
    'IgASgFUghwb3NpdGlvbg==');

@$core.Deprecated('Use votePollResponseDescriptor instead')
const VotePollResponse$json = {
  '1': 'VotePollResponse',
};

/// Descriptor for `VotePollResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List votePollResponseDescriptor =
    $convert.base64Decode('ChBWb3RlUG9sbFJlc3BvbnNl');

@$core.Deprecated('Use rsvpEventRequestDescriptor instead')
const RsvpEventRequest$json = {
  '1': 'RsvpEventRequest',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
    {'1': 'status', '3': 2, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `RsvpEventRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List rsvpEventRequestDescriptor = $convert.base64Decode(
    'ChBSc3ZwRXZlbnRSZXF1ZXN0EhcKB3Bvc3RfaWQYASABKAlSBnBvc3RJZBIWCgZzdGF0dXMYAi'
    'ABKAlSBnN0YXR1cw==');

@$core.Deprecated('Use rsvpEventResponseDescriptor instead')
const RsvpEventResponse$json = {
  '1': 'RsvpEventResponse',
};

/// Descriptor for `RsvpEventResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List rsvpEventResponseDescriptor =
    $convert.base64Decode('ChFSc3ZwRXZlbnRSZXNwb25zZQ==');

@$core.Deprecated('Use postCardsRequestDescriptor instead')
const PostCardsRequest$json = {
  '1': 'PostCardsRequest',
  '2': [
    {'1': 'post_ids', '3': 1, '4': 3, '5': 9, '10': 'postIds'},
  ],
};

/// Descriptor for `PostCardsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List postCardsRequestDescriptor = $convert.base64Decode(
    'ChBQb3N0Q2FyZHNSZXF1ZXN0EhkKCHBvc3RfaWRzGAEgAygJUgdwb3N0SWRz');

@$core.Deprecated('Use postCardDescriptor instead')
const PostCard$json = {
  '1': 'PostCard',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
    {'1': 'audience', '3': 3, '4': 1, '5': 9, '10': 'audience'},
    {'1': 'body', '3': 4, '4': 1, '5': 9, '10': 'body'},
    {'1': 'created_at', '3': 5, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'edited_at', '3': 6, '4': 1, '5': 9, '10': 'editedAt'},
    {'1': 'pinned_until', '3': 7, '4': 1, '5': 9, '10': 'pinnedUntil'},
    {'1': 'stage', '3': 8, '4': 1, '5': 9, '10': 'stage'},
    {'1': 'author_id', '3': 9, '4': 1, '5': 9, '10': 'authorId'},
    {'1': 'author_username', '3': 10, '4': 1, '5': 9, '10': 'authorUsername'},
    {'1': 'author_name', '3': 11, '4': 1, '5': 9, '10': 'authorName'},
    {
      '1': 'author_avatar_path',
      '3': 12,
      '4': 1,
      '5': 9,
      '10': 'authorAvatarPath'
    },
    {'1': 'is_mine', '3': 13, '4': 1, '5': 8, '10': 'isMine'},
    {'1': 'can_edit', '3': 14, '4': 1, '5': 8, '10': 'canEdit'},
    {
      '1': 'media',
      '3': 15,
      '4': 3,
      '5': 11,
      '6': '.skilient.content.v1.Media',
      '10': 'media'
    },
    {
      '1': 'event',
      '3': 16,
      '4': 1,
      '5': 11,
      '6': '.skilient.content.v1.PostCard.Event',
      '10': 'event'
    },
    {
      '1': 'poll',
      '3': 17,
      '4': 1,
      '5': 11,
      '6': '.skilient.content.v1.PostCard.Poll',
      '10': 'poll'
    },
    {'1': 'venture_id', '3': 18, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'venture_json', '3': 19, '4': 1, '5': 9, '10': 'ventureJson'},
    {'1': 'comment_count', '3': 20, '4': 1, '5': 5, '10': 'commentCount'},
    {
      '1': 'link',
      '3': 21,
      '4': 1,
      '5': 11,
      '6': '.skilient.content.v1.PostCard.Link',
      '10': 'link'
    },
    {'1': 'author_muted', '3': 22, '4': 1, '5': 8, '10': 'authorMuted'},
    {'1': 'society_id', '3': 23, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'society_json', '3': 24, '4': 1, '5': 9, '10': 'societyJson'},
  ],
  '3': [
    PostCard_Event$json,
    PostCard_PollOption$json,
    PostCard_Poll$json,
    PostCard_Link$json
  ],
};

@$core.Deprecated('Use postCardDescriptor instead')
const PostCard_Event$json = {
  '1': 'Event',
  '2': [
    {'1': 'starts_at', '3': 1, '4': 1, '5': 9, '10': 'startsAt'},
    {'1': 'place', '3': 2, '4': 1, '5': 9, '10': 'place'},
    {'1': 'url', '3': 3, '4': 1, '5': 9, '10': 'url'},
    {'1': 'going', '3': 4, '4': 1, '5': 5, '10': 'going'},
    {'1': 'interested', '3': 5, '4': 1, '5': 5, '10': 'interested'},
    {'1': 'mine', '3': 6, '4': 1, '5': 9, '10': 'mine'},
  ],
};

@$core.Deprecated('Use postCardDescriptor instead')
const PostCard_PollOption$json = {
  '1': 'PollOption',
  '2': [
    {'1': 'position', '3': 1, '4': 1, '5': 5, '10': 'position'},
    {'1': 'label', '3': 2, '4': 1, '5': 9, '10': 'label'},
    {'1': 'votes', '3': 3, '4': 1, '5': 5, '10': 'votes'},
  ],
};

@$core.Deprecated('Use postCardDescriptor instead')
const PostCard_Poll$json = {
  '1': 'Poll',
  '2': [
    {'1': 'closes_at', '3': 1, '4': 1, '5': 9, '10': 'closesAt'},
    {'1': 'closed', '3': 2, '4': 1, '5': 8, '10': 'closed'},
    {'1': 'my_vote', '3': 3, '4': 1, '5': 5, '10': 'myVote'},
    {'1': 'total', '3': 4, '4': 1, '5': 5, '10': 'total'},
    {
      '1': 'options',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.skilient.content.v1.PostCard.PollOption',
      '10': 'options'
    },
  ],
};

@$core.Deprecated('Use postCardDescriptor instead')
const PostCard_Link$json = {
  '1': 'Link',
  '2': [
    {'1': 'url', '3': 1, '4': 1, '5': 9, '10': 'url'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'description', '3': 3, '4': 1, '5': 9, '10': 'description'},
    {'1': 'image_url', '3': 4, '4': 1, '5': 9, '10': 'imageUrl'},
    {'1': 'site_name', '3': 5, '4': 1, '5': 9, '10': 'siteName'},
  ],
};

/// Descriptor for `PostCard`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List postCardDescriptor = $convert.base64Decode(
    'CghQb3N0Q2FyZBIOCgJpZBgBIAEoCVICaWQSEgoEdHlwZRgCIAEoCVIEdHlwZRIaCghhdWRpZW'
    '5jZRgDIAEoCVIIYXVkaWVuY2USEgoEYm9keRgEIAEoCVIEYm9keRIdCgpjcmVhdGVkX2F0GAUg'
    'ASgJUgljcmVhdGVkQXQSGwoJZWRpdGVkX2F0GAYgASgJUghlZGl0ZWRBdBIhCgxwaW5uZWRfdW'
    '50aWwYByABKAlSC3Bpbm5lZFVudGlsEhQKBXN0YWdlGAggASgJUgVzdGFnZRIbCglhdXRob3Jf'
    'aWQYCSABKAlSCGF1dGhvcklkEicKD2F1dGhvcl91c2VybmFtZRgKIAEoCVIOYXV0aG9yVXNlcm'
    '5hbWUSHwoLYXV0aG9yX25hbWUYCyABKAlSCmF1dGhvck5hbWUSLAoSYXV0aG9yX2F2YXRhcl9w'
    'YXRoGAwgASgJUhBhdXRob3JBdmF0YXJQYXRoEhcKB2lzX21pbmUYDSABKAhSBmlzTWluZRIZCg'
    'hjYW5fZWRpdBgOIAEoCFIHY2FuRWRpdBIwCgVtZWRpYRgPIAMoCzIaLnNraWxpZW50LmNvbnRl'
    'bnQudjEuTWVkaWFSBW1lZGlhEjkKBWV2ZW50GBAgASgLMiMuc2tpbGllbnQuY29udGVudC52MS'
    '5Qb3N0Q2FyZC5FdmVudFIFZXZlbnQSNgoEcG9sbBgRIAEoCzIiLnNraWxpZW50LmNvbnRlbnQu'
    'djEuUG9zdENhcmQuUG9sbFIEcG9sbBIdCgp2ZW50dXJlX2lkGBIgASgJUgl2ZW50dXJlSWQSIQ'
    'oMdmVudHVyZV9qc29uGBMgASgJUgt2ZW50dXJlSnNvbhIjCg1jb21tZW50X2NvdW50GBQgASgF'
    'Ugxjb21tZW50Q291bnQSNgoEbGluaxgVIAEoCzIiLnNraWxpZW50LmNvbnRlbnQudjEuUG9zdE'
    'NhcmQuTGlua1IEbGluaxIhCgxhdXRob3JfbXV0ZWQYFiABKAhSC2F1dGhvck11dGVkEh0KCnNv'
    'Y2lldHlfaWQYFyABKAlSCXNvY2lldHlJZBIhCgxzb2NpZXR5X2pzb24YGCABKAlSC3NvY2lldH'
    'lKc29uGpYBCgVFdmVudBIbCglzdGFydHNfYXQYASABKAlSCHN0YXJ0c0F0EhQKBXBsYWNlGAIg'
    'ASgJUgVwbGFjZRIQCgN1cmwYAyABKAlSA3VybBIUCgVnb2luZxgEIAEoBVIFZ29pbmcSHgoKaW'
    '50ZXJlc3RlZBgFIAEoBVIKaW50ZXJlc3RlZBISCgRtaW5lGAYgASgJUgRtaW5lGlQKClBvbGxP'
    'cHRpb24SGgoIcG9zaXRpb24YASABKAVSCHBvc2l0aW9uEhQKBWxhYmVsGAIgASgJUgVsYWJlbB'
    'IUCgV2b3RlcxgDIAEoBVIFdm90ZXMargEKBFBvbGwSGwoJY2xvc2VzX2F0GAEgASgJUghjbG9z'
    'ZXNBdBIWCgZjbG9zZWQYAiABKAhSBmNsb3NlZBIXCgdteV92b3RlGAMgASgFUgZteVZvdGUSFA'
    'oFdG90YWwYBCABKAVSBXRvdGFsEkIKB29wdGlvbnMYBSADKAsyKC5za2lsaWVudC5jb250ZW50'
    'LnYxLlBvc3RDYXJkLlBvbGxPcHRpb25SB29wdGlvbnMaigEKBExpbmsSEAoDdXJsGAEgASgJUg'
    'N1cmwSFAoFdGl0bGUYAiABKAlSBXRpdGxlEiAKC2Rlc2NyaXB0aW9uGAMgASgJUgtkZXNjcmlw'
    'dGlvbhIbCglpbWFnZV91cmwYBCABKAlSCGltYWdlVXJsEhsKCXNpdGVfbmFtZRgFIAEoCVIIc2'
    'l0ZU5hbWU=');

@$core.Deprecated('Use postCardsResponseDescriptor instead')
const PostCardsResponse$json = {
  '1': 'PostCardsResponse',
  '2': [
    {
      '1': 'cards',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.content.v1.PostCard',
      '10': 'cards'
    },
  ],
};

/// Descriptor for `PostCardsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List postCardsResponseDescriptor = $convert.base64Decode(
    'ChFQb3N0Q2FyZHNSZXNwb25zZRIzCgVjYXJkcxgBIAMoCzIdLnNraWxpZW50LmNvbnRlbnQudj'
    'EuUG9zdENhcmRSBWNhcmRz');

@$core.Deprecated('Use publicPostRequestDescriptor instead')
const PublicPostRequest$json = {
  '1': 'PublicPostRequest',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
  ],
};

/// Descriptor for `PublicPostRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List publicPostRequestDescriptor = $convert.base64Decode(
    'ChFQdWJsaWNQb3N0UmVxdWVzdBIXCgdwb3N0X2lkGAEgASgJUgZwb3N0SWQ=');

@$core.Deprecated('Use publicPostResponseDescriptor instead')
const PublicPostResponse$json = {
  '1': 'PublicPostResponse',
  '2': [
    {
      '1': 'card',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.skilient.content.v1.PostCard',
      '10': 'card'
    },
    {
      '1': 'public_line',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.content.v1.SurveyForPostsResponse.PublicPart',
      '10': 'publicLine'
    },
    {
      '1': 'teaser',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.skilient.content.v1.PublicPostResponse.Teaser',
      '10': 'teaser'
    },
    {
      '1': 'comments',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.skilient.content.v1.PublicPostResponse.Comment',
      '10': 'comments'
    },
  ],
  '3': [PublicPostResponse_Teaser$json, PublicPostResponse_Comment$json],
};

@$core.Deprecated('Use publicPostResponseDescriptor instead')
const PublicPostResponse_Teaser$json = {
  '1': 'Teaser',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
    {'1': 'created_at', '3': 3, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'author_name', '3': 4, '4': 1, '5': 9, '10': 'authorName'},
    {
      '1': 'author_avatar_path',
      '3': 5,
      '4': 1,
      '5': 9,
      '10': 'authorAvatarPath'
    },
    {'1': 'university_id', '3': 6, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'first_line', '3': 7, '4': 1, '5': 9, '10': 'firstLine'},
    {'1': 'image_path', '3': 8, '4': 1, '5': 9, '10': 'imagePath'},
    {'1': 'image_width', '3': 9, '4': 1, '5': 5, '10': 'imageWidth'},
    {'1': 'image_height', '3': 10, '4': 1, '5': 5, '10': 'imageHeight'},
    {'1': 'image_count', '3': 11, '4': 1, '5': 5, '10': 'imageCount'},
    {'1': 'comment_count', '3': 12, '4': 1, '5': 5, '10': 'commentCount'},
  ],
};

@$core.Deprecated('Use publicPostResponseDescriptor instead')
const PublicPostResponse_Comment$json = {
  '1': 'Comment',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'body', '3': 2, '4': 1, '5': 9, '10': 'body'},
    {'1': 'created_at', '3': 3, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'author_name', '3': 4, '4': 1, '5': 9, '10': 'authorName'},
    {
      '1': 'author_avatar_path',
      '3': 5,
      '4': 1,
      '5': 9,
      '10': 'authorAvatarPath'
    },
  ],
};

/// Descriptor for `PublicPostResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List publicPostResponseDescriptor = $convert.base64Decode(
    'ChJQdWJsaWNQb3N0UmVzcG9uc2USMQoEY2FyZBgBIAEoCzIdLnNraWxpZW50LmNvbnRlbnQudj'
    'EuUG9zdENhcmRSBGNhcmQSVwoLcHVibGljX2xpbmUYAiADKAsyNi5za2lsaWVudC5jb250ZW50'
    'LnYxLlN1cnZleUZvclBvc3RzUmVzcG9uc2UuUHVibGljUGFydFIKcHVibGljTGluZRJGCgZ0ZW'
    'FzZXIYAyABKAsyLi5za2lsaWVudC5jb250ZW50LnYxLlB1YmxpY1Bvc3RSZXNwb25zZS5UZWFz'
    'ZXJSBnRlYXNlchJLCghjb21tZW50cxgEIAMoCzIvLnNraWxpZW50LmNvbnRlbnQudjEuUHVibG'
    'ljUG9zdFJlc3BvbnNlLkNvbW1lbnRSCGNvbW1lbnRzGocDCgZUZWFzZXISDgoCaWQYASABKAlS'
    'AmlkEhIKBHR5cGUYAiABKAlSBHR5cGUSHQoKY3JlYXRlZF9hdBgDIAEoCVIJY3JlYXRlZEF0Eh'
    '8KC2F1dGhvcl9uYW1lGAQgASgJUgphdXRob3JOYW1lEiwKEmF1dGhvcl9hdmF0YXJfcGF0aBgF'
    'IAEoCVIQYXV0aG9yQXZhdGFyUGF0aBIjCg11bml2ZXJzaXR5X2lkGAYgASgJUgx1bml2ZXJzaX'
    'R5SWQSHQoKZmlyc3RfbGluZRgHIAEoCVIJZmlyc3RMaW5lEh0KCmltYWdlX3BhdGgYCCABKAlS'
    'CWltYWdlUGF0aBIfCgtpbWFnZV93aWR0aBgJIAEoBVIKaW1hZ2VXaWR0aBIhCgxpbWFnZV9oZW'
    'lnaHQYCiABKAVSC2ltYWdlSGVpZ2h0Eh8KC2ltYWdlX2NvdW50GAsgASgFUgppbWFnZUNvdW50'
    'EiMKDWNvbW1lbnRfY291bnQYDCABKAVSDGNvbW1lbnRDb3VudBqbAQoHQ29tbWVudBIOCgJpZB'
    'gBIAEoCVICaWQSEgoEYm9keRgCIAEoCVIEYm9keRIdCgpjcmVhdGVkX2F0GAMgASgJUgljcmVh'
    'dGVkQXQSHwoLYXV0aG9yX25hbWUYBCABKAlSCmF1dGhvck5hbWUSLAoSYXV0aG9yX2F2YXRhcl'
    '9wYXRoGAUgASgJUhBhdXRob3JBdmF0YXJQYXRo');

@$core.Deprecated('Use listPostsRequestDescriptor instead')
const ListPostsRequest$json = {
  '1': 'ListPostsRequest',
  '2': [
    {'1': 'scope', '3': 1, '4': 1, '5': 9, '10': 'scope'},
    {'1': 'filter', '3': 2, '4': 1, '5': 9, '10': 'filter'},
    {'1': 'before', '3': 3, '4': 1, '5': 9, '10': 'before'},
    {'1': 'before_id', '3': 4, '4': 1, '5': 9, '10': 'beforeId'},
    {'1': 'author_id', '3': 5, '4': 1, '5': 9, '10': 'authorId'},
    {'1': 'limit', '3': 6, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `ListPostsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listPostsRequestDescriptor = $convert.base64Decode(
    'ChBMaXN0UG9zdHNSZXF1ZXN0EhQKBXNjb3BlGAEgASgJUgVzY29wZRIWCgZmaWx0ZXIYAiABKA'
    'lSBmZpbHRlchIWCgZiZWZvcmUYAyABKAlSBmJlZm9yZRIbCgliZWZvcmVfaWQYBCABKAlSCGJl'
    'Zm9yZUlkEhsKCWF1dGhvcl9pZBgFIAEoCVIIYXV0aG9ySWQSFAoFbGltaXQYBiABKAVSBWxpbW'
    'l0');

@$core.Deprecated('Use listPostsResponseDescriptor instead')
const ListPostsResponse$json = {
  '1': 'ListPostsResponse',
  '2': [
    {
      '1': 'posts',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.content.v1.ListPostsResponse.Entry',
      '10': 'posts'
    },
  ],
  '3': [ListPostsResponse_Entry$json],
};

@$core.Deprecated('Use listPostsResponseDescriptor instead')
const ListPostsResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'created_at', '3': 2, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `ListPostsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listPostsResponseDescriptor = $convert.base64Decode(
    'ChFMaXN0UG9zdHNSZXNwb25zZRJCCgVwb3N0cxgBIAMoCzIsLnNraWxpZW50LmNvbnRlbnQudj'
    'EuTGlzdFBvc3RzUmVzcG9uc2UuRW50cnlSBXBvc3RzGjYKBUVudHJ5Eg4KAmlkGAEgASgJUgJp'
    'ZBIdCgpjcmVhdGVkX2F0GAIgASgJUgljcmVhdGVkQXQ=');

@$core.Deprecated('Use pinnedAnnouncementRequestDescriptor instead')
const PinnedAnnouncementRequest$json = {
  '1': 'PinnedAnnouncementRequest',
};

/// Descriptor for `PinnedAnnouncementRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pinnedAnnouncementRequestDescriptor =
    $convert.base64Decode('ChlQaW5uZWRBbm5vdW5jZW1lbnRSZXF1ZXN0');

@$core.Deprecated('Use pinnedAnnouncementResponseDescriptor instead')
const PinnedAnnouncementResponse$json = {
  '1': 'PinnedAnnouncementResponse',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
  ],
};

/// Descriptor for `PinnedAnnouncementResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pinnedAnnouncementResponseDescriptor =
    $convert.base64Decode(
        'ChpQaW5uZWRBbm5vdW5jZW1lbnRSZXNwb25zZRIXCgdwb3N0X2lkGAEgASgJUgZwb3N0SWQ=');

@$core.Deprecated('Use pinnedUniversityAnnouncementRequestDescriptor instead')
const PinnedUniversityAnnouncementRequest$json = {
  '1': 'PinnedUniversityAnnouncementRequest',
};

/// Descriptor for `PinnedUniversityAnnouncementRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pinnedUniversityAnnouncementRequestDescriptor =
    $convert
        .base64Decode('CiNQaW5uZWRVbml2ZXJzaXR5QW5ub3VuY2VtZW50UmVxdWVzdA==');

@$core.Deprecated('Use pinnedUniversityAnnouncementResponseDescriptor instead')
const PinnedUniversityAnnouncementResponse$json = {
  '1': 'PinnedUniversityAnnouncementResponse',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
  ],
};

/// Descriptor for `PinnedUniversityAnnouncementResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pinnedUniversityAnnouncementResponseDescriptor =
    $convert.base64Decode(
        'CiRQaW5uZWRVbml2ZXJzaXR5QW5ub3VuY2VtZW50UmVzcG9uc2USFwoHcG9zdF9pZBgBIAEoCV'
        'IGcG9zdElk');

@$core.Deprecated('Use addCommentRequestDescriptor instead')
const AddCommentRequest$json = {
  '1': 'AddCommentRequest',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
    {'1': 'parent_id', '3': 2, '4': 1, '5': 9, '10': 'parentId'},
    {'1': 'body', '3': 3, '4': 1, '5': 9, '10': 'body'},
  ],
};

/// Descriptor for `AddCommentRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addCommentRequestDescriptor = $convert.base64Decode(
    'ChFBZGRDb21tZW50UmVxdWVzdBIXCgdwb3N0X2lkGAEgASgJUgZwb3N0SWQSGwoJcGFyZW50X2'
    'lkGAIgASgJUghwYXJlbnRJZBISCgRib2R5GAMgASgJUgRib2R5');

@$core.Deprecated('Use addCommentResponseDescriptor instead')
const AddCommentResponse$json = {
  '1': 'AddCommentResponse',
  '2': [
    {'1': 'comment_id', '3': 1, '4': 1, '5': 9, '10': 'commentId'},
  ],
};

/// Descriptor for `AddCommentResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addCommentResponseDescriptor =
    $convert.base64Decode(
        'ChJBZGRDb21tZW50UmVzcG9uc2USHQoKY29tbWVudF9pZBgBIAEoCVIJY29tbWVudElk');

@$core.Deprecated('Use deleteCommentRequestDescriptor instead')
const DeleteCommentRequest$json = {
  '1': 'DeleteCommentRequest',
  '2': [
    {'1': 'comment_id', '3': 1, '4': 1, '5': 9, '10': 'commentId'},
  ],
};

/// Descriptor for `DeleteCommentRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteCommentRequestDescriptor = $convert.base64Decode(
    'ChREZWxldGVDb21tZW50UmVxdWVzdBIdCgpjb21tZW50X2lkGAEgASgJUgljb21tZW50SWQ=');

@$core.Deprecated('Use deleteCommentResponseDescriptor instead')
const DeleteCommentResponse$json = {
  '1': 'DeleteCommentResponse',
};

/// Descriptor for `DeleteCommentResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteCommentResponseDescriptor =
    $convert.base64Decode('ChVEZWxldGVDb21tZW50UmVzcG9uc2U=');

@$core.Deprecated('Use pinCommentRequestDescriptor instead')
const PinCommentRequest$json = {
  '1': 'PinCommentRequest',
  '2': [
    {'1': 'comment_id', '3': 1, '4': 1, '5': 9, '10': 'commentId'},
    {'1': 'pin', '3': 2, '4': 1, '5': 8, '10': 'pin'},
  ],
};

/// Descriptor for `PinCommentRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pinCommentRequestDescriptor = $convert.base64Decode(
    'ChFQaW5Db21tZW50UmVxdWVzdBIdCgpjb21tZW50X2lkGAEgASgJUgljb21tZW50SWQSEAoDcG'
    'luGAIgASgIUgNwaW4=');

@$core.Deprecated('Use pinCommentResponseDescriptor instead')
const PinCommentResponse$json = {
  '1': 'PinCommentResponse',
};

/// Descriptor for `PinCommentResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pinCommentResponseDescriptor =
    $convert.base64Decode('ChJQaW5Db21tZW50UmVzcG9uc2U=');

@$core.Deprecated('Use hidePostRequestDescriptor instead')
const HidePostRequest$json = {
  '1': 'HidePostRequest',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
    {'1': 'hide', '3': 2, '4': 1, '5': 8, '10': 'hide'},
  ],
};

/// Descriptor for `HidePostRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hidePostRequestDescriptor = $convert.base64Decode(
    'Cg9IaWRlUG9zdFJlcXVlc3QSFwoHcG9zdF9pZBgBIAEoCVIGcG9zdElkEhIKBGhpZGUYAiABKA'
    'hSBGhpZGU=');

@$core.Deprecated('Use hidePostResponseDescriptor instead')
const HidePostResponse$json = {
  '1': 'HidePostResponse',
};

/// Descriptor for `HidePostResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hidePostResponseDescriptor =
    $convert.base64Decode('ChBIaWRlUG9zdFJlc3BvbnNl');

@$core.Deprecated('Use postCommentsRequestDescriptor instead')
const PostCommentsRequest$json = {
  '1': 'PostCommentsRequest',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
  ],
};

/// Descriptor for `PostCommentsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List postCommentsRequestDescriptor =
    $convert.base64Decode(
        'ChNQb3N0Q29tbWVudHNSZXF1ZXN0EhcKB3Bvc3RfaWQYASABKAlSBnBvc3RJZA==');

@$core.Deprecated('Use postCommentsResponseDescriptor instead')
const PostCommentsResponse$json = {
  '1': 'PostCommentsResponse',
  '2': [
    {
      '1': 'comments',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.content.v1.PostCommentsResponse.Comment',
      '10': 'comments'
    },
  ],
  '3': [PostCommentsResponse_Comment$json],
};

@$core.Deprecated('Use postCommentsResponseDescriptor instead')
const PostCommentsResponse_Comment$json = {
  '1': 'Comment',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'parent_id', '3': 2, '4': 1, '5': 9, '10': 'parentId'},
    {'1': 'body', '3': 3, '4': 1, '5': 9, '10': 'body'},
    {'1': 'pinned', '3': 4, '4': 1, '5': 8, '10': 'pinned'},
    {'1': 'deleted', '3': 5, '4': 1, '5': 8, '10': 'deleted'},
    {'1': 'created_at', '3': 6, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'author_username', '3': 7, '4': 1, '5': 9, '10': 'authorUsername'},
    {'1': 'author_name', '3': 8, '4': 1, '5': 9, '10': 'authorName'},
    {
      '1': 'author_avatar_path',
      '3': 9,
      '4': 1,
      '5': 9,
      '10': 'authorAvatarPath'
    },
    {'1': 'is_mine', '3': 10, '4': 1, '5': 8, '10': 'isMine'},
    {'1': 'can_delete', '3': 11, '4': 1, '5': 8, '10': 'canDelete'},
  ],
};

/// Descriptor for `PostCommentsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List postCommentsResponseDescriptor = $convert.base64Decode(
    'ChRQb3N0Q29tbWVudHNSZXNwb25zZRJNCghjb21tZW50cxgBIAMoCzIxLnNraWxpZW50LmNvbn'
    'RlbnQudjEuUG9zdENvbW1lbnRzUmVzcG9uc2UuQ29tbWVudFIIY29tbWVudHMaywIKB0NvbW1l'
    'bnQSDgoCaWQYASABKAlSAmlkEhsKCXBhcmVudF9pZBgCIAEoCVIIcGFyZW50SWQSEgoEYm9keR'
    'gDIAEoCVIEYm9keRIWCgZwaW5uZWQYBCABKAhSBnBpbm5lZBIYCgdkZWxldGVkGAUgASgIUgdk'
    'ZWxldGVkEh0KCmNyZWF0ZWRfYXQYBiABKAlSCWNyZWF0ZWRBdBInCg9hdXRob3JfdXNlcm5hbW'
    'UYByABKAlSDmF1dGhvclVzZXJuYW1lEh8KC2F1dGhvcl9uYW1lGAggASgJUgphdXRob3JOYW1l'
    'EiwKEmF1dGhvcl9hdmF0YXJfcGF0aBgJIAEoCVIQYXV0aG9yQXZhdGFyUGF0aBIXCgdpc19taW'
    '5lGAogASgIUgZpc01pbmUSHQoKY2FuX2RlbGV0ZRgLIAEoCFIJY2FuRGVsZXRl');

@$core.Deprecated('Use surveyForPostsRequestDescriptor instead')
const SurveyForPostsRequest$json = {
  '1': 'SurveyForPostsRequest',
  '2': [
    {'1': 'post_ids', '3': 1, '4': 3, '5': 9, '10': 'postIds'},
  ],
};

/// Descriptor for `SurveyForPostsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List surveyForPostsRequestDescriptor =
    $convert.base64Decode(
        'ChVTdXJ2ZXlGb3JQb3N0c1JlcXVlc3QSGQoIcG9zdF9pZHMYASADKAlSB3Bvc3RJZHM=');

@$core.Deprecated('Use surveyForPostsResponseDescriptor instead')
const SurveyForPostsResponse$json = {
  '1': 'SurveyForPostsResponse',
  '2': [
    {
      '1': 'entries',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.content.v1.SurveyForPostsResponse.Entry',
      '10': 'entries'
    },
  ],
  '3': [
    SurveyForPostsResponse_PublicPart$json,
    SurveyForPostsResponse_Entry$json
  ],
};

@$core.Deprecated('Use surveyForPostsResponseDescriptor instead')
const SurveyForPostsResponse_PublicPart$json = {
  '1': 'PublicPart',
  '2': [
    {'1': 'dimension', '3': 1, '4': 1, '5': 9, '10': 'dimension'},
    {'1': 'count', '3': 2, '4': 1, '5': 5, '10': 'count'},
    {'1': 'phrase', '3': 3, '4': 1, '5': 9, '10': 'phrase'},
  ],
};

@$core.Deprecated('Use surveyForPostsResponseDescriptor instead')
const SurveyForPostsResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
    {'1': 'question_id', '3': 2, '4': 1, '5': 5, '10': 'questionId'},
    {'1': 'question', '3': 3, '4': 1, '5': 9, '10': 'question'},
    {'1': 'dimension', '3': 4, '4': 1, '5': 9, '10': 'dimension'},
    {'1': 'my_answer', '3': 5, '4': 1, '5': 9, '10': 'myAnswer'},
    {'1': 'answered_at', '3': 6, '4': 1, '5': 9, '10': 'answeredAt'},
    {'1': 'can_change', '3': 7, '4': 1, '5': 8, '10': 'canChange'},
    {
      '1': 'public_line',
      '3': 8,
      '4': 3,
      '5': 11,
      '6': '.skilient.content.v1.SurveyForPostsResponse.PublicPart',
      '10': 'publicLine'
    },
  ],
};

/// Descriptor for `SurveyForPostsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List surveyForPostsResponseDescriptor = $convert.base64Decode(
    'ChZTdXJ2ZXlGb3JQb3N0c1Jlc3BvbnNlEksKB2VudHJpZXMYASADKAsyMS5za2lsaWVudC5jb2'
    '50ZW50LnYxLlN1cnZleUZvclBvc3RzUmVzcG9uc2UuRW50cnlSB2VudHJpZXMaWAoKUHVibGlj'
    'UGFydBIcCglkaW1lbnNpb24YASABKAlSCWRpbWVuc2lvbhIUCgVjb3VudBgCIAEoBVIFY291bn'
    'QSFgoGcGhyYXNlGAMgASgJUgZwaHJhc2UasQIKBUVudHJ5EhcKB3Bvc3RfaWQYASABKAlSBnBv'
    'c3RJZBIfCgtxdWVzdGlvbl9pZBgCIAEoBVIKcXVlc3Rpb25JZBIaCghxdWVzdGlvbhgDIAEoCV'
    'IIcXVlc3Rpb24SHAoJZGltZW5zaW9uGAQgASgJUglkaW1lbnNpb24SGwoJbXlfYW5zd2VyGAUg'
    'ASgJUghteUFuc3dlchIfCgthbnN3ZXJlZF9hdBgGIAEoCVIKYW5zd2VyZWRBdBIdCgpjYW5fY2'
    'hhbmdlGAcgASgIUgljYW5DaGFuZ2USVwoLcHVibGljX2xpbmUYCCADKAsyNi5za2lsaWVudC5j'
    'b250ZW50LnYxLlN1cnZleUZvclBvc3RzUmVzcG9uc2UuUHVibGljUGFydFIKcHVibGljTGluZQ'
    '==');

@$core.Deprecated('Use answerSurveyRequestDescriptor instead')
const AnswerSurveyRequest$json = {
  '1': 'AnswerSurveyRequest',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
    {'1': 'answer', '3': 2, '4': 1, '5': 8, '10': 'answer'},
    {'1': 'latency_ms', '3': 3, '4': 1, '5': 5, '10': 'latencyMs'},
  ],
};

/// Descriptor for `AnswerSurveyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List answerSurveyRequestDescriptor = $convert.base64Decode(
    'ChNBbnN3ZXJTdXJ2ZXlSZXF1ZXN0EhcKB3Bvc3RfaWQYASABKAlSBnBvc3RJZBIWCgZhbnN3ZX'
    'IYAiABKAhSBmFuc3dlchIdCgpsYXRlbmN5X21zGAMgASgFUglsYXRlbmN5TXM=');

@$core.Deprecated('Use answerSurveyResponseDescriptor instead')
const AnswerSurveyResponse$json = {
  '1': 'AnswerSurveyResponse',
};

/// Descriptor for `AnswerSurveyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List answerSurveyResponseDescriptor =
    $convert.base64Decode('ChRBbnN3ZXJTdXJ2ZXlSZXNwb25zZQ==');

@$core.Deprecated('Use recordViewsRequestDescriptor instead')
const RecordViewsRequest$json = {
  '1': 'RecordViewsRequest',
  '2': [
    {'1': 'post_ids', '3': 1, '4': 3, '5': 9, '10': 'postIds'},
  ],
};

/// Descriptor for `RecordViewsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordViewsRequestDescriptor =
    $convert.base64Decode(
        'ChJSZWNvcmRWaWV3c1JlcXVlc3QSGQoIcG9zdF9pZHMYASADKAlSB3Bvc3RJZHM=');

@$core.Deprecated('Use recordViewsResponseDescriptor instead')
const RecordViewsResponse$json = {
  '1': 'RecordViewsResponse',
  '2': [
    {'1': 'recorded', '3': 1, '4': 1, '5': 5, '10': 'recorded'},
  ],
};

/// Descriptor for `RecordViewsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordViewsResponseDescriptor =
    $convert.base64Decode(
        'ChNSZWNvcmRWaWV3c1Jlc3BvbnNlEhoKCHJlY29yZGVkGAEgASgFUghyZWNvcmRlZA==');

@$core.Deprecated('Use postInsightsRequestDescriptor instead')
const PostInsightsRequest$json = {
  '1': 'PostInsightsRequest',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
  ],
};

/// Descriptor for `PostInsightsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List postInsightsRequestDescriptor =
    $convert.base64Decode(
        'ChNQb3N0SW5zaWdodHNSZXF1ZXN0EhcKB3Bvc3RfaWQYASABKAlSBnBvc3RJZA==');

@$core.Deprecated('Use postInsightsResponseDescriptor instead')
const PostInsightsResponse$json = {
  '1': 'PostInsightsResponse',
  '2': [
    {
      '1': 'rows',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.content.v1.PostInsightsResponse.Row',
      '10': 'rows'
    },
  ],
  '3': [PostInsightsResponse_Row$json],
};

@$core.Deprecated('Use postInsightsResponseDescriptor instead')
const PostInsightsResponse_Row$json = {
  '1': 'Row',
  '2': [
    {'1': 'dimension', '3': 1, '4': 1, '5': 9, '10': 'dimension'},
    {'1': 'label', '3': 2, '4': 1, '5': 9, '10': 'label'},
    {'1': 'ticks', '3': 3, '4': 1, '5': 5, '10': 'ticks'},
    {'1': 'crosses', '3': 4, '4': 1, '5': 5, '10': 'crosses'},
    {'1': 'weighted_rate', '3': 5, '4': 1, '5': 1, '10': 'weightedRate'},
    {'1': 'views', '3': 6, '4': 1, '5': 5, '10': 'views'},
    {'1': 'commenters', '3': 7, '4': 1, '5': 5, '10': 'commenters'},
  ],
};

/// Descriptor for `PostInsightsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List postInsightsResponseDescriptor = $convert.base64Decode(
    'ChRQb3N0SW5zaWdodHNSZXNwb25zZRJBCgRyb3dzGAEgAygLMi0uc2tpbGllbnQuY29udGVudC'
    '52MS5Qb3N0SW5zaWdodHNSZXNwb25zZS5Sb3dSBHJvd3MaxAEKA1JvdxIcCglkaW1lbnNpb24Y'
    'ASABKAlSCWRpbWVuc2lvbhIUCgVsYWJlbBgCIAEoCVIFbGFiZWwSFAoFdGlja3MYAyABKAVSBX'
    'RpY2tzEhgKB2Nyb3NzZXMYBCABKAVSB2Nyb3NzZXMSIwoNd2VpZ2h0ZWRfcmF0ZRgFIAEoAVIM'
    'd2VpZ2h0ZWRSYXRlEhQKBXZpZXdzGAYgASgFUgV2aWV3cxIeCgpjb21tZW50ZXJzGAcgASgFUg'
    'pjb21tZW50ZXJz');

@$core.Deprecated('Use feedPageRequestDescriptor instead')
const FeedPageRequest$json = {
  '1': 'FeedPageRequest',
  '2': [
    {'1': 'audience', '3': 1, '4': 1, '5': 9, '10': 'audience'},
    {'1': 'filter', '3': 2, '4': 1, '5': 9, '10': 'filter'},
    {'1': 'cursor', '3': 3, '4': 1, '5': 9, '10': 'cursor'},
    {'1': 'limit', '3': 4, '4': 1, '5': 5, '10': 'limit'},
    {'1': 'with_cards', '3': 5, '4': 1, '5': 8, '10': 'withCards'},
  ],
};

/// Descriptor for `FeedPageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List feedPageRequestDescriptor = $convert.base64Decode(
    'Cg9GZWVkUGFnZVJlcXVlc3QSGgoIYXVkaWVuY2UYASABKAlSCGF1ZGllbmNlEhYKBmZpbHRlch'
    'gCIAEoCVIGZmlsdGVyEhYKBmN1cnNvchgDIAEoCVIGY3Vyc29yEhQKBWxpbWl0GAQgASgFUgVs'
    'aW1pdBIdCgp3aXRoX2NhcmRzGAUgASgIUgl3aXRoQ2FyZHM=');

@$core.Deprecated('Use feedPageResponseDescriptor instead')
const FeedPageResponse$json = {
  '1': 'FeedPageResponse',
  '2': [
    {
      '1': 'items',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.content.v1.FeedPageResponse.Item',
      '10': 'items'
    },
    {'1': 'next_cursor', '3': 2, '4': 1, '5': 9, '10': 'nextCursor'},
    {
      '1': 'cards',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.skilient.content.v1.PostCard',
      '10': 'cards'
    },
  ],
  '3': [FeedPageResponse_Item$json],
};

@$core.Deprecated('Use feedPageResponseDescriptor instead')
const FeedPageResponse_Item$json = {
  '1': 'Item',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
    {'1': 'rank', '3': 2, '4': 1, '5': 5, '10': 'rank'},
  ],
};

/// Descriptor for `FeedPageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List feedPageResponseDescriptor = $convert.base64Decode(
    'ChBGZWVkUGFnZVJlc3BvbnNlEkAKBWl0ZW1zGAEgAygLMiouc2tpbGllbnQuY29udGVudC52MS'
    '5GZWVkUGFnZVJlc3BvbnNlLkl0ZW1SBWl0ZW1zEh8KC25leHRfY3Vyc29yGAIgASgJUgpuZXh0'
    'Q3Vyc29yEjMKBWNhcmRzGAMgAygLMh0uc2tpbGllbnQuY29udGVudC52MS5Qb3N0Q2FyZFIFY2'
    'FyZHMaMwoESXRlbRIXCgdwb3N0X2lkGAEgASgJUgZwb3N0SWQSEgoEcmFuaxgCIAEoBVIEcmFu'
    'aw==');

@$core.Deprecated('Use visiblePostsRequestDescriptor instead')
const VisiblePostsRequest$json = {
  '1': 'VisiblePostsRequest',
  '2': [
    {'1': 'viewer_id', '3': 1, '4': 1, '5': 9, '10': 'viewerId'},
    {'1': 'post_ids', '3': 2, '4': 3, '5': 9, '10': 'postIds'},
  ],
};

/// Descriptor for `VisiblePostsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List visiblePostsRequestDescriptor = $convert.base64Decode(
    'ChNWaXNpYmxlUG9zdHNSZXF1ZXN0EhsKCXZpZXdlcl9pZBgBIAEoCVIIdmlld2VySWQSGQoIcG'
    '9zdF9pZHMYAiADKAlSB3Bvc3RJZHM=');

@$core.Deprecated('Use linkPreviewsRequestDescriptor instead')
const LinkPreviewsRequest$json = {
  '1': 'LinkPreviewsRequest',
  '2': [
    {'1': 'urls', '3': 1, '4': 3, '5': 9, '10': 'urls'},
  ],
};

/// Descriptor for `LinkPreviewsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List linkPreviewsRequestDescriptor = $convert
    .base64Decode('ChNMaW5rUHJldmlld3NSZXF1ZXN0EhIKBHVybHMYASADKAlSBHVybHM=');

@$core.Deprecated('Use linkPreviewsResponseDescriptor instead')
const LinkPreviewsResponse$json = {
  '1': 'LinkPreviewsResponse',
  '2': [
    {
      '1': 'previews',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.content.v1.LinkPreviewsResponse.Preview',
      '10': 'previews'
    },
  ],
  '3': [LinkPreviewsResponse_Preview$json],
};

@$core.Deprecated('Use linkPreviewsResponseDescriptor instead')
const LinkPreviewsResponse_Preview$json = {
  '1': 'Preview',
  '2': [
    {'1': 'url', '3': 1, '4': 1, '5': 9, '10': 'url'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'description', '3': 3, '4': 1, '5': 9, '10': 'description'},
    {'1': 'image_url', '3': 4, '4': 1, '5': 9, '10': 'imageUrl'},
    {'1': 'site_name', '3': 5, '4': 1, '5': 9, '10': 'siteName'},
  ],
};

/// Descriptor for `LinkPreviewsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List linkPreviewsResponseDescriptor = $convert.base64Decode(
    'ChRMaW5rUHJldmlld3NSZXNwb25zZRJNCghwcmV2aWV3cxgBIAMoCzIxLnNraWxpZW50LmNvbn'
    'RlbnQudjEuTGlua1ByZXZpZXdzUmVzcG9uc2UuUHJldmlld1IIcHJldmlld3MajQEKB1ByZXZp'
    'ZXcSEAoDdXJsGAEgASgJUgN1cmwSFAoFdGl0bGUYAiABKAlSBXRpdGxlEiAKC2Rlc2NyaXB0aW'
    '9uGAMgASgJUgtkZXNjcmlwdGlvbhIbCglpbWFnZV91cmwYBCABKAlSCGltYWdlVXJsEhsKCXNp'
    'dGVfbmFtZRgFIAEoCVIIc2l0ZU5hbWU=');

@$core.Deprecated('Use queueLinkPreviewsRequestDescriptor instead')
const QueueLinkPreviewsRequest$json = {
  '1': 'QueueLinkPreviewsRequest',
  '2': [
    {'1': 'urls', '3': 1, '4': 3, '5': 9, '10': 'urls'},
  ],
};

/// Descriptor for `QueueLinkPreviewsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List queueLinkPreviewsRequestDescriptor =
    $convert.base64Decode(
        'ChhRdWV1ZUxpbmtQcmV2aWV3c1JlcXVlc3QSEgoEdXJscxgBIAMoCVIEdXJscw==');

@$core.Deprecated('Use queueLinkPreviewsResponseDescriptor instead')
const QueueLinkPreviewsResponse$json = {
  '1': 'QueueLinkPreviewsResponse',
};

/// Descriptor for `QueueLinkPreviewsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List queueLinkPreviewsResponseDescriptor =
    $convert.base64Decode('ChlRdWV1ZUxpbmtQcmV2aWV3c1Jlc3BvbnNl');

@$core.Deprecated('Use canListenFeedRequestDescriptor instead')
const CanListenFeedRequest$json = {
  '1': 'CanListenFeedRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'feed_id', '3': 2, '4': 1, '5': 9, '10': 'feedId'},
  ],
};

/// Descriptor for `CanListenFeedRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List canListenFeedRequestDescriptor = $convert.base64Decode(
    'ChRDYW5MaXN0ZW5GZWVkUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQSFwoHZmVlZF'
    '9pZBgCIAEoCVIGZmVlZElk');

@$core.Deprecated('Use canListenFeedResponseDescriptor instead')
const CanListenFeedResponse$json = {
  '1': 'CanListenFeedResponse',
  '2': [
    {'1': 'allowed', '3': 1, '4': 1, '5': 8, '10': 'allowed'},
  ],
};

/// Descriptor for `CanListenFeedResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List canListenFeedResponseDescriptor =
    $convert.base64Decode(
        'ChVDYW5MaXN0ZW5GZWVkUmVzcG9uc2USGAoHYWxsb3dlZBgBIAEoCFIHYWxsb3dlZA==');

@$core.Deprecated('Use visiblePostsResponseDescriptor instead')
const VisiblePostsResponse$json = {
  '1': 'VisiblePostsResponse',
  '2': [
    {
      '1': 'posts',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.content.v1.VisiblePostsResponse.Entry',
      '10': 'posts'
    },
  ],
  '3': [VisiblePostsResponse_Entry$json],
};

@$core.Deprecated('Use visiblePostsResponseDescriptor instead')
const VisiblePostsResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
    {'1': 'author_id', '3': 2, '4': 1, '5': 9, '10': 'authorId'},
    {'1': 'visible', '3': 3, '4': 1, '5': 8, '10': 'visible'},
  ],
};

/// Descriptor for `VisiblePostsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List visiblePostsResponseDescriptor = $convert.base64Decode(
    'ChRWaXNpYmxlUG9zdHNSZXNwb25zZRJFCgVwb3N0cxgBIAMoCzIvLnNraWxpZW50LmNvbnRlbn'
    'QudjEuVmlzaWJsZVBvc3RzUmVzcG9uc2UuRW50cnlSBXBvc3RzGlcKBUVudHJ5EhcKB3Bvc3Rf'
    'aWQYASABKAlSBnBvc3RJZBIbCglhdXRob3JfaWQYAiABKAlSCGF1dGhvcklkEhgKB3Zpc2libG'
    'UYAyABKAhSB3Zpc2libGU=');

@$core.Deprecated('Use commentExcerptsRequestDescriptor instead')
const CommentExcerptsRequest$json = {
  '1': 'CommentExcerptsRequest',
  '2': [
    {'1': 'comment_ids', '3': 1, '4': 3, '5': 9, '10': 'commentIds'},
  ],
};

/// Descriptor for `CommentExcerptsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List commentExcerptsRequestDescriptor =
    $convert.base64Decode(
        'ChZDb21tZW50RXhjZXJwdHNSZXF1ZXN0Eh8KC2NvbW1lbnRfaWRzGAEgAygJUgpjb21tZW50SW'
        'Rz');

@$core.Deprecated('Use commentExcerptsResponseDescriptor instead')
const CommentExcerptsResponse$json = {
  '1': 'CommentExcerptsResponse',
  '2': [
    {
      '1': 'comments',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.content.v1.CommentExcerptsResponse.Entry',
      '10': 'comments'
    },
  ],
  '3': [CommentExcerptsResponse_Entry$json],
};

@$core.Deprecated('Use commentExcerptsResponseDescriptor instead')
const CommentExcerptsResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'comment_id', '3': 1, '4': 1, '5': 9, '10': 'commentId'},
    {'1': 'post_id', '3': 2, '4': 1, '5': 9, '10': 'postId'},
    {'1': 'excerpt', '3': 3, '4': 1, '5': 9, '10': 'excerpt'},
  ],
};

/// Descriptor for `CommentExcerptsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List commentExcerptsResponseDescriptor = $convert.base64Decode(
    'ChdDb21tZW50RXhjZXJwdHNSZXNwb25zZRJOCghjb21tZW50cxgBIAMoCzIyLnNraWxpZW50Lm'
    'NvbnRlbnQudjEuQ29tbWVudEV4Y2VycHRzUmVzcG9uc2UuRW50cnlSCGNvbW1lbnRzGlkKBUVu'
    'dHJ5Eh0KCmNvbW1lbnRfaWQYASABKAlSCWNvbW1lbnRJZBIXCgdwb3N0X2lkGAIgASgJUgZwb3'
    'N0SWQSGAoHZXhjZXJwdBgDIAEoCVIHZXhjZXJwdA==');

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
      '6': '.skilient.content.v1.ReportTargetsRequest.Target',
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
    'ChRSZXBvcnRUYXJnZXRzUmVxdWVzdBIbCgl2aWV3ZXJfaWQYASABKAlSCHZpZXdlcklkEkoKB3'
    'RhcmdldHMYAiADKAsyMC5za2lsaWVudC5jb250ZW50LnYxLlJlcG9ydFRhcmdldHNSZXF1ZXN0'
    'LlRhcmdldFIHdGFyZ2V0cxosCgZUYXJnZXQSEgoEdHlwZRgBIAEoCVIEdHlwZRIOCgJpZBgCIA'
    'EoCVICaWQ=');

@$core.Deprecated('Use reportTargetsResponseDescriptor instead')
const ReportTargetsResponse$json = {
  '1': 'ReportTargetsResponse',
  '2': [
    {
      '1': 'facts',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.content.v1.ReportTargetsResponse.Fact',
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
    'ChVSZXBvcnRUYXJnZXRzUmVzcG9uc2USRQoFZmFjdHMYASADKAsyLy5za2lsaWVudC5jb250ZW'
    '50LnYxLlJlcG9ydFRhcmdldHNSZXNwb25zZS5GYWN0UgVmYWN0cxqnAQoERmFjdBISCgR0eXBl'
    'GAEgASgJUgR0eXBlEg4KAmlkGAIgASgJUgJpZBIeCgpyZXBvcnRhYmxlGAMgASgIUgpyZXBvcn'
    'RhYmxlEhkKCG93bmVyX2lkGAQgASgJUgdvd25lcklkEiMKDXNuYXBzaG90X2pzb24YBSABKAlS'
    'DHNuYXBzaG90SnNvbhIbCglhdXRob3JfaWQYBiABKAlSCGF1dGhvcklk');

@$core.Deprecated('Use postUniversityAnnouncementRequestDescriptor instead')
const PostUniversityAnnouncementRequest$json = {
  '1': 'PostUniversityAnnouncementRequest',
  '2': [
    {'1': 'author_id', '3': 1, '4': 1, '5': 9, '10': 'authorId'},
    {'1': 'university_id', '3': 2, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'body', '3': 3, '4': 1, '5': 9, '10': 'body'},
    {'1': 'category', '3': 4, '4': 1, '5': 9, '10': 'category'},
    {'1': 'expires_days', '3': 5, '4': 1, '5': 5, '10': 'expiresDays'},
    {'1': 'pin_days', '3': 6, '4': 1, '5': 5, '10': 'pinDays'},
    {'1': 'department_ids', '3': 7, '4': 3, '5': 9, '10': 'departmentIds'},
    {'1': 'batches', '3': 8, '4': 3, '5': 5, '10': 'batches'},
  ],
};

/// Descriptor for `PostUniversityAnnouncementRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List postUniversityAnnouncementRequestDescriptor = $convert.base64Decode(
    'CiFQb3N0VW5pdmVyc2l0eUFubm91bmNlbWVudFJlcXVlc3QSGwoJYXV0aG9yX2lkGAEgASgJUg'
    'hhdXRob3JJZBIjCg11bml2ZXJzaXR5X2lkGAIgASgJUgx1bml2ZXJzaXR5SWQSEgoEYm9keRgD'
    'IAEoCVIEYm9keRIaCghjYXRlZ29yeRgEIAEoCVIIY2F0ZWdvcnkSIQoMZXhwaXJlc19kYXlzGA'
    'UgASgFUgtleHBpcmVzRGF5cxIZCghwaW5fZGF5cxgGIAEoBVIHcGluRGF5cxIlCg5kZXBhcnRt'
    'ZW50X2lkcxgHIAMoCVINZGVwYXJ0bWVudElkcxIYCgdiYXRjaGVzGAggAygFUgdiYXRjaGVz');

@$core.Deprecated('Use postUniversityAnnouncementResponseDescriptor instead')
const PostUniversityAnnouncementResponse$json = {
  '1': 'PostUniversityAnnouncementResponse',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
  ],
};

/// Descriptor for `PostUniversityAnnouncementResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List postUniversityAnnouncementResponseDescriptor =
    $convert.base64Decode(
        'CiJQb3N0VW5pdmVyc2l0eUFubm91bmNlbWVudFJlc3BvbnNlEhcKB3Bvc3RfaWQYASABKAlSBn'
        'Bvc3RJZA==');

@$core.Deprecated('Use endUniversityAnnouncementRequestDescriptor instead')
const EndUniversityAnnouncementRequest$json = {
  '1': 'EndUniversityAnnouncementRequest',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'post_id', '3': 2, '4': 1, '5': 9, '10': 'postId'},
  ],
};

/// Descriptor for `EndUniversityAnnouncementRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List endUniversityAnnouncementRequestDescriptor =
    $convert.base64Decode(
        'CiBFbmRVbml2ZXJzaXR5QW5ub3VuY2VtZW50UmVxdWVzdBIjCg11bml2ZXJzaXR5X2lkGAEgAS'
        'gJUgx1bml2ZXJzaXR5SWQSFwoHcG9zdF9pZBgCIAEoCVIGcG9zdElk');

@$core.Deprecated('Use endUniversityAnnouncementResponseDescriptor instead')
const EndUniversityAnnouncementResponse$json = {
  '1': 'EndUniversityAnnouncementResponse',
};

/// Descriptor for `EndUniversityAnnouncementResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List endUniversityAnnouncementResponseDescriptor =
    $convert.base64Decode('CiFFbmRVbml2ZXJzaXR5QW5ub3VuY2VtZW50UmVzcG9uc2U=');

@$core.Deprecated('Use universityAnnouncementsRequestDescriptor instead')
const UniversityAnnouncementsRequest$json = {
  '1': 'UniversityAnnouncementsRequest',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'post_ids', '3': 2, '4': 3, '5': 9, '10': 'postIds'},
  ],
};

/// Descriptor for `UniversityAnnouncementsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List universityAnnouncementsRequestDescriptor =
    $convert.base64Decode(
        'Ch5Vbml2ZXJzaXR5QW5ub3VuY2VtZW50c1JlcXVlc3QSIwoNdW5pdmVyc2l0eV9pZBgBIAEoCV'
        'IMdW5pdmVyc2l0eUlkEhkKCHBvc3RfaWRzGAIgAygJUgdwb3N0SWRz');

@$core.Deprecated('Use universityAnnouncementsResponseDescriptor instead')
const UniversityAnnouncementsResponse$json = {
  '1': 'UniversityAnnouncementsResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `UniversityAnnouncementsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List universityAnnouncementsResponseDescriptor =
    $convert.base64Decode(
        'Ch9Vbml2ZXJzaXR5QW5ub3VuY2VtZW50c1Jlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use universityHideTargetRequestDescriptor instead')
const UniversityHideTargetRequest$json = {
  '1': 'UniversityHideTargetRequest',
  '2': [
    {'1': 'university_id', '3': 1, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'target_type', '3': 2, '4': 1, '5': 9, '10': 'targetType'},
    {'1': 'target_id', '3': 3, '4': 1, '5': 9, '10': 'targetId'},
  ],
};

/// Descriptor for `UniversityHideTargetRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List universityHideTargetRequestDescriptor =
    $convert.base64Decode(
        'ChtVbml2ZXJzaXR5SGlkZVRhcmdldFJlcXVlc3QSIwoNdW5pdmVyc2l0eV9pZBgBIAEoCVIMdW'
        '5pdmVyc2l0eUlkEh8KC3RhcmdldF90eXBlGAIgASgJUgp0YXJnZXRUeXBlEhsKCXRhcmdldF9p'
        'ZBgDIAEoCVIIdGFyZ2V0SWQ=');

@$core.Deprecated('Use universityHideTargetResponseDescriptor instead')
const UniversityHideTargetResponse$json = {
  '1': 'UniversityHideTargetResponse',
  '2': [
    {'1': 'found', '3': 1, '4': 1, '5': 8, '10': 'found'},
    {'1': 'in_feed', '3': 2, '4': 1, '5': 8, '10': 'inFeed'},
    {'1': 'already_hidden', '3': 3, '4': 1, '5': 8, '10': 'alreadyHidden'},
    {'1': 'author_id', '3': 4, '4': 1, '5': 9, '10': 'authorId'},
    {'1': 'post_id', '3': 5, '4': 1, '5': 9, '10': 'postId'},
    {'1': 'snapshot_json', '3': 6, '4': 1, '5': 9, '10': 'snapshotJson'},
  ],
};

/// Descriptor for `UniversityHideTargetResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List universityHideTargetResponseDescriptor = $convert.base64Decode(
    'ChxVbml2ZXJzaXR5SGlkZVRhcmdldFJlc3BvbnNlEhQKBWZvdW5kGAEgASgIUgVmb3VuZBIXCg'
    'dpbl9mZWVkGAIgASgIUgZpbkZlZWQSJQoOYWxyZWFkeV9oaWRkZW4YAyABKAhSDWFscmVhZHlI'
    'aWRkZW4SGwoJYXV0aG9yX2lkGAQgASgJUghhdXRob3JJZBIXCgdwb3N0X2lkGAUgASgJUgZwb3'
    'N0SWQSIwoNc25hcHNob3RfanNvbhgGIAEoCVIMc25hcHNob3RKc29u');

const $core.Map<$core.String, $core.dynamic> ContentServiceBase$json = {
  '1': 'ContentService',
  '2': [
    {
      '1': 'CreatePost',
      '2': '.skilient.content.v1.CreatePostRequest',
      '3': '.skilient.content.v1.CreatePostResponse'
    },
    {
      '1': 'EditPost',
      '2': '.skilient.content.v1.EditPostRequest',
      '3': '.skilient.content.v1.EditPostResponse'
    },
    {
      '1': 'DeletePost',
      '2': '.skilient.content.v1.DeletePostRequest',
      '3': '.skilient.content.v1.DeletePostResponse'
    },
    {
      '1': 'VotePoll',
      '2': '.skilient.content.v1.VotePollRequest',
      '3': '.skilient.content.v1.VotePollResponse'
    },
    {
      '1': 'RsvpEvent',
      '2': '.skilient.content.v1.RsvpEventRequest',
      '3': '.skilient.content.v1.RsvpEventResponse'
    },
    {
      '1': 'PostCards',
      '2': '.skilient.content.v1.PostCardsRequest',
      '3': '.skilient.content.v1.PostCardsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'PublicPost',
      '2': '.skilient.content.v1.PublicPostRequest',
      '3': '.skilient.content.v1.PublicPostResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ListPosts',
      '2': '.skilient.content.v1.ListPostsRequest',
      '3': '.skilient.content.v1.ListPostsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'PinnedAnnouncement',
      '2': '.skilient.content.v1.PinnedAnnouncementRequest',
      '3': '.skilient.content.v1.PinnedAnnouncementResponse',
      '4': {'34': 1},
    },
    {
      '1': 'PinnedUniversityAnnouncement',
      '2': '.skilient.content.v1.PinnedUniversityAnnouncementRequest',
      '3': '.skilient.content.v1.PinnedUniversityAnnouncementResponse',
      '4': {'34': 1},
    },
    {
      '1': 'AddComment',
      '2': '.skilient.content.v1.AddCommentRequest',
      '3': '.skilient.content.v1.AddCommentResponse'
    },
    {
      '1': 'DeleteComment',
      '2': '.skilient.content.v1.DeleteCommentRequest',
      '3': '.skilient.content.v1.DeleteCommentResponse'
    },
    {
      '1': 'PinComment',
      '2': '.skilient.content.v1.PinCommentRequest',
      '3': '.skilient.content.v1.PinCommentResponse'
    },
    {
      '1': 'HidePost',
      '2': '.skilient.content.v1.HidePostRequest',
      '3': '.skilient.content.v1.HidePostResponse'
    },
    {
      '1': 'PostComments',
      '2': '.skilient.content.v1.PostCommentsRequest',
      '3': '.skilient.content.v1.PostCommentsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SurveyForPosts',
      '2': '.skilient.content.v1.SurveyForPostsRequest',
      '3': '.skilient.content.v1.SurveyForPostsResponse'
    },
    {
      '1': 'AnswerSurvey',
      '2': '.skilient.content.v1.AnswerSurveyRequest',
      '3': '.skilient.content.v1.AnswerSurveyResponse'
    },
    {
      '1': 'RecordViews',
      '2': '.skilient.content.v1.RecordViewsRequest',
      '3': '.skilient.content.v1.RecordViewsResponse'
    },
    {
      '1': 'PostInsights',
      '2': '.skilient.content.v1.PostInsightsRequest',
      '3': '.skilient.content.v1.PostInsightsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'FeedPage',
      '2': '.skilient.content.v1.FeedPageRequest',
      '3': '.skilient.content.v1.FeedPageResponse'
    },
    {
      '1': 'VisiblePosts',
      '2': '.skilient.content.v1.VisiblePostsRequest',
      '3': '.skilient.content.v1.VisiblePostsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'LinkPreviews',
      '2': '.skilient.content.v1.LinkPreviewsRequest',
      '3': '.skilient.content.v1.LinkPreviewsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'QueueLinkPreviews',
      '2': '.skilient.content.v1.QueueLinkPreviewsRequest',
      '3': '.skilient.content.v1.QueueLinkPreviewsResponse'
    },
    {
      '1': 'CanListenFeed',
      '2': '.skilient.content.v1.CanListenFeedRequest',
      '3': '.skilient.content.v1.CanListenFeedResponse',
      '4': {'34': 1},
    },
    {
      '1': 'CommentExcerpts',
      '2': '.skilient.content.v1.CommentExcerptsRequest',
      '3': '.skilient.content.v1.CommentExcerptsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ReportTargets',
      '2': '.skilient.content.v1.ReportTargetsRequest',
      '3': '.skilient.content.v1.ReportTargetsResponse'
    },
    {
      '1': 'PostUniversityAnnouncement',
      '2': '.skilient.content.v1.PostUniversityAnnouncementRequest',
      '3': '.skilient.content.v1.PostUniversityAnnouncementResponse'
    },
    {
      '1': 'EndUniversityAnnouncement',
      '2': '.skilient.content.v1.EndUniversityAnnouncementRequest',
      '3': '.skilient.content.v1.EndUniversityAnnouncementResponse'
    },
    {
      '1': 'UniversityAnnouncements',
      '2': '.skilient.content.v1.UniversityAnnouncementsRequest',
      '3': '.skilient.content.v1.UniversityAnnouncementsResponse'
    },
    {
      '1': 'UniversityHideTarget',
      '2': '.skilient.content.v1.UniversityHideTargetRequest',
      '3': '.skilient.content.v1.UniversityHideTargetResponse'
    },
  ],
};

@$core.Deprecated('Use contentServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    ContentServiceBase$messageJson = {
  '.skilient.content.v1.CreatePostRequest': CreatePostRequest$json,
  '.skilient.content.v1.Media': Media$json,
  '.skilient.content.v1.EventDetails': EventDetails$json,
  '.skilient.content.v1.PollDetails': PollDetails$json,
  '.skilient.content.v1.CreatePostResponse': CreatePostResponse$json,
  '.skilient.content.v1.EditPostRequest': EditPostRequest$json,
  '.skilient.content.v1.EditPostResponse': EditPostResponse$json,
  '.skilient.content.v1.DeletePostRequest': DeletePostRequest$json,
  '.skilient.content.v1.DeletePostResponse': DeletePostResponse$json,
  '.skilient.content.v1.VotePollRequest': VotePollRequest$json,
  '.skilient.content.v1.VotePollResponse': VotePollResponse$json,
  '.skilient.content.v1.RsvpEventRequest': RsvpEventRequest$json,
  '.skilient.content.v1.RsvpEventResponse': RsvpEventResponse$json,
  '.skilient.content.v1.PostCardsRequest': PostCardsRequest$json,
  '.skilient.content.v1.PostCardsResponse': PostCardsResponse$json,
  '.skilient.content.v1.PostCard': PostCard$json,
  '.skilient.content.v1.PostCard.Event': PostCard_Event$json,
  '.skilient.content.v1.PostCard.Poll': PostCard_Poll$json,
  '.skilient.content.v1.PostCard.PollOption': PostCard_PollOption$json,
  '.skilient.content.v1.PostCard.Link': PostCard_Link$json,
  '.skilient.content.v1.PublicPostRequest': PublicPostRequest$json,
  '.skilient.content.v1.PublicPostResponse': PublicPostResponse$json,
  '.skilient.content.v1.SurveyForPostsResponse.PublicPart':
      SurveyForPostsResponse_PublicPart$json,
  '.skilient.content.v1.PublicPostResponse.Teaser':
      PublicPostResponse_Teaser$json,
  '.skilient.content.v1.PublicPostResponse.Comment':
      PublicPostResponse_Comment$json,
  '.skilient.content.v1.ListPostsRequest': ListPostsRequest$json,
  '.skilient.content.v1.ListPostsResponse': ListPostsResponse$json,
  '.skilient.content.v1.ListPostsResponse.Entry': ListPostsResponse_Entry$json,
  '.skilient.content.v1.PinnedAnnouncementRequest':
      PinnedAnnouncementRequest$json,
  '.skilient.content.v1.PinnedAnnouncementResponse':
      PinnedAnnouncementResponse$json,
  '.skilient.content.v1.PinnedUniversityAnnouncementRequest':
      PinnedUniversityAnnouncementRequest$json,
  '.skilient.content.v1.PinnedUniversityAnnouncementResponse':
      PinnedUniversityAnnouncementResponse$json,
  '.skilient.content.v1.AddCommentRequest': AddCommentRequest$json,
  '.skilient.content.v1.AddCommentResponse': AddCommentResponse$json,
  '.skilient.content.v1.DeleteCommentRequest': DeleteCommentRequest$json,
  '.skilient.content.v1.DeleteCommentResponse': DeleteCommentResponse$json,
  '.skilient.content.v1.PinCommentRequest': PinCommentRequest$json,
  '.skilient.content.v1.PinCommentResponse': PinCommentResponse$json,
  '.skilient.content.v1.HidePostRequest': HidePostRequest$json,
  '.skilient.content.v1.HidePostResponse': HidePostResponse$json,
  '.skilient.content.v1.PostCommentsRequest': PostCommentsRequest$json,
  '.skilient.content.v1.PostCommentsResponse': PostCommentsResponse$json,
  '.skilient.content.v1.PostCommentsResponse.Comment':
      PostCommentsResponse_Comment$json,
  '.skilient.content.v1.SurveyForPostsRequest': SurveyForPostsRequest$json,
  '.skilient.content.v1.SurveyForPostsResponse': SurveyForPostsResponse$json,
  '.skilient.content.v1.SurveyForPostsResponse.Entry':
      SurveyForPostsResponse_Entry$json,
  '.skilient.content.v1.AnswerSurveyRequest': AnswerSurveyRequest$json,
  '.skilient.content.v1.AnswerSurveyResponse': AnswerSurveyResponse$json,
  '.skilient.content.v1.RecordViewsRequest': RecordViewsRequest$json,
  '.skilient.content.v1.RecordViewsResponse': RecordViewsResponse$json,
  '.skilient.content.v1.PostInsightsRequest': PostInsightsRequest$json,
  '.skilient.content.v1.PostInsightsResponse': PostInsightsResponse$json,
  '.skilient.content.v1.PostInsightsResponse.Row':
      PostInsightsResponse_Row$json,
  '.skilient.content.v1.FeedPageRequest': FeedPageRequest$json,
  '.skilient.content.v1.FeedPageResponse': FeedPageResponse$json,
  '.skilient.content.v1.FeedPageResponse.Item': FeedPageResponse_Item$json,
  '.skilient.content.v1.VisiblePostsRequest': VisiblePostsRequest$json,
  '.skilient.content.v1.VisiblePostsResponse': VisiblePostsResponse$json,
  '.skilient.content.v1.VisiblePostsResponse.Entry':
      VisiblePostsResponse_Entry$json,
  '.skilient.content.v1.LinkPreviewsRequest': LinkPreviewsRequest$json,
  '.skilient.content.v1.LinkPreviewsResponse': LinkPreviewsResponse$json,
  '.skilient.content.v1.LinkPreviewsResponse.Preview':
      LinkPreviewsResponse_Preview$json,
  '.skilient.content.v1.QueueLinkPreviewsRequest':
      QueueLinkPreviewsRequest$json,
  '.skilient.content.v1.QueueLinkPreviewsResponse':
      QueueLinkPreviewsResponse$json,
  '.skilient.content.v1.CanListenFeedRequest': CanListenFeedRequest$json,
  '.skilient.content.v1.CanListenFeedResponse': CanListenFeedResponse$json,
  '.skilient.content.v1.CommentExcerptsRequest': CommentExcerptsRequest$json,
  '.skilient.content.v1.CommentExcerptsResponse': CommentExcerptsResponse$json,
  '.skilient.content.v1.CommentExcerptsResponse.Entry':
      CommentExcerptsResponse_Entry$json,
  '.skilient.content.v1.ReportTargetsRequest': ReportTargetsRequest$json,
  '.skilient.content.v1.ReportTargetsRequest.Target':
      ReportTargetsRequest_Target$json,
  '.skilient.content.v1.ReportTargetsResponse': ReportTargetsResponse$json,
  '.skilient.content.v1.ReportTargetsResponse.Fact':
      ReportTargetsResponse_Fact$json,
  '.skilient.content.v1.PostUniversityAnnouncementRequest':
      PostUniversityAnnouncementRequest$json,
  '.skilient.content.v1.PostUniversityAnnouncementResponse':
      PostUniversityAnnouncementResponse$json,
  '.skilient.content.v1.EndUniversityAnnouncementRequest':
      EndUniversityAnnouncementRequest$json,
  '.skilient.content.v1.EndUniversityAnnouncementResponse':
      EndUniversityAnnouncementResponse$json,
  '.skilient.content.v1.UniversityAnnouncementsRequest':
      UniversityAnnouncementsRequest$json,
  '.skilient.content.v1.UniversityAnnouncementsResponse':
      UniversityAnnouncementsResponse$json,
  '.skilient.content.v1.UniversityHideTargetRequest':
      UniversityHideTargetRequest$json,
  '.skilient.content.v1.UniversityHideTargetResponse':
      UniversityHideTargetResponse$json,
};

/// Descriptor for `ContentService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List contentServiceDescriptor = $convert.base64Decode(
    'Cg5Db250ZW50U2VydmljZRJdCgpDcmVhdGVQb3N0EiYuc2tpbGllbnQuY29udGVudC52MS5Dcm'
    'VhdGVQb3N0UmVxdWVzdBonLnNraWxpZW50LmNvbnRlbnQudjEuQ3JlYXRlUG9zdFJlc3BvbnNl'
    'ElcKCEVkaXRQb3N0EiQuc2tpbGllbnQuY29udGVudC52MS5FZGl0UG9zdFJlcXVlc3QaJS5za2'
    'lsaWVudC5jb250ZW50LnYxLkVkaXRQb3N0UmVzcG9uc2USXQoKRGVsZXRlUG9zdBImLnNraWxp'
    'ZW50LmNvbnRlbnQudjEuRGVsZXRlUG9zdFJlcXVlc3QaJy5za2lsaWVudC5jb250ZW50LnYxLk'
    'RlbGV0ZVBvc3RSZXNwb25zZRJXCghWb3RlUG9sbBIkLnNraWxpZW50LmNvbnRlbnQudjEuVm90'
    'ZVBvbGxSZXF1ZXN0GiUuc2tpbGllbnQuY29udGVudC52MS5Wb3RlUG9sbFJlc3BvbnNlEloKCV'
    'JzdnBFdmVudBIlLnNraWxpZW50LmNvbnRlbnQudjEuUnN2cEV2ZW50UmVxdWVzdBomLnNraWxp'
    'ZW50LmNvbnRlbnQudjEuUnN2cEV2ZW50UmVzcG9uc2USXwoJUG9zdENhcmRzEiUuc2tpbGllbn'
    'QuY29udGVudC52MS5Qb3N0Q2FyZHNSZXF1ZXN0GiYuc2tpbGllbnQuY29udGVudC52MS5Qb3N0'
    'Q2FyZHNSZXNwb25zZSIDkAIBEmIKClB1YmxpY1Bvc3QSJi5za2lsaWVudC5jb250ZW50LnYxLl'
    'B1YmxpY1Bvc3RSZXF1ZXN0Gicuc2tpbGllbnQuY29udGVudC52MS5QdWJsaWNQb3N0UmVzcG9u'
    'c2UiA5ACARJfCglMaXN0UG9zdHMSJS5za2lsaWVudC5jb250ZW50LnYxLkxpc3RQb3N0c1JlcX'
    'Vlc3QaJi5za2lsaWVudC5jb250ZW50LnYxLkxpc3RQb3N0c1Jlc3BvbnNlIgOQAgESegoSUGlu'
    'bmVkQW5ub3VuY2VtZW50Ei4uc2tpbGllbnQuY29udGVudC52MS5QaW5uZWRBbm5vdW5jZW1lbn'
    'RSZXF1ZXN0Gi8uc2tpbGllbnQuY29udGVudC52MS5QaW5uZWRBbm5vdW5jZW1lbnRSZXNwb25z'
    'ZSIDkAIBEpgBChxQaW5uZWRVbml2ZXJzaXR5QW5ub3VuY2VtZW50Ejguc2tpbGllbnQuY29udG'
    'VudC52MS5QaW5uZWRVbml2ZXJzaXR5QW5ub3VuY2VtZW50UmVxdWVzdBo5LnNraWxpZW50LmNv'
    'bnRlbnQudjEuUGlubmVkVW5pdmVyc2l0eUFubm91bmNlbWVudFJlc3BvbnNlIgOQAgESXQoKQW'
    'RkQ29tbWVudBImLnNraWxpZW50LmNvbnRlbnQudjEuQWRkQ29tbWVudFJlcXVlc3QaJy5za2ls'
    'aWVudC5jb250ZW50LnYxLkFkZENvbW1lbnRSZXNwb25zZRJmCg1EZWxldGVDb21tZW50Eikuc2'
    'tpbGllbnQuY29udGVudC52MS5EZWxldGVDb21tZW50UmVxdWVzdBoqLnNraWxpZW50LmNvbnRl'
    'bnQudjEuRGVsZXRlQ29tbWVudFJlc3BvbnNlEl0KClBpbkNvbW1lbnQSJi5za2lsaWVudC5jb2'
    '50ZW50LnYxLlBpbkNvbW1lbnRSZXF1ZXN0Gicuc2tpbGllbnQuY29udGVudC52MS5QaW5Db21t'
    'ZW50UmVzcG9uc2USVwoISGlkZVBvc3QSJC5za2lsaWVudC5jb250ZW50LnYxLkhpZGVQb3N0Um'
    'VxdWVzdBolLnNraWxpZW50LmNvbnRlbnQudjEuSGlkZVBvc3RSZXNwb25zZRJoCgxQb3N0Q29t'
    'bWVudHMSKC5za2lsaWVudC5jb250ZW50LnYxLlBvc3RDb21tZW50c1JlcXVlc3QaKS5za2lsaW'
    'VudC5jb250ZW50LnYxLlBvc3RDb21tZW50c1Jlc3BvbnNlIgOQAgESaQoOU3VydmV5Rm9yUG9z'
    'dHMSKi5za2lsaWVudC5jb250ZW50LnYxLlN1cnZleUZvclBvc3RzUmVxdWVzdBorLnNraWxpZW'
    '50LmNvbnRlbnQudjEuU3VydmV5Rm9yUG9zdHNSZXNwb25zZRJjCgxBbnN3ZXJTdXJ2ZXkSKC5z'
    'a2lsaWVudC5jb250ZW50LnYxLkFuc3dlclN1cnZleVJlcXVlc3QaKS5za2lsaWVudC5jb250ZW'
    '50LnYxLkFuc3dlclN1cnZleVJlc3BvbnNlEmAKC1JlY29yZFZpZXdzEicuc2tpbGllbnQuY29u'
    'dGVudC52MS5SZWNvcmRWaWV3c1JlcXVlc3QaKC5za2lsaWVudC5jb250ZW50LnYxLlJlY29yZF'
    'ZpZXdzUmVzcG9uc2USaAoMUG9zdEluc2lnaHRzEiguc2tpbGllbnQuY29udGVudC52MS5Qb3N0'
    'SW5zaWdodHNSZXF1ZXN0Gikuc2tpbGllbnQuY29udGVudC52MS5Qb3N0SW5zaWdodHNSZXNwb2'
    '5zZSIDkAIBElcKCEZlZWRQYWdlEiQuc2tpbGllbnQuY29udGVudC52MS5GZWVkUGFnZVJlcXVl'
    'c3QaJS5za2lsaWVudC5jb250ZW50LnYxLkZlZWRQYWdlUmVzcG9uc2USaAoMVmlzaWJsZVBvc3'
    'RzEiguc2tpbGllbnQuY29udGVudC52MS5WaXNpYmxlUG9zdHNSZXF1ZXN0Gikuc2tpbGllbnQu'
    'Y29udGVudC52MS5WaXNpYmxlUG9zdHNSZXNwb25zZSIDkAIBEmgKDExpbmtQcmV2aWV3cxIoLn'
    'NraWxpZW50LmNvbnRlbnQudjEuTGlua1ByZXZpZXdzUmVxdWVzdBopLnNraWxpZW50LmNvbnRl'
    'bnQudjEuTGlua1ByZXZpZXdzUmVzcG9uc2UiA5ACARJyChFRdWV1ZUxpbmtQcmV2aWV3cxItLn'
    'NraWxpZW50LmNvbnRlbnQudjEuUXVldWVMaW5rUHJldmlld3NSZXF1ZXN0Gi4uc2tpbGllbnQu'
    'Y29udGVudC52MS5RdWV1ZUxpbmtQcmV2aWV3c1Jlc3BvbnNlEmsKDUNhbkxpc3RlbkZlZWQSKS'
    '5za2lsaWVudC5jb250ZW50LnYxLkNhbkxpc3RlbkZlZWRSZXF1ZXN0Giouc2tpbGllbnQuY29u'
    'dGVudC52MS5DYW5MaXN0ZW5GZWVkUmVzcG9uc2UiA5ACARJxCg9Db21tZW50RXhjZXJwdHMSKy'
    '5za2lsaWVudC5jb250ZW50LnYxLkNvbW1lbnRFeGNlcnB0c1JlcXVlc3QaLC5za2lsaWVudC5j'
    'b250ZW50LnYxLkNvbW1lbnRFeGNlcnB0c1Jlc3BvbnNlIgOQAgESZgoNUmVwb3J0VGFyZ2V0cx'
    'IpLnNraWxpZW50LmNvbnRlbnQudjEuUmVwb3J0VGFyZ2V0c1JlcXVlc3QaKi5za2lsaWVudC5j'
    'b250ZW50LnYxLlJlcG9ydFRhcmdldHNSZXNwb25zZRKNAQoaUG9zdFVuaXZlcnNpdHlBbm5vdW'
    '5jZW1lbnQSNi5za2lsaWVudC5jb250ZW50LnYxLlBvc3RVbml2ZXJzaXR5QW5ub3VuY2VtZW50'
    'UmVxdWVzdBo3LnNraWxpZW50LmNvbnRlbnQudjEuUG9zdFVuaXZlcnNpdHlBbm5vdW5jZW1lbn'
    'RSZXNwb25zZRKKAQoZRW5kVW5pdmVyc2l0eUFubm91bmNlbWVudBI1LnNraWxpZW50LmNvbnRl'
    'bnQudjEuRW5kVW5pdmVyc2l0eUFubm91bmNlbWVudFJlcXVlc3QaNi5za2lsaWVudC5jb250ZW'
    '50LnYxLkVuZFVuaXZlcnNpdHlBbm5vdW5jZW1lbnRSZXNwb25zZRKEAQoXVW5pdmVyc2l0eUFu'
    'bm91bmNlbWVudHMSMy5za2lsaWVudC5jb250ZW50LnYxLlVuaXZlcnNpdHlBbm5vdW5jZW1lbn'
    'RzUmVxdWVzdBo0LnNraWxpZW50LmNvbnRlbnQudjEuVW5pdmVyc2l0eUFubm91bmNlbWVudHNS'
    'ZXNwb25zZRJ7ChRVbml2ZXJzaXR5SGlkZVRhcmdldBIwLnNraWxpZW50LmNvbnRlbnQudjEuVW'
    '5pdmVyc2l0eUhpZGVUYXJnZXRSZXF1ZXN0GjEuc2tpbGllbnQuY29udGVudC52MS5Vbml2ZXJz'
    'aXR5SGlkZVRhcmdldFJlc3BvbnNl');
