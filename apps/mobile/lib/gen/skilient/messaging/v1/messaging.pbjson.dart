// This is a generated file - do not edit.
//
// Generated from skilient/messaging/v1/messaging.proto.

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

@$core.Deprecated('Use getOrCreateDmRequestDescriptor instead')
const GetOrCreateDmRequest$json = {
  '1': 'GetOrCreateDmRequest',
  '2': [
    {'1': 'username', '3': 1, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `GetOrCreateDmRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getOrCreateDmRequestDescriptor =
    $convert.base64Decode(
        'ChRHZXRPckNyZWF0ZURtUmVxdWVzdBIaCgh1c2VybmFtZRgBIAEoCVIIdXNlcm5hbWU=');

@$core.Deprecated('Use getOrCreateDmResponseDescriptor instead')
const GetOrCreateDmResponse$json = {
  '1': 'GetOrCreateDmResponse',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
  ],
};

/// Descriptor for `GetOrCreateDmResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getOrCreateDmResponseDescriptor = $convert.base64Decode(
    'ChVHZXRPckNyZWF0ZURtUmVzcG9uc2USGwoJdGhyZWFkX2lkGAEgASgJUgh0aHJlYWRJZA==');

@$core.Deprecated('Use myThreadsRequestDescriptor instead')
const MyThreadsRequest$json = {
  '1': 'MyThreadsRequest',
};

/// Descriptor for `MyThreadsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myThreadsRequestDescriptor =
    $convert.base64Decode('ChBNeVRocmVhZHNSZXF1ZXN0');

@$core.Deprecated('Use threadDescriptor instead')
const Thread$json = {
  '1': 'Thread',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'username', '3': 4, '4': 1, '5': 9, '10': 'username'},
    {'1': 'avatar_path', '3': 5, '4': 1, '5': 9, '10': 'avatarPath'},
    {'1': 'venture_id', '3': 6, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'last_message', '3': 7, '4': 1, '5': 9, '10': 'lastMessage'},
    {'1': 'last_message_at', '3': 8, '4': 1, '5': 9, '10': 'lastMessageAt'},
    {'1': 'last_sender_is_me', '3': 9, '4': 1, '5': 8, '10': 'lastSenderIsMe'},
    {'1': 'unread', '3': 10, '4': 1, '5': 5, '10': 'unread'},
    {'1': 'muted', '3': 11, '4': 1, '5': 8, '10': 'muted'},
    {'1': 'event_id', '3': 12, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'society_id', '3': 13, '4': 1, '5': 9, '10': 'societyId'},
    {'1': 'read_only_after', '3': 14, '4': 1, '5': 9, '10': 'readOnlyAfter'},
    {'1': 'can_moderate', '3': 15, '4': 1, '5': 8, '10': 'canModerate'},
    {'1': 'request_state', '3': 16, '4': 1, '5': 9, '10': 'requestState'},
    {'1': 'request_incoming', '3': 17, '4': 1, '5': 8, '10': 'requestIncoming'},
    {'1': 'pinned_at', '3': 18, '4': 1, '5': 9, '10': 'pinnedAt'},
    {'1': 'archived_at', '3': 19, '4': 1, '5': 9, '10': 'archivedAt'},
    {
      '1': 'other_delivered_at',
      '3': 20,
      '4': 1,
      '5': 9,
      '10': 'otherDeliveredAt'
    },
    {'1': 'other_read_at', '3': 21, '4': 1, '5': 9, '10': 'otherReadAt'},
    {'1': 'other_id', '3': 22, '4': 1, '5': 9, '10': 'otherId'},
  ],
};

/// Descriptor for `Thread`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List threadDescriptor = $convert.base64Decode(
    'CgZUaHJlYWQSDgoCaWQYASABKAlSAmlkEhIKBHR5cGUYAiABKAlSBHR5cGUSFAoFdGl0bGUYAy'
    'ABKAlSBXRpdGxlEhoKCHVzZXJuYW1lGAQgASgJUgh1c2VybmFtZRIfCgthdmF0YXJfcGF0aBgF'
    'IAEoCVIKYXZhdGFyUGF0aBIdCgp2ZW50dXJlX2lkGAYgASgJUgl2ZW50dXJlSWQSIQoMbGFzdF'
    '9tZXNzYWdlGAcgASgJUgtsYXN0TWVzc2FnZRImCg9sYXN0X21lc3NhZ2VfYXQYCCABKAlSDWxh'
    'c3RNZXNzYWdlQXQSKQoRbGFzdF9zZW5kZXJfaXNfbWUYCSABKAhSDmxhc3RTZW5kZXJJc01lEh'
    'YKBnVucmVhZBgKIAEoBVIGdW5yZWFkEhQKBW11dGVkGAsgASgIUgVtdXRlZBIZCghldmVudF9p'
    'ZBgMIAEoCVIHZXZlbnRJZBIdCgpzb2NpZXR5X2lkGA0gASgJUglzb2NpZXR5SWQSJgoPcmVhZF'
    '9vbmx5X2FmdGVyGA4gASgJUg1yZWFkT25seUFmdGVyEiEKDGNhbl9tb2RlcmF0ZRgPIAEoCFIL'
    'Y2FuTW9kZXJhdGUSIwoNcmVxdWVzdF9zdGF0ZRgQIAEoCVIMcmVxdWVzdFN0YXRlEikKEHJlcX'
    'Vlc3RfaW5jb21pbmcYESABKAhSD3JlcXVlc3RJbmNvbWluZxIbCglwaW5uZWRfYXQYEiABKAlS'
    'CHBpbm5lZEF0Eh8KC2FyY2hpdmVkX2F0GBMgASgJUgphcmNoaXZlZEF0EiwKEm90aGVyX2RlbG'
    'l2ZXJlZF9hdBgUIAEoCVIQb3RoZXJEZWxpdmVyZWRBdBIiCg1vdGhlcl9yZWFkX2F0GBUgASgJ'
    'UgtvdGhlclJlYWRBdBIZCghvdGhlcl9pZBgWIAEoCVIHb3RoZXJJZA==');

@$core.Deprecated('Use myThreadsResponseDescriptor instead')
const MyThreadsResponse$json = {
  '1': 'MyThreadsResponse',
  '2': [
    {
      '1': 'threads',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.messaging.v1.Thread',
      '10': 'threads'
    },
  ],
};

/// Descriptor for `MyThreadsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myThreadsResponseDescriptor = $convert.base64Decode(
    'ChFNeVRocmVhZHNSZXNwb25zZRI3Cgd0aHJlYWRzGAEgAygLMh0uc2tpbGllbnQubWVzc2FnaW'
    '5nLnYxLlRocmVhZFIHdGhyZWFkcw==');

@$core.Deprecated('Use getThreadRequestDescriptor instead')
const GetThreadRequest$json = {
  '1': 'GetThreadRequest',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
  ],
};

/// Descriptor for `GetThreadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getThreadRequestDescriptor = $convert.base64Decode(
    'ChBHZXRUaHJlYWRSZXF1ZXN0EhsKCXRocmVhZF9pZBgBIAEoCVIIdGhyZWFkSWQ=');

@$core.Deprecated('Use getThreadResponseDescriptor instead')
const GetThreadResponse$json = {
  '1': 'GetThreadResponse',
  '2': [
    {
      '1': 'thread',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.skilient.messaging.v1.Thread',
      '10': 'thread'
    },
    {'1': 'can_pin', '3': 2, '4': 1, '5': 8, '10': 'canPin'},
  ],
};

/// Descriptor for `GetThreadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getThreadResponseDescriptor = $convert.base64Decode(
    'ChFHZXRUaHJlYWRSZXNwb25zZRI1CgZ0aHJlYWQYASABKAsyHS5za2lsaWVudC5tZXNzYWdpbm'
    'cudjEuVGhyZWFkUgZ0aHJlYWQSFwoHY2FuX3BpbhgCIAEoCFIGY2FuUGlu');

@$core.Deprecated('Use imageLinksRequestDescriptor instead')
const ImageLinksRequest$json = {
  '1': 'ImageLinksRequest',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
    {'1': 'paths', '3': 2, '4': 3, '5': 9, '10': 'paths'},
  ],
};

/// Descriptor for `ImageLinksRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List imageLinksRequestDescriptor = $convert.base64Decode(
    'ChFJbWFnZUxpbmtzUmVxdWVzdBIbCgl0aHJlYWRfaWQYASABKAlSCHRocmVhZElkEhQKBXBhdG'
    'hzGAIgAygJUgVwYXRocw==');

@$core.Deprecated('Use imageLinksResponseDescriptor instead')
const ImageLinksResponse$json = {
  '1': 'ImageLinksResponse',
  '2': [
    {
      '1': 'links',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.messaging.v1.ImageLinksResponse.Link',
      '10': 'links'
    },
  ],
  '3': [ImageLinksResponse_Link$json],
};

@$core.Deprecated('Use imageLinksResponseDescriptor instead')
const ImageLinksResponse_Link$json = {
  '1': 'Link',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'url', '3': 2, '4': 1, '5': 9, '10': 'url'},
  ],
};

/// Descriptor for `ImageLinksResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List imageLinksResponseDescriptor = $convert.base64Decode(
    'ChJJbWFnZUxpbmtzUmVzcG9uc2USRAoFbGlua3MYASADKAsyLi5za2lsaWVudC5tZXNzYWdpbm'
    'cudjEuSW1hZ2VMaW5rc1Jlc3BvbnNlLkxpbmtSBWxpbmtzGiwKBExpbmsSEgoEcGF0aBgBIAEo'
    'CVIEcGF0aBIQCgN1cmwYAiABKAlSA3VybA==');

@$core.Deprecated('Use reactionSummaryRequestDescriptor instead')
const ReactionSummaryRequest$json = {
  '1': 'ReactionSummaryRequest',
  '2': [
    {'1': 'message_ids', '3': 1, '4': 3, '5': 9, '10': 'messageIds'},
  ],
};

/// Descriptor for `ReactionSummaryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reactionSummaryRequestDescriptor =
    $convert.base64Decode(
        'ChZSZWFjdGlvblN1bW1hcnlSZXF1ZXN0Eh8KC21lc3NhZ2VfaWRzGAEgAygJUgptZXNzYWdlSW'
        'Rz');

@$core.Deprecated('Use reactionSummaryResponseDescriptor instead')
const ReactionSummaryResponse$json = {
  '1': 'ReactionSummaryResponse',
  '2': [
    {
      '1': 'messages',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.messaging.v1.ReactionSummaryResponse.Entry',
      '10': 'messages'
    },
  ],
  '3': [ReactionSummaryResponse_Entry$json],
};

@$core.Deprecated('Use reactionSummaryResponseDescriptor instead')
const ReactionSummaryResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'message_id', '3': 1, '4': 1, '5': 9, '10': 'messageId'},
    {
      '1': 'reactions',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.messaging.v1.Reaction',
      '10': 'reactions'
    },
  ],
};

/// Descriptor for `ReactionSummaryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reactionSummaryResponseDescriptor = $convert.base64Decode(
    'ChdSZWFjdGlvblN1bW1hcnlSZXNwb25zZRJQCghtZXNzYWdlcxgBIAMoCzI0LnNraWxpZW50Lm'
    '1lc3NhZ2luZy52MS5SZWFjdGlvblN1bW1hcnlSZXNwb25zZS5FbnRyeVIIbWVzc2FnZXMaZQoF'
    'RW50cnkSHQoKbWVzc2FnZV9pZBgBIAEoCVIJbWVzc2FnZUlkEj0KCXJlYWN0aW9ucxgCIAMoCz'
    'IfLnNraWxpZW50Lm1lc3NhZ2luZy52MS5SZWFjdGlvblIJcmVhY3Rpb25z');

@$core.Deprecated('Use unreadChatCountRequestDescriptor instead')
const UnreadChatCountRequest$json = {
  '1': 'UnreadChatCountRequest',
};

/// Descriptor for `UnreadChatCountRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List unreadChatCountRequestDescriptor =
    $convert.base64Decode('ChZVbnJlYWRDaGF0Q291bnRSZXF1ZXN0');

@$core.Deprecated('Use unreadChatCountResponseDescriptor instead')
const UnreadChatCountResponse$json = {
  '1': 'UnreadChatCountResponse',
  '2': [
    {'1': 'count', '3': 1, '4': 1, '5': 5, '10': 'count'},
  ],
};

/// Descriptor for `UnreadChatCountResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List unreadChatCountResponseDescriptor =
    $convert.base64Decode(
        'ChdVbnJlYWRDaGF0Q291bnRSZXNwb25zZRIUCgVjb3VudBgBIAEoBVIFY291bnQ=');

@$core.Deprecated('Use ventureChatRequestDescriptor instead')
const VentureChatRequest$json = {
  '1': 'VentureChatRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
  ],
};

/// Descriptor for `VentureChatRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ventureChatRequestDescriptor =
    $convert.base64Decode(
        'ChJWZW50dXJlQ2hhdFJlcXVlc3QSHQoKdmVudHVyZV9pZBgBIAEoCVIJdmVudHVyZUlk');

@$core.Deprecated('Use ventureChatResponseDescriptor instead')
const VentureChatResponse$json = {
  '1': 'VentureChatResponse',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
  ],
};

/// Descriptor for `VentureChatResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ventureChatResponseDescriptor =
    $convert.base64Decode(
        'ChNWZW50dXJlQ2hhdFJlc3BvbnNlEhsKCXRocmVhZF9pZBgBIAEoCVIIdGhyZWFkSWQ=');

@$core.Deprecated('Use eventChatRequestDescriptor instead')
const EventChatRequest$json = {
  '1': 'EventChatRequest',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
  ],
};

/// Descriptor for `EventChatRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventChatRequestDescriptor = $convert.base64Decode(
    'ChBFdmVudENoYXRSZXF1ZXN0EhkKCGV2ZW50X2lkGAEgASgJUgdldmVudElk');

@$core.Deprecated('Use eventChatResponseDescriptor instead')
const EventChatResponse$json = {
  '1': 'EventChatResponse',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
  ],
};

/// Descriptor for `EventChatResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventChatResponseDescriptor = $convert.base64Decode(
    'ChFFdmVudENoYXRSZXNwb25zZRIbCgl0aHJlYWRfaWQYASABKAlSCHRocmVhZElk');

@$core.Deprecated('Use societyChatRequestDescriptor instead')
const SocietyChatRequest$json = {
  '1': 'SocietyChatRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
  ],
};

/// Descriptor for `SocietyChatRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyChatRequestDescriptor =
    $convert.base64Decode(
        'ChJTb2NpZXR5Q2hhdFJlcXVlc3QSHQoKc29jaWV0eV9pZBgBIAEoCVIJc29jaWV0eUlk');

@$core.Deprecated('Use societyChatResponseDescriptor instead')
const SocietyChatResponse$json = {
  '1': 'SocietyChatResponse',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
  ],
};

/// Descriptor for `SocietyChatResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyChatResponseDescriptor =
    $convert.base64Decode(
        'ChNTb2NpZXR5Q2hhdFJlc3BvbnNlEhsKCXRocmVhZF9pZBgBIAEoCVIIdGhyZWFkSWQ=');

@$core.Deprecated('Use leaveThreadRequestDescriptor instead')
const LeaveThreadRequest$json = {
  '1': 'LeaveThreadRequest',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
  ],
};

/// Descriptor for `LeaveThreadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List leaveThreadRequestDescriptor =
    $convert.base64Decode(
        'ChJMZWF2ZVRocmVhZFJlcXVlc3QSGwoJdGhyZWFkX2lkGAEgASgJUgh0aHJlYWRJZA==');

@$core.Deprecated('Use leaveThreadResponseDescriptor instead')
const LeaveThreadResponse$json = {
  '1': 'LeaveThreadResponse',
};

/// Descriptor for `LeaveThreadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List leaveThreadResponseDescriptor =
    $convert.base64Decode('ChNMZWF2ZVRocmVhZFJlc3BvbnNl');

@$core.Deprecated('Use moderateThreadRequestDescriptor instead')
const ModerateThreadRequest$json = {
  '1': 'ModerateThreadRequest',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
    {'1': 'action', '3': 2, '4': 1, '5': 9, '10': 'action'},
    {'1': 'message_id', '3': 3, '4': 1, '5': 9, '10': 'messageId'},
    {'1': 'user_id', '3': 4, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'hours', '3': 5, '4': 1, '5': 5, '10': 'hours'},
  ],
};

/// Descriptor for `ModerateThreadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List moderateThreadRequestDescriptor = $convert.base64Decode(
    'ChVNb2RlcmF0ZVRocmVhZFJlcXVlc3QSGwoJdGhyZWFkX2lkGAEgASgJUgh0aHJlYWRJZBIWCg'
    'ZhY3Rpb24YAiABKAlSBmFjdGlvbhIdCgptZXNzYWdlX2lkGAMgASgJUgltZXNzYWdlSWQSFwoH'
    'dXNlcl9pZBgEIAEoCVIGdXNlcklkEhQKBWhvdXJzGAUgASgFUgVob3Vycw==');

@$core.Deprecated('Use moderateThreadResponseDescriptor instead')
const ModerateThreadResponse$json = {
  '1': 'ModerateThreadResponse',
};

/// Descriptor for `ModerateThreadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List moderateThreadResponseDescriptor =
    $convert.base64Decode('ChZNb2RlcmF0ZVRocmVhZFJlc3BvbnNl');

@$core.Deprecated('Use threadPeopleRequestDescriptor instead')
const ThreadPeopleRequest$json = {
  '1': 'ThreadPeopleRequest',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
  ],
};

/// Descriptor for `ThreadPeopleRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List threadPeopleRequestDescriptor =
    $convert.base64Decode(
        'ChNUaHJlYWRQZW9wbGVSZXF1ZXN0EhsKCXRocmVhZF9pZBgBIAEoCVIIdGhyZWFkSWQ=');

@$core.Deprecated('Use threadPeopleResponseDescriptor instead')
const ThreadPeopleResponse$json = {
  '1': 'ThreadPeopleResponse',
  '2': [
    {
      '1': 'people',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.messaging.v1.ThreadPeopleResponse.Person',
      '10': 'people'
    },
  ],
  '3': [ThreadPeopleResponse_Person$json],
};

@$core.Deprecated('Use threadPeopleResponseDescriptor instead')
const ThreadPeopleResponse_Person$json = {
  '1': 'Person',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'username', '3': 3, '4': 1, '5': 9, '10': 'username'},
    {'1': 'avatar_path', '3': 4, '4': 1, '5': 9, '10': 'avatarPath'},
    {'1': 'blocked', '3': 5, '4': 1, '5': 8, '10': 'blocked'},
    {'1': 'is_me', '3': 6, '4': 1, '5': 8, '10': 'isMe'},
  ],
};

/// Descriptor for `ThreadPeopleResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List threadPeopleResponseDescriptor = $convert.base64Decode(
    'ChRUaHJlYWRQZW9wbGVSZXNwb25zZRJKCgZwZW9wbGUYASADKAsyMi5za2lsaWVudC5tZXNzYW'
    'dpbmcudjEuVGhyZWFkUGVvcGxlUmVzcG9uc2UuUGVyc29uUgZwZW9wbGUaoQEKBlBlcnNvbhIX'
    'Cgd1c2VyX2lkGAEgASgJUgZ1c2VySWQSEgoEbmFtZRgCIAEoCVIEbmFtZRIaCgh1c2VybmFtZR'
    'gDIAEoCVIIdXNlcm5hbWUSHwoLYXZhdGFyX3BhdGgYBCABKAlSCmF2YXRhclBhdGgSGAoHYmxv'
    'Y2tlZBgFIAEoCFIHYmxvY2tlZBITCgVpc19tZRgGIAEoCFIEaXNNZQ==');

@$core.Deprecated('Use muteThreadRequestDescriptor instead')
const MuteThreadRequest$json = {
  '1': 'MuteThreadRequest',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
    {'1': 'hours', '3': 2, '4': 1, '5': 5, '10': 'hours'},
  ],
};

/// Descriptor for `MuteThreadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List muteThreadRequestDescriptor = $convert.base64Decode(
    'ChFNdXRlVGhyZWFkUmVxdWVzdBIbCgl0aHJlYWRfaWQYASABKAlSCHRocmVhZElkEhQKBWhvdX'
    'JzGAIgASgFUgVob3Vycw==');

@$core.Deprecated('Use muteThreadResponseDescriptor instead')
const MuteThreadResponse$json = {
  '1': 'MuteThreadResponse',
};

/// Descriptor for `MuteThreadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List muteThreadResponseDescriptor =
    $convert.base64Decode('ChJNdXRlVGhyZWFkUmVzcG9uc2U=');

@$core.Deprecated('Use markThreadReadRequestDescriptor instead')
const MarkThreadReadRequest$json = {
  '1': 'MarkThreadReadRequest',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
  ],
};

/// Descriptor for `MarkThreadReadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markThreadReadRequestDescriptor = $convert.base64Decode(
    'ChVNYXJrVGhyZWFkUmVhZFJlcXVlc3QSGwoJdGhyZWFkX2lkGAEgASgJUgh0aHJlYWRJZA==');

@$core.Deprecated('Use markThreadReadResponseDescriptor instead')
const MarkThreadReadResponse$json = {
  '1': 'MarkThreadReadResponse',
  '2': [
    {'1': 'unread_total', '3': 1, '4': 1, '5': 5, '10': 'unreadTotal'},
  ],
};

/// Descriptor for `MarkThreadReadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markThreadReadResponseDescriptor =
    $convert.base64Decode(
        'ChZNYXJrVGhyZWFkUmVhZFJlc3BvbnNlEiEKDHVucmVhZF90b3RhbBgBIAEoBVILdW5yZWFkVG'
        '90YWw=');

@$core.Deprecated('Use dmReceiptRequestDescriptor instead')
const DmReceiptRequest$json = {
  '1': 'DmReceiptRequest',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
  ],
};

/// Descriptor for `DmReceiptRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dmReceiptRequestDescriptor = $convert.base64Decode(
    'ChBEbVJlY2VpcHRSZXF1ZXN0EhsKCXRocmVhZF9pZBgBIAEoCVIIdGhyZWFkSWQ=');

@$core.Deprecated('Use dmReceiptResponseDescriptor instead')
const DmReceiptResponse$json = {
  '1': 'DmReceiptResponse',
  '2': [
    {'1': 'read_at', '3': 1, '4': 1, '5': 9, '10': 'readAt'},
  ],
};

/// Descriptor for `DmReceiptResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dmReceiptResponseDescriptor = $convert.base64Decode(
    'ChFEbVJlY2VpcHRSZXNwb25zZRIXCgdyZWFkX2F0GAEgASgJUgZyZWFkQXQ=');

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

@$core.Deprecated('Use sendMessageRequestDescriptor instead')
const SendMessageRequest$json = {
  '1': 'SendMessageRequest',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
    {'1': 'body', '3': 2, '4': 1, '5': 9, '10': 'body'},
    {
      '1': 'media',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.skilient.messaging.v1.Media',
      '10': 'media'
    },
    {'1': 'reply_to_id', '3': 4, '4': 1, '5': 9, '10': 'replyToId'},
  ],
};

/// Descriptor for `SendMessageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendMessageRequestDescriptor = $convert.base64Decode(
    'ChJTZW5kTWVzc2FnZVJlcXVlc3QSGwoJdGhyZWFkX2lkGAEgASgJUgh0aHJlYWRJZBISCgRib2'
    'R5GAIgASgJUgRib2R5EjIKBW1lZGlhGAMgASgLMhwuc2tpbGllbnQubWVzc2FnaW5nLnYxLk1l'
    'ZGlhUgVtZWRpYRIeCgtyZXBseV90b19pZBgEIAEoCVIJcmVwbHlUb0lk');

@$core.Deprecated('Use sendMessageResponseDescriptor instead')
const SendMessageResponse$json = {
  '1': 'SendMessageResponse',
  '2': [
    {'1': 'message_id', '3': 1, '4': 1, '5': 9, '10': 'messageId'},
  ],
};

/// Descriptor for `SendMessageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendMessageResponseDescriptor = $convert.base64Decode(
    'ChNTZW5kTWVzc2FnZVJlc3BvbnNlEh0KCm1lc3NhZ2VfaWQYASABKAlSCW1lc3NhZ2VJZA==');

@$core.Deprecated('Use editMessageRequestDescriptor instead')
const EditMessageRequest$json = {
  '1': 'EditMessageRequest',
  '2': [
    {'1': 'message_id', '3': 1, '4': 1, '5': 9, '10': 'messageId'},
    {'1': 'body', '3': 2, '4': 1, '5': 9, '10': 'body'},
  ],
};

/// Descriptor for `EditMessageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List editMessageRequestDescriptor = $convert.base64Decode(
    'ChJFZGl0TWVzc2FnZVJlcXVlc3QSHQoKbWVzc2FnZV9pZBgBIAEoCVIJbWVzc2FnZUlkEhIKBG'
    'JvZHkYAiABKAlSBGJvZHk=');

@$core.Deprecated('Use editMessageResponseDescriptor instead')
const EditMessageResponse$json = {
  '1': 'EditMessageResponse',
};

/// Descriptor for `EditMessageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List editMessageResponseDescriptor =
    $convert.base64Decode('ChNFZGl0TWVzc2FnZVJlc3BvbnNl');

@$core.Deprecated('Use deleteMessageRequestDescriptor instead')
const DeleteMessageRequest$json = {
  '1': 'DeleteMessageRequest',
  '2': [
    {'1': 'message_id', '3': 1, '4': 1, '5': 9, '10': 'messageId'},
  ],
};

/// Descriptor for `DeleteMessageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteMessageRequestDescriptor = $convert.base64Decode(
    'ChREZWxldGVNZXNzYWdlUmVxdWVzdBIdCgptZXNzYWdlX2lkGAEgASgJUgltZXNzYWdlSWQ=');

@$core.Deprecated('Use deleteMessageResponseDescriptor instead')
const DeleteMessageResponse$json = {
  '1': 'DeleteMessageResponse',
  '2': [
    {'1': 'media_path', '3': 1, '4': 1, '5': 9, '10': 'mediaPath'},
  ],
};

/// Descriptor for `DeleteMessageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteMessageResponseDescriptor = $convert.base64Decode(
    'ChVEZWxldGVNZXNzYWdlUmVzcG9uc2USHQoKbWVkaWFfcGF0aBgBIAEoCVIJbWVkaWFQYXRo');

@$core.Deprecated('Use threadMessagesRequestDescriptor instead')
const ThreadMessagesRequest$json = {
  '1': 'ThreadMessagesRequest',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
    {'1': 'before', '3': 2, '4': 1, '5': 9, '10': 'before'},
    {'1': 'limit', '3': 3, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `ThreadMessagesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List threadMessagesRequestDescriptor = $convert.base64Decode(
    'ChVUaHJlYWRNZXNzYWdlc1JlcXVlc3QSGwoJdGhyZWFkX2lkGAEgASgJUgh0aHJlYWRJZBIWCg'
    'ZiZWZvcmUYAiABKAlSBmJlZm9yZRIUCgVsaW1pdBgDIAEoBVIFbGltaXQ=');

@$core.Deprecated('Use reactionDescriptor instead')
const Reaction$json = {
  '1': 'Reaction',
  '2': [
    {'1': 'emoji', '3': 1, '4': 1, '5': 9, '10': 'emoji'},
    {'1': 'count', '3': 2, '4': 1, '5': 5, '10': 'count'},
    {'1': 'mine', '3': 3, '4': 1, '5': 8, '10': 'mine'},
  ],
};

/// Descriptor for `Reaction`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reactionDescriptor = $convert.base64Decode(
    'CghSZWFjdGlvbhIUCgVlbW9qaRgBIAEoCVIFZW1vamkSFAoFY291bnQYAiABKAVSBWNvdW50Eh'
    'IKBG1pbmUYAyABKAhSBG1pbmU=');

@$core.Deprecated('Use messageDescriptor instead')
const Message$json = {
  '1': 'Message',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'sender_id', '3': 2, '4': 1, '5': 9, '10': 'senderId'},
    {'1': 'body', '3': 3, '4': 1, '5': 9, '10': 'body'},
    {
      '1': 'media',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.skilient.messaging.v1.Media',
      '10': 'media'
    },
    {'1': 'created_at', '3': 5, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'edited_at', '3': 6, '4': 1, '5': 9, '10': 'editedAt'},
    {'1': 'deleted', '3': 7, '4': 1, '5': 8, '10': 'deleted'},
    {'1': 'reply_to_id', '3': 8, '4': 1, '5': 9, '10': 'replyToId'},
    {'1': 'reply_sender_id', '3': 9, '4': 1, '5': 9, '10': 'replySenderId'},
    {'1': 'reply_excerpt', '3': 10, '4': 1, '5': 9, '10': 'replyExcerpt'},
    {
      '1': 'reactions',
      '3': 11,
      '4': 3,
      '5': 11,
      '6': '.skilient.messaging.v1.Reaction',
      '10': 'reactions'
    },
    {'1': 'pinned', '3': 12, '4': 1, '5': 8, '10': 'pinned'},
    {
      '1': 'link',
      '3': 13,
      '4': 1,
      '5': 11,
      '6': '.skilient.messaging.v1.Message.Link',
      '10': 'link'
    },
    {'1': 'shared_post_id', '3': 14, '4': 1, '5': 9, '10': 'sharedPostId'},
    {'1': 'shared', '3': 15, '4': 1, '5': 8, '10': 'shared'},
  ],
  '3': [Message_Link$json],
};

@$core.Deprecated('Use messageDescriptor instead')
const Message_Link$json = {
  '1': 'Link',
  '2': [
    {'1': 'url', '3': 1, '4': 1, '5': 9, '10': 'url'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'description', '3': 3, '4': 1, '5': 9, '10': 'description'},
    {'1': 'site_name', '3': 4, '4': 1, '5': 9, '10': 'siteName'},
  ],
};

/// Descriptor for `Message`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List messageDescriptor = $convert.base64Decode(
    'CgdNZXNzYWdlEg4KAmlkGAEgASgJUgJpZBIbCglzZW5kZXJfaWQYAiABKAlSCHNlbmRlcklkEh'
    'IKBGJvZHkYAyABKAlSBGJvZHkSMgoFbWVkaWEYBCABKAsyHC5za2lsaWVudC5tZXNzYWdpbmcu'
    'djEuTWVkaWFSBW1lZGlhEh0KCmNyZWF0ZWRfYXQYBSABKAlSCWNyZWF0ZWRBdBIbCgllZGl0ZW'
    'RfYXQYBiABKAlSCGVkaXRlZEF0EhgKB2RlbGV0ZWQYByABKAhSB2RlbGV0ZWQSHgoLcmVwbHlf'
    'dG9faWQYCCABKAlSCXJlcGx5VG9JZBImCg9yZXBseV9zZW5kZXJfaWQYCSABKAlSDXJlcGx5U2'
    'VuZGVySWQSIwoNcmVwbHlfZXhjZXJwdBgKIAEoCVIMcmVwbHlFeGNlcnB0Ej0KCXJlYWN0aW9u'
    'cxgLIAMoCzIfLnNraWxpZW50Lm1lc3NhZ2luZy52MS5SZWFjdGlvblIJcmVhY3Rpb25zEhYKBn'
    'Bpbm5lZBgMIAEoCFIGcGlubmVkEjcKBGxpbmsYDSABKAsyIy5za2lsaWVudC5tZXNzYWdpbmcu'
    'djEuTWVzc2FnZS5MaW5rUgRsaW5rEiQKDnNoYXJlZF9wb3N0X2lkGA4gASgJUgxzaGFyZWRQb3'
    'N0SWQSFgoGc2hhcmVkGA8gASgIUgZzaGFyZWQabQoETGluaxIQCgN1cmwYASABKAlSA3VybBIU'
    'CgV0aXRsZRgCIAEoCVIFdGl0bGUSIAoLZGVzY3JpcHRpb24YAyABKAlSC2Rlc2NyaXB0aW9uEh'
    'sKCXNpdGVfbmFtZRgEIAEoCVIIc2l0ZU5hbWU=');

@$core.Deprecated('Use threadMessagesResponseDescriptor instead')
const ThreadMessagesResponse$json = {
  '1': 'ThreadMessagesResponse',
  '2': [
    {
      '1': 'messages',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.messaging.v1.Message',
      '10': 'messages'
    },
  ],
};

/// Descriptor for `ThreadMessagesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List threadMessagesResponseDescriptor =
    $convert.base64Decode(
        'ChZUaHJlYWRNZXNzYWdlc1Jlc3BvbnNlEjoKCG1lc3NhZ2VzGAEgAygLMh4uc2tpbGllbnQubW'
        'Vzc2FnaW5nLnYxLk1lc3NhZ2VSCG1lc3NhZ2Vz');

@$core.Deprecated('Use toggleReactionRequestDescriptor instead')
const ToggleReactionRequest$json = {
  '1': 'ToggleReactionRequest',
  '2': [
    {'1': 'message_id', '3': 1, '4': 1, '5': 9, '10': 'messageId'},
    {'1': 'emoji', '3': 2, '4': 1, '5': 9, '10': 'emoji'},
  ],
};

/// Descriptor for `ToggleReactionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleReactionRequestDescriptor = $convert.base64Decode(
    'ChVUb2dnbGVSZWFjdGlvblJlcXVlc3QSHQoKbWVzc2FnZV9pZBgBIAEoCVIJbWVzc2FnZUlkEh'
    'QKBWVtb2ppGAIgASgJUgVlbW9qaQ==');

@$core.Deprecated('Use toggleReactionResponseDescriptor instead')
const ToggleReactionResponse$json = {
  '1': 'ToggleReactionResponse',
  '2': [
    {'1': 'on', '3': 1, '4': 1, '5': 8, '10': 'on'},
  ],
};

/// Descriptor for `ToggleReactionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleReactionResponseDescriptor = $convert
    .base64Decode('ChZUb2dnbGVSZWFjdGlvblJlc3BvbnNlEg4KAm9uGAEgASgIUgJvbg==');

@$core.Deprecated('Use pinMessageRequestDescriptor instead')
const PinMessageRequest$json = {
  '1': 'PinMessageRequest',
  '2': [
    {'1': 'message_id', '3': 1, '4': 1, '5': 9, '10': 'messageId'},
    {'1': 'pin', '3': 2, '4': 1, '5': 8, '10': 'pin'},
  ],
};

/// Descriptor for `PinMessageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pinMessageRequestDescriptor = $convert.base64Decode(
    'ChFQaW5NZXNzYWdlUmVxdWVzdBIdCgptZXNzYWdlX2lkGAEgASgJUgltZXNzYWdlSWQSEAoDcG'
    'luGAIgASgIUgNwaW4=');

@$core.Deprecated('Use pinMessageResponseDescriptor instead')
const PinMessageResponse$json = {
  '1': 'PinMessageResponse',
};

/// Descriptor for `PinMessageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pinMessageResponseDescriptor =
    $convert.base64Decode('ChJQaW5NZXNzYWdlUmVzcG9uc2U=');

@$core.Deprecated('Use threadPinsRequestDescriptor instead')
const ThreadPinsRequest$json = {
  '1': 'ThreadPinsRequest',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
  ],
};

/// Descriptor for `ThreadPinsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List threadPinsRequestDescriptor = $convert.base64Decode(
    'ChFUaHJlYWRQaW5zUmVxdWVzdBIbCgl0aHJlYWRfaWQYASABKAlSCHRocmVhZElk');

@$core.Deprecated('Use threadPinsResponseDescriptor instead')
const ThreadPinsResponse$json = {
  '1': 'ThreadPinsResponse',
  '2': [
    {
      '1': 'pins',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.messaging.v1.ThreadPinsResponse.Pin',
      '10': 'pins'
    },
  ],
  '3': [ThreadPinsResponse_Pin$json],
};

@$core.Deprecated('Use threadPinsResponseDescriptor instead')
const ThreadPinsResponse_Pin$json = {
  '1': 'Pin',
  '2': [
    {'1': 'message_id', '3': 1, '4': 1, '5': 9, '10': 'messageId'},
    {'1': 'sender_id', '3': 2, '4': 1, '5': 9, '10': 'senderId'},
    {'1': 'excerpt', '3': 3, '4': 1, '5': 9, '10': 'excerpt'},
    {'1': 'pinned_at', '3': 4, '4': 1, '5': 9, '10': 'pinnedAt'},
  ],
};

/// Descriptor for `ThreadPinsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List threadPinsResponseDescriptor = $convert.base64Decode(
    'ChJUaHJlYWRQaW5zUmVzcG9uc2USQQoEcGlucxgBIAMoCzItLnNraWxpZW50Lm1lc3NhZ2luZy'
    '52MS5UaHJlYWRQaW5zUmVzcG9uc2UuUGluUgRwaW5zGngKA1BpbhIdCgptZXNzYWdlX2lkGAEg'
    'ASgJUgltZXNzYWdlSWQSGwoJc2VuZGVyX2lkGAIgASgJUghzZW5kZXJJZBIYCgdleGNlcnB0GA'
    'MgASgJUgdleGNlcnB0EhsKCXBpbm5lZF9hdBgEIAEoCVIIcGlubmVkQXQ=');

@$core.Deprecated('Use searchChatsRequestDescriptor instead')
const SearchChatsRequest$json = {
  '1': 'SearchChatsRequest',
  '2': [
    {'1': 'q', '3': 1, '4': 1, '5': 9, '10': 'q'},
    {'1': 'thread_id', '3': 2, '4': 1, '5': 9, '10': 'threadId'},
  ],
};

/// Descriptor for `SearchChatsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchChatsRequestDescriptor = $convert.base64Decode(
    'ChJTZWFyY2hDaGF0c1JlcXVlc3QSDAoBcRgBIAEoCVIBcRIbCgl0aHJlYWRfaWQYAiABKAlSCH'
    'RocmVhZElk');

@$core.Deprecated('Use searchChatsResponseDescriptor instead')
const SearchChatsResponse$json = {
  '1': 'SearchChatsResponse',
  '2': [
    {
      '1': 'hits',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.messaging.v1.SearchChatsResponse.Hit',
      '10': 'hits'
    },
  ],
  '3': [SearchChatsResponse_Hit$json],
};

@$core.Deprecated('Use searchChatsResponseDescriptor instead')
const SearchChatsResponse_Hit$json = {
  '1': 'Hit',
  '2': [
    {'1': 'message_id', '3': 1, '4': 1, '5': 9, '10': 'messageId'},
    {'1': 'thread_id', '3': 2, '4': 1, '5': 9, '10': 'threadId'},
    {'1': 'thread_title', '3': 3, '4': 1, '5': 9, '10': 'threadTitle'},
    {'1': 'sender_name', '3': 4, '4': 1, '5': 9, '10': 'senderName'},
    {'1': 'excerpt', '3': 5, '4': 1, '5': 9, '10': 'excerpt'},
    {'1': 'created_at', '3': 6, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `SearchChatsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchChatsResponseDescriptor = $convert.base64Decode(
    'ChNTZWFyY2hDaGF0c1Jlc3BvbnNlEkIKBGhpdHMYASADKAsyLi5za2lsaWVudC5tZXNzYWdpbm'
    'cudjEuU2VhcmNoQ2hhdHNSZXNwb25zZS5IaXRSBGhpdHMavgEKA0hpdBIdCgptZXNzYWdlX2lk'
    'GAEgASgJUgltZXNzYWdlSWQSGwoJdGhyZWFkX2lkGAIgASgJUgh0aHJlYWRJZBIhCgx0aHJlYW'
    'RfdGl0bGUYAyABKAlSC3RocmVhZFRpdGxlEh8KC3NlbmRlcl9uYW1lGAQgASgJUgpzZW5kZXJO'
    'YW1lEhgKB2V4Y2VycHQYBSABKAlSB2V4Y2VycHQSHQoKY3JlYXRlZF9hdBgGIAEoCVIJY3JlYX'
    'RlZEF0');

@$core.Deprecated('Use shareTargetsRequestDescriptor instead')
const ShareTargetsRequest$json = {
  '1': 'ShareTargetsRequest',
  '2': [
    {'1': 'q', '3': 1, '4': 1, '5': 9, '10': 'q'},
  ],
};

/// Descriptor for `ShareTargetsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List shareTargetsRequestDescriptor =
    $convert.base64Decode('ChNTaGFyZVRhcmdldHNSZXF1ZXN0EgwKAXEYASABKAlSAXE=');

@$core.Deprecated('Use shareTargetsResponseDescriptor instead')
const ShareTargetsResponse$json = {
  '1': 'ShareTargetsResponse',
  '2': [
    {
      '1': 'targets',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.messaging.v1.ShareTargetsResponse.Target',
      '10': 'targets'
    },
  ],
  '3': [ShareTargetsResponse_Target$json],
};

@$core.Deprecated('Use shareTargetsResponseDescriptor instead')
const ShareTargetsResponse_Target$json = {
  '1': 'Target',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'username', '3': 4, '4': 1, '5': 9, '10': 'username'},
    {'1': 'avatar_path', '3': 5, '4': 1, '5': 9, '10': 'avatarPath'},
    {'1': 'last_at', '3': 6, '4': 1, '5': 9, '10': 'lastAt'},
  ],
};

/// Descriptor for `ShareTargetsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List shareTargetsResponseDescriptor = $convert.base64Decode(
    'ChRTaGFyZVRhcmdldHNSZXNwb25zZRJMCgd0YXJnZXRzGAEgAygLMjIuc2tpbGllbnQubWVzc2'
    'FnaW5nLnYxLlNoYXJlVGFyZ2V0c1Jlc3BvbnNlLlRhcmdldFIHdGFyZ2V0cxqYAQoGVGFyZ2V0'
    'Eg4KAmlkGAEgASgJUgJpZBISCgR0eXBlGAIgASgJUgR0eXBlEhQKBXRpdGxlGAMgASgJUgV0aX'
    'RsZRIaCgh1c2VybmFtZRgEIAEoCVIIdXNlcm5hbWUSHwoLYXZhdGFyX3BhdGgYBSABKAlSCmF2'
    'YXRhclBhdGgSFwoHbGFzdF9hdBgGIAEoCVIGbGFzdEF0');

@$core.Deprecated('Use sharePostRequestDescriptor instead')
const SharePostRequest$json = {
  '1': 'SharePostRequest',
  '2': [
    {'1': 'post_id', '3': 1, '4': 1, '5': 9, '10': 'postId'},
    {'1': 'thread_ids', '3': 2, '4': 3, '5': 9, '10': 'threadIds'},
    {'1': 'note', '3': 3, '4': 1, '5': 9, '10': 'note'},
  ],
};

/// Descriptor for `SharePostRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sharePostRequestDescriptor = $convert.base64Decode(
    'ChBTaGFyZVBvc3RSZXF1ZXN0EhcKB3Bvc3RfaWQYASABKAlSBnBvc3RJZBIdCgp0aHJlYWRfaW'
    'RzGAIgAygJUgl0aHJlYWRJZHMSEgoEbm90ZRgDIAEoCVIEbm90ZQ==');

@$core.Deprecated('Use sharePostResponseDescriptor instead')
const SharePostResponse$json = {
  '1': 'SharePostResponse',
  '2': [
    {'1': 'message_ids', '3': 1, '4': 3, '5': 9, '10': 'messageIds'},
  ],
};

/// Descriptor for `SharePostResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sharePostResponseDescriptor = $convert.base64Decode(
    'ChFTaGFyZVBvc3RSZXNwb25zZRIfCgttZXNzYWdlX2lkcxgBIAMoCVIKbWVzc2FnZUlkcw==');

@$core.Deprecated('Use undoShareRequestDescriptor instead')
const UndoShareRequest$json = {
  '1': 'UndoShareRequest',
  '2': [
    {'1': 'message_ids', '3': 1, '4': 3, '5': 9, '10': 'messageIds'},
  ],
};

/// Descriptor for `UndoShareRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List undoShareRequestDescriptor = $convert.base64Decode(
    'ChBVbmRvU2hhcmVSZXF1ZXN0Eh8KC21lc3NhZ2VfaWRzGAEgAygJUgptZXNzYWdlSWRz');

@$core.Deprecated('Use undoShareResponseDescriptor instead')
const UndoShareResponse$json = {
  '1': 'UndoShareResponse',
  '2': [
    {'1': 'removed', '3': 1, '4': 1, '5': 5, '10': 'removed'},
  ],
};

/// Descriptor for `UndoShareResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List undoShareResponseDescriptor = $convert.base64Decode(
    'ChFVbmRvU2hhcmVSZXNwb25zZRIYCgdyZW1vdmVkGAEgASgFUgdyZW1vdmVk');

@$core.Deprecated('Use canListenRequestDescriptor instead')
const CanListenRequest$json = {
  '1': 'CanListenRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'thread_id', '3': 2, '4': 1, '5': 9, '10': 'threadId'},
  ],
};

/// Descriptor for `CanListenRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List canListenRequestDescriptor = $convert.base64Decode(
    'ChBDYW5MaXN0ZW5SZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBIbCgl0aHJlYWRfaW'
    'QYAiABKAlSCHRocmVhZElk');

@$core.Deprecated('Use canListenResponseDescriptor instead')
const CanListenResponse$json = {
  '1': 'CanListenResponse',
  '2': [
    {'1': 'allowed', '3': 1, '4': 1, '5': 8, '10': 'allowed'},
  ],
};

/// Descriptor for `CanListenResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List canListenResponseDescriptor = $convert.base64Decode(
    'ChFDYW5MaXN0ZW5SZXNwb25zZRIYCgdhbGxvd2VkGAEgASgIUgdhbGxvd2Vk');

@$core.Deprecated('Use openContactThreadRequestDescriptor instead')
const OpenContactThreadRequest$json = {
  '1': 'OpenContactThreadRequest',
  '2': [
    {'1': 'student_id', '3': 1, '4': 1, '5': 9, '10': 'studentId'},
    {'1': 'recruiter_id', '3': 2, '4': 1, '5': 9, '10': 'recruiterId'},
    {'1': 'org_id', '3': 3, '4': 1, '5': 9, '10': 'orgId'},
    {'1': 'opening_message', '3': 4, '4': 1, '5': 9, '10': 'openingMessage'},
    {'1': 'opening_sent_at', '3': 5, '4': 1, '5': 9, '10': 'openingSentAt'},
  ],
};

/// Descriptor for `OpenContactThreadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List openContactThreadRequestDescriptor = $convert.base64Decode(
    'ChhPcGVuQ29udGFjdFRocmVhZFJlcXVlc3QSHQoKc3R1ZGVudF9pZBgBIAEoCVIJc3R1ZGVudE'
    'lkEiEKDHJlY3J1aXRlcl9pZBgCIAEoCVILcmVjcnVpdGVySWQSFQoGb3JnX2lkGAMgASgJUgVv'
    'cmdJZBInCg9vcGVuaW5nX21lc3NhZ2UYBCABKAlSDm9wZW5pbmdNZXNzYWdlEiYKD29wZW5pbm'
    'dfc2VudF9hdBgFIAEoCVINb3BlbmluZ1NlbnRBdA==');

@$core.Deprecated('Use openContactThreadResponseDescriptor instead')
const OpenContactThreadResponse$json = {
  '1': 'OpenContactThreadResponse',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
  ],
};

/// Descriptor for `OpenContactThreadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List openContactThreadResponseDescriptor =
    $convert.base64Decode(
        'ChlPcGVuQ29udGFjdFRocmVhZFJlc3BvbnNlEhsKCXRocmVhZF9pZBgBIAEoCVIIdGhyZWFkSW'
        'Q=');

@$core.Deprecated('Use closeThreadRequestDescriptor instead')
const CloseThreadRequest$json = {
  '1': 'CloseThreadRequest',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
  ],
};

/// Descriptor for `CloseThreadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List closeThreadRequestDescriptor =
    $convert.base64Decode(
        'ChJDbG9zZVRocmVhZFJlcXVlc3QSGwoJdGhyZWFkX2lkGAEgASgJUgh0aHJlYWRJZA==');

@$core.Deprecated('Use closeThreadResponseDescriptor instead')
const CloseThreadResponse$json = {
  '1': 'CloseThreadResponse',
};

/// Descriptor for `CloseThreadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List closeThreadResponseDescriptor =
    $convert.base64Decode('ChNDbG9zZVRocmVhZFJlc3BvbnNl');

@$core.Deprecated('Use messageExcerptsRequestDescriptor instead')
const MessageExcerptsRequest$json = {
  '1': 'MessageExcerptsRequest',
  '2': [
    {'1': 'message_ids', '3': 1, '4': 3, '5': 9, '10': 'messageIds'},
  ],
};

/// Descriptor for `MessageExcerptsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List messageExcerptsRequestDescriptor =
    $convert.base64Decode(
        'ChZNZXNzYWdlRXhjZXJwdHNSZXF1ZXN0Eh8KC21lc3NhZ2VfaWRzGAEgAygJUgptZXNzYWdlSW'
        'Rz');

@$core.Deprecated('Use messageExcerptsResponseDescriptor instead')
const MessageExcerptsResponse$json = {
  '1': 'MessageExcerptsResponse',
  '2': [
    {
      '1': 'messages',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.messaging.v1.MessageExcerptsResponse.Entry',
      '10': 'messages'
    },
  ],
  '3': [MessageExcerptsResponse_Entry$json],
};

@$core.Deprecated('Use messageExcerptsResponseDescriptor instead')
const MessageExcerptsResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'message_id', '3': 1, '4': 1, '5': 9, '10': 'messageId'},
    {'1': 'thread_id', '3': 2, '4': 1, '5': 9, '10': 'threadId'},
    {'1': 'excerpt', '3': 3, '4': 1, '5': 9, '10': 'excerpt'},
    {'1': 'venture_id', '3': 4, '4': 1, '5': 9, '10': 'ventureId'},
  ],
};

/// Descriptor for `MessageExcerptsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List messageExcerptsResponseDescriptor = $convert.base64Decode(
    'ChdNZXNzYWdlRXhjZXJwdHNSZXNwb25zZRJQCghtZXNzYWdlcxgBIAMoCzI0LnNraWxpZW50Lm'
    '1lc3NhZ2luZy52MS5NZXNzYWdlRXhjZXJwdHNSZXNwb25zZS5FbnRyeVIIbWVzc2FnZXMafAoF'
    'RW50cnkSHQoKbWVzc2FnZV9pZBgBIAEoCVIJbWVzc2FnZUlkEhsKCXRocmVhZF9pZBgCIAEoCV'
    'IIdGhyZWFkSWQSGAoHZXhjZXJwdBgDIAEoCVIHZXhjZXJwdBIdCgp2ZW50dXJlX2lkGAQgASgJ'
    'Ugl2ZW50dXJlSWQ=');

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
      '6': '.skilient.messaging.v1.ReportTargetsRequest.Target',
      '10': 'targets'
    },
    {'1': 'context_ids', '3': 3, '4': 3, '5': 9, '10': 'contextIds'},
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
    'RhcmdldHMYAiADKAsyMi5za2lsaWVudC5tZXNzYWdpbmcudjEuUmVwb3J0VGFyZ2V0c1JlcXVl'
    'c3QuVGFyZ2V0Ugd0YXJnZXRzEh8KC2NvbnRleHRfaWRzGAMgAygJUgpjb250ZXh0SWRzGiwKBl'
    'RhcmdldBISCgR0eXBlGAEgASgJUgR0eXBlEg4KAmlkGAIgASgJUgJpZA==');

@$core.Deprecated('Use reportTargetsResponseDescriptor instead')
const ReportTargetsResponse$json = {
  '1': 'ReportTargetsResponse',
  '2': [
    {
      '1': 'facts',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.messaging.v1.ReportTargetsResponse.Fact',
      '10': 'facts'
    },
    {
      '1': 'messages',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.messaging.v1.ReportTargetsResponse.ContextMessage',
      '10': 'messages'
    },
  ],
  '3': [
    ReportTargetsResponse_Fact$json,
    ReportTargetsResponse_ContextMessage$json
  ],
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

@$core.Deprecated('Use reportTargetsResponseDescriptor instead')
const ReportTargetsResponse_ContextMessage$json = {
  '1': 'ContextMessage',
  '2': [
    {'1': 'message_id', '3': 1, '4': 1, '5': 9, '10': 'messageId'},
    {'1': 'sender_id', '3': 2, '4': 1, '5': 9, '10': 'senderId'},
    {'1': 'body', '3': 3, '4': 1, '5': 9, '10': 'body'},
    {'1': 'had_image', '3': 4, '4': 1, '5': 8, '10': 'hadImage'},
    {'1': 'sent_at', '3': 5, '4': 1, '5': 9, '10': 'sentAt'},
    {'1': 'is_reported', '3': 6, '4': 1, '5': 8, '10': 'isReported'},
  ],
};

/// Descriptor for `ReportTargetsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reportTargetsResponseDescriptor = $convert.base64Decode(
    'ChVSZXBvcnRUYXJnZXRzUmVzcG9uc2USRwoFZmFjdHMYASADKAsyMS5za2lsaWVudC5tZXNzYW'
    'dpbmcudjEuUmVwb3J0VGFyZ2V0c1Jlc3BvbnNlLkZhY3RSBWZhY3RzElcKCG1lc3NhZ2VzGAIg'
    'AygLMjsuc2tpbGllbnQubWVzc2FnaW5nLnYxLlJlcG9ydFRhcmdldHNSZXNwb25zZS5Db250ZX'
    'h0TWVzc2FnZVIIbWVzc2FnZXMapwEKBEZhY3QSEgoEdHlwZRgBIAEoCVIEdHlwZRIOCgJpZBgC'
    'IAEoCVICaWQSHgoKcmVwb3J0YWJsZRgDIAEoCFIKcmVwb3J0YWJsZRIZCghvd25lcl9pZBgEIA'
    'EoCVIHb3duZXJJZBIjCg1zbmFwc2hvdF9qc29uGAUgASgJUgxzbmFwc2hvdEpzb24SGwoJYXV0'
    'aG9yX2lkGAYgASgJUghhdXRob3JJZBq3AQoOQ29udGV4dE1lc3NhZ2USHQoKbWVzc2FnZV9pZB'
    'gBIAEoCVIJbWVzc2FnZUlkEhsKCXNlbmRlcl9pZBgCIAEoCVIIc2VuZGVySWQSEgoEYm9keRgD'
    'IAEoCVIEYm9keRIbCgloYWRfaW1hZ2UYBCABKAhSCGhhZEltYWdlEhcKB3NlbnRfYXQYBSABKA'
    'lSBnNlbnRBdBIfCgtpc19yZXBvcnRlZBgGIAEoCFIKaXNSZXBvcnRlZA==');

@$core.Deprecated('Use respondDmRequestRequestDescriptor instead')
const RespondDmRequestRequest$json = {
  '1': 'RespondDmRequestRequest',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
    {'1': 'accept', '3': 2, '4': 1, '5': 8, '10': 'accept'},
  ],
};

/// Descriptor for `RespondDmRequestRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List respondDmRequestRequestDescriptor =
    $convert.base64Decode(
        'ChdSZXNwb25kRG1SZXF1ZXN0UmVxdWVzdBIbCgl0aHJlYWRfaWQYASABKAlSCHRocmVhZElkEh'
        'YKBmFjY2VwdBgCIAEoCFIGYWNjZXB0');

@$core.Deprecated('Use respondDmRequestResponseDescriptor instead')
const RespondDmRequestResponse$json = {
  '1': 'RespondDmRequestResponse',
};

/// Descriptor for `RespondDmRequestResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List respondDmRequestResponseDescriptor =
    $convert.base64Decode('ChhSZXNwb25kRG1SZXF1ZXN0UmVzcG9uc2U=');

@$core.Deprecated('Use markThreadDeliveredRequestDescriptor instead')
const MarkThreadDeliveredRequest$json = {
  '1': 'MarkThreadDeliveredRequest',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
  ],
};

/// Descriptor for `MarkThreadDeliveredRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markThreadDeliveredRequestDescriptor =
    $convert.base64Decode(
        'ChpNYXJrVGhyZWFkRGVsaXZlcmVkUmVxdWVzdBIbCgl0aHJlYWRfaWQYASABKAlSCHRocmVhZE'
        'lk');

@$core.Deprecated('Use markThreadDeliveredResponseDescriptor instead')
const MarkThreadDeliveredResponse$json = {
  '1': 'MarkThreadDeliveredResponse',
};

/// Descriptor for `MarkThreadDeliveredResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markThreadDeliveredResponseDescriptor =
    $convert.base64Decode('ChtNYXJrVGhyZWFkRGVsaXZlcmVkUmVzcG9uc2U=');

@$core.Deprecated('Use pinThreadRequestDescriptor instead')
const PinThreadRequest$json = {
  '1': 'PinThreadRequest',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
    {'1': 'pin', '3': 2, '4': 1, '5': 8, '10': 'pin'},
  ],
};

/// Descriptor for `PinThreadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pinThreadRequestDescriptor = $convert.base64Decode(
    'ChBQaW5UaHJlYWRSZXF1ZXN0EhsKCXRocmVhZF9pZBgBIAEoCVIIdGhyZWFkSWQSEAoDcGluGA'
    'IgASgIUgNwaW4=');

@$core.Deprecated('Use pinThreadResponseDescriptor instead')
const PinThreadResponse$json = {
  '1': 'PinThreadResponse',
};

/// Descriptor for `PinThreadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pinThreadResponseDescriptor =
    $convert.base64Decode('ChFQaW5UaHJlYWRSZXNwb25zZQ==');

@$core.Deprecated('Use archiveThreadRequestDescriptor instead')
const ArchiveThreadRequest$json = {
  '1': 'ArchiveThreadRequest',
  '2': [
    {'1': 'thread_id', '3': 1, '4': 1, '5': 9, '10': 'threadId'},
    {'1': 'archive', '3': 2, '4': 1, '5': 8, '10': 'archive'},
  ],
};

/// Descriptor for `ArchiveThreadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List archiveThreadRequestDescriptor = $convert.base64Decode(
    'ChRBcmNoaXZlVGhyZWFkUmVxdWVzdBIbCgl0aHJlYWRfaWQYASABKAlSCHRocmVhZElkEhgKB2'
    'FyY2hpdmUYAiABKAhSB2FyY2hpdmU=');

@$core.Deprecated('Use archiveThreadResponseDescriptor instead')
const ArchiveThreadResponse$json = {
  '1': 'ArchiveThreadResponse',
};

/// Descriptor for `ArchiveThreadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List archiveThreadResponseDescriptor =
    $convert.base64Decode('ChVBcmNoaXZlVGhyZWFkUmVzcG9uc2U=');

const $core.Map<$core.String, $core.dynamic> MessagingServiceBase$json = {
  '1': 'MessagingService',
  '2': [
    {
      '1': 'GetOrCreateDm',
      '2': '.skilient.messaging.v1.GetOrCreateDmRequest',
      '3': '.skilient.messaging.v1.GetOrCreateDmResponse'
    },
    {
      '1': 'MyThreads',
      '2': '.skilient.messaging.v1.MyThreadsRequest',
      '3': '.skilient.messaging.v1.MyThreadsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'UnreadChatCount',
      '2': '.skilient.messaging.v1.UnreadChatCountRequest',
      '3': '.skilient.messaging.v1.UnreadChatCountResponse',
      '4': {'34': 1},
    },
    {
      '1': 'GetThread',
      '2': '.skilient.messaging.v1.GetThreadRequest',
      '3': '.skilient.messaging.v1.GetThreadResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ImageLinks',
      '2': '.skilient.messaging.v1.ImageLinksRequest',
      '3': '.skilient.messaging.v1.ImageLinksResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ReactionSummary',
      '2': '.skilient.messaging.v1.ReactionSummaryRequest',
      '3': '.skilient.messaging.v1.ReactionSummaryResponse',
      '4': {'34': 1},
    },
    {
      '1': 'VentureChat',
      '2': '.skilient.messaging.v1.VentureChatRequest',
      '3': '.skilient.messaging.v1.VentureChatResponse',
      '4': {'34': 1},
    },
    {
      '1': 'EventChat',
      '2': '.skilient.messaging.v1.EventChatRequest',
      '3': '.skilient.messaging.v1.EventChatResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SocietyChat',
      '2': '.skilient.messaging.v1.SocietyChatRequest',
      '3': '.skilient.messaging.v1.SocietyChatResponse',
      '4': {'34': 1},
    },
    {
      '1': 'LeaveThread',
      '2': '.skilient.messaging.v1.LeaveThreadRequest',
      '3': '.skilient.messaging.v1.LeaveThreadResponse'
    },
    {
      '1': 'ModerateThread',
      '2': '.skilient.messaging.v1.ModerateThreadRequest',
      '3': '.skilient.messaging.v1.ModerateThreadResponse'
    },
    {
      '1': 'RespondDmRequest',
      '2': '.skilient.messaging.v1.RespondDmRequestRequest',
      '3': '.skilient.messaging.v1.RespondDmRequestResponse'
    },
    {
      '1': 'MarkThreadDelivered',
      '2': '.skilient.messaging.v1.MarkThreadDeliveredRequest',
      '3': '.skilient.messaging.v1.MarkThreadDeliveredResponse'
    },
    {
      '1': 'PinThread',
      '2': '.skilient.messaging.v1.PinThreadRequest',
      '3': '.skilient.messaging.v1.PinThreadResponse'
    },
    {
      '1': 'ArchiveThread',
      '2': '.skilient.messaging.v1.ArchiveThreadRequest',
      '3': '.skilient.messaging.v1.ArchiveThreadResponse'
    },
    {
      '1': 'ThreadPeople',
      '2': '.skilient.messaging.v1.ThreadPeopleRequest',
      '3': '.skilient.messaging.v1.ThreadPeopleResponse',
      '4': {'34': 1},
    },
    {
      '1': 'MuteThread',
      '2': '.skilient.messaging.v1.MuteThreadRequest',
      '3': '.skilient.messaging.v1.MuteThreadResponse'
    },
    {
      '1': 'MarkThreadRead',
      '2': '.skilient.messaging.v1.MarkThreadReadRequest',
      '3': '.skilient.messaging.v1.MarkThreadReadResponse'
    },
    {
      '1': 'DmReceipt',
      '2': '.skilient.messaging.v1.DmReceiptRequest',
      '3': '.skilient.messaging.v1.DmReceiptResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SendMessage',
      '2': '.skilient.messaging.v1.SendMessageRequest',
      '3': '.skilient.messaging.v1.SendMessageResponse'
    },
    {
      '1': 'EditMessage',
      '2': '.skilient.messaging.v1.EditMessageRequest',
      '3': '.skilient.messaging.v1.EditMessageResponse'
    },
    {
      '1': 'DeleteMessage',
      '2': '.skilient.messaging.v1.DeleteMessageRequest',
      '3': '.skilient.messaging.v1.DeleteMessageResponse'
    },
    {
      '1': 'ThreadMessages',
      '2': '.skilient.messaging.v1.ThreadMessagesRequest',
      '3': '.skilient.messaging.v1.ThreadMessagesResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ToggleReaction',
      '2': '.skilient.messaging.v1.ToggleReactionRequest',
      '3': '.skilient.messaging.v1.ToggleReactionResponse'
    },
    {
      '1': 'PinMessage',
      '2': '.skilient.messaging.v1.PinMessageRequest',
      '3': '.skilient.messaging.v1.PinMessageResponse'
    },
    {
      '1': 'ThreadPins',
      '2': '.skilient.messaging.v1.ThreadPinsRequest',
      '3': '.skilient.messaging.v1.ThreadPinsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SearchChats',
      '2': '.skilient.messaging.v1.SearchChatsRequest',
      '3': '.skilient.messaging.v1.SearchChatsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ShareTargets',
      '2': '.skilient.messaging.v1.ShareTargetsRequest',
      '3': '.skilient.messaging.v1.ShareTargetsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SharePost',
      '2': '.skilient.messaging.v1.SharePostRequest',
      '3': '.skilient.messaging.v1.SharePostResponse'
    },
    {
      '1': 'UndoShare',
      '2': '.skilient.messaging.v1.UndoShareRequest',
      '3': '.skilient.messaging.v1.UndoShareResponse'
    },
    {
      '1': 'CanListen',
      '2': '.skilient.messaging.v1.CanListenRequest',
      '3': '.skilient.messaging.v1.CanListenResponse',
      '4': {'34': 1},
    },
    {
      '1': 'OpenContactThread',
      '2': '.skilient.messaging.v1.OpenContactThreadRequest',
      '3': '.skilient.messaging.v1.OpenContactThreadResponse'
    },
    {
      '1': 'CloseThread',
      '2': '.skilient.messaging.v1.CloseThreadRequest',
      '3': '.skilient.messaging.v1.CloseThreadResponse'
    },
    {
      '1': 'MessageExcerpts',
      '2': '.skilient.messaging.v1.MessageExcerptsRequest',
      '3': '.skilient.messaging.v1.MessageExcerptsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ReportTargets',
      '2': '.skilient.messaging.v1.ReportTargetsRequest',
      '3': '.skilient.messaging.v1.ReportTargetsResponse'
    },
  ],
};

@$core.Deprecated('Use messagingServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    MessagingServiceBase$messageJson = {
  '.skilient.messaging.v1.GetOrCreateDmRequest': GetOrCreateDmRequest$json,
  '.skilient.messaging.v1.GetOrCreateDmResponse': GetOrCreateDmResponse$json,
  '.skilient.messaging.v1.MyThreadsRequest': MyThreadsRequest$json,
  '.skilient.messaging.v1.MyThreadsResponse': MyThreadsResponse$json,
  '.skilient.messaging.v1.Thread': Thread$json,
  '.skilient.messaging.v1.UnreadChatCountRequest': UnreadChatCountRequest$json,
  '.skilient.messaging.v1.UnreadChatCountResponse':
      UnreadChatCountResponse$json,
  '.skilient.messaging.v1.GetThreadRequest': GetThreadRequest$json,
  '.skilient.messaging.v1.GetThreadResponse': GetThreadResponse$json,
  '.skilient.messaging.v1.ImageLinksRequest': ImageLinksRequest$json,
  '.skilient.messaging.v1.ImageLinksResponse': ImageLinksResponse$json,
  '.skilient.messaging.v1.ImageLinksResponse.Link':
      ImageLinksResponse_Link$json,
  '.skilient.messaging.v1.ReactionSummaryRequest': ReactionSummaryRequest$json,
  '.skilient.messaging.v1.ReactionSummaryResponse':
      ReactionSummaryResponse$json,
  '.skilient.messaging.v1.ReactionSummaryResponse.Entry':
      ReactionSummaryResponse_Entry$json,
  '.skilient.messaging.v1.Reaction': Reaction$json,
  '.skilient.messaging.v1.VentureChatRequest': VentureChatRequest$json,
  '.skilient.messaging.v1.VentureChatResponse': VentureChatResponse$json,
  '.skilient.messaging.v1.EventChatRequest': EventChatRequest$json,
  '.skilient.messaging.v1.EventChatResponse': EventChatResponse$json,
  '.skilient.messaging.v1.SocietyChatRequest': SocietyChatRequest$json,
  '.skilient.messaging.v1.SocietyChatResponse': SocietyChatResponse$json,
  '.skilient.messaging.v1.LeaveThreadRequest': LeaveThreadRequest$json,
  '.skilient.messaging.v1.LeaveThreadResponse': LeaveThreadResponse$json,
  '.skilient.messaging.v1.ModerateThreadRequest': ModerateThreadRequest$json,
  '.skilient.messaging.v1.ModerateThreadResponse': ModerateThreadResponse$json,
  '.skilient.messaging.v1.RespondDmRequestRequest':
      RespondDmRequestRequest$json,
  '.skilient.messaging.v1.RespondDmRequestResponse':
      RespondDmRequestResponse$json,
  '.skilient.messaging.v1.MarkThreadDeliveredRequest':
      MarkThreadDeliveredRequest$json,
  '.skilient.messaging.v1.MarkThreadDeliveredResponse':
      MarkThreadDeliveredResponse$json,
  '.skilient.messaging.v1.PinThreadRequest': PinThreadRequest$json,
  '.skilient.messaging.v1.PinThreadResponse': PinThreadResponse$json,
  '.skilient.messaging.v1.ArchiveThreadRequest': ArchiveThreadRequest$json,
  '.skilient.messaging.v1.ArchiveThreadResponse': ArchiveThreadResponse$json,
  '.skilient.messaging.v1.ThreadPeopleRequest': ThreadPeopleRequest$json,
  '.skilient.messaging.v1.ThreadPeopleResponse': ThreadPeopleResponse$json,
  '.skilient.messaging.v1.ThreadPeopleResponse.Person':
      ThreadPeopleResponse_Person$json,
  '.skilient.messaging.v1.MuteThreadRequest': MuteThreadRequest$json,
  '.skilient.messaging.v1.MuteThreadResponse': MuteThreadResponse$json,
  '.skilient.messaging.v1.MarkThreadReadRequest': MarkThreadReadRequest$json,
  '.skilient.messaging.v1.MarkThreadReadResponse': MarkThreadReadResponse$json,
  '.skilient.messaging.v1.DmReceiptRequest': DmReceiptRequest$json,
  '.skilient.messaging.v1.DmReceiptResponse': DmReceiptResponse$json,
  '.skilient.messaging.v1.SendMessageRequest': SendMessageRequest$json,
  '.skilient.messaging.v1.Media': Media$json,
  '.skilient.messaging.v1.SendMessageResponse': SendMessageResponse$json,
  '.skilient.messaging.v1.EditMessageRequest': EditMessageRequest$json,
  '.skilient.messaging.v1.EditMessageResponse': EditMessageResponse$json,
  '.skilient.messaging.v1.DeleteMessageRequest': DeleteMessageRequest$json,
  '.skilient.messaging.v1.DeleteMessageResponse': DeleteMessageResponse$json,
  '.skilient.messaging.v1.ThreadMessagesRequest': ThreadMessagesRequest$json,
  '.skilient.messaging.v1.ThreadMessagesResponse': ThreadMessagesResponse$json,
  '.skilient.messaging.v1.Message': Message$json,
  '.skilient.messaging.v1.Message.Link': Message_Link$json,
  '.skilient.messaging.v1.ToggleReactionRequest': ToggleReactionRequest$json,
  '.skilient.messaging.v1.ToggleReactionResponse': ToggleReactionResponse$json,
  '.skilient.messaging.v1.PinMessageRequest': PinMessageRequest$json,
  '.skilient.messaging.v1.PinMessageResponse': PinMessageResponse$json,
  '.skilient.messaging.v1.ThreadPinsRequest': ThreadPinsRequest$json,
  '.skilient.messaging.v1.ThreadPinsResponse': ThreadPinsResponse$json,
  '.skilient.messaging.v1.ThreadPinsResponse.Pin': ThreadPinsResponse_Pin$json,
  '.skilient.messaging.v1.SearchChatsRequest': SearchChatsRequest$json,
  '.skilient.messaging.v1.SearchChatsResponse': SearchChatsResponse$json,
  '.skilient.messaging.v1.SearchChatsResponse.Hit':
      SearchChatsResponse_Hit$json,
  '.skilient.messaging.v1.ShareTargetsRequest': ShareTargetsRequest$json,
  '.skilient.messaging.v1.ShareTargetsResponse': ShareTargetsResponse$json,
  '.skilient.messaging.v1.ShareTargetsResponse.Target':
      ShareTargetsResponse_Target$json,
  '.skilient.messaging.v1.SharePostRequest': SharePostRequest$json,
  '.skilient.messaging.v1.SharePostResponse': SharePostResponse$json,
  '.skilient.messaging.v1.UndoShareRequest': UndoShareRequest$json,
  '.skilient.messaging.v1.UndoShareResponse': UndoShareResponse$json,
  '.skilient.messaging.v1.CanListenRequest': CanListenRequest$json,
  '.skilient.messaging.v1.CanListenResponse': CanListenResponse$json,
  '.skilient.messaging.v1.OpenContactThreadRequest':
      OpenContactThreadRequest$json,
  '.skilient.messaging.v1.OpenContactThreadResponse':
      OpenContactThreadResponse$json,
  '.skilient.messaging.v1.CloseThreadRequest': CloseThreadRequest$json,
  '.skilient.messaging.v1.CloseThreadResponse': CloseThreadResponse$json,
  '.skilient.messaging.v1.MessageExcerptsRequest': MessageExcerptsRequest$json,
  '.skilient.messaging.v1.MessageExcerptsResponse':
      MessageExcerptsResponse$json,
  '.skilient.messaging.v1.MessageExcerptsResponse.Entry':
      MessageExcerptsResponse_Entry$json,
  '.skilient.messaging.v1.ReportTargetsRequest': ReportTargetsRequest$json,
  '.skilient.messaging.v1.ReportTargetsRequest.Target':
      ReportTargetsRequest_Target$json,
  '.skilient.messaging.v1.ReportTargetsResponse': ReportTargetsResponse$json,
  '.skilient.messaging.v1.ReportTargetsResponse.Fact':
      ReportTargetsResponse_Fact$json,
  '.skilient.messaging.v1.ReportTargetsResponse.ContextMessage':
      ReportTargetsResponse_ContextMessage$json,
};

/// Descriptor for `MessagingService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List messagingServiceDescriptor = $convert.base64Decode(
    'ChBNZXNzYWdpbmdTZXJ2aWNlEmoKDUdldE9yQ3JlYXRlRG0SKy5za2lsaWVudC5tZXNzYWdpbm'
    'cudjEuR2V0T3JDcmVhdGVEbVJlcXVlc3QaLC5za2lsaWVudC5tZXNzYWdpbmcudjEuR2V0T3JD'
    'cmVhdGVEbVJlc3BvbnNlEmMKCU15VGhyZWFkcxInLnNraWxpZW50Lm1lc3NhZ2luZy52MS5NeV'
    'RocmVhZHNSZXF1ZXN0Giguc2tpbGllbnQubWVzc2FnaW5nLnYxLk15VGhyZWFkc1Jlc3BvbnNl'
    'IgOQAgESdQoPVW5yZWFkQ2hhdENvdW50Ei0uc2tpbGllbnQubWVzc2FnaW5nLnYxLlVucmVhZE'
    'NoYXRDb3VudFJlcXVlc3QaLi5za2lsaWVudC5tZXNzYWdpbmcudjEuVW5yZWFkQ2hhdENvdW50'
    'UmVzcG9uc2UiA5ACARJjCglHZXRUaHJlYWQSJy5za2lsaWVudC5tZXNzYWdpbmcudjEuR2V0VG'
    'hyZWFkUmVxdWVzdBooLnNraWxpZW50Lm1lc3NhZ2luZy52MS5HZXRUaHJlYWRSZXNwb25zZSID'
    'kAIBEmYKCkltYWdlTGlua3MSKC5za2lsaWVudC5tZXNzYWdpbmcudjEuSW1hZ2VMaW5rc1JlcX'
    'Vlc3QaKS5za2lsaWVudC5tZXNzYWdpbmcudjEuSW1hZ2VMaW5rc1Jlc3BvbnNlIgOQAgESdQoP'
    'UmVhY3Rpb25TdW1tYXJ5Ei0uc2tpbGllbnQubWVzc2FnaW5nLnYxLlJlYWN0aW9uU3VtbWFyeV'
    'JlcXVlc3QaLi5za2lsaWVudC5tZXNzYWdpbmcudjEuUmVhY3Rpb25TdW1tYXJ5UmVzcG9uc2Ui'
    'A5ACARJpCgtWZW50dXJlQ2hhdBIpLnNraWxpZW50Lm1lc3NhZ2luZy52MS5WZW50dXJlQ2hhdF'
    'JlcXVlc3QaKi5za2lsaWVudC5tZXNzYWdpbmcudjEuVmVudHVyZUNoYXRSZXNwb25zZSIDkAIB'
    'EmMKCUV2ZW50Q2hhdBInLnNraWxpZW50Lm1lc3NhZ2luZy52MS5FdmVudENoYXRSZXF1ZXN0Gi'
    'guc2tpbGllbnQubWVzc2FnaW5nLnYxLkV2ZW50Q2hhdFJlc3BvbnNlIgOQAgESaQoLU29jaWV0'
    'eUNoYXQSKS5za2lsaWVudC5tZXNzYWdpbmcudjEuU29jaWV0eUNoYXRSZXF1ZXN0Giouc2tpbG'
    'llbnQubWVzc2FnaW5nLnYxLlNvY2lldHlDaGF0UmVzcG9uc2UiA5ACARJkCgtMZWF2ZVRocmVh'
    'ZBIpLnNraWxpZW50Lm1lc3NhZ2luZy52MS5MZWF2ZVRocmVhZFJlcXVlc3QaKi5za2lsaWVudC'
    '5tZXNzYWdpbmcudjEuTGVhdmVUaHJlYWRSZXNwb25zZRJtCg5Nb2RlcmF0ZVRocmVhZBIsLnNr'
    'aWxpZW50Lm1lc3NhZ2luZy52MS5Nb2RlcmF0ZVRocmVhZFJlcXVlc3QaLS5za2lsaWVudC5tZX'
    'NzYWdpbmcudjEuTW9kZXJhdGVUaHJlYWRSZXNwb25zZRJzChBSZXNwb25kRG1SZXF1ZXN0Ei4u'
    'c2tpbGllbnQubWVzc2FnaW5nLnYxLlJlc3BvbmREbVJlcXVlc3RSZXF1ZXN0Gi8uc2tpbGllbn'
    'QubWVzc2FnaW5nLnYxLlJlc3BvbmREbVJlcXVlc3RSZXNwb25zZRJ8ChNNYXJrVGhyZWFkRGVs'
    'aXZlcmVkEjEuc2tpbGllbnQubWVzc2FnaW5nLnYxLk1hcmtUaHJlYWREZWxpdmVyZWRSZXF1ZX'
    'N0GjIuc2tpbGllbnQubWVzc2FnaW5nLnYxLk1hcmtUaHJlYWREZWxpdmVyZWRSZXNwb25zZRJe'
    'CglQaW5UaHJlYWQSJy5za2lsaWVudC5tZXNzYWdpbmcudjEuUGluVGhyZWFkUmVxdWVzdBooLn'
    'NraWxpZW50Lm1lc3NhZ2luZy52MS5QaW5UaHJlYWRSZXNwb25zZRJqCg1BcmNoaXZlVGhyZWFk'
    'Eisuc2tpbGllbnQubWVzc2FnaW5nLnYxLkFyY2hpdmVUaHJlYWRSZXF1ZXN0Giwuc2tpbGllbn'
    'QubWVzc2FnaW5nLnYxLkFyY2hpdmVUaHJlYWRSZXNwb25zZRJsCgxUaHJlYWRQZW9wbGUSKi5z'
    'a2lsaWVudC5tZXNzYWdpbmcudjEuVGhyZWFkUGVvcGxlUmVxdWVzdBorLnNraWxpZW50Lm1lc3'
    'NhZ2luZy52MS5UaHJlYWRQZW9wbGVSZXNwb25zZSIDkAIBEmEKCk11dGVUaHJlYWQSKC5za2ls'
    'aWVudC5tZXNzYWdpbmcudjEuTXV0ZVRocmVhZFJlcXVlc3QaKS5za2lsaWVudC5tZXNzYWdpbm'
    'cudjEuTXV0ZVRocmVhZFJlc3BvbnNlEm0KDk1hcmtUaHJlYWRSZWFkEiwuc2tpbGllbnQubWVz'
    'c2FnaW5nLnYxLk1hcmtUaHJlYWRSZWFkUmVxdWVzdBotLnNraWxpZW50Lm1lc3NhZ2luZy52MS'
    '5NYXJrVGhyZWFkUmVhZFJlc3BvbnNlEmMKCURtUmVjZWlwdBInLnNraWxpZW50Lm1lc3NhZ2lu'
    'Zy52MS5EbVJlY2VpcHRSZXF1ZXN0Giguc2tpbGllbnQubWVzc2FnaW5nLnYxLkRtUmVjZWlwdF'
    'Jlc3BvbnNlIgOQAgESZAoLU2VuZE1lc3NhZ2USKS5za2lsaWVudC5tZXNzYWdpbmcudjEuU2Vu'
    'ZE1lc3NhZ2VSZXF1ZXN0Giouc2tpbGllbnQubWVzc2FnaW5nLnYxLlNlbmRNZXNzYWdlUmVzcG'
    '9uc2USZAoLRWRpdE1lc3NhZ2USKS5za2lsaWVudC5tZXNzYWdpbmcudjEuRWRpdE1lc3NhZ2VS'
    'ZXF1ZXN0Giouc2tpbGllbnQubWVzc2FnaW5nLnYxLkVkaXRNZXNzYWdlUmVzcG9uc2USagoNRG'
    'VsZXRlTWVzc2FnZRIrLnNraWxpZW50Lm1lc3NhZ2luZy52MS5EZWxldGVNZXNzYWdlUmVxdWVz'
    'dBosLnNraWxpZW50Lm1lc3NhZ2luZy52MS5EZWxldGVNZXNzYWdlUmVzcG9uc2UScgoOVGhyZW'
    'FkTWVzc2FnZXMSLC5za2lsaWVudC5tZXNzYWdpbmcudjEuVGhyZWFkTWVzc2FnZXNSZXF1ZXN0'
    'Gi0uc2tpbGllbnQubWVzc2FnaW5nLnYxLlRocmVhZE1lc3NhZ2VzUmVzcG9uc2UiA5ACARJtCg'
    '5Ub2dnbGVSZWFjdGlvbhIsLnNraWxpZW50Lm1lc3NhZ2luZy52MS5Ub2dnbGVSZWFjdGlvblJl'
    'cXVlc3QaLS5za2lsaWVudC5tZXNzYWdpbmcudjEuVG9nZ2xlUmVhY3Rpb25SZXNwb25zZRJhCg'
    'pQaW5NZXNzYWdlEiguc2tpbGllbnQubWVzc2FnaW5nLnYxLlBpbk1lc3NhZ2VSZXF1ZXN0Giku'
    'c2tpbGllbnQubWVzc2FnaW5nLnYxLlBpbk1lc3NhZ2VSZXNwb25zZRJmCgpUaHJlYWRQaW5zEi'
    'guc2tpbGllbnQubWVzc2FnaW5nLnYxLlRocmVhZFBpbnNSZXF1ZXN0Gikuc2tpbGllbnQubWVz'
    'c2FnaW5nLnYxLlRocmVhZFBpbnNSZXNwb25zZSIDkAIBEmkKC1NlYXJjaENoYXRzEikuc2tpbG'
    'llbnQubWVzc2FnaW5nLnYxLlNlYXJjaENoYXRzUmVxdWVzdBoqLnNraWxpZW50Lm1lc3NhZ2lu'
    'Zy52MS5TZWFyY2hDaGF0c1Jlc3BvbnNlIgOQAgESbAoMU2hhcmVUYXJnZXRzEiouc2tpbGllbn'
    'QubWVzc2FnaW5nLnYxLlNoYXJlVGFyZ2V0c1JlcXVlc3QaKy5za2lsaWVudC5tZXNzYWdpbmcu'
    'djEuU2hhcmVUYXJnZXRzUmVzcG9uc2UiA5ACARJeCglTaGFyZVBvc3QSJy5za2lsaWVudC5tZX'
    'NzYWdpbmcudjEuU2hhcmVQb3N0UmVxdWVzdBooLnNraWxpZW50Lm1lc3NhZ2luZy52MS5TaGFy'
    'ZVBvc3RSZXNwb25zZRJeCglVbmRvU2hhcmUSJy5za2lsaWVudC5tZXNzYWdpbmcudjEuVW5kb1'
    'NoYXJlUmVxdWVzdBooLnNraWxpZW50Lm1lc3NhZ2luZy52MS5VbmRvU2hhcmVSZXNwb25zZRJj'
    'CglDYW5MaXN0ZW4SJy5za2lsaWVudC5tZXNzYWdpbmcudjEuQ2FuTGlzdGVuUmVxdWVzdBooLn'
    'NraWxpZW50Lm1lc3NhZ2luZy52MS5DYW5MaXN0ZW5SZXNwb25zZSIDkAIBEnYKEU9wZW5Db250'
    'YWN0VGhyZWFkEi8uc2tpbGllbnQubWVzc2FnaW5nLnYxLk9wZW5Db250YWN0VGhyZWFkUmVxdW'
    'VzdBowLnNraWxpZW50Lm1lc3NhZ2luZy52MS5PcGVuQ29udGFjdFRocmVhZFJlc3BvbnNlEmQK'
    'C0Nsb3NlVGhyZWFkEikuc2tpbGllbnQubWVzc2FnaW5nLnYxLkNsb3NlVGhyZWFkUmVxdWVzdB'
    'oqLnNraWxpZW50Lm1lc3NhZ2luZy52MS5DbG9zZVRocmVhZFJlc3BvbnNlEnUKD01lc3NhZ2VF'
    'eGNlcnB0cxItLnNraWxpZW50Lm1lc3NhZ2luZy52MS5NZXNzYWdlRXhjZXJwdHNSZXF1ZXN0Gi'
    '4uc2tpbGllbnQubWVzc2FnaW5nLnYxLk1lc3NhZ2VFeGNlcnB0c1Jlc3BvbnNlIgOQAgESagoN'
    'UmVwb3J0VGFyZ2V0cxIrLnNraWxpZW50Lm1lc3NhZ2luZy52MS5SZXBvcnRUYXJnZXRzUmVxdW'
    'VzdBosLnNraWxpZW50Lm1lc3NhZ2luZy52MS5SZXBvcnRUYXJnZXRzUmVzcG9uc2U=');
