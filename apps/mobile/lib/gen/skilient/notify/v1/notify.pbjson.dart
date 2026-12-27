// This is a generated file - do not edit.
//
// Generated from skilient/notify/v1/notify.proto.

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

@$core.Deprecated('Use emailChannelDescriptor instead')
const EmailChannel$json = {
  '1': 'EmailChannel',
  '2': [
    {'1': 'EMAIL_CHANNEL_UNSPECIFIED', '2': 0},
    {'1': 'EMAIL_CHANNEL_INSTANT_EMAIL', '2': 1},
    {'1': 'EMAIL_CHANNEL_DIGEST', '2': 2},
    {'1': 'EMAIL_CHANNEL_OFF', '2': 3},
  ],
};

/// Descriptor for `EmailChannel`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List emailChannelDescriptor = $convert.base64Decode(
    'CgxFbWFpbENoYW5uZWwSHQoZRU1BSUxfQ0hBTk5FTF9VTlNQRUNJRklFRBAAEh8KG0VNQUlMX0'
    'NIQU5ORUxfSU5TVEFOVF9FTUFJTBABEhgKFEVNQUlMX0NIQU5ORUxfRElHRVNUEAISFQoRRU1B'
    'SUxfQ0hBTk5FTF9PRkYQAw==');

@$core.Deprecated('Use notificationDescriptor instead')
const Notification$json = {
  '1': 'Notification',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
    {'1': 'category', '3': 3, '4': 1, '5': 9, '10': 'category'},
    {'1': 'actor_username', '3': 4, '4': 1, '5': 9, '10': 'actorUsername'},
    {'1': 'actor_name', '3': 5, '4': 1, '5': 9, '10': 'actorName'},
    {'1': 'actor_avatar_path', '3': 6, '4': 1, '5': 9, '10': 'actorAvatarPath'},
    {'1': 'entity_type', '3': 7, '4': 1, '5': 9, '10': 'entityType'},
    {'1': 'entity_id', '3': 8, '4': 1, '5': 9, '10': 'entityId'},
    {'1': 'data_json', '3': 9, '4': 1, '5': 9, '10': 'dataJson'},
    {'1': 'read_at', '3': 10, '4': 1, '5': 9, '10': 'readAt'},
    {'1': 'created_at', '3': 11, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `Notification`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List notificationDescriptor = $convert.base64Decode(
    'CgxOb3RpZmljYXRpb24SDgoCaWQYASABKAlSAmlkEhIKBHR5cGUYAiABKAlSBHR5cGUSGgoIY2'
    'F0ZWdvcnkYAyABKAlSCGNhdGVnb3J5EiUKDmFjdG9yX3VzZXJuYW1lGAQgASgJUg1hY3RvclVz'
    'ZXJuYW1lEh0KCmFjdG9yX25hbWUYBSABKAlSCWFjdG9yTmFtZRIqChFhY3Rvcl9hdmF0YXJfcG'
    'F0aBgGIAEoCVIPYWN0b3JBdmF0YXJQYXRoEh8KC2VudGl0eV90eXBlGAcgASgJUgplbnRpdHlU'
    'eXBlEhsKCWVudGl0eV9pZBgIIAEoCVIIZW50aXR5SWQSGwoJZGF0YV9qc29uGAkgASgJUghkYX'
    'RhSnNvbhIXCgdyZWFkX2F0GAogASgJUgZyZWFkQXQSHQoKY3JlYXRlZF9hdBgLIAEoCVIJY3Jl'
    'YXRlZEF0');

@$core.Deprecated('Use myNotificationsRequestDescriptor instead')
const MyNotificationsRequest$json = {
  '1': 'MyNotificationsRequest',
  '2': [
    {'1': 'before', '3': 1, '4': 1, '5': 9, '10': 'before'},
    {'1': 'limit', '3': 2, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `MyNotificationsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myNotificationsRequestDescriptor =
    $convert.base64Decode(
        'ChZNeU5vdGlmaWNhdGlvbnNSZXF1ZXN0EhYKBmJlZm9yZRgBIAEoCVIGYmVmb3JlEhQKBWxpbW'
        'l0GAIgASgFUgVsaW1pdA==');

@$core.Deprecated('Use myNotificationsResponseDescriptor instead')
const MyNotificationsResponse$json = {
  '1': 'MyNotificationsResponse',
  '2': [
    {
      '1': 'notifications',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.notify.v1.Notification',
      '10': 'notifications'
    },
  ],
};

/// Descriptor for `MyNotificationsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myNotificationsResponseDescriptor =
    $convert.base64Decode(
        'ChdNeU5vdGlmaWNhdGlvbnNSZXNwb25zZRJGCg1ub3RpZmljYXRpb25zGAEgAygLMiAuc2tpbG'
        'llbnQubm90aWZ5LnYxLk5vdGlmaWNhdGlvblINbm90aWZpY2F0aW9ucw==');

@$core.Deprecated('Use unreadCountRequestDescriptor instead')
const UnreadCountRequest$json = {
  '1': 'UnreadCountRequest',
};

/// Descriptor for `UnreadCountRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List unreadCountRequestDescriptor =
    $convert.base64Decode('ChJVbnJlYWRDb3VudFJlcXVlc3Q=');

@$core.Deprecated('Use unreadCountResponseDescriptor instead')
const UnreadCountResponse$json = {
  '1': 'UnreadCountResponse',
  '2': [
    {'1': 'count', '3': 1, '4': 1, '5': 5, '10': 'count'},
  ],
};

/// Descriptor for `UnreadCountResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List unreadCountResponseDescriptor =
    $convert.base64Decode(
        'ChNVbnJlYWRDb3VudFJlc3BvbnNlEhQKBWNvdW50GAEgASgFUgVjb3VudA==');

@$core.Deprecated('Use markReadRequestDescriptor instead')
const MarkReadRequest$json = {
  '1': 'MarkReadRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `MarkReadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markReadRequestDescriptor =
    $convert.base64Decode('Cg9NYXJrUmVhZFJlcXVlc3QSDgoCaWQYASABKAlSAmlk');

@$core.Deprecated('Use markReadResponseDescriptor instead')
const MarkReadResponse$json = {
  '1': 'MarkReadResponse',
};

/// Descriptor for `MarkReadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markReadResponseDescriptor =
    $convert.base64Decode('ChBNYXJrUmVhZFJlc3BvbnNl');

@$core.Deprecated('Use markAllReadRequestDescriptor instead')
const MarkAllReadRequest$json = {
  '1': 'MarkAllReadRequest',
};

/// Descriptor for `MarkAllReadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markAllReadRequestDescriptor =
    $convert.base64Decode('ChJNYXJrQWxsUmVhZFJlcXVlc3Q=');

@$core.Deprecated('Use markAllReadResponseDescriptor instead')
const MarkAllReadResponse$json = {
  '1': 'MarkAllReadResponse',
  '2': [
    {'1': 'count', '3': 1, '4': 1, '5': 5, '10': 'count'},
  ],
};

/// Descriptor for `MarkAllReadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markAllReadResponseDescriptor =
    $convert.base64Decode(
        'ChNNYXJrQWxsUmVhZFJlc3BvbnNlEhQKBWNvdW50GAEgASgFUgVjb3VudA==');

@$core.Deprecated('Use touchActivityRequestDescriptor instead')
const TouchActivityRequest$json = {
  '1': 'TouchActivityRequest',
};

/// Descriptor for `TouchActivityRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List touchActivityRequestDescriptor =
    $convert.base64Decode('ChRUb3VjaEFjdGl2aXR5UmVxdWVzdA==');

@$core.Deprecated('Use touchActivityResponseDescriptor instead')
const TouchActivityResponse$json = {
  '1': 'TouchActivityResponse',
};

/// Descriptor for `TouchActivityResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List touchActivityResponseDescriptor =
    $convert.base64Decode('ChVUb3VjaEFjdGl2aXR5UmVzcG9uc2U=');

@$core.Deprecated('Use mySettingsRequestDescriptor instead')
const MySettingsRequest$json = {
  '1': 'MySettingsRequest',
};

/// Descriptor for `MySettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List mySettingsRequestDescriptor =
    $convert.base64Decode('ChFNeVNldHRpbmdzUmVxdWVzdA==');

@$core.Deprecated('Use mySettingsResponseDescriptor instead')
const MySettingsResponse$json = {
  '1': 'MySettingsResponse',
  '2': [
    {
      '1': 'categories',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.notify.v1.MySettingsResponse.Category',
      '10': 'categories'
    },
  ],
  '3': [MySettingsResponse_Category$json],
};

@$core.Deprecated('Use mySettingsResponseDescriptor instead')
const MySettingsResponse_Category$json = {
  '1': 'Category',
  '2': [
    {'1': 'category', '3': 1, '4': 1, '5': 9, '10': 'category'},
    {'1': 'label', '3': 2, '4': 1, '5': 9, '10': 'label'},
    {'1': 'description', '3': 3, '4': 1, '5': 9, '10': 'description'},
    {
      '1': 'channel',
      '3': 4,
      '4': 1,
      '5': 14,
      '6': '.skilient.notify.v1.EmailChannel',
      '10': 'channel'
    },
    {'1': 'allow_instant', '3': 5, '4': 1, '5': 8, '10': 'allowInstant'},
  ],
};

/// Descriptor for `MySettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List mySettingsResponseDescriptor = $convert.base64Decode(
    'ChJNeVNldHRpbmdzUmVzcG9uc2USTwoKY2F0ZWdvcmllcxgBIAMoCzIvLnNraWxpZW50Lm5vdG'
    'lmeS52MS5NeVNldHRpbmdzUmVzcG9uc2UuQ2F0ZWdvcnlSCmNhdGVnb3JpZXMavwEKCENhdGVn'
    'b3J5EhoKCGNhdGVnb3J5GAEgASgJUghjYXRlZ29yeRIUCgVsYWJlbBgCIAEoCVIFbGFiZWwSIA'
    'oLZGVzY3JpcHRpb24YAyABKAlSC2Rlc2NyaXB0aW9uEjoKB2NoYW5uZWwYBCABKA4yIC5za2ls'
    'aWVudC5ub3RpZnkudjEuRW1haWxDaGFubmVsUgdjaGFubmVsEiMKDWFsbG93X2luc3RhbnQYBS'
    'ABKAhSDGFsbG93SW5zdGFudA==');

@$core.Deprecated('Use setPrefRequestDescriptor instead')
const SetPrefRequest$json = {
  '1': 'SetPrefRequest',
  '2': [
    {'1': 'category', '3': 1, '4': 1, '5': 9, '10': 'category'},
    {
      '1': 'channel',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.skilient.notify.v1.EmailChannel',
      '10': 'channel'
    },
  ],
};

/// Descriptor for `SetPrefRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setPrefRequestDescriptor = $convert.base64Decode(
    'Cg5TZXRQcmVmUmVxdWVzdBIaCghjYXRlZ29yeRgBIAEoCVIIY2F0ZWdvcnkSOgoHY2hhbm5lbB'
    'gCIAEoDjIgLnNraWxpZW50Lm5vdGlmeS52MS5FbWFpbENoYW5uZWxSB2NoYW5uZWw=');

@$core.Deprecated('Use setPrefResponseDescriptor instead')
const SetPrefResponse$json = {
  '1': 'SetPrefResponse',
};

/// Descriptor for `SetPrefResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setPrefResponseDescriptor =
    $convert.base64Decode('Cg9TZXRQcmVmUmVzcG9uc2U=');

@$core.Deprecated('Use pushPublicKeyRequestDescriptor instead')
const PushPublicKeyRequest$json = {
  '1': 'PushPublicKeyRequest',
};

/// Descriptor for `PushPublicKeyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pushPublicKeyRequestDescriptor =
    $convert.base64Decode('ChRQdXNoUHVibGljS2V5UmVxdWVzdA==');

@$core.Deprecated('Use pushPublicKeyResponseDescriptor instead')
const PushPublicKeyResponse$json = {
  '1': 'PushPublicKeyResponse',
  '2': [
    {'1': 'public_key', '3': 1, '4': 1, '5': 9, '10': 'publicKey'},
  ],
};

/// Descriptor for `PushPublicKeyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pushPublicKeyResponseDescriptor = $convert.base64Decode(
    'ChVQdXNoUHVibGljS2V5UmVzcG9uc2USHQoKcHVibGljX2tleRgBIAEoCVIJcHVibGljS2V5');

@$core.Deprecated('Use myPushSettingsRequestDescriptor instead')
const MyPushSettingsRequest$json = {
  '1': 'MyPushSettingsRequest',
};

/// Descriptor for `MyPushSettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myPushSettingsRequestDescriptor =
    $convert.base64Decode('ChVNeVB1c2hTZXR0aW5nc1JlcXVlc3Q=');

@$core.Deprecated('Use myPushSettingsResponseDescriptor instead')
const MyPushSettingsResponse$json = {
  '1': 'MyPushSettingsResponse',
  '2': [
    {'1': 'devices', '3': 1, '4': 1, '5': 5, '10': 'devices'},
    {
      '1': 'categories',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.notify.v1.MyPushSettingsResponse.Category',
      '10': 'categories'
    },
  ],
  '3': [MyPushSettingsResponse_Category$json],
};

@$core.Deprecated('Use myPushSettingsResponseDescriptor instead')
const MyPushSettingsResponse_Category$json = {
  '1': 'Category',
  '2': [
    {'1': 'category', '3': 1, '4': 1, '5': 9, '10': 'category'},
    {'1': 'label', '3': 2, '4': 1, '5': 9, '10': 'label'},
    {'1': 'push', '3': 3, '4': 1, '5': 8, '10': 'push'},
  ],
};

/// Descriptor for `MyPushSettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myPushSettingsResponseDescriptor = $convert.base64Decode(
    'ChZNeVB1c2hTZXR0aW5nc1Jlc3BvbnNlEhgKB2RldmljZXMYASABKAVSB2RldmljZXMSUwoKY2'
    'F0ZWdvcmllcxgCIAMoCzIzLnNraWxpZW50Lm5vdGlmeS52MS5NeVB1c2hTZXR0aW5nc1Jlc3Bv'
    'bnNlLkNhdGVnb3J5UgpjYXRlZ29yaWVzGlAKCENhdGVnb3J5EhoKCGNhdGVnb3J5GAEgASgJUg'
    'hjYXRlZ29yeRIUCgVsYWJlbBgCIAEoCVIFbGFiZWwSEgoEcHVzaBgDIAEoCFIEcHVzaA==');

@$core.Deprecated('Use setPushPrefRequestDescriptor instead')
const SetPushPrefRequest$json = {
  '1': 'SetPushPrefRequest',
  '2': [
    {'1': 'category', '3': 1, '4': 1, '5': 9, '10': 'category'},
    {'1': 'on', '3': 2, '4': 1, '5': 8, '10': 'on'},
  ],
};

/// Descriptor for `SetPushPrefRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setPushPrefRequestDescriptor = $convert.base64Decode(
    'ChJTZXRQdXNoUHJlZlJlcXVlc3QSGgoIY2F0ZWdvcnkYASABKAlSCGNhdGVnb3J5Eg4KAm9uGA'
    'IgASgIUgJvbg==');

@$core.Deprecated('Use setPushPrefResponseDescriptor instead')
const SetPushPrefResponse$json = {
  '1': 'SetPushPrefResponse',
};

/// Descriptor for `SetPushPrefResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setPushPrefResponseDescriptor =
    $convert.base64Decode('ChNTZXRQdXNoUHJlZlJlc3BvbnNl');

@$core.Deprecated('Use savePushSubscriptionRequestDescriptor instead')
const SavePushSubscriptionRequest$json = {
  '1': 'SavePushSubscriptionRequest',
  '2': [
    {'1': 'endpoint', '3': 1, '4': 1, '5': 9, '10': 'endpoint'},
    {'1': 'p256dh', '3': 2, '4': 1, '5': 9, '10': 'p256dh'},
    {'1': 'auth', '3': 3, '4': 1, '5': 9, '10': 'auth'},
    {'1': 'user_agent', '3': 4, '4': 1, '5': 9, '10': 'userAgent'},
  ],
};

/// Descriptor for `SavePushSubscriptionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List savePushSubscriptionRequestDescriptor =
    $convert.base64Decode(
        'ChtTYXZlUHVzaFN1YnNjcmlwdGlvblJlcXVlc3QSGgoIZW5kcG9pbnQYASABKAlSCGVuZHBvaW'
        '50EhYKBnAyNTZkaBgCIAEoCVIGcDI1NmRoEhIKBGF1dGgYAyABKAlSBGF1dGgSHQoKdXNlcl9h'
        'Z2VudBgEIAEoCVIJdXNlckFnZW50');

@$core.Deprecated('Use savePushSubscriptionResponseDescriptor instead')
const SavePushSubscriptionResponse$json = {
  '1': 'SavePushSubscriptionResponse',
};

/// Descriptor for `SavePushSubscriptionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List savePushSubscriptionResponseDescriptor =
    $convert.base64Decode('ChxTYXZlUHVzaFN1YnNjcmlwdGlvblJlc3BvbnNl');

@$core.Deprecated('Use deletePushSubscriptionRequestDescriptor instead')
const DeletePushSubscriptionRequest$json = {
  '1': 'DeletePushSubscriptionRequest',
  '2': [
    {'1': 'endpoint', '3': 1, '4': 1, '5': 9, '10': 'endpoint'},
  ],
};

/// Descriptor for `DeletePushSubscriptionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deletePushSubscriptionRequestDescriptor =
    $convert.base64Decode(
        'Ch1EZWxldGVQdXNoU3Vic2NyaXB0aW9uUmVxdWVzdBIaCghlbmRwb2ludBgBIAEoCVIIZW5kcG'
        '9pbnQ=');

@$core.Deprecated('Use deletePushSubscriptionResponseDescriptor instead')
const DeletePushSubscriptionResponse$json = {
  '1': 'DeletePushSubscriptionResponse',
};

/// Descriptor for `DeletePushSubscriptionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deletePushSubscriptionResponseDescriptor =
    $convert.base64Decode('Ch5EZWxldGVQdXNoU3Vic2NyaXB0aW9uUmVzcG9uc2U=');

@$core.Deprecated('Use saveAppDeviceRequestDescriptor instead')
const SaveAppDeviceRequest$json = {
  '1': 'SaveAppDeviceRequest',
  '2': [
    {'1': 'platform', '3': 1, '4': 1, '5': 9, '10': 'platform'},
    {'1': 'fcm_token', '3': 2, '4': 1, '5': 9, '10': 'fcmToken'},
    {'1': 'p256dh', '3': 3, '4': 1, '5': 9, '10': 'p256dh'},
    {'1': 'auth', '3': 4, '4': 1, '5': 9, '10': 'auth'},
    {'1': 'app_version', '3': 5, '4': 1, '5': 9, '10': 'appVersion'},
  ],
};

/// Descriptor for `SaveAppDeviceRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveAppDeviceRequestDescriptor = $convert.base64Decode(
    'ChRTYXZlQXBwRGV2aWNlUmVxdWVzdBIaCghwbGF0Zm9ybRgBIAEoCVIIcGxhdGZvcm0SGwoJZm'
    'NtX3Rva2VuGAIgASgJUghmY21Ub2tlbhIWCgZwMjU2ZGgYAyABKAlSBnAyNTZkaBISCgRhdXRo'
    'GAQgASgJUgRhdXRoEh8KC2FwcF92ZXJzaW9uGAUgASgJUgphcHBWZXJzaW9u');

@$core.Deprecated('Use saveAppDeviceResponseDescriptor instead')
const SaveAppDeviceResponse$json = {
  '1': 'SaveAppDeviceResponse',
};

/// Descriptor for `SaveAppDeviceResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveAppDeviceResponseDescriptor =
    $convert.base64Decode('ChVTYXZlQXBwRGV2aWNlUmVzcG9uc2U=');

@$core.Deprecated('Use deleteAppDeviceRequestDescriptor instead')
const DeleteAppDeviceRequest$json = {
  '1': 'DeleteAppDeviceRequest',
  '2': [
    {'1': 'fcm_token', '3': 1, '4': 1, '5': 9, '10': 'fcmToken'},
  ],
};

/// Descriptor for `DeleteAppDeviceRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteAppDeviceRequestDescriptor =
    $convert.base64Decode(
        'ChZEZWxldGVBcHBEZXZpY2VSZXF1ZXN0EhsKCWZjbV90b2tlbhgBIAEoCVIIZmNtVG9rZW4=');

@$core.Deprecated('Use deleteAppDeviceResponseDescriptor instead')
const DeleteAppDeviceResponse$json = {
  '1': 'DeleteAppDeviceResponse',
};

/// Descriptor for `DeleteAppDeviceResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteAppDeviceResponseDescriptor =
    $convert.base64Decode('ChdEZWxldGVBcHBEZXZpY2VSZXNwb25zZQ==');

@$core.Deprecated('Use queueOpsAlertRequestDescriptor instead')
const QueueOpsAlertRequest$json = {
  '1': 'QueueOpsAlertRequest',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'state', '3': 2, '4': 1, '5': 9, '10': 'state'},
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'detail', '3': 4, '4': 1, '5': 9, '10': 'detail'},
    {'1': 'since', '3': 5, '4': 1, '5': 9, '10': 'since'},
    {'1': 'recipients', '3': 6, '4': 3, '5': 9, '10': 'recipients'},
  ],
};

/// Descriptor for `QueueOpsAlertRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List queueOpsAlertRequestDescriptor = $convert.base64Decode(
    'ChRRdWV1ZU9wc0FsZXJ0UmVxdWVzdBIQCgNrZXkYASABKAlSA2tleRIUCgVzdGF0ZRgCIAEoCV'
    'IFc3RhdGUSFAoFdGl0bGUYAyABKAlSBXRpdGxlEhYKBmRldGFpbBgEIAEoCVIGZGV0YWlsEhQK'
    'BXNpbmNlGAUgASgJUgVzaW5jZRIeCgpyZWNpcGllbnRzGAYgAygJUgpyZWNpcGllbnRz');

@$core.Deprecated('Use queueOpsAlertResponseDescriptor instead')
const QueueOpsAlertResponse$json = {
  '1': 'QueueOpsAlertResponse',
};

/// Descriptor for `QueueOpsAlertResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List queueOpsAlertResponseDescriptor =
    $convert.base64Decode('ChVRdWV1ZU9wc0FsZXJ0UmVzcG9uc2U=');

@$core.Deprecated('Use sendTransactionalRequestDescriptor instead')
const SendTransactionalRequest$json = {
  '1': 'SendTransactionalRequest',
  '2': [
    {'1': 'template', '3': 1, '4': 1, '5': 9, '10': 'template'},
    {'1': 'to', '3': 2, '4': 1, '5': 9, '10': 'to'},
    {
      '1': 'params',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.skilient.notify.v1.SendTransactionalRequest.ParamsEntry',
      '10': 'params'
    },
  ],
  '3': [SendTransactionalRequest_ParamsEntry$json],
};

@$core.Deprecated('Use sendTransactionalRequestDescriptor instead')
const SendTransactionalRequest_ParamsEntry$json = {
  '1': 'ParamsEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `SendTransactionalRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendTransactionalRequestDescriptor = $convert.base64Decode(
    'ChhTZW5kVHJhbnNhY3Rpb25hbFJlcXVlc3QSGgoIdGVtcGxhdGUYASABKAlSCHRlbXBsYXRlEg'
    '4KAnRvGAIgASgJUgJ0bxJQCgZwYXJhbXMYAyADKAsyOC5za2lsaWVudC5ub3RpZnkudjEuU2Vu'
    'ZFRyYW5zYWN0aW9uYWxSZXF1ZXN0LlBhcmFtc0VudHJ5UgZwYXJhbXMaOQoLUGFyYW1zRW50cn'
    'kSEAoDa2V5GAEgASgJUgNrZXkSFAoFdmFsdWUYAiABKAlSBXZhbHVlOgI4AQ==');

@$core.Deprecated('Use sendTransactionalResponseDescriptor instead')
const SendTransactionalResponse$json = {
  '1': 'SendTransactionalResponse',
  '2': [
    {'1': 'queued', '3': 1, '4': 1, '5': 8, '10': 'queued'},
  ],
};

/// Descriptor for `SendTransactionalResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sendTransactionalResponseDescriptor =
    $convert.base64Decode(
        'ChlTZW5kVHJhbnNhY3Rpb25hbFJlc3BvbnNlEhYKBnF1ZXVlZBgBIAEoCFIGcXVldWVk');

@$core.Deprecated('Use lastActiveRequestDescriptor instead')
const LastActiveRequest$json = {
  '1': 'LastActiveRequest',
  '2': [
    {'1': 'user_ids', '3': 1, '4': 3, '5': 9, '10': 'userIds'},
  ],
};

/// Descriptor for `LastActiveRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List lastActiveRequestDescriptor = $convert.base64Decode(
    'ChFMYXN0QWN0aXZlUmVxdWVzdBIZCgh1c2VyX2lkcxgBIAMoCVIHdXNlcklkcw==');

@$core.Deprecated('Use lastActiveResponseDescriptor instead')
const LastActiveResponse$json = {
  '1': 'LastActiveResponse',
  '2': [
    {
      '1': 'users',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.notify.v1.LastActiveResponse.Entry',
      '10': 'users'
    },
  ],
  '3': [LastActiveResponse_Entry$json],
};

@$core.Deprecated('Use lastActiveResponseDescriptor instead')
const LastActiveResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'last_active_at', '3': 2, '4': 1, '5': 9, '10': 'lastActiveAt'},
  ],
};

/// Descriptor for `LastActiveResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List lastActiveResponseDescriptor = $convert.base64Decode(
    'ChJMYXN0QWN0aXZlUmVzcG9uc2USQgoFdXNlcnMYASADKAsyLC5za2lsaWVudC5ub3RpZnkudj'
    'EuTGFzdEFjdGl2ZVJlc3BvbnNlLkVudHJ5UgV1c2VycxpGCgVFbnRyeRIXCgd1c2VyX2lkGAEg'
    'ASgJUgZ1c2VySWQSJAoObGFzdF9hY3RpdmVfYXQYAiABKAlSDGxhc3RBY3RpdmVBdA==');

const $core.Map<$core.String, $core.dynamic> NotifyServiceBase$json = {
  '1': 'NotifyService',
  '2': [
    {
      '1': 'MyNotifications',
      '2': '.skilient.notify.v1.MyNotificationsRequest',
      '3': '.skilient.notify.v1.MyNotificationsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'UnreadCount',
      '2': '.skilient.notify.v1.UnreadCountRequest',
      '3': '.skilient.notify.v1.UnreadCountResponse',
      '4': {'34': 1},
    },
    {
      '1': 'MarkRead',
      '2': '.skilient.notify.v1.MarkReadRequest',
      '3': '.skilient.notify.v1.MarkReadResponse'
    },
    {
      '1': 'MarkAllRead',
      '2': '.skilient.notify.v1.MarkAllReadRequest',
      '3': '.skilient.notify.v1.MarkAllReadResponse'
    },
    {
      '1': 'TouchActivity',
      '2': '.skilient.notify.v1.TouchActivityRequest',
      '3': '.skilient.notify.v1.TouchActivityResponse'
    },
    {
      '1': 'MySettings',
      '2': '.skilient.notify.v1.MySettingsRequest',
      '3': '.skilient.notify.v1.MySettingsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SetPref',
      '2': '.skilient.notify.v1.SetPrefRequest',
      '3': '.skilient.notify.v1.SetPrefResponse'
    },
    {
      '1': 'PushPublicKey',
      '2': '.skilient.notify.v1.PushPublicKeyRequest',
      '3': '.skilient.notify.v1.PushPublicKeyResponse',
      '4': {'34': 1},
    },
    {
      '1': 'MyPushSettings',
      '2': '.skilient.notify.v1.MyPushSettingsRequest',
      '3': '.skilient.notify.v1.MyPushSettingsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SetPushPref',
      '2': '.skilient.notify.v1.SetPushPrefRequest',
      '3': '.skilient.notify.v1.SetPushPrefResponse'
    },
    {
      '1': 'SavePushSubscription',
      '2': '.skilient.notify.v1.SavePushSubscriptionRequest',
      '3': '.skilient.notify.v1.SavePushSubscriptionResponse'
    },
    {
      '1': 'DeletePushSubscription',
      '2': '.skilient.notify.v1.DeletePushSubscriptionRequest',
      '3': '.skilient.notify.v1.DeletePushSubscriptionResponse'
    },
    {
      '1': 'SaveAppDevice',
      '2': '.skilient.notify.v1.SaveAppDeviceRequest',
      '3': '.skilient.notify.v1.SaveAppDeviceResponse'
    },
    {
      '1': 'DeleteAppDevice',
      '2': '.skilient.notify.v1.DeleteAppDeviceRequest',
      '3': '.skilient.notify.v1.DeleteAppDeviceResponse'
    },
    {
      '1': 'QueueOpsAlert',
      '2': '.skilient.notify.v1.QueueOpsAlertRequest',
      '3': '.skilient.notify.v1.QueueOpsAlertResponse'
    },
    {
      '1': 'SendTransactional',
      '2': '.skilient.notify.v1.SendTransactionalRequest',
      '3': '.skilient.notify.v1.SendTransactionalResponse'
    },
    {
      '1': 'LastActive',
      '2': '.skilient.notify.v1.LastActiveRequest',
      '3': '.skilient.notify.v1.LastActiveResponse'
    },
  ],
};

@$core.Deprecated('Use notifyServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    NotifyServiceBase$messageJson = {
  '.skilient.notify.v1.MyNotificationsRequest': MyNotificationsRequest$json,
  '.skilient.notify.v1.MyNotificationsResponse': MyNotificationsResponse$json,
  '.skilient.notify.v1.Notification': Notification$json,
  '.skilient.notify.v1.UnreadCountRequest': UnreadCountRequest$json,
  '.skilient.notify.v1.UnreadCountResponse': UnreadCountResponse$json,
  '.skilient.notify.v1.MarkReadRequest': MarkReadRequest$json,
  '.skilient.notify.v1.MarkReadResponse': MarkReadResponse$json,
  '.skilient.notify.v1.MarkAllReadRequest': MarkAllReadRequest$json,
  '.skilient.notify.v1.MarkAllReadResponse': MarkAllReadResponse$json,
  '.skilient.notify.v1.TouchActivityRequest': TouchActivityRequest$json,
  '.skilient.notify.v1.TouchActivityResponse': TouchActivityResponse$json,
  '.skilient.notify.v1.MySettingsRequest': MySettingsRequest$json,
  '.skilient.notify.v1.MySettingsResponse': MySettingsResponse$json,
  '.skilient.notify.v1.MySettingsResponse.Category':
      MySettingsResponse_Category$json,
  '.skilient.notify.v1.SetPrefRequest': SetPrefRequest$json,
  '.skilient.notify.v1.SetPrefResponse': SetPrefResponse$json,
  '.skilient.notify.v1.PushPublicKeyRequest': PushPublicKeyRequest$json,
  '.skilient.notify.v1.PushPublicKeyResponse': PushPublicKeyResponse$json,
  '.skilient.notify.v1.MyPushSettingsRequest': MyPushSettingsRequest$json,
  '.skilient.notify.v1.MyPushSettingsResponse': MyPushSettingsResponse$json,
  '.skilient.notify.v1.MyPushSettingsResponse.Category':
      MyPushSettingsResponse_Category$json,
  '.skilient.notify.v1.SetPushPrefRequest': SetPushPrefRequest$json,
  '.skilient.notify.v1.SetPushPrefResponse': SetPushPrefResponse$json,
  '.skilient.notify.v1.SavePushSubscriptionRequest':
      SavePushSubscriptionRequest$json,
  '.skilient.notify.v1.SavePushSubscriptionResponse':
      SavePushSubscriptionResponse$json,
  '.skilient.notify.v1.DeletePushSubscriptionRequest':
      DeletePushSubscriptionRequest$json,
  '.skilient.notify.v1.DeletePushSubscriptionResponse':
      DeletePushSubscriptionResponse$json,
  '.skilient.notify.v1.SaveAppDeviceRequest': SaveAppDeviceRequest$json,
  '.skilient.notify.v1.SaveAppDeviceResponse': SaveAppDeviceResponse$json,
  '.skilient.notify.v1.DeleteAppDeviceRequest': DeleteAppDeviceRequest$json,
  '.skilient.notify.v1.DeleteAppDeviceResponse': DeleteAppDeviceResponse$json,
  '.skilient.notify.v1.QueueOpsAlertRequest': QueueOpsAlertRequest$json,
  '.skilient.notify.v1.QueueOpsAlertResponse': QueueOpsAlertResponse$json,
  '.skilient.notify.v1.SendTransactionalRequest': SendTransactionalRequest$json,
  '.skilient.notify.v1.SendTransactionalRequest.ParamsEntry':
      SendTransactionalRequest_ParamsEntry$json,
  '.skilient.notify.v1.SendTransactionalResponse':
      SendTransactionalResponse$json,
  '.skilient.notify.v1.LastActiveRequest': LastActiveRequest$json,
  '.skilient.notify.v1.LastActiveResponse': LastActiveResponse$json,
  '.skilient.notify.v1.LastActiveResponse.Entry': LastActiveResponse_Entry$json,
};

/// Descriptor for `NotifyService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List notifyServiceDescriptor = $convert.base64Decode(
    'Cg1Ob3RpZnlTZXJ2aWNlEm8KD015Tm90aWZpY2F0aW9ucxIqLnNraWxpZW50Lm5vdGlmeS52MS'
    '5NeU5vdGlmaWNhdGlvbnNSZXF1ZXN0Gisuc2tpbGllbnQubm90aWZ5LnYxLk15Tm90aWZpY2F0'
    'aW9uc1Jlc3BvbnNlIgOQAgESYwoLVW5yZWFkQ291bnQSJi5za2lsaWVudC5ub3RpZnkudjEuVW'
    '5yZWFkQ291bnRSZXF1ZXN0Gicuc2tpbGllbnQubm90aWZ5LnYxLlVucmVhZENvdW50UmVzcG9u'
    'c2UiA5ACARJVCghNYXJrUmVhZBIjLnNraWxpZW50Lm5vdGlmeS52MS5NYXJrUmVhZFJlcXVlc3'
    'QaJC5za2lsaWVudC5ub3RpZnkudjEuTWFya1JlYWRSZXNwb25zZRJeCgtNYXJrQWxsUmVhZBIm'
    'LnNraWxpZW50Lm5vdGlmeS52MS5NYXJrQWxsUmVhZFJlcXVlc3QaJy5za2lsaWVudC5ub3RpZn'
    'kudjEuTWFya0FsbFJlYWRSZXNwb25zZRJkCg1Ub3VjaEFjdGl2aXR5Eiguc2tpbGllbnQubm90'
    'aWZ5LnYxLlRvdWNoQWN0aXZpdHlSZXF1ZXN0Gikuc2tpbGllbnQubm90aWZ5LnYxLlRvdWNoQW'
    'N0aXZpdHlSZXNwb25zZRJgCgpNeVNldHRpbmdzEiUuc2tpbGllbnQubm90aWZ5LnYxLk15U2V0'
    'dGluZ3NSZXF1ZXN0GiYuc2tpbGllbnQubm90aWZ5LnYxLk15U2V0dGluZ3NSZXNwb25zZSIDkA'
    'IBElIKB1NldFByZWYSIi5za2lsaWVudC5ub3RpZnkudjEuU2V0UHJlZlJlcXVlc3QaIy5za2ls'
    'aWVudC5ub3RpZnkudjEuU2V0UHJlZlJlc3BvbnNlEmkKDVB1c2hQdWJsaWNLZXkSKC5za2lsaW'
    'VudC5ub3RpZnkudjEuUHVzaFB1YmxpY0tleVJlcXVlc3QaKS5za2lsaWVudC5ub3RpZnkudjEu'
    'UHVzaFB1YmxpY0tleVJlc3BvbnNlIgOQAgESbAoOTXlQdXNoU2V0dGluZ3MSKS5za2lsaWVudC'
    '5ub3RpZnkudjEuTXlQdXNoU2V0dGluZ3NSZXF1ZXN0Giouc2tpbGllbnQubm90aWZ5LnYxLk15'
    'UHVzaFNldHRpbmdzUmVzcG9uc2UiA5ACARJeCgtTZXRQdXNoUHJlZhImLnNraWxpZW50Lm5vdG'
    'lmeS52MS5TZXRQdXNoUHJlZlJlcXVlc3QaJy5za2lsaWVudC5ub3RpZnkudjEuU2V0UHVzaFBy'
    'ZWZSZXNwb25zZRJ5ChRTYXZlUHVzaFN1YnNjcmlwdGlvbhIvLnNraWxpZW50Lm5vdGlmeS52MS'
    '5TYXZlUHVzaFN1YnNjcmlwdGlvblJlcXVlc3QaMC5za2lsaWVudC5ub3RpZnkudjEuU2F2ZVB1'
    'c2hTdWJzY3JpcHRpb25SZXNwb25zZRJ/ChZEZWxldGVQdXNoU3Vic2NyaXB0aW9uEjEuc2tpbG'
    'llbnQubm90aWZ5LnYxLkRlbGV0ZVB1c2hTdWJzY3JpcHRpb25SZXF1ZXN0GjIuc2tpbGllbnQu'
    'bm90aWZ5LnYxLkRlbGV0ZVB1c2hTdWJzY3JpcHRpb25SZXNwb25zZRJkCg1TYXZlQXBwRGV2aW'
    'NlEiguc2tpbGllbnQubm90aWZ5LnYxLlNhdmVBcHBEZXZpY2VSZXF1ZXN0Gikuc2tpbGllbnQu'
    'bm90aWZ5LnYxLlNhdmVBcHBEZXZpY2VSZXNwb25zZRJqCg9EZWxldGVBcHBEZXZpY2USKi5za2'
    'lsaWVudC5ub3RpZnkudjEuRGVsZXRlQXBwRGV2aWNlUmVxdWVzdBorLnNraWxpZW50Lm5vdGlm'
    'eS52MS5EZWxldGVBcHBEZXZpY2VSZXNwb25zZRJkCg1RdWV1ZU9wc0FsZXJ0Eiguc2tpbGllbn'
    'Qubm90aWZ5LnYxLlF1ZXVlT3BzQWxlcnRSZXF1ZXN0Gikuc2tpbGllbnQubm90aWZ5LnYxLlF1'
    'ZXVlT3BzQWxlcnRSZXNwb25zZRJwChFTZW5kVHJhbnNhY3Rpb25hbBIsLnNraWxpZW50Lm5vdG'
    'lmeS52MS5TZW5kVHJhbnNhY3Rpb25hbFJlcXVlc3QaLS5za2lsaWVudC5ub3RpZnkudjEuU2Vu'
    'ZFRyYW5zYWN0aW9uYWxSZXNwb25zZRJbCgpMYXN0QWN0aXZlEiUuc2tpbGllbnQubm90aWZ5Ln'
    'YxLkxhc3RBY3RpdmVSZXF1ZXN0GiYuc2tpbGllbnQubm90aWZ5LnYxLkxhc3RBY3RpdmVSZXNw'
    'b25zZQ==');
