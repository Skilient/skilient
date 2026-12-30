// This is a generated file - do not edit.
//
// Generated from skilient/work/v1/work.proto.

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

@$core.Deprecated('Use roleInputDescriptor instead')
const RoleInput$json = {
  '1': 'RoleInput',
  '2': [
    {'1': 'title', '3': 1, '4': 1, '5': 9, '10': 'title'},
    {'1': 'skill_ids', '3': 2, '4': 3, '5': 9, '10': 'skillIds'},
    {'1': 'slots', '3': 3, '4': 1, '5': 5, '10': 'slots'},
  ],
};

/// Descriptor for `RoleInput`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List roleInputDescriptor = $convert.base64Decode(
    'CglSb2xlSW5wdXQSFAoFdGl0bGUYASABKAlSBXRpdGxlEhsKCXNraWxsX2lkcxgCIAMoCVIIc2'
    'tpbGxJZHMSFAoFc2xvdHMYAyABKAVSBXNsb3Rz');

@$core.Deprecated('Use createVentureRequestDescriptor instead')
const CreateVentureRequest$json = {
  '1': 'CreateVentureRequest',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 9, '10': 'type'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'description', '3': 3, '4': 1, '5': 9, '10': 'description'},
    {'1': 'visibility', '3': 4, '4': 1, '5': 9, '10': 'visibility'},
    {'1': 'stage', '3': 5, '4': 1, '5': 9, '10': 'stage'},
    {'1': 'pitch_url', '3': 6, '4': 1, '5': 9, '10': 'pitchUrl'},
    {'1': 'affiliation', '3': 7, '4': 1, '5': 9, '10': 'affiliation'},
    {'1': 'skill_ids', '3': 8, '4': 3, '5': 9, '10': 'skillIds'},
    {'1': 'team_size', '3': 9, '4': 1, '5': 5, '10': 'teamSize'},
    {
      '1': 'roles',
      '3': 10,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.RoleInput',
      '10': 'roles'
    },
    {'1': 'questions', '3': 11, '4': 3, '5': 9, '10': 'questions'},
    {'1': 'idea_id', '3': 12, '4': 1, '5': 9, '10': 'ideaId'},
  ],
};

/// Descriptor for `CreateVentureRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createVentureRequestDescriptor = $convert.base64Decode(
    'ChRDcmVhdGVWZW50dXJlUmVxdWVzdBISCgR0eXBlGAEgASgJUgR0eXBlEhQKBXRpdGxlGAIgAS'
    'gJUgV0aXRsZRIgCgtkZXNjcmlwdGlvbhgDIAEoCVILZGVzY3JpcHRpb24SHgoKdmlzaWJpbGl0'
    'eRgEIAEoCVIKdmlzaWJpbGl0eRIUCgVzdGFnZRgFIAEoCVIFc3RhZ2USGwoJcGl0Y2hfdXJsGA'
    'YgASgJUghwaXRjaFVybBIgCgthZmZpbGlhdGlvbhgHIAEoCVILYWZmaWxpYXRpb24SGwoJc2tp'
    'bGxfaWRzGAggAygJUghza2lsbElkcxIbCgl0ZWFtX3NpemUYCSABKAVSCHRlYW1TaXplEjEKBX'
    'JvbGVzGAogAygLMhsuc2tpbGllbnQud29yay52MS5Sb2xlSW5wdXRSBXJvbGVzEhwKCXF1ZXN0'
    'aW9ucxgLIAMoCVIJcXVlc3Rpb25zEhcKB2lkZWFfaWQYDCABKAlSBmlkZWFJZA==');

@$core.Deprecated('Use createVentureResponseDescriptor instead')
const CreateVentureResponse$json = {
  '1': 'CreateVentureResponse',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
  ],
};

/// Descriptor for `CreateVentureResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createVentureResponseDescriptor = $convert.base64Decode(
    'ChVDcmVhdGVWZW50dXJlUmVzcG9uc2USHQoKdmVudHVyZV9pZBgBIAEoCVIJdmVudHVyZUlk');

@$core.Deprecated('Use updateVentureRequestDescriptor instead')
const UpdateVentureRequest$json = {
  '1': 'UpdateVentureRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'title', '17': true},
    {
      '1': 'description',
      '3': 3,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'description',
      '17': true
    },
    {
      '1': 'visibility',
      '3': 4,
      '4': 1,
      '5': 9,
      '9': 2,
      '10': 'visibility',
      '17': true
    },
    {'1': 'stage', '3': 5, '4': 1, '5': 9, '9': 3, '10': 'stage', '17': true},
    {
      '1': 'pitch_url',
      '3': 6,
      '4': 1,
      '5': 9,
      '9': 4,
      '10': 'pitchUrl',
      '17': true
    },
    {
      '1': 'affiliation',
      '3': 7,
      '4': 1,
      '5': 9,
      '9': 5,
      '10': 'affiliation',
      '17': true
    },
    {'1': 'set_skill_ids', '3': 8, '4': 1, '5': 8, '10': 'setSkillIds'},
    {'1': 'skill_ids', '3': 9, '4': 3, '5': 9, '10': 'skillIds'},
    {
      '1': 'team_size',
      '3': 10,
      '4': 1,
      '5': 5,
      '9': 6,
      '10': 'teamSize',
      '17': true
    },
  ],
  '8': [
    {'1': '_title'},
    {'1': '_description'},
    {'1': '_visibility'},
    {'1': '_stage'},
    {'1': '_pitch_url'},
    {'1': '_affiliation'},
    {'1': '_team_size'},
  ],
};

/// Descriptor for `UpdateVentureRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateVentureRequestDescriptor = $convert.base64Decode(
    'ChRVcGRhdGVWZW50dXJlUmVxdWVzdBIdCgp2ZW50dXJlX2lkGAEgASgJUgl2ZW50dXJlSWQSGQ'
    'oFdGl0bGUYAiABKAlIAFIFdGl0bGWIAQESJQoLZGVzY3JpcHRpb24YAyABKAlIAVILZGVzY3Jp'
    'cHRpb26IAQESIwoKdmlzaWJpbGl0eRgEIAEoCUgCUgp2aXNpYmlsaXR5iAEBEhkKBXN0YWdlGA'
    'UgASgJSANSBXN0YWdliAEBEiAKCXBpdGNoX3VybBgGIAEoCUgEUghwaXRjaFVybIgBARIlCgth'
    'ZmZpbGlhdGlvbhgHIAEoCUgFUgthZmZpbGlhdGlvbogBARIiCg1zZXRfc2tpbGxfaWRzGAggAS'
    'gIUgtzZXRTa2lsbElkcxIbCglza2lsbF9pZHMYCSADKAlSCHNraWxsSWRzEiAKCXRlYW1fc2l6'
    'ZRgKIAEoBUgGUgh0ZWFtU2l6ZYgBAUIICgZfdGl0bGVCDgoMX2Rlc2NyaXB0aW9uQg0KC192aX'
    'NpYmlsaXR5QggKBl9zdGFnZUIMCgpfcGl0Y2hfdXJsQg4KDF9hZmZpbGlhdGlvbkIMCgpfdGVh'
    'bV9zaXpl');

@$core.Deprecated('Use updateVentureResponseDescriptor instead')
const UpdateVentureResponse$json = {
  '1': 'UpdateVentureResponse',
};

/// Descriptor for `UpdateVentureResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateVentureResponseDescriptor =
    $convert.base64Decode('ChVVcGRhdGVWZW50dXJlUmVzcG9uc2U=');

@$core.Deprecated('Use transitionVentureRequestDescriptor instead')
const TransitionVentureRequest$json = {
  '1': 'TransitionVentureRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'to', '3': 2, '4': 1, '5': 9, '10': 'to'},
  ],
};

/// Descriptor for `TransitionVentureRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List transitionVentureRequestDescriptor =
    $convert.base64Decode(
        'ChhUcmFuc2l0aW9uVmVudHVyZVJlcXVlc3QSHQoKdmVudHVyZV9pZBgBIAEoCVIJdmVudHVyZU'
        'lkEg4KAnRvGAIgASgJUgJ0bw==');

@$core.Deprecated('Use transitionVentureResponseDescriptor instead')
const TransitionVentureResponse$json = {
  '1': 'TransitionVentureResponse',
};

/// Descriptor for `TransitionVentureResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List transitionVentureResponseDescriptor =
    $convert.base64Decode('ChlUcmFuc2l0aW9uVmVudHVyZVJlc3BvbnNl');

@$core.Deprecated('Use getVentureRequestDescriptor instead')
const GetVentureRequest$json = {
  '1': 'GetVentureRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
  ],
};

/// Descriptor for `GetVentureRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getVentureRequestDescriptor = $convert.base64Decode(
    'ChFHZXRWZW50dXJlUmVxdWVzdBIdCgp2ZW50dXJlX2lkGAEgASgJUgl2ZW50dXJlSWQ=');

@$core.Deprecated('Use ventureDescriptor instead')
const Venture$json = {
  '1': 'Venture',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'description', '3': 4, '4': 1, '5': 9, '10': 'description'},
    {'1': 'status', '3': 5, '4': 1, '5': 9, '10': 'status'},
    {'1': 'visibility', '3': 6, '4': 1, '5': 9, '10': 'visibility'},
    {'1': 'stage', '3': 7, '4': 1, '5': 9, '10': 'stage'},
    {'1': 'pitch_url', '3': 8, '4': 1, '5': 9, '10': 'pitchUrl'},
    {'1': 'affiliation', '3': 9, '4': 1, '5': 9, '10': 'affiliation'},
    {'1': 'skill_ids', '3': 10, '4': 3, '5': 9, '10': 'skillIds'},
    {'1': 'team_size', '3': 11, '4': 1, '5': 5, '10': 'teamSize'},
    {'1': 'owner_id', '3': 12, '4': 1, '5': 9, '10': 'ownerId'},
    {'1': 'university_id', '3': 13, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'repo_full_name', '3': 14, '4': 1, '5': 9, '10': 'repoFullName'},
    {'1': 'created_at', '3': 15, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'completed_at', '3': 16, '4': 1, '5': 9, '10': 'completedAt'},
    {'1': 'abandoned_at', '3': 17, '4': 1, '5': 9, '10': 'abandonedAt'},
    {'1': 'repo_id', '3': 18, '4': 1, '5': 3, '10': 'repoId'},
    {'1': 'idea_id', '3': 19, '4': 1, '5': 9, '10': 'ideaId'},
  ],
};

/// Descriptor for `Venture`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ventureDescriptor = $convert.base64Decode(
    'CgdWZW50dXJlEg4KAmlkGAEgASgJUgJpZBISCgR0eXBlGAIgASgJUgR0eXBlEhQKBXRpdGxlGA'
    'MgASgJUgV0aXRsZRIgCgtkZXNjcmlwdGlvbhgEIAEoCVILZGVzY3JpcHRpb24SFgoGc3RhdHVz'
    'GAUgASgJUgZzdGF0dXMSHgoKdmlzaWJpbGl0eRgGIAEoCVIKdmlzaWJpbGl0eRIUCgVzdGFnZR'
    'gHIAEoCVIFc3RhZ2USGwoJcGl0Y2hfdXJsGAggASgJUghwaXRjaFVybBIgCgthZmZpbGlhdGlv'
    'bhgJIAEoCVILYWZmaWxpYXRpb24SGwoJc2tpbGxfaWRzGAogAygJUghza2lsbElkcxIbCgl0ZW'
    'FtX3NpemUYCyABKAVSCHRlYW1TaXplEhkKCG93bmVyX2lkGAwgASgJUgdvd25lcklkEiMKDXVu'
    'aXZlcnNpdHlfaWQYDSABKAlSDHVuaXZlcnNpdHlJZBIkCg5yZXBvX2Z1bGxfbmFtZRgOIAEoCV'
    'IMcmVwb0Z1bGxOYW1lEh0KCmNyZWF0ZWRfYXQYDyABKAlSCWNyZWF0ZWRBdBIhCgxjb21wbGV0'
    'ZWRfYXQYECABKAlSC2NvbXBsZXRlZEF0EiEKDGFiYW5kb25lZF9hdBgRIAEoCVILYWJhbmRvbm'
    'VkQXQSFwoHcmVwb19pZBgSIAEoA1IGcmVwb0lkEhcKB2lkZWFfaWQYEyABKAlSBmlkZWFJZA==');

@$core.Deprecated('Use teamMemberDescriptor instead')
const TeamMember$json = {
  '1': 'TeamMember',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'team_role', '3': 2, '4': 1, '5': 9, '10': 'teamRole'},
    {'1': 'joined_at', '3': 3, '4': 1, '5': 9, '10': 'joinedAt'},
    {'1': 'is_owner', '3': 4, '4': 1, '5': 8, '10': 'isOwner'},
    {'1': 'profile_visible', '3': 5, '4': 1, '5': 8, '10': 'profileVisible'},
  ],
};

/// Descriptor for `TeamMember`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List teamMemberDescriptor = $convert.base64Decode(
    'CgpUZWFtTWVtYmVyEhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBIbCgl0ZWFtX3JvbGUYAiABKA'
    'lSCHRlYW1Sb2xlEhsKCWpvaW5lZF9hdBgDIAEoCVIIam9pbmVkQXQSGQoIaXNfb3duZXIYBCAB'
    'KAhSB2lzT3duZXISJwoPcHJvZmlsZV92aXNpYmxlGAUgASgIUg5wcm9maWxlVmlzaWJsZQ==');

@$core.Deprecated('Use ventureRoleDescriptor instead')
const VentureRole$json = {
  '1': 'VentureRole',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'skill_ids', '3': 3, '4': 3, '5': 9, '10': 'skillIds'},
    {'1': 'slots', '3': 4, '4': 1, '5': 5, '10': 'slots'},
    {'1': 'filled', '3': 5, '4': 1, '5': 5, '10': 'filled'},
  ],
};

/// Descriptor for `VentureRole`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ventureRoleDescriptor = $convert.base64Decode(
    'CgtWZW50dXJlUm9sZRIOCgJpZBgBIAEoCVICaWQSFAoFdGl0bGUYAiABKAlSBXRpdGxlEhsKCX'
    'NraWxsX2lkcxgDIAMoCVIIc2tpbGxJZHMSFAoFc2xvdHMYBCABKAVSBXNsb3RzEhYKBmZpbGxl'
    'ZBgFIAEoBVIGZmlsbGVk');

@$core.Deprecated('Use ventureQuestionDescriptor instead')
const VentureQuestion$json = {
  '1': 'VentureQuestion',
  '2': [
    {'1': 'position', '3': 1, '4': 1, '5': 5, '10': 'position'},
    {'1': 'body', '3': 2, '4': 1, '5': 9, '10': 'body'},
  ],
};

/// Descriptor for `VentureQuestion`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ventureQuestionDescriptor = $convert.base64Decode(
    'Cg9WZW50dXJlUXVlc3Rpb24SGgoIcG9zaXRpb24YASABKAVSCHBvc2l0aW9uEhIKBGJvZHkYAi'
    'ABKAlSBGJvZHk=');

@$core.Deprecated('Use getVentureResponseDescriptor instead')
const GetVentureResponse$json = {
  '1': 'GetVentureResponse',
  '2': [
    {
      '1': 'venture',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.skilient.work.v1.Venture',
      '10': 'venture'
    },
    {'1': 'by_link_only', '3': 2, '4': 1, '5': 8, '10': 'byLinkOnly'},
    {
      '1': 'team',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.TeamMember',
      '10': 'team'
    },
    {
      '1': 'roles',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.VentureRole',
      '10': 'roles'
    },
    {
      '1': 'questions',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.VentureQuestion',
      '10': 'questions'
    },
    {'1': 'members', '3': 6, '4': 1, '5': 5, '10': 'members'},
    {'1': 'followers', '3': 7, '4': 1, '5': 5, '10': 'followers'},
    {'1': 'deliverables', '3': 8, '4': 1, '5': 5, '10': 'deliverables'},
    {'1': 'updates', '3': 9, '4': 1, '5': 5, '10': 'updates'},
    {'1': 'is_member', '3': 10, '4': 1, '5': 8, '10': 'isMember'},
    {'1': 'is_owner', '3': 11, '4': 1, '5': 8, '10': 'isOwner'},
    {'1': 'following', '3': 12, '4': 1, '5': 8, '10': 'following'},
    {
      '1': 'pending_application_id',
      '3': 13,
      '4': 1,
      '5': 9,
      '10': 'pendingApplicationId'
    },
    {
      '1': 'pending_invite_id',
      '3': 14,
      '4': 1,
      '5': 9,
      '10': 'pendingInviteId'
    },
    {
      '1': 'viewer_university_id',
      '3': 15,
      '4': 1,
      '5': 9,
      '10': 'viewerUniversityId'
    },
  ],
};

/// Descriptor for `GetVentureResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getVentureResponseDescriptor = $convert.base64Decode(
    'ChJHZXRWZW50dXJlUmVzcG9uc2USMwoHdmVudHVyZRgBIAEoCzIZLnNraWxpZW50Lndvcmsudj'
    'EuVmVudHVyZVIHdmVudHVyZRIgCgxieV9saW5rX29ubHkYAiABKAhSCmJ5TGlua09ubHkSMAoE'
    'dGVhbRgDIAMoCzIcLnNraWxpZW50LndvcmsudjEuVGVhbU1lbWJlclIEdGVhbRIzCgVyb2xlcx'
    'gEIAMoCzIdLnNraWxpZW50LndvcmsudjEuVmVudHVyZVJvbGVSBXJvbGVzEj8KCXF1ZXN0aW9u'
    'cxgFIAMoCzIhLnNraWxpZW50LndvcmsudjEuVmVudHVyZVF1ZXN0aW9uUglxdWVzdGlvbnMSGA'
    'oHbWVtYmVycxgGIAEoBVIHbWVtYmVycxIcCglmb2xsb3dlcnMYByABKAVSCWZvbGxvd2VycxIi'
    'CgxkZWxpdmVyYWJsZXMYCCABKAVSDGRlbGl2ZXJhYmxlcxIYCgd1cGRhdGVzGAkgASgFUgd1cG'
    'RhdGVzEhsKCWlzX21lbWJlchgKIAEoCFIIaXNNZW1iZXISGQoIaXNfb3duZXIYCyABKAhSB2lz'
    'T3duZXISHAoJZm9sbG93aW5nGAwgASgIUglmb2xsb3dpbmcSNAoWcGVuZGluZ19hcHBsaWNhdG'
    'lvbl9pZBgNIAEoCVIUcGVuZGluZ0FwcGxpY2F0aW9uSWQSKgoRcGVuZGluZ19pbnZpdGVfaWQY'
    'DiABKAlSD3BlbmRpbmdJbnZpdGVJZBIwChR2aWV3ZXJfdW5pdmVyc2l0eV9pZBgPIAEoCVISdm'
    'lld2VyVW5pdmVyc2l0eUlk');

@$core.Deprecated('Use browseVenturesRequestDescriptor instead')
const BrowseVenturesRequest$json = {
  '1': 'BrowseVenturesRequest',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 9, '10': 'type'},
    {'1': 'status', '3': 2, '4': 1, '5': 9, '10': 'status'},
    {'1': 'open_roles', '3': 3, '4': 1, '5': 8, '10': 'openRoles'},
    {'1': 'my_university', '3': 4, '4': 1, '5': 8, '10': 'myUniversity'},
    {'1': 'before', '3': 5, '4': 1, '5': 9, '10': 'before'},
    {'1': 'limit', '3': 6, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `BrowseVenturesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List browseVenturesRequestDescriptor = $convert.base64Decode(
    'ChVCcm93c2VWZW50dXJlc1JlcXVlc3QSEgoEdHlwZRgBIAEoCVIEdHlwZRIWCgZzdGF0dXMYAi'
    'ABKAlSBnN0YXR1cxIdCgpvcGVuX3JvbGVzGAMgASgIUglvcGVuUm9sZXMSIwoNbXlfdW5pdmVy'
    'c2l0eRgEIAEoCFIMbXlVbml2ZXJzaXR5EhYKBmJlZm9yZRgFIAEoCVIGYmVmb3JlEhQKBWxpbW'
    'l0GAYgASgFUgVsaW1pdA==');

@$core.Deprecated('Use searchVenturesRequestDescriptor instead')
const SearchVenturesRequest$json = {
  '1': 'SearchVenturesRequest',
  '2': [
    {'1': 'q', '3': 1, '4': 1, '5': 9, '10': 'q'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
    {'1': 'skill_id', '3': 3, '4': 1, '5': 9, '10': 'skillId'},
    {'1': 'university_id', '3': 4, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'offset', '3': 5, '4': 1, '5': 5, '10': 'offset'},
  ],
};

/// Descriptor for `SearchVenturesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchVenturesRequestDescriptor = $convert.base64Decode(
    'ChVTZWFyY2hWZW50dXJlc1JlcXVlc3QSDAoBcRgBIAEoCVIBcRISCgR0eXBlGAIgASgJUgR0eX'
    'BlEhkKCHNraWxsX2lkGAMgASgJUgdza2lsbElkEiMKDXVuaXZlcnNpdHlfaWQYBCABKAlSDHVu'
    'aXZlcnNpdHlJZBIWCgZvZmZzZXQYBSABKAVSBm9mZnNldA==');

@$core.Deprecated('Use ventureSummaryDescriptor instead')
const VentureSummary$json = {
  '1': 'VentureSummary',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'summary', '3': 4, '4': 1, '5': 9, '10': 'summary'},
    {'1': 'status', '3': 5, '4': 1, '5': 9, '10': 'status'},
    {'1': 'visibility', '3': 6, '4': 1, '5': 9, '10': 'visibility'},
    {'1': 'stage', '3': 7, '4': 1, '5': 9, '10': 'stage'},
    {'1': 'skill_ids', '3': 8, '4': 3, '5': 9, '10': 'skillIds'},
    {'1': 'university_id', '3': 9, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'owner_id', '3': 10, '4': 1, '5': 9, '10': 'ownerId'},
    {'1': 'members', '3': 11, '4': 1, '5': 5, '10': 'members'},
    {'1': 'team_size', '3': 12, '4': 1, '5': 5, '10': 'teamSize'},
    {'1': 'open_slots', '3': 13, '4': 1, '5': 5, '10': 'openSlots'},
    {'1': 'created_at', '3': 14, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `VentureSummary`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ventureSummaryDescriptor = $convert.base64Decode(
    'Cg5WZW50dXJlU3VtbWFyeRIOCgJpZBgBIAEoCVICaWQSEgoEdHlwZRgCIAEoCVIEdHlwZRIUCg'
    'V0aXRsZRgDIAEoCVIFdGl0bGUSGAoHc3VtbWFyeRgEIAEoCVIHc3VtbWFyeRIWCgZzdGF0dXMY'
    'BSABKAlSBnN0YXR1cxIeCgp2aXNpYmlsaXR5GAYgASgJUgp2aXNpYmlsaXR5EhQKBXN0YWdlGA'
    'cgASgJUgVzdGFnZRIbCglza2lsbF9pZHMYCCADKAlSCHNraWxsSWRzEiMKDXVuaXZlcnNpdHlf'
    'aWQYCSABKAlSDHVuaXZlcnNpdHlJZBIZCghvd25lcl9pZBgKIAEoCVIHb3duZXJJZBIYCgdtZW'
    '1iZXJzGAsgASgFUgdtZW1iZXJzEhsKCXRlYW1fc2l6ZRgMIAEoBVIIdGVhbVNpemUSHQoKb3Bl'
    'bl9zbG90cxgNIAEoBVIJb3BlblNsb3RzEh0KCmNyZWF0ZWRfYXQYDiABKAlSCWNyZWF0ZWRBdA'
    '==');

@$core.Deprecated('Use browseVenturesResponseDescriptor instead')
const BrowseVenturesResponse$json = {
  '1': 'BrowseVenturesResponse',
  '2': [
    {
      '1': 'ventures',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.VentureSummary',
      '10': 'ventures'
    },
  ],
};

/// Descriptor for `BrowseVenturesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List browseVenturesResponseDescriptor =
    $convert.base64Decode(
        'ChZCcm93c2VWZW50dXJlc1Jlc3BvbnNlEjwKCHZlbnR1cmVzGAEgAygLMiAuc2tpbGllbnQud2'
        '9yay52MS5WZW50dXJlU3VtbWFyeVIIdmVudHVyZXM=');

@$core.Deprecated('Use profileVenturesRequestDescriptor instead')
const ProfileVenturesRequest$json = {
  '1': 'ProfileVenturesRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `ProfileVenturesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List profileVenturesRequestDescriptor =
    $convert.base64Decode(
        'ChZQcm9maWxlVmVudHVyZXNSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZA==');

@$core.Deprecated('Use profileVenturesResponseDescriptor instead')
const ProfileVenturesResponse$json = {
  '1': 'ProfileVenturesResponse',
  '2': [
    {
      '1': 'ventures',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.ProfileVenturesResponse.Entry',
      '10': 'ventures'
    },
  ],
  '3': [ProfileVenturesResponse_Entry$json],
};

@$core.Deprecated('Use profileVenturesResponseDescriptor instead')
const ProfileVenturesResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'status', '3': 4, '4': 1, '5': 9, '10': 'status'},
    {'1': 'team_role', '3': 5, '4': 1, '5': 9, '10': 'teamRole'},
    {'1': 'is_owner', '3': 6, '4': 1, '5': 8, '10': 'isOwner'},
    {'1': 'joined_at', '3': 7, '4': 1, '5': 9, '10': 'joinedAt'},
  ],
};

/// Descriptor for `ProfileVenturesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List profileVenturesResponseDescriptor = $convert.base64Decode(
    'ChdQcm9maWxlVmVudHVyZXNSZXNwb25zZRJLCgh2ZW50dXJlcxgBIAMoCzIvLnNraWxpZW50Ln'
    'dvcmsudjEuUHJvZmlsZVZlbnR1cmVzUmVzcG9uc2UuRW50cnlSCHZlbnR1cmVzGq4BCgVFbnRy'
    'eRIOCgJpZBgBIAEoCVICaWQSEgoEdHlwZRgCIAEoCVIEdHlwZRIUCgV0aXRsZRgDIAEoCVIFdG'
    'l0bGUSFgoGc3RhdHVzGAQgASgJUgZzdGF0dXMSGwoJdGVhbV9yb2xlGAUgASgJUgh0ZWFtUm9s'
    'ZRIZCghpc19vd25lchgGIAEoCFIHaXNPd25lchIbCglqb2luZWRfYXQYByABKAlSCGpvaW5lZE'
    'F0');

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

@$core.Deprecated('Use ventureUpdatesRequestDescriptor instead')
const VentureUpdatesRequest$json = {
  '1': 'VentureUpdatesRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
  ],
};

/// Descriptor for `VentureUpdatesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ventureUpdatesRequestDescriptor = $convert.base64Decode(
    'ChVWZW50dXJlVXBkYXRlc1JlcXVlc3QSHQoKdmVudHVyZV9pZBgBIAEoCVIJdmVudHVyZUlk');

@$core.Deprecated('Use followedVentureUpdatesRequestDescriptor instead')
const FollowedVentureUpdatesRequest$json = {
  '1': 'FollowedVentureUpdatesRequest',
};

/// Descriptor for `FollowedVentureUpdatesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List followedVentureUpdatesRequestDescriptor =
    $convert.base64Decode('Ch1Gb2xsb3dlZFZlbnR1cmVVcGRhdGVzUmVxdWVzdA==');

@$core.Deprecated('Use ventureUpdateDescriptor instead')
const VentureUpdate$json = {
  '1': 'VentureUpdate',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'venture_id', '3': 2, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'venture_title', '3': 3, '4': 1, '5': 9, '10': 'ventureTitle'},
    {'1': 'author_id', '3': 4, '4': 1, '5': 9, '10': 'authorId'},
    {'1': 'body', '3': 5, '4': 1, '5': 9, '10': 'body'},
    {
      '1': 'media',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.Media',
      '10': 'media'
    },
    {'1': 'created_at', '3': 7, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'can_delete', '3': 8, '4': 1, '5': 8, '10': 'canDelete'},
  ],
};

/// Descriptor for `VentureUpdate`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ventureUpdateDescriptor = $convert.base64Decode(
    'Cg1WZW50dXJlVXBkYXRlEg4KAmlkGAEgASgJUgJpZBIdCgp2ZW50dXJlX2lkGAIgASgJUgl2ZW'
    '50dXJlSWQSIwoNdmVudHVyZV90aXRsZRgDIAEoCVIMdmVudHVyZVRpdGxlEhsKCWF1dGhvcl9p'
    'ZBgEIAEoCVIIYXV0aG9ySWQSEgoEYm9keRgFIAEoCVIEYm9keRItCgVtZWRpYRgGIAMoCzIXLn'
    'NraWxpZW50LndvcmsudjEuTWVkaWFSBW1lZGlhEh0KCmNyZWF0ZWRfYXQYByABKAlSCWNyZWF0'
    'ZWRBdBIdCgpjYW5fZGVsZXRlGAggASgIUgljYW5EZWxldGU=');

@$core.Deprecated('Use ventureUpdatesResponseDescriptor instead')
const VentureUpdatesResponse$json = {
  '1': 'VentureUpdatesResponse',
  '2': [
    {
      '1': 'updates',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.VentureUpdate',
      '10': 'updates'
    },
  ],
};

/// Descriptor for `VentureUpdatesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ventureUpdatesResponseDescriptor =
    $convert.base64Decode(
        'ChZWZW50dXJlVXBkYXRlc1Jlc3BvbnNlEjkKB3VwZGF0ZXMYASADKAsyHy5za2lsaWVudC53b3'
        'JrLnYxLlZlbnR1cmVVcGRhdGVSB3VwZGF0ZXM=');

@$core.Deprecated('Use deliverablesRequestDescriptor instead')
const DeliverablesRequest$json = {
  '1': 'DeliverablesRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
  ],
};

/// Descriptor for `DeliverablesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deliverablesRequestDescriptor = $convert.base64Decode(
    'ChNEZWxpdmVyYWJsZXNSZXF1ZXN0Eh0KCnZlbnR1cmVfaWQYASABKAlSCXZlbnR1cmVJZA==');

@$core.Deprecated('Use deliverablesResponseDescriptor instead')
const DeliverablesResponse$json = {
  '1': 'DeliverablesResponse',
  '2': [
    {
      '1': 'deliverables',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.DeliverablesResponse.Entry',
      '10': 'deliverables'
    },
  ],
  '3': [DeliverablesResponse_Entry$json],
};

@$core.Deprecated('Use deliverablesResponseDescriptor instead')
const DeliverablesResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'label', '3': 2, '4': 1, '5': 9, '10': 'label'},
    {'1': 'url', '3': 3, '4': 1, '5': 9, '10': 'url'},
    {'1': 'added_by', '3': 4, '4': 1, '5': 9, '10': 'addedBy'},
    {'1': 'created_at', '3': 5, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `DeliverablesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deliverablesResponseDescriptor = $convert.base64Decode(
    'ChREZWxpdmVyYWJsZXNSZXNwb25zZRJQCgxkZWxpdmVyYWJsZXMYASADKAsyLC5za2lsaWVudC'
    '53b3JrLnYxLkRlbGl2ZXJhYmxlc1Jlc3BvbnNlLkVudHJ5UgxkZWxpdmVyYWJsZXMaeQoFRW50'
    'cnkSDgoCaWQYASABKAlSAmlkEhQKBWxhYmVsGAIgASgJUgVsYWJlbBIQCgN1cmwYAyABKAlSA3'
    'VybBIZCghhZGRlZF9ieRgEIAEoCVIHYWRkZWRCeRIdCgpjcmVhdGVkX2F0GAUgASgJUgljcmVh'
    'dGVkQXQ=');

@$core.Deprecated('Use ownerInvitesRequestDescriptor instead')
const OwnerInvitesRequest$json = {
  '1': 'OwnerInvitesRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
  ],
};

/// Descriptor for `OwnerInvitesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ownerInvitesRequestDescriptor = $convert.base64Decode(
    'ChNPd25lckludml0ZXNSZXF1ZXN0Eh0KCnZlbnR1cmVfaWQYASABKAlSCXZlbnR1cmVJZA==');

@$core.Deprecated('Use ownerInvitesResponseDescriptor instead')
const OwnerInvitesResponse$json = {
  '1': 'OwnerInvitesResponse',
  '2': [
    {
      '1': 'invites',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.OwnerInvitesResponse.Entry',
      '10': 'invites'
    },
  ],
  '3': [OwnerInvitesResponse_Entry$json],
};

@$core.Deprecated('Use ownerInvitesResponseDescriptor instead')
const OwnerInvitesResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'invitee_id', '3': 2, '4': 1, '5': 9, '10': 'inviteeId'},
    {'1': 'created_at', '3': 3, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `OwnerInvitesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ownerInvitesResponseDescriptor = $convert.base64Decode(
    'ChRPd25lckludml0ZXNSZXNwb25zZRJGCgdpbnZpdGVzGAEgAygLMiwuc2tpbGllbnQud29yay'
    '52MS5Pd25lckludml0ZXNSZXNwb25zZS5FbnRyeVIHaW52aXRlcxpVCgVFbnRyeRIOCgJpZBgB'
    'IAEoCVICaWQSHQoKaW52aXRlZV9pZBgCIAEoCVIJaW52aXRlZUlkEh0KCmNyZWF0ZWRfYXQYAy'
    'ABKAlSCWNyZWF0ZWRBdA==');

@$core.Deprecated('Use myRequestsRequestDescriptor instead')
const MyRequestsRequest$json = {
  '1': 'MyRequestsRequest',
};

/// Descriptor for `MyRequestsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myRequestsRequestDescriptor =
    $convert.base64Decode('ChFNeVJlcXVlc3RzUmVxdWVzdA==');

@$core.Deprecated('Use myRequestsResponseDescriptor instead')
const MyRequestsResponse$json = {
  '1': 'MyRequestsResponse',
  '2': [
    {
      '1': 'applications',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.MyRequestsResponse.Application',
      '10': 'applications'
    },
    {
      '1': 'invites',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.MyRequestsResponse.Invite',
      '10': 'invites'
    },
  ],
  '3': [
    MyRequestsResponse_Message$json,
    MyRequestsResponse_Application$json,
    MyRequestsResponse_Invite$json
  ],
};

@$core.Deprecated('Use myRequestsResponseDescriptor instead')
const MyRequestsResponse_Message$json = {
  '1': 'Message',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {'1': 'sender_id', '3': 2, '4': 1, '5': 9, '10': 'senderId'},
    {'1': 'body', '3': 3, '4': 1, '5': 9, '10': 'body'},
    {'1': 'created_at', '3': 4, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

@$core.Deprecated('Use myRequestsResponseDescriptor instead')
const MyRequestsResponse_Application$json = {
  '1': 'Application',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'venture_id', '3': 2, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'venture_title', '3': 3, '4': 1, '5': 9, '10': 'ventureTitle'},
    {'1': 'venture_type', '3': 4, '4': 1, '5': 9, '10': 'ventureType'},
    {'1': 'role_id', '3': 5, '4': 1, '5': 9, '10': 'roleId'},
    {'1': 'role_title', '3': 6, '4': 1, '5': 9, '10': 'roleTitle'},
    {'1': 'candidate_id', '3': 7, '4': 1, '5': 9, '10': 'candidateId'},
    {'1': 'owner_id', '3': 8, '4': 1, '5': 9, '10': 'ownerId'},
    {'1': 'status', '3': 9, '4': 1, '5': 9, '10': 'status'},
    {'1': 'message', '3': 10, '4': 1, '5': 9, '10': 'message'},
    {'1': 'answers_json', '3': 11, '4': 1, '5': 9, '10': 'answersJson'},
    {'1': 'created_at', '3': 12, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'decided_at', '3': 13, '4': 1, '5': 9, '10': 'decidedAt'},
    {
      '1': 'messages',
      '3': 14,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.MyRequestsResponse.Message',
      '10': 'messages'
    },
    {'1': 'sent', '3': 15, '4': 1, '5': 8, '10': 'sent'},
  ],
};

@$core.Deprecated('Use myRequestsResponseDescriptor instead')
const MyRequestsResponse_Invite$json = {
  '1': 'Invite',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'venture_id', '3': 2, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'venture_title', '3': 3, '4': 1, '5': 9, '10': 'ventureTitle'},
    {'1': 'venture_type', '3': 4, '4': 1, '5': 9, '10': 'ventureType'},
    {'1': 'inviter_id', '3': 5, '4': 1, '5': 9, '10': 'inviterId'},
    {'1': 'status', '3': 6, '4': 1, '5': 9, '10': 'status'},
    {'1': 'created_at', '3': 7, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `MyRequestsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myRequestsResponseDescriptor = $convert.base64Decode(
    'ChJNeVJlcXVlc3RzUmVzcG9uc2USVAoMYXBwbGljYXRpb25zGAEgAygLMjAuc2tpbGllbnQud2'
    '9yay52MS5NeVJlcXVlc3RzUmVzcG9uc2UuQXBwbGljYXRpb25SDGFwcGxpY2F0aW9ucxJFCgdp'
    'bnZpdGVzGAIgAygLMisuc2tpbGllbnQud29yay52MS5NeVJlcXVlc3RzUmVzcG9uc2UuSW52aX'
    'RlUgdpbnZpdGVzGmkKB01lc3NhZ2USDgoCaWQYASABKANSAmlkEhsKCXNlbmRlcl9pZBgCIAEo'
    'CVIIc2VuZGVySWQSEgoEYm9keRgDIAEoCVIEYm9keRIdCgpjcmVhdGVkX2F0GAQgASgJUgljcm'
    'VhdGVkQXQa6wMKC0FwcGxpY2F0aW9uEg4KAmlkGAEgASgJUgJpZBIdCgp2ZW50dXJlX2lkGAIg'
    'ASgJUgl2ZW50dXJlSWQSIwoNdmVudHVyZV90aXRsZRgDIAEoCVIMdmVudHVyZVRpdGxlEiEKDH'
    'ZlbnR1cmVfdHlwZRgEIAEoCVILdmVudHVyZVR5cGUSFwoHcm9sZV9pZBgFIAEoCVIGcm9sZUlk'
    'Eh0KCnJvbGVfdGl0bGUYBiABKAlSCXJvbGVUaXRsZRIhCgxjYW5kaWRhdGVfaWQYByABKAlSC2'
    'NhbmRpZGF0ZUlkEhkKCG93bmVyX2lkGAggASgJUgdvd25lcklkEhYKBnN0YXR1cxgJIAEoCVIG'
    'c3RhdHVzEhgKB21lc3NhZ2UYCiABKAlSB21lc3NhZ2USIQoMYW5zd2Vyc19qc29uGAsgASgJUg'
    'thbnN3ZXJzSnNvbhIdCgpjcmVhdGVkX2F0GAwgASgJUgljcmVhdGVkQXQSHQoKZGVjaWRlZF9h'
    'dBgNIAEoCVIJZGVjaWRlZEF0EkgKCG1lc3NhZ2VzGA4gAygLMiwuc2tpbGllbnQud29yay52MS'
    '5NeVJlcXVlc3RzUmVzcG9uc2UuTWVzc2FnZVIIbWVzc2FnZXMSEgoEc2VudBgPIAEoCFIEc2Vu'
    'dBrVAQoGSW52aXRlEg4KAmlkGAEgASgJUgJpZBIdCgp2ZW50dXJlX2lkGAIgASgJUgl2ZW50dX'
    'JlSWQSIwoNdmVudHVyZV90aXRsZRgDIAEoCVIMdmVudHVyZVRpdGxlEiEKDHZlbnR1cmVfdHlw'
    'ZRgEIAEoCVILdmVudHVyZVR5cGUSHQoKaW52aXRlcl9pZBgFIAEoCVIJaW52aXRlcklkEhYKBn'
    'N0YXR1cxgGIAEoCVIGc3RhdHVzEh0KCmNyZWF0ZWRfYXQYByABKAlSCWNyZWF0ZWRBdA==');

@$core.Deprecated('Use applyToVentureRequestDescriptor instead')
const ApplyToVentureRequest$json = {
  '1': 'ApplyToVentureRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'role_id', '3': 2, '4': 1, '5': 9, '10': 'roleId'},
    {'1': 'message', '3': 3, '4': 1, '5': 9, '10': 'message'},
    {'1': 'answers', '3': 4, '4': 3, '5': 9, '10': 'answers'},
  ],
};

/// Descriptor for `ApplyToVentureRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List applyToVentureRequestDescriptor = $convert.base64Decode(
    'ChVBcHBseVRvVmVudHVyZVJlcXVlc3QSHQoKdmVudHVyZV9pZBgBIAEoCVIJdmVudHVyZUlkEh'
    'cKB3JvbGVfaWQYAiABKAlSBnJvbGVJZBIYCgdtZXNzYWdlGAMgASgJUgdtZXNzYWdlEhgKB2Fu'
    'c3dlcnMYBCADKAlSB2Fuc3dlcnM=');

@$core.Deprecated('Use applyToVentureResponseDescriptor instead')
const ApplyToVentureResponse$json = {
  '1': 'ApplyToVentureResponse',
  '2': [
    {'1': 'application_id', '3': 1, '4': 1, '5': 9, '10': 'applicationId'},
  ],
};

/// Descriptor for `ApplyToVentureResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List applyToVentureResponseDescriptor =
    $convert.base64Decode(
        'ChZBcHBseVRvVmVudHVyZVJlc3BvbnNlEiUKDmFwcGxpY2F0aW9uX2lkGAEgASgJUg1hcHBsaW'
        'NhdGlvbklk');

@$core.Deprecated('Use decideApplicationRequestDescriptor instead')
const DecideApplicationRequest$json = {
  '1': 'DecideApplicationRequest',
  '2': [
    {'1': 'application_id', '3': 1, '4': 1, '5': 9, '10': 'applicationId'},
    {'1': 'accept', '3': 2, '4': 1, '5': 8, '10': 'accept'},
  ],
};

/// Descriptor for `DecideApplicationRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List decideApplicationRequestDescriptor =
    $convert.base64Decode(
        'ChhEZWNpZGVBcHBsaWNhdGlvblJlcXVlc3QSJQoOYXBwbGljYXRpb25faWQYASABKAlSDWFwcG'
        'xpY2F0aW9uSWQSFgoGYWNjZXB0GAIgASgIUgZhY2NlcHQ=');

@$core.Deprecated('Use decideApplicationResponseDescriptor instead')
const DecideApplicationResponse$json = {
  '1': 'DecideApplicationResponse',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `DecideApplicationResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List decideApplicationResponseDescriptor =
    $convert.base64Decode(
        'ChlEZWNpZGVBcHBsaWNhdGlvblJlc3BvbnNlEhYKBnN0YXR1cxgBIAEoCVIGc3RhdHVz');

@$core.Deprecated('Use withdrawApplicationRequestDescriptor instead')
const WithdrawApplicationRequest$json = {
  '1': 'WithdrawApplicationRequest',
  '2': [
    {'1': 'application_id', '3': 1, '4': 1, '5': 9, '10': 'applicationId'},
  ],
};

/// Descriptor for `WithdrawApplicationRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List withdrawApplicationRequestDescriptor =
    $convert.base64Decode(
        'ChpXaXRoZHJhd0FwcGxpY2F0aW9uUmVxdWVzdBIlCg5hcHBsaWNhdGlvbl9pZBgBIAEoCVINYX'
        'BwbGljYXRpb25JZA==');

@$core.Deprecated('Use withdrawApplicationResponseDescriptor instead')
const WithdrawApplicationResponse$json = {
  '1': 'WithdrawApplicationResponse',
  '2': [
    {'1': 'withdrawn', '3': 1, '4': 1, '5': 8, '10': 'withdrawn'},
  ],
};

/// Descriptor for `WithdrawApplicationResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List withdrawApplicationResponseDescriptor =
    $convert.base64Decode(
        'ChtXaXRoZHJhd0FwcGxpY2F0aW9uUmVzcG9uc2USHAoJd2l0aGRyYXduGAEgASgIUgl3aXRoZH'
        'Jhd24=');

@$core.Deprecated('Use addApplicationMessageRequestDescriptor instead')
const AddApplicationMessageRequest$json = {
  '1': 'AddApplicationMessageRequest',
  '2': [
    {'1': 'application_id', '3': 1, '4': 1, '5': 9, '10': 'applicationId'},
    {'1': 'body', '3': 2, '4': 1, '5': 9, '10': 'body'},
  ],
};

/// Descriptor for `AddApplicationMessageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addApplicationMessageRequestDescriptor =
    $convert.base64Decode(
        'ChxBZGRBcHBsaWNhdGlvbk1lc3NhZ2VSZXF1ZXN0EiUKDmFwcGxpY2F0aW9uX2lkGAEgASgJUg'
        '1hcHBsaWNhdGlvbklkEhIKBGJvZHkYAiABKAlSBGJvZHk=');

@$core.Deprecated('Use addApplicationMessageResponseDescriptor instead')
const AddApplicationMessageResponse$json = {
  '1': 'AddApplicationMessageResponse',
  '2': [
    {'1': 'message_id', '3': 1, '4': 1, '5': 3, '10': 'messageId'},
  ],
};

/// Descriptor for `AddApplicationMessageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addApplicationMessageResponseDescriptor =
    $convert.base64Decode(
        'Ch1BZGRBcHBsaWNhdGlvbk1lc3NhZ2VSZXNwb25zZRIdCgptZXNzYWdlX2lkGAEgASgDUgltZX'
        'NzYWdlSWQ=');

@$core.Deprecated('Use inviteToVentureRequestDescriptor instead')
const InviteToVentureRequest$json = {
  '1': 'InviteToVentureRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
  ],
};

/// Descriptor for `InviteToVentureRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List inviteToVentureRequestDescriptor =
    $convert.base64Decode(
        'ChZJbnZpdGVUb1ZlbnR1cmVSZXF1ZXN0Eh0KCnZlbnR1cmVfaWQYASABKAlSCXZlbnR1cmVJZB'
        'IaCgh1c2VybmFtZRgCIAEoCVIIdXNlcm5hbWU=');

@$core.Deprecated('Use inviteToVentureResponseDescriptor instead')
const InviteToVentureResponse$json = {
  '1': 'InviteToVentureResponse',
  '2': [
    {'1': 'invite_id', '3': 1, '4': 1, '5': 9, '10': 'inviteId'},
  ],
};

/// Descriptor for `InviteToVentureResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List inviteToVentureResponseDescriptor =
    $convert.base64Decode(
        'ChdJbnZpdGVUb1ZlbnR1cmVSZXNwb25zZRIbCglpbnZpdGVfaWQYASABKAlSCGludml0ZUlk');

@$core.Deprecated('Use respondInviteRequestDescriptor instead')
const RespondInviteRequest$json = {
  '1': 'RespondInviteRequest',
  '2': [
    {'1': 'invite_id', '3': 1, '4': 1, '5': 9, '10': 'inviteId'},
    {'1': 'accept', '3': 2, '4': 1, '5': 8, '10': 'accept'},
  ],
};

/// Descriptor for `RespondInviteRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List respondInviteRequestDescriptor = $convert.base64Decode(
    'ChRSZXNwb25kSW52aXRlUmVxdWVzdBIbCglpbnZpdGVfaWQYASABKAlSCGludml0ZUlkEhYKBm'
    'FjY2VwdBgCIAEoCFIGYWNjZXB0');

@$core.Deprecated('Use respondInviteResponseDescriptor instead')
const RespondInviteResponse$json = {
  '1': 'RespondInviteResponse',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `RespondInviteResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List respondInviteResponseDescriptor =
    $convert.base64Decode(
        'ChVSZXNwb25kSW52aXRlUmVzcG9uc2USFgoGc3RhdHVzGAEgASgJUgZzdGF0dXM=');

@$core.Deprecated('Use markRequestsSeenRequestDescriptor instead')
const MarkRequestsSeenRequest$json = {
  '1': 'MarkRequestsSeenRequest',
};

/// Descriptor for `MarkRequestsSeenRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markRequestsSeenRequestDescriptor =
    $convert.base64Decode('ChdNYXJrUmVxdWVzdHNTZWVuUmVxdWVzdA==');

@$core.Deprecated('Use markRequestsSeenResponseDescriptor instead')
const MarkRequestsSeenResponse$json = {
  '1': 'MarkRequestsSeenResponse',
};

/// Descriptor for `MarkRequestsSeenResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markRequestsSeenResponseDescriptor =
    $convert.base64Decode('ChhNYXJrUmVxdWVzdHNTZWVuUmVzcG9uc2U=');

@$core.Deprecated('Use revokeInviteRequestDescriptor instead')
const RevokeInviteRequest$json = {
  '1': 'RevokeInviteRequest',
  '2': [
    {'1': 'invite_id', '3': 1, '4': 1, '5': 9, '10': 'inviteId'},
  ],
};

/// Descriptor for `RevokeInviteRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List revokeInviteRequestDescriptor =
    $convert.base64Decode(
        'ChNSZXZva2VJbnZpdGVSZXF1ZXN0EhsKCWludml0ZV9pZBgBIAEoCVIIaW52aXRlSWQ=');

@$core.Deprecated('Use revokeInviteResponseDescriptor instead')
const RevokeInviteResponse$json = {
  '1': 'RevokeInviteResponse',
  '2': [
    {'1': 'revoked', '3': 1, '4': 1, '5': 8, '10': 'revoked'},
  ],
};

/// Descriptor for `RevokeInviteResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List revokeInviteResponseDescriptor =
    $convert.base64Decode(
        'ChRSZXZva2VJbnZpdGVSZXNwb25zZRIYCgdyZXZva2VkGAEgASgIUgdyZXZva2Vk');

@$core.Deprecated('Use leaveVentureRequestDescriptor instead')
const LeaveVentureRequest$json = {
  '1': 'LeaveVentureRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
  ],
};

/// Descriptor for `LeaveVentureRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List leaveVentureRequestDescriptor = $convert.base64Decode(
    'ChNMZWF2ZVZlbnR1cmVSZXF1ZXN0Eh0KCnZlbnR1cmVfaWQYASABKAlSCXZlbnR1cmVJZA==');

@$core.Deprecated('Use leaveVentureResponseDescriptor instead')
const LeaveVentureResponse$json = {
  '1': 'LeaveVentureResponse',
};

/// Descriptor for `LeaveVentureResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List leaveVentureResponseDescriptor =
    $convert.base64Decode('ChRMZWF2ZVZlbnR1cmVSZXNwb25zZQ==');

@$core.Deprecated('Use removeVentureMemberRequestDescriptor instead')
const RemoveVentureMemberRequest$json = {
  '1': 'RemoveVentureMemberRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'member_id', '3': 2, '4': 1, '5': 9, '10': 'memberId'},
  ],
};

/// Descriptor for `RemoveVentureMemberRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeVentureMemberRequestDescriptor =
    $convert.base64Decode(
        'ChpSZW1vdmVWZW50dXJlTWVtYmVyUmVxdWVzdBIdCgp2ZW50dXJlX2lkGAEgASgJUgl2ZW50dX'
        'JlSWQSGwoJbWVtYmVyX2lkGAIgASgJUghtZW1iZXJJZA==');

@$core.Deprecated('Use removeVentureMemberResponseDescriptor instead')
const RemoveVentureMemberResponse$json = {
  '1': 'RemoveVentureMemberResponse',
};

/// Descriptor for `RemoveVentureMemberResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeVentureMemberResponseDescriptor =
    $convert.base64Decode('ChtSZW1vdmVWZW50dXJlTWVtYmVyUmVzcG9uc2U=');

@$core.Deprecated('Use setMemberRoleRequestDescriptor instead')
const SetMemberRoleRequest$json = {
  '1': 'SetMemberRoleRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'member_id', '3': 2, '4': 1, '5': 9, '10': 'memberId'},
    {'1': 'team_role', '3': 3, '4': 1, '5': 9, '10': 'teamRole'},
  ],
};

/// Descriptor for `SetMemberRoleRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setMemberRoleRequestDescriptor = $convert.base64Decode(
    'ChRTZXRNZW1iZXJSb2xlUmVxdWVzdBIdCgp2ZW50dXJlX2lkGAEgASgJUgl2ZW50dXJlSWQSGw'
    'oJbWVtYmVyX2lkGAIgASgJUghtZW1iZXJJZBIbCgl0ZWFtX3JvbGUYAyABKAlSCHRlYW1Sb2xl');

@$core.Deprecated('Use setMemberRoleResponseDescriptor instead')
const SetMemberRoleResponse$json = {
  '1': 'SetMemberRoleResponse',
};

/// Descriptor for `SetMemberRoleResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setMemberRoleResponseDescriptor =
    $convert.base64Decode('ChVTZXRNZW1iZXJSb2xlUmVzcG9uc2U=');

@$core.Deprecated('Use transferVentureOwnershipRequestDescriptor instead')
const TransferVentureOwnershipRequest$json = {
  '1': 'TransferVentureOwnershipRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'member_id', '3': 2, '4': 1, '5': 9, '10': 'memberId'},
  ],
};

/// Descriptor for `TransferVentureOwnershipRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List transferVentureOwnershipRequestDescriptor =
    $convert.base64Decode(
        'Ch9UcmFuc2ZlclZlbnR1cmVPd25lcnNoaXBSZXF1ZXN0Eh0KCnZlbnR1cmVfaWQYASABKAlSCX'
        'ZlbnR1cmVJZBIbCgltZW1iZXJfaWQYAiABKAlSCG1lbWJlcklk');

@$core.Deprecated('Use transferVentureOwnershipResponseDescriptor instead')
const TransferVentureOwnershipResponse$json = {
  '1': 'TransferVentureOwnershipResponse',
};

/// Descriptor for `TransferVentureOwnershipResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List transferVentureOwnershipResponseDescriptor =
    $convert.base64Decode('CiBUcmFuc2ZlclZlbnR1cmVPd25lcnNoaXBSZXNwb25zZQ==');

@$core.Deprecated('Use saveVentureRoleRequestDescriptor instead')
const SaveVentureRoleRequest$json = {
  '1': 'SaveVentureRoleRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'role_id', '3': 2, '4': 1, '5': 9, '10': 'roleId'},
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'skill_ids', '3': 4, '4': 3, '5': 9, '10': 'skillIds'},
    {'1': 'slots', '3': 5, '4': 1, '5': 5, '10': 'slots'},
  ],
};

/// Descriptor for `SaveVentureRoleRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveVentureRoleRequestDescriptor = $convert.base64Decode(
    'ChZTYXZlVmVudHVyZVJvbGVSZXF1ZXN0Eh0KCnZlbnR1cmVfaWQYASABKAlSCXZlbnR1cmVJZB'
    'IXCgdyb2xlX2lkGAIgASgJUgZyb2xlSWQSFAoFdGl0bGUYAyABKAlSBXRpdGxlEhsKCXNraWxs'
    'X2lkcxgEIAMoCVIIc2tpbGxJZHMSFAoFc2xvdHMYBSABKAVSBXNsb3Rz');

@$core.Deprecated('Use saveVentureRoleResponseDescriptor instead')
const SaveVentureRoleResponse$json = {
  '1': 'SaveVentureRoleResponse',
  '2': [
    {'1': 'role_id', '3': 1, '4': 1, '5': 9, '10': 'roleId'},
  ],
};

/// Descriptor for `SaveVentureRoleResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveVentureRoleResponseDescriptor =
    $convert.base64Decode(
        'ChdTYXZlVmVudHVyZVJvbGVSZXNwb25zZRIXCgdyb2xlX2lkGAEgASgJUgZyb2xlSWQ=');

@$core.Deprecated('Use deleteVentureRoleRequestDescriptor instead')
const DeleteVentureRoleRequest$json = {
  '1': 'DeleteVentureRoleRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'role_id', '3': 2, '4': 1, '5': 9, '10': 'roleId'},
  ],
};

/// Descriptor for `DeleteVentureRoleRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteVentureRoleRequestDescriptor =
    $convert.base64Decode(
        'ChhEZWxldGVWZW50dXJlUm9sZVJlcXVlc3QSHQoKdmVudHVyZV9pZBgBIAEoCVIJdmVudHVyZU'
        'lkEhcKB3JvbGVfaWQYAiABKAlSBnJvbGVJZA==');

@$core.Deprecated('Use deleteVentureRoleResponseDescriptor instead')
const DeleteVentureRoleResponse$json = {
  '1': 'DeleteVentureRoleResponse',
};

/// Descriptor for `DeleteVentureRoleResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteVentureRoleResponseDescriptor =
    $convert.base64Decode('ChlEZWxldGVWZW50dXJlUm9sZVJlc3BvbnNl');

@$core.Deprecated('Use setVentureQuestionsRequestDescriptor instead')
const SetVentureQuestionsRequest$json = {
  '1': 'SetVentureQuestionsRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'questions', '3': 2, '4': 3, '5': 9, '10': 'questions'},
  ],
};

/// Descriptor for `SetVentureQuestionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setVentureQuestionsRequestDescriptor =
    $convert.base64Decode(
        'ChpTZXRWZW50dXJlUXVlc3Rpb25zUmVxdWVzdBIdCgp2ZW50dXJlX2lkGAEgASgJUgl2ZW50dX'
        'JlSWQSHAoJcXVlc3Rpb25zGAIgAygJUglxdWVzdGlvbnM=');

@$core.Deprecated('Use setVentureQuestionsResponseDescriptor instead')
const SetVentureQuestionsResponse$json = {
  '1': 'SetVentureQuestionsResponse',
};

/// Descriptor for `SetVentureQuestionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setVentureQuestionsResponseDescriptor =
    $convert.base64Decode('ChtTZXRWZW50dXJlUXVlc3Rpb25zUmVzcG9uc2U=');

@$core.Deprecated('Use addVentureDeliverableRequestDescriptor instead')
const AddVentureDeliverableRequest$json = {
  '1': 'AddVentureDeliverableRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'label', '3': 2, '4': 1, '5': 9, '10': 'label'},
    {'1': 'url', '3': 3, '4': 1, '5': 9, '10': 'url'},
  ],
};

/// Descriptor for `AddVentureDeliverableRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addVentureDeliverableRequestDescriptor =
    $convert.base64Decode(
        'ChxBZGRWZW50dXJlRGVsaXZlcmFibGVSZXF1ZXN0Eh0KCnZlbnR1cmVfaWQYASABKAlSCXZlbn'
        'R1cmVJZBIUCgVsYWJlbBgCIAEoCVIFbGFiZWwSEAoDdXJsGAMgASgJUgN1cmw=');

@$core.Deprecated('Use addVentureDeliverableResponseDescriptor instead')
const AddVentureDeliverableResponse$json = {
  '1': 'AddVentureDeliverableResponse',
  '2': [
    {'1': 'deliverable_id', '3': 1, '4': 1, '5': 9, '10': 'deliverableId'},
  ],
};

/// Descriptor for `AddVentureDeliverableResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addVentureDeliverableResponseDescriptor =
    $convert.base64Decode(
        'Ch1BZGRWZW50dXJlRGVsaXZlcmFibGVSZXNwb25zZRIlCg5kZWxpdmVyYWJsZV9pZBgBIAEoCV'
        'INZGVsaXZlcmFibGVJZA==');

@$core.Deprecated('Use removeVentureDeliverableRequestDescriptor instead')
const RemoveVentureDeliverableRequest$json = {
  '1': 'RemoveVentureDeliverableRequest',
  '2': [
    {'1': 'deliverable_id', '3': 1, '4': 1, '5': 9, '10': 'deliverableId'},
  ],
};

/// Descriptor for `RemoveVentureDeliverableRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeVentureDeliverableRequestDescriptor =
    $convert.base64Decode(
        'Ch9SZW1vdmVWZW50dXJlRGVsaXZlcmFibGVSZXF1ZXN0EiUKDmRlbGl2ZXJhYmxlX2lkGAEgAS'
        'gJUg1kZWxpdmVyYWJsZUlk');

@$core.Deprecated('Use removeVentureDeliverableResponseDescriptor instead')
const RemoveVentureDeliverableResponse$json = {
  '1': 'RemoveVentureDeliverableResponse',
  '2': [
    {'1': 'removed', '3': 1, '4': 1, '5': 8, '10': 'removed'},
  ],
};

/// Descriptor for `RemoveVentureDeliverableResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeVentureDeliverableResponseDescriptor =
    $convert.base64Decode(
        'CiBSZW1vdmVWZW50dXJlRGVsaXZlcmFibGVSZXNwb25zZRIYCgdyZW1vdmVkGAEgASgIUgdyZW'
        '1vdmVk');

@$core.Deprecated('Use followVentureRequestDescriptor instead')
const FollowVentureRequest$json = {
  '1': 'FollowVentureRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'follow', '3': 2, '4': 1, '5': 8, '10': 'follow'},
  ],
};

/// Descriptor for `FollowVentureRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List followVentureRequestDescriptor = $convert.base64Decode(
    'ChRGb2xsb3dWZW50dXJlUmVxdWVzdBIdCgp2ZW50dXJlX2lkGAEgASgJUgl2ZW50dXJlSWQSFg'
    'oGZm9sbG93GAIgASgIUgZmb2xsb3c=');

@$core.Deprecated('Use followVentureResponseDescriptor instead')
const FollowVentureResponse$json = {
  '1': 'FollowVentureResponse',
  '2': [
    {'1': 'following', '3': 1, '4': 1, '5': 8, '10': 'following'},
  ],
};

/// Descriptor for `FollowVentureResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List followVentureResponseDescriptor = $convert.base64Decode(
    'ChVGb2xsb3dWZW50dXJlUmVzcG9uc2USHAoJZm9sbG93aW5nGAEgASgIUglmb2xsb3dpbmc=');

@$core.Deprecated('Use postVentureUpdateRequestDescriptor instead')
const PostVentureUpdateRequest$json = {
  '1': 'PostVentureUpdateRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'body', '3': 2, '4': 1, '5': 9, '10': 'body'},
    {
      '1': 'media',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.Media',
      '10': 'media'
    },
  ],
};

/// Descriptor for `PostVentureUpdateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List postVentureUpdateRequestDescriptor = $convert.base64Decode(
    'ChhQb3N0VmVudHVyZVVwZGF0ZVJlcXVlc3QSHQoKdmVudHVyZV9pZBgBIAEoCVIJdmVudHVyZU'
    'lkEhIKBGJvZHkYAiABKAlSBGJvZHkSLQoFbWVkaWEYAyADKAsyFy5za2lsaWVudC53b3JrLnYx'
    'Lk1lZGlhUgVtZWRpYQ==');

@$core.Deprecated('Use postVentureUpdateResponseDescriptor instead')
const PostVentureUpdateResponse$json = {
  '1': 'PostVentureUpdateResponse',
  '2': [
    {'1': 'update_id', '3': 1, '4': 1, '5': 9, '10': 'updateId'},
  ],
};

/// Descriptor for `PostVentureUpdateResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List postVentureUpdateResponseDescriptor =
    $convert.base64Decode(
        'ChlQb3N0VmVudHVyZVVwZGF0ZVJlc3BvbnNlEhsKCXVwZGF0ZV9pZBgBIAEoCVIIdXBkYXRlSW'
        'Q=');

@$core.Deprecated('Use deleteVentureUpdateRequestDescriptor instead')
const DeleteVentureUpdateRequest$json = {
  '1': 'DeleteVentureUpdateRequest',
  '2': [
    {'1': 'update_id', '3': 1, '4': 1, '5': 9, '10': 'updateId'},
  ],
};

/// Descriptor for `DeleteVentureUpdateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteVentureUpdateRequestDescriptor =
    $convert.base64Decode(
        'ChpEZWxldGVWZW50dXJlVXBkYXRlUmVxdWVzdBIbCgl1cGRhdGVfaWQYASABKAlSCHVwZGF0ZU'
        'lk');

@$core.Deprecated('Use deleteVentureUpdateResponseDescriptor instead')
const DeleteVentureUpdateResponse$json = {
  '1': 'DeleteVentureUpdateResponse',
  '2': [
    {'1': 'deleted', '3': 1, '4': 1, '5': 8, '10': 'deleted'},
  ],
};

/// Descriptor for `DeleteVentureUpdateResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteVentureUpdateResponseDescriptor =
    $convert.base64Decode(
        'ChtEZWxldGVWZW50dXJlVXBkYXRlUmVzcG9uc2USGAoHZGVsZXRlZBgBIAEoCFIHZGVsZXRlZA'
        '==');

@$core.Deprecated('Use logContributionRequestDescriptor instead')
const LogContributionRequest$json = {
  '1': 'LogContributionRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'kind', '3': 2, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'description', '3': 3, '4': 1, '5': 9, '10': 'description'},
    {'1': 'evidence_url', '3': 4, '4': 1, '5': 9, '10': 'evidenceUrl'},
    {'1': 'hours', '3': 5, '4': 1, '5': 1, '10': 'hours'},
    {'1': 'skill_ids', '3': 6, '4': 3, '5': 9, '10': 'skillIds'},
  ],
};

/// Descriptor for `LogContributionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List logContributionRequestDescriptor = $convert.base64Decode(
    'ChZMb2dDb250cmlidXRpb25SZXF1ZXN0Eh0KCnZlbnR1cmVfaWQYASABKAlSCXZlbnR1cmVJZB'
    'ISCgRraW5kGAIgASgJUgRraW5kEiAKC2Rlc2NyaXB0aW9uGAMgASgJUgtkZXNjcmlwdGlvbhIh'
    'CgxldmlkZW5jZV91cmwYBCABKAlSC2V2aWRlbmNlVXJsEhQKBWhvdXJzGAUgASgBUgVob3Vycx'
    'IbCglza2lsbF9pZHMYBiADKAlSCHNraWxsSWRz');

@$core.Deprecated('Use logContributionResponseDescriptor instead')
const LogContributionResponse$json = {
  '1': 'LogContributionResponse',
  '2': [
    {'1': 'contribution_id', '3': 1, '4': 1, '5': 9, '10': 'contributionId'},
  ],
};

/// Descriptor for `LogContributionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List logContributionResponseDescriptor =
    $convert.base64Decode(
        'ChdMb2dDb250cmlidXRpb25SZXNwb25zZRInCg9jb250cmlidXRpb25faWQYASABKAlSDmNvbn'
        'RyaWJ1dGlvbklk');

@$core.Deprecated('Use correctContributionRequestDescriptor instead')
const CorrectContributionRequest$json = {
  '1': 'CorrectContributionRequest',
  '2': [
    {'1': 'original_id', '3': 1, '4': 1, '5': 9, '10': 'originalId'},
    {'1': 'kind', '3': 2, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'description', '3': 3, '4': 1, '5': 9, '10': 'description'},
    {'1': 'evidence_url', '3': 4, '4': 1, '5': 9, '10': 'evidenceUrl'},
    {'1': 'hours', '3': 5, '4': 1, '5': 1, '10': 'hours'},
    {'1': 'skill_ids', '3': 6, '4': 3, '5': 9, '10': 'skillIds'},
  ],
};

/// Descriptor for `CorrectContributionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List correctContributionRequestDescriptor = $convert.base64Decode(
    'ChpDb3JyZWN0Q29udHJpYnV0aW9uUmVxdWVzdBIfCgtvcmlnaW5hbF9pZBgBIAEoCVIKb3JpZ2'
    'luYWxJZBISCgRraW5kGAIgASgJUgRraW5kEiAKC2Rlc2NyaXB0aW9uGAMgASgJUgtkZXNjcmlw'
    'dGlvbhIhCgxldmlkZW5jZV91cmwYBCABKAlSC2V2aWRlbmNlVXJsEhQKBWhvdXJzGAUgASgBUg'
    'Vob3VycxIbCglza2lsbF9pZHMYBiADKAlSCHNraWxsSWRz');

@$core.Deprecated('Use confirmContributionRequestDescriptor instead')
const ConfirmContributionRequest$json = {
  '1': 'ConfirmContributionRequest',
  '2': [
    {'1': 'contribution_id', '3': 1, '4': 1, '5': 9, '10': 'contributionId'},
  ],
};

/// Descriptor for `ConfirmContributionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmContributionRequestDescriptor =
    $convert.base64Decode(
        'ChpDb25maXJtQ29udHJpYnV0aW9uUmVxdWVzdBInCg9jb250cmlidXRpb25faWQYASABKAlSDm'
        'NvbnRyaWJ1dGlvbklk');

@$core.Deprecated('Use confirmContributionResponseDescriptor instead')
const ConfirmContributionResponse$json = {
  '1': 'ConfirmContributionResponse',
  '2': [
    {'1': 'confirmed', '3': 1, '4': 1, '5': 8, '10': 'confirmed'},
  ],
};

/// Descriptor for `ConfirmContributionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmContributionResponseDescriptor =
    $convert.base64Decode(
        'ChtDb25maXJtQ29udHJpYnV0aW9uUmVzcG9uc2USHAoJY29uZmlybWVkGAEgASgIUgljb25maX'
        'JtZWQ=');

@$core.Deprecated('Use contributionsRequestDescriptor instead')
const ContributionsRequest$json = {
  '1': 'ContributionsRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
  ],
};

/// Descriptor for `ContributionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List contributionsRequestDescriptor = $convert.base64Decode(
    'ChRDb250cmlidXRpb25zUmVxdWVzdBIdCgp2ZW50dXJlX2lkGAEgASgJUgl2ZW50dXJlSWQ=');

@$core.Deprecated('Use contributionDescriptor instead')
const Contribution$json = {
  '1': 'Contribution',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'venture_id', '3': 2, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'user_id', '3': 3, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'current_id', '3': 4, '4': 1, '5': 9, '10': 'currentId'},
    {'1': 'kind', '3': 5, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'description', '3': 6, '4': 1, '5': 9, '10': 'description'},
    {'1': 'evidence_url', '3': 7, '4': 1, '5': 9, '10': 'evidenceUrl'},
    {'1': 'hours', '3': 8, '4': 1, '5': 1, '10': 'hours'},
    {'1': 'source', '3': 9, '4': 1, '5': 9, '10': 'source'},
    {'1': 'commit_sha', '3': 10, '4': 1, '5': 9, '10': 'commitSha'},
    {'1': 'created_at', '3': 11, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'corrected_at', '3': 12, '4': 1, '5': 9, '10': 'correctedAt'},
    {'1': 'confirmations', '3': 13, '4': 1, '5': 5, '10': 'confirmations'},
    {'1': 'verified', '3': 14, '4': 1, '5': 8, '10': 'verified'},
    {'1': 'before_venture', '3': 15, '4': 1, '5': 8, '10': 'beforeVenture'},
    {'1': 'skill_ids', '3': 16, '4': 3, '5': 9, '10': 'skillIds'},
    {'1': 'ai_agent', '3': 17, '4': 1, '5': 9, '10': 'aiAgent'},
    {'1': 'confirmed_by_me', '3': 18, '4': 1, '5': 8, '10': 'confirmedByMe'},
    {'1': 'by_member', '3': 19, '4': 1, '5': 8, '10': 'byMember'},
  ],
};

/// Descriptor for `Contribution`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List contributionDescriptor = $convert.base64Decode(
    'CgxDb250cmlidXRpb24SDgoCaWQYASABKAlSAmlkEh0KCnZlbnR1cmVfaWQYAiABKAlSCXZlbn'
    'R1cmVJZBIXCgd1c2VyX2lkGAMgASgJUgZ1c2VySWQSHQoKY3VycmVudF9pZBgEIAEoCVIJY3Vy'
    'cmVudElkEhIKBGtpbmQYBSABKAlSBGtpbmQSIAoLZGVzY3JpcHRpb24YBiABKAlSC2Rlc2NyaX'
    'B0aW9uEiEKDGV2aWRlbmNlX3VybBgHIAEoCVILZXZpZGVuY2VVcmwSFAoFaG91cnMYCCABKAFS'
    'BWhvdXJzEhYKBnNvdXJjZRgJIAEoCVIGc291cmNlEh0KCmNvbW1pdF9zaGEYCiABKAlSCWNvbW'
    '1pdFNoYRIdCgpjcmVhdGVkX2F0GAsgASgJUgljcmVhdGVkQXQSIQoMY29ycmVjdGVkX2F0GAwg'
    'ASgJUgtjb3JyZWN0ZWRBdBIkCg1jb25maXJtYXRpb25zGA0gASgFUg1jb25maXJtYXRpb25zEh'
    'oKCHZlcmlmaWVkGA4gASgIUgh2ZXJpZmllZBIlCg5iZWZvcmVfdmVudHVyZRgPIAEoCFINYmVm'
    'b3JlVmVudHVyZRIbCglza2lsbF9pZHMYECADKAlSCHNraWxsSWRzEhkKCGFpX2FnZW50GBEgAS'
    'gJUgdhaUFnZW50EiYKD2NvbmZpcm1lZF9ieV9tZRgSIAEoCFINY29uZmlybWVkQnlNZRIbCgli'
    'eV9tZW1iZXIYEyABKAhSCGJ5TWVtYmVy');

@$core.Deprecated('Use contributionsResponseDescriptor instead')
const ContributionsResponse$json = {
  '1': 'ContributionsResponse',
  '2': [
    {
      '1': 'contributions',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.Contribution',
      '10': 'contributions'
    },
  ],
};

/// Descriptor for `ContributionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List contributionsResponseDescriptor = $convert.base64Decode(
    'ChVDb250cmlidXRpb25zUmVzcG9uc2USRAoNY29udHJpYnV0aW9ucxgBIAMoCzIeLnNraWxpZW'
    '50LndvcmsudjEuQ29udHJpYnV0aW9uUg1jb250cmlidXRpb25z');

@$core.Deprecated('Use verifiedContributorsRequestDescriptor instead')
const VerifiedContributorsRequest$json = {
  '1': 'VerifiedContributorsRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
  ],
};

/// Descriptor for `VerifiedContributorsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifiedContributorsRequestDescriptor =
    $convert.base64Decode(
        'ChtWZXJpZmllZENvbnRyaWJ1dG9yc1JlcXVlc3QSHQoKdmVudHVyZV9pZBgBIAEoCVIJdmVudH'
        'VyZUlk');

@$core.Deprecated('Use verifiedContributorsResponseDescriptor instead')
const VerifiedContributorsResponse$json = {
  '1': 'VerifiedContributorsResponse',
  '2': [
    {'1': 'count', '3': 1, '4': 1, '5': 5, '10': 'count'},
  ],
};

/// Descriptor for `VerifiedContributorsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifiedContributorsResponseDescriptor =
    $convert.base64Decode(
        'ChxWZXJpZmllZENvbnRyaWJ1dG9yc1Jlc3BvbnNlEhQKBWNvdW50GAEgASgFUgVjb3VudA==');

@$core.Deprecated('Use contributionSummaryRequestDescriptor instead')
const ContributionSummaryRequest$json = {
  '1': 'ContributionSummaryRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `ContributionSummaryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List contributionSummaryRequestDescriptor =
    $convert.base64Decode(
        'ChpDb250cmlidXRpb25TdW1tYXJ5UmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQ=');

@$core.Deprecated('Use contributionSummaryResponseDescriptor instead')
const ContributionSummaryResponse$json = {
  '1': 'ContributionSummaryResponse',
  '2': [
    {
      '1': 'ventures',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.ContributionSummaryResponse.Entry',
      '10': 'ventures'
    },
  ],
  '3': [ContributionSummaryResponse_Entry$json],
};

@$core.Deprecated('Use contributionSummaryResponseDescriptor instead')
const ContributionSummaryResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'entries', '3': 2, '4': 1, '5': 5, '10': 'entries'},
    {'1': 'verified', '3': 3, '4': 1, '5': 5, '10': 'verified'},
  ],
};

/// Descriptor for `ContributionSummaryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List contributionSummaryResponseDescriptor = $convert.base64Decode(
    'ChtDb250cmlidXRpb25TdW1tYXJ5UmVzcG9uc2USTwoIdmVudHVyZXMYASADKAsyMy5za2lsaW'
    'VudC53b3JrLnYxLkNvbnRyaWJ1dGlvblN1bW1hcnlSZXNwb25zZS5FbnRyeVIIdmVudHVyZXMa'
    'XAoFRW50cnkSHQoKdmVudHVyZV9pZBgBIAEoCVIJdmVudHVyZUlkEhgKB2VudHJpZXMYAiABKA'
    'VSB2VudHJpZXMSGgoIdmVyaWZpZWQYAyABKAVSCHZlcmlmaWVk');

@$core.Deprecated('Use ventureCardsRequestDescriptor instead')
const VentureCardsRequest$json = {
  '1': 'VentureCardsRequest',
  '2': [
    {'1': 'viewer_id', '3': 1, '4': 1, '5': 9, '10': 'viewerId'},
    {'1': 'venture_ids', '3': 2, '4': 3, '5': 9, '10': 'ventureIds'},
  ],
};

/// Descriptor for `VentureCardsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ventureCardsRequestDescriptor = $convert.base64Decode(
    'ChNWZW50dXJlQ2FyZHNSZXF1ZXN0EhsKCXZpZXdlcl9pZBgBIAEoCVIIdmlld2VySWQSHwoLdm'
    'VudHVyZV9pZHMYAiADKAlSCnZlbnR1cmVJZHM=');

@$core.Deprecated('Use ventureCardsResponseDescriptor instead')
const VentureCardsResponse$json = {
  '1': 'VentureCardsResponse',
  '2': [
    {
      '1': 'cards',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.VentureCardsResponse.Card',
      '10': 'cards'
    },
  ],
  '3': [
    VentureCardsResponse_Role$json,
    VentureCardsResponse_Member$json,
    VentureCardsResponse_Card$json
  ],
};

@$core.Deprecated('Use ventureCardsResponseDescriptor instead')
const VentureCardsResponse_Role$json = {
  '1': 'Role',
  '2': [
    {'1': 'title', '3': 1, '4': 1, '5': 9, '10': 'title'},
    {'1': 'open', '3': 2, '4': 1, '5': 5, '10': 'open'},
  ],
};

@$core.Deprecated('Use ventureCardsResponseDescriptor instead')
const VentureCardsResponse_Member$json = {
  '1': 'Member',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'profile_visible', '3': 2, '4': 1, '5': 8, '10': 'profileVisible'},
  ],
};

@$core.Deprecated('Use ventureCardsResponseDescriptor instead')
const VentureCardsResponse_Card$json = {
  '1': 'Card',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'type', '3': 3, '4': 1, '5': 9, '10': 'type'},
    {'1': 'status', '3': 4, '4': 1, '5': 9, '10': 'status'},
    {'1': 'visibility', '3': 5, '4': 1, '5': 9, '10': 'visibility'},
    {'1': 'members', '3': 6, '4': 1, '5': 5, '10': 'members'},
    {'1': 'team_size', '3': 7, '4': 1, '5': 5, '10': 'teamSize'},
    {'1': 'is_member', '3': 8, '4': 1, '5': 8, '10': 'isMember'},
    {'1': 'my_application', '3': 9, '4': 1, '5': 9, '10': 'myApplication'},
    {
      '1': 'roles',
      '3': 10,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.VentureCardsResponse.Role',
      '10': 'roles'
    },
    {
      '1': 'team',
      '3': 11,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.VentureCardsResponse.Member',
      '10': 'team'
    },
  ],
};

/// Descriptor for `VentureCardsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ventureCardsResponseDescriptor = $convert.base64Decode(
    'ChRWZW50dXJlQ2FyZHNSZXNwb25zZRJBCgVjYXJkcxgBIAMoCzIrLnNraWxpZW50Lndvcmsudj'
    'EuVmVudHVyZUNhcmRzUmVzcG9uc2UuQ2FyZFIFY2FyZHMaMAoEUm9sZRIUCgV0aXRsZRgBIAEo'
    'CVIFdGl0bGUSEgoEb3BlbhgCIAEoBVIEb3BlbhpKCgZNZW1iZXISFwoHdXNlcl9pZBgBIAEoCV'
    'IGdXNlcklkEicKD3Byb2ZpbGVfdmlzaWJsZRgCIAEoCFIOcHJvZmlsZVZpc2libGUa+QIKBENh'
    'cmQSDgoCaWQYASABKAlSAmlkEhQKBXRpdGxlGAIgASgJUgV0aXRsZRISCgR0eXBlGAMgASgJUg'
    'R0eXBlEhYKBnN0YXR1cxgEIAEoCVIGc3RhdHVzEh4KCnZpc2liaWxpdHkYBSABKAlSCnZpc2li'
    'aWxpdHkSGAoHbWVtYmVycxgGIAEoBVIHbWVtYmVycxIbCgl0ZWFtX3NpemUYByABKAVSCHRlYW'
    '1TaXplEhsKCWlzX21lbWJlchgIIAEoCFIIaXNNZW1iZXISJQoObXlfYXBwbGljYXRpb24YCSAB'
    'KAlSDW15QXBwbGljYXRpb24SQQoFcm9sZXMYCiADKAsyKy5za2lsaWVudC53b3JrLnYxLlZlbn'
    'R1cmVDYXJkc1Jlc3BvbnNlLlJvbGVSBXJvbGVzEkEKBHRlYW0YCyADKAsyLS5za2lsaWVudC53'
    'b3JrLnYxLlZlbnR1cmVDYXJkc1Jlc3BvbnNlLk1lbWJlclIEdGVhbQ==');

@$core.Deprecated('Use ventureTitlesRequestDescriptor instead')
const VentureTitlesRequest$json = {
  '1': 'VentureTitlesRequest',
  '2': [
    {'1': 'venture_ids', '3': 1, '4': 3, '5': 9, '10': 'ventureIds'},
  ],
};

/// Descriptor for `VentureTitlesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ventureTitlesRequestDescriptor = $convert.base64Decode(
    'ChRWZW50dXJlVGl0bGVzUmVxdWVzdBIfCgt2ZW50dXJlX2lkcxgBIAMoCVIKdmVudHVyZUlkcw'
    '==');

@$core.Deprecated('Use ventureTitlesResponseDescriptor instead')
const VentureTitlesResponse$json = {
  '1': 'VentureTitlesResponse',
  '2': [
    {
      '1': 'ventures',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.VentureTitlesResponse.Entry',
      '10': 'ventures'
    },
  ],
  '3': [VentureTitlesResponse_Entry$json],
};

@$core.Deprecated('Use ventureTitlesResponseDescriptor instead')
const VentureTitlesResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
  ],
};

/// Descriptor for `VentureTitlesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ventureTitlesResponseDescriptor = $convert.base64Decode(
    'ChVWZW50dXJlVGl0bGVzUmVzcG9uc2USSQoIdmVudHVyZXMYASADKAsyLS5za2lsaWVudC53b3'
    'JrLnYxLlZlbnR1cmVUaXRsZXNSZXNwb25zZS5FbnRyeVIIdmVudHVyZXMaPAoFRW50cnkSHQoK'
    'dmVudHVyZV9pZBgBIAEoCVIJdmVudHVyZUlkEhQKBXRpdGxlGAIgASgJUgV0aXRsZQ==');

@$core.Deprecated('Use connectGithubRequestDescriptor instead')
const ConnectGithubRequest$json = {
  '1': 'ConnectGithubRequest',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
    {'1': 'installation_id', '3': 2, '4': 1, '5': 3, '10': 'installationId'},
  ],
};

/// Descriptor for `ConnectGithubRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List connectGithubRequestDescriptor = $convert.base64Decode(
    'ChRDb25uZWN0R2l0aHViUmVxdWVzdBISCgRjb2RlGAEgASgJUgRjb2RlEicKD2luc3RhbGxhdG'
    'lvbl9pZBgCIAEoA1IOaW5zdGFsbGF0aW9uSWQ=');

@$core.Deprecated('Use connectGithubResponseDescriptor instead')
const ConnectGithubResponse$json = {
  '1': 'ConnectGithubResponse',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `ConnectGithubResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List connectGithubResponseDescriptor =
    $convert.base64Decode(
        'ChVDb25uZWN0R2l0aHViUmVzcG9uc2USFgoGc3RhdHVzGAEgASgJUgZzdGF0dXM=');

@$core.Deprecated('Use disconnectGithubRequestDescriptor instead')
const DisconnectGithubRequest$json = {
  '1': 'DisconnectGithubRequest',
};

/// Descriptor for `DisconnectGithubRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List disconnectGithubRequestDescriptor =
    $convert.base64Decode('ChdEaXNjb25uZWN0R2l0aHViUmVxdWVzdA==');

@$core.Deprecated('Use disconnectGithubResponseDescriptor instead')
const DisconnectGithubResponse$json = {
  '1': 'DisconnectGithubResponse',
  '2': [
    {'1': 'disconnected', '3': 1, '4': 1, '5': 8, '10': 'disconnected'},
  ],
};

/// Descriptor for `DisconnectGithubResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List disconnectGithubResponseDescriptor =
    $convert.base64Decode(
        'ChhEaXNjb25uZWN0R2l0aHViUmVzcG9uc2USIgoMZGlzY29ubmVjdGVkGAEgASgIUgxkaXNjb2'
        '5uZWN0ZWQ=');

@$core.Deprecated('Use requestGithubResyncRequestDescriptor instead')
const RequestGithubResyncRequest$json = {
  '1': 'RequestGithubResyncRequest',
};

/// Descriptor for `RequestGithubResyncRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestGithubResyncRequestDescriptor =
    $convert.base64Decode('ChpSZXF1ZXN0R2l0aHViUmVzeW5jUmVxdWVzdA==');

@$core.Deprecated('Use requestGithubResyncResponseDescriptor instead')
const RequestGithubResyncResponse$json = {
  '1': 'RequestGithubResyncResponse',
  '2': [
    {'1': 'started', '3': 1, '4': 1, '5': 8, '10': 'started'},
  ],
};

/// Descriptor for `RequestGithubResyncResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestGithubResyncResponseDescriptor =
    $convert.base64Decode(
        'ChtSZXF1ZXN0R2l0aHViUmVzeW5jUmVzcG9uc2USGAoHc3RhcnRlZBgBIAEoCFIHc3RhcnRlZA'
        '==');

@$core.Deprecated('Use setRepoExcludedRequestDescriptor instead')
const SetRepoExcludedRequest$json = {
  '1': 'SetRepoExcludedRequest',
  '2': [
    {'1': 'repo_id', '3': 1, '4': 1, '5': 3, '10': 'repoId'},
    {'1': 'excluded', '3': 2, '4': 1, '5': 8, '10': 'excluded'},
  ],
};

/// Descriptor for `SetRepoExcludedRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setRepoExcludedRequestDescriptor =
    $convert.base64Decode(
        'ChZTZXRSZXBvRXhjbHVkZWRSZXF1ZXN0EhcKB3JlcG9faWQYASABKANSBnJlcG9JZBIaCghleG'
        'NsdWRlZBgCIAEoCFIIZXhjbHVkZWQ=');

@$core.Deprecated('Use setRepoExcludedResponseDescriptor instead')
const SetRepoExcludedResponse$json = {
  '1': 'SetRepoExcludedResponse',
};

/// Descriptor for `SetRepoExcludedResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setRepoExcludedResponseDescriptor =
    $convert.base64Decode('ChdTZXRSZXBvRXhjbHVkZWRSZXNwb25zZQ==');

@$core.Deprecated('Use githubOverviewRequestDescriptor instead')
const GithubOverviewRequest$json = {
  '1': 'GithubOverviewRequest',
  '2': [
    {'1': 'with_repos', '3': 1, '4': 1, '5': 8, '10': 'withRepos'},
  ],
};

/// Descriptor for `GithubOverviewRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List githubOverviewRequestDescriptor = $convert.base64Decode(
    'ChVHaXRodWJPdmVydmlld1JlcXVlc3QSHQoKd2l0aF9yZXBvcxgBIAEoCFIJd2l0aFJlcG9z');

@$core.Deprecated('Use githubOverviewResponseDescriptor instead')
const GithubOverviewResponse$json = {
  '1': 'GithubOverviewResponse',
  '2': [
    {'1': 'connected', '3': 1, '4': 1, '5': 8, '10': 'connected'},
    {'1': 'login', '3': 2, '4': 1, '5': 9, '10': 'login'},
    {'1': 'connected_at', '3': 3, '4': 1, '5': 9, '10': 'connectedAt'},
    {'1': 'revoked_at', '3': 4, '4': 1, '5': 9, '10': 'revokedAt'},
    {
      '1': 'sync',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.skilient.work.v1.GithubOverviewResponse.Sync',
      '10': 'sync'
    },
    {
      '1': 'repos',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.GithubOverviewResponse.Repo',
      '10': 'repos'
    },
  ],
  '3': [GithubOverviewResponse_Repo$json, GithubOverviewResponse_Sync$json],
};

@$core.Deprecated('Use githubOverviewResponseDescriptor instead')
const GithubOverviewResponse_Repo$json = {
  '1': 'Repo',
  '2': [
    {'1': 'repo_id', '3': 1, '4': 1, '5': 3, '10': 'repoId'},
    {'1': 'full_name', '3': 2, '4': 1, '5': 9, '10': 'fullName'},
    {'1': 'private', '3': 3, '4': 1, '5': 8, '10': 'private'},
    {'1': 'kind', '3': 4, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'excluded', '3': 5, '4': 1, '5': 8, '10': 'excluded'},
    {'1': 'harvested_at', '3': 6, '4': 1, '5': 9, '10': 'harvestedAt'},
  ],
};

@$core.Deprecated('Use githubOverviewResponseDescriptor instead')
const GithubOverviewResponse_Sync$json = {
  '1': 'Sync',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
    {'1': 'stage', '3': 2, '4': 1, '5': 9, '10': 'stage'},
    {'1': 'repos_total', '3': 3, '4': 1, '5': 5, '10': 'reposTotal'},
    {'1': 'repos_done', '3': 4, '4': 1, '5': 5, '10': 'reposDone'},
    {'1': 'commits_analysed', '3': 5, '4': 1, '5': 5, '10': 'commitsAnalysed'},
    {'1': 'skills_found', '3': 6, '4': 1, '5': 5, '10': 'skillsFound'},
    {'1': 'created_at', '3': 7, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'finished_at', '3': 8, '4': 1, '5': 9, '10': 'finishedAt'},
  ],
};

/// Descriptor for `GithubOverviewResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List githubOverviewResponseDescriptor = $convert.base64Decode(
    'ChZHaXRodWJPdmVydmlld1Jlc3BvbnNlEhwKCWNvbm5lY3RlZBgBIAEoCFIJY29ubmVjdGVkEh'
    'QKBWxvZ2luGAIgASgJUgVsb2dpbhIhCgxjb25uZWN0ZWRfYXQYAyABKAlSC2Nvbm5lY3RlZEF0'
    'Eh0KCnJldm9rZWRfYXQYBCABKAlSCXJldm9rZWRBdBJBCgRzeW5jGAUgASgLMi0uc2tpbGllbn'
    'Qud29yay52MS5HaXRodWJPdmVydmlld1Jlc3BvbnNlLlN5bmNSBHN5bmMSQwoFcmVwb3MYBiAD'
    'KAsyLS5za2lsaWVudC53b3JrLnYxLkdpdGh1Yk92ZXJ2aWV3UmVzcG9uc2UuUmVwb1IFcmVwb3'
    'MaqQEKBFJlcG8SFwoHcmVwb19pZBgBIAEoA1IGcmVwb0lkEhsKCWZ1bGxfbmFtZRgCIAEoCVII'
    'ZnVsbE5hbWUSGAoHcHJpdmF0ZRgDIAEoCFIHcHJpdmF0ZRISCgRraW5kGAQgASgJUgRraW5kEh'
    'oKCGV4Y2x1ZGVkGAUgASgIUghleGNsdWRlZBIhCgxoYXJ2ZXN0ZWRfYXQYBiABKAlSC2hhcnZl'
    'c3RlZEF0GoICCgRTeW5jEhYKBnN0YXR1cxgBIAEoCVIGc3RhdHVzEhQKBXN0YWdlGAIgASgJUg'
    'VzdGFnZRIfCgtyZXBvc190b3RhbBgDIAEoBVIKcmVwb3NUb3RhbBIdCgpyZXBvc19kb25lGAQg'
    'ASgFUglyZXBvc0RvbmUSKQoQY29tbWl0c19hbmFseXNlZBgFIAEoBVIPY29tbWl0c0FuYWx5c2'
    'VkEiEKDHNraWxsc19mb3VuZBgGIAEoBVILc2tpbGxzRm91bmQSHQoKY3JlYXRlZF9hdBgHIAEo'
    'CVIJY3JlYXRlZEF0Eh8KC2ZpbmlzaGVkX2F0GAggASgJUgpmaW5pc2hlZEF0');

@$core.Deprecated('Use ownerReposRequestDescriptor instead')
const OwnerReposRequest$json = {
  '1': 'OwnerReposRequest',
};

/// Descriptor for `OwnerReposRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ownerReposRequestDescriptor =
    $convert.base64Decode('ChFPd25lclJlcG9zUmVxdWVzdA==');

@$core.Deprecated('Use ownerReposResponseDescriptor instead')
const OwnerReposResponse$json = {
  '1': 'OwnerReposResponse',
  '2': [
    {
      '1': 'repos',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.OwnerReposResponse.Repo',
      '10': 'repos'
    },
  ],
  '3': [OwnerReposResponse_Repo$json],
};

@$core.Deprecated('Use ownerReposResponseDescriptor instead')
const OwnerReposResponse_Repo$json = {
  '1': 'Repo',
  '2': [
    {'1': 'repo_id', '3': 1, '4': 1, '5': 3, '10': 'repoId'},
    {'1': 'full_name', '3': 2, '4': 1, '5': 9, '10': 'fullName'},
  ],
};

/// Descriptor for `OwnerReposResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ownerReposResponseDescriptor = $convert.base64Decode(
    'ChJPd25lclJlcG9zUmVzcG9uc2USPwoFcmVwb3MYASADKAsyKS5za2lsaWVudC53b3JrLnYxLk'
    '93bmVyUmVwb3NSZXNwb25zZS5SZXBvUgVyZXBvcxo8CgRSZXBvEhcKB3JlcG9faWQYASABKANS'
    'BnJlcG9JZBIbCglmdWxsX25hbWUYAiABKAlSCGZ1bGxOYW1l');

@$core.Deprecated('Use linkVentureRepoRequestDescriptor instead')
const LinkVentureRepoRequest$json = {
  '1': 'LinkVentureRepoRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'repo_id', '3': 2, '4': 1, '5': 3, '10': 'repoId'},
  ],
};

/// Descriptor for `LinkVentureRepoRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List linkVentureRepoRequestDescriptor =
    $convert.base64Decode(
        'ChZMaW5rVmVudHVyZVJlcG9SZXF1ZXN0Eh0KCnZlbnR1cmVfaWQYASABKAlSCXZlbnR1cmVJZB'
        'IXCgdyZXBvX2lkGAIgASgDUgZyZXBvSWQ=');

@$core.Deprecated('Use linkVentureRepoResponseDescriptor instead')
const LinkVentureRepoResponse$json = {
  '1': 'LinkVentureRepoResponse',
};

/// Descriptor for `LinkVentureRepoResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List linkVentureRepoResponseDescriptor =
    $convert.base64Decode('ChdMaW5rVmVudHVyZVJlcG9SZXNwb25zZQ==');

@$core.Deprecated('Use recordGithubWebhookRequestDescriptor instead')
const RecordGithubWebhookRequest$json = {
  '1': 'RecordGithubWebhookRequest',
  '2': [
    {'1': 'delivery_id', '3': 1, '4': 1, '5': 9, '10': 'deliveryId'},
    {'1': 'event', '3': 2, '4': 1, '5': 9, '10': 'event'},
    {'1': 'action', '3': 3, '4': 1, '5': 9, '10': 'action'},
    {'1': 'installation_id', '3': 4, '4': 1, '5': 3, '10': 'installationId'},
    {'1': 'payload_json', '3': 5, '4': 1, '5': 9, '10': 'payloadJson'},
  ],
};

/// Descriptor for `RecordGithubWebhookRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordGithubWebhookRequestDescriptor = $convert.base64Decode(
    'ChpSZWNvcmRHaXRodWJXZWJob29rUmVxdWVzdBIfCgtkZWxpdmVyeV9pZBgBIAEoCVIKZGVsaX'
    'ZlcnlJZBIUCgVldmVudBgCIAEoCVIFZXZlbnQSFgoGYWN0aW9uGAMgASgJUgZhY3Rpb24SJwoP'
    'aW5zdGFsbGF0aW9uX2lkGAQgASgDUg5pbnN0YWxsYXRpb25JZBIhCgxwYXlsb2FkX2pzb24YBS'
    'ABKAlSC3BheWxvYWRKc29u');

@$core.Deprecated('Use recordGithubWebhookResponseDescriptor instead')
const RecordGithubWebhookResponse$json = {
  '1': 'RecordGithubWebhookResponse',
  '2': [
    {'1': 'recorded', '3': 1, '4': 1, '5': 8, '10': 'recorded'},
  ],
};

/// Descriptor for `RecordGithubWebhookResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordGithubWebhookResponseDescriptor =
    $convert.base64Decode(
        'ChtSZWNvcmRHaXRodWJXZWJob29rUmVzcG9uc2USGgoIcmVjb3JkZWQYASABKAhSCHJlY29yZG'
        'Vk');

@$core.Deprecated('Use mySkillsRequestDescriptor instead')
const MySkillsRequest$json = {
  '1': 'MySkillsRequest',
};

/// Descriptor for `MySkillsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List mySkillsRequestDescriptor =
    $convert.base64Decode('Cg9NeVNraWxsc1JlcXVlc3Q=');

@$core.Deprecated('Use skillLevelDescriptor instead')
const SkillLevel$json = {
  '1': 'SkillLevel',
  '2': [
    {'1': 'skill_id', '3': 1, '4': 1, '5': 9, '10': 'skillId'},
    {'1': 'level', '3': 2, '4': 1, '5': 5, '10': 'level'},
    {'1': 'active_days', '3': 3, '4': 1, '5': 5, '10': 'activeDays'},
    {'1': 'lines', '3': 4, '4': 1, '5': 5, '10': 'lines'},
    {'1': 'hits', '3': 5, '4': 1, '5': 5, '10': 'hits'},
    {'1': 'repos', '3': 6, '4': 1, '5': 5, '10': 'repos'},
    {'1': 'last_used_at', '3': 7, '4': 1, '5': 9, '10': 'lastUsedAt'},
    {'1': 'ai_lines', '3': 8, '4': 1, '5': 5, '10': 'aiLines'},
    {'1': 'peer_verified', '3': 10, '4': 1, '5': 8, '10': 'peerVerified'},
  ],
  '9': [
    {'1': 9, '2': 10},
  ],
  '10': ['ai_assisted'],
};

/// Descriptor for `SkillLevel`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List skillLevelDescriptor = $convert.base64Decode(
    'CgpTa2lsbExldmVsEhkKCHNraWxsX2lkGAEgASgJUgdza2lsbElkEhQKBWxldmVsGAIgASgFUg'
    'VsZXZlbBIfCgthY3RpdmVfZGF5cxgDIAEoBVIKYWN0aXZlRGF5cxIUCgVsaW5lcxgEIAEoBVIF'
    'bGluZXMSEgoEaGl0cxgFIAEoBVIEaGl0cxIUCgVyZXBvcxgGIAEoBVIFcmVwb3MSIAoMbGFzdF'
    '91c2VkX2F0GAcgASgJUgpsYXN0VXNlZEF0EhkKCGFpX2xpbmVzGAggASgFUgdhaUxpbmVzEiMK'
    'DXBlZXJfdmVyaWZpZWQYCiABKAhSDHBlZXJWZXJpZmllZEoECAkQClILYWlfYXNzaXN0ZWQ=');

@$core.Deprecated('Use mySkillsResponseDescriptor instead')
const MySkillsResponse$json = {
  '1': 'MySkillsResponse',
  '2': [
    {
      '1': 'skills',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.SkillLevel',
      '10': 'skills'
    },
    {'1': 'held_commits', '3': 2, '4': 1, '5': 5, '10': 'heldCommits'},
    {'1': 'github_login', '3': 3, '4': 1, '5': 9, '10': 'githubLogin'},
  ],
};

/// Descriptor for `MySkillsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List mySkillsResponseDescriptor = $convert.base64Decode(
    'ChBNeVNraWxsc1Jlc3BvbnNlEjQKBnNraWxscxgBIAMoCzIcLnNraWxpZW50LndvcmsudjEuU2'
    'tpbGxMZXZlbFIGc2tpbGxzEiEKDGhlbGRfY29tbWl0cxgCIAEoBVILaGVsZENvbW1pdHMSIQoM'
    'Z2l0aHViX2xvZ2luGAMgASgJUgtnaXRodWJMb2dpbg==');

@$core.Deprecated('Use skillEvidenceRequestDescriptor instead')
const SkillEvidenceRequest$json = {
  '1': 'SkillEvidenceRequest',
  '2': [
    {'1': 'skill_id', '3': 1, '4': 1, '5': 9, '10': 'skillId'},
  ],
};

/// Descriptor for `SkillEvidenceRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List skillEvidenceRequestDescriptor =
    $convert.base64Decode(
        'ChRTa2lsbEV2aWRlbmNlUmVxdWVzdBIZCghza2lsbF9pZBgBIAEoCVIHc2tpbGxJZA==');

@$core.Deprecated('Use skillEvidenceResponseDescriptor instead')
const SkillEvidenceResponse$json = {
  '1': 'SkillEvidenceResponse',
  '2': [
    {
      '1': 'items',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.SkillEvidenceResponse.Item',
      '10': 'items'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 5, '10': 'total'},
    {
      '1': 'proofs',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.SkillEvidenceResponse.Proof',
      '10': 'proofs'
    },
  ],
  '3': [SkillEvidenceResponse_Item$json, SkillEvidenceResponse_Proof$json],
};

@$core.Deprecated('Use skillEvidenceResponseDescriptor instead')
const SkillEvidenceResponse_Item$json = {
  '1': 'Item',
  '2': [
    {'1': 'repo_id', '3': 1, '4': 1, '5': 3, '10': 'repoId'},
    {'1': 'repo_full_name', '3': 2, '4': 1, '5': 9, '10': 'repoFullName'},
    {'1': 'sha', '3': 3, '4': 1, '5': 9, '10': 'sha'},
    {'1': 'detectors', '3': 4, '4': 3, '5': 9, '10': 'detectors'},
    {'1': 'paths', '3': 5, '4': 3, '5': 9, '10': 'paths'},
    {'1': 'lines', '3': 6, '4': 1, '5': 5, '10': 'lines'},
    {'1': 'occurred_at', '3': 7, '4': 1, '5': 9, '10': 'occurredAt'},
    {'1': 'status', '3': 8, '4': 1, '5': 9, '10': 'status'},
    {'1': 'exclusion', '3': 9, '4': 1, '5': 9, '10': 'exclusion'},
    {'1': 'signed', '3': 10, '4': 1, '5': 8, '10': 'signed'},
    {'1': 'ai_agent', '3': 11, '4': 1, '5': 9, '10': 'aiAgent'},
  ],
};

@$core.Deprecated('Use skillEvidenceResponseDescriptor instead')
const SkillEvidenceResponse_Proof$json = {
  '1': 'Proof',
  '2': [
    {'1': 'kind', '3': 1, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'level', '3': 2, '4': 1, '5': 5, '10': 'level'},
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'detail', '3': 4, '4': 1, '5': 9, '10': 'detail'},
    {'1': 'url', '3': 5, '4': 1, '5': 9, '10': 'url'},
    {'1': 'venture_id', '3': 6, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'endorser_id', '3': 7, '4': 1, '5': 9, '10': 'endorserId'},
    {'1': 'occurred_at', '3': 8, '4': 1, '5': 9, '10': 'occurredAt'},
  ],
};

/// Descriptor for `SkillEvidenceResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List skillEvidenceResponseDescriptor = $convert.base64Decode(
    'ChVTa2lsbEV2aWRlbmNlUmVzcG9uc2USQgoFaXRlbXMYASADKAsyLC5za2lsaWVudC53b3JrLn'
    'YxLlNraWxsRXZpZGVuY2VSZXNwb25zZS5JdGVtUgVpdGVtcxIUCgV0b3RhbBgCIAEoBVIFdG90'
    'YWwSRQoGcHJvb2ZzGAMgAygLMi0uc2tpbGllbnQud29yay52MS5Ta2lsbEV2aWRlbmNlUmVzcG'
    '9uc2UuUHJvb2ZSBnByb29mcxqrAgoESXRlbRIXCgdyZXBvX2lkGAEgASgDUgZyZXBvSWQSJAoO'
    'cmVwb19mdWxsX25hbWUYAiABKAlSDHJlcG9GdWxsTmFtZRIQCgNzaGEYAyABKAlSA3NoYRIcCg'
    'lkZXRlY3RvcnMYBCADKAlSCWRldGVjdG9ycxIUCgVwYXRocxgFIAMoCVIFcGF0aHMSFAoFbGlu'
    'ZXMYBiABKAVSBWxpbmVzEh8KC29jY3VycmVkX2F0GAcgASgJUgpvY2N1cnJlZEF0EhYKBnN0YX'
    'R1cxgIIAEoCVIGc3RhdHVzEhwKCWV4Y2x1c2lvbhgJIAEoCVIJZXhjbHVzaW9uEhYKBnNpZ25l'
    'ZBgKIAEoCFIGc2lnbmVkEhkKCGFpX2FnZW50GAsgASgJUgdhaUFnZW50GtIBCgVQcm9vZhISCg'
    'RraW5kGAEgASgJUgRraW5kEhQKBWxldmVsGAIgASgFUgVsZXZlbBIUCgV0aXRsZRgDIAEoCVIF'
    'dGl0bGUSFgoGZGV0YWlsGAQgASgJUgZkZXRhaWwSEAoDdXJsGAUgASgJUgN1cmwSHQoKdmVudH'
    'VyZV9pZBgGIAEoCVIJdmVudHVyZUlkEh8KC2VuZG9yc2VyX2lkGAcgASgJUgplbmRvcnNlcklk'
    'Eh8KC29jY3VycmVkX2F0GAggASgJUgpvY2N1cnJlZEF0');

@$core.Deprecated('Use skillCatalogueRequestDescriptor instead')
const SkillCatalogueRequest$json = {
  '1': 'SkillCatalogueRequest',
  '2': [
    {'1': 'skill_ids', '3': 1, '4': 3, '5': 9, '10': 'skillIds'},
  ],
};

/// Descriptor for `SkillCatalogueRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List skillCatalogueRequestDescriptor = $convert.base64Decode(
    'ChVTa2lsbENhdGFsb2d1ZVJlcXVlc3QSGwoJc2tpbGxfaWRzGAEgAygJUghza2lsbElkcw==');

@$core.Deprecated('Use skillCatalogueResponseDescriptor instead')
const SkillCatalogueResponse$json = {
  '1': 'SkillCatalogueResponse',
  '2': [
    {
      '1': 'skills',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.SkillCatalogueResponse.Skill',
      '10': 'skills'
    },
  ],
  '3': [SkillCatalogueResponse_Skill$json],
};

@$core.Deprecated('Use skillCatalogueResponseDescriptor instead')
const SkillCatalogueResponse_Skill$json = {
  '1': 'Skill',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'category', '3': 3, '4': 1, '5': 9, '10': 'category'},
    {'1': 'parent_id', '3': 4, '4': 1, '5': 9, '10': 'parentId'},
  ],
};

/// Descriptor for `SkillCatalogueResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List skillCatalogueResponseDescriptor = $convert.base64Decode(
    'ChZTa2lsbENhdGFsb2d1ZVJlc3BvbnNlEkYKBnNraWxscxgBIAMoCzIuLnNraWxpZW50Lndvcm'
    'sudjEuU2tpbGxDYXRhbG9ndWVSZXNwb25zZS5Ta2lsbFIGc2tpbGxzGmQKBVNraWxsEg4KAmlk'
    'GAEgASgJUgJpZBISCgRuYW1lGAIgASgJUgRuYW1lEhoKCGNhdGVnb3J5GAMgASgJUghjYXRlZ2'
    '9yeRIbCglwYXJlbnRfaWQYBCABKAlSCHBhcmVudElk');

@$core.Deprecated('Use skillsOfRequestDescriptor instead')
const SkillsOfRequest$json = {
  '1': 'SkillsOfRequest',
  '2': [
    {'1': 'user_ids', '3': 1, '4': 3, '5': 9, '10': 'userIds'},
  ],
};

/// Descriptor for `SkillsOfRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List skillsOfRequestDescriptor = $convert.base64Decode(
    'Cg9Ta2lsbHNPZlJlcXVlc3QSGQoIdXNlcl9pZHMYASADKAlSB3VzZXJJZHM=');

@$core.Deprecated('Use skillsOfResponseDescriptor instead')
const SkillsOfResponse$json = {
  '1': 'SkillsOfResponse',
  '2': [
    {
      '1': 'skills',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.SkillsOfResponse.Entry',
      '10': 'skills'
    },
  ],
  '3': [SkillsOfResponse_Entry$json],
};

@$core.Deprecated('Use skillsOfResponseDescriptor instead')
const SkillsOfResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'skill_id', '3': 2, '4': 1, '5': 9, '10': 'skillId'},
    {'1': 'level', '3': 3, '4': 1, '5': 5, '10': 'level'},
    {'1': 'peer_verified', '3': 4, '4': 1, '5': 8, '10': 'peerVerified'},
  ],
  '9': [
    {'1': 5, '2': 6},
    {'1': 6, '2': 7},
  ],
  '10': ['ai_assisted', 'code_check_passed'],
};

/// Descriptor for `SkillsOfResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List skillsOfResponseDescriptor = $convert.base64Decode(
    'ChBTa2lsbHNPZlJlc3BvbnNlEkAKBnNraWxscxgBIAMoCzIoLnNraWxpZW50LndvcmsudjEuU2'
    'tpbGxzT2ZSZXNwb25zZS5FbnRyeVIGc2tpbGxzGqIBCgVFbnRyeRIXCgd1c2VyX2lkGAEgASgJ'
    'UgZ1c2VySWQSGQoIc2tpbGxfaWQYAiABKAlSB3NraWxsSWQSFAoFbGV2ZWwYAyABKAVSBWxldm'
    'VsEiMKDXBlZXJfdmVyaWZpZWQYBCABKAhSDHBlZXJWZXJpZmllZEoECAUQBkoECAYQB1ILYWlf'
    'YXNzaXN0ZWRSEWNvZGVfY2hlY2tfcGFzc2Vk');

@$core.Deprecated('Use endorseRequestDescriptor instead')
const EndorseRequest$json = {
  '1': 'EndorseRequest',
  '2': [
    {'1': 'endorsee_id', '3': 1, '4': 1, '5': 9, '10': 'endorseeId'},
    {'1': 'venture_id', '3': 2, '4': 1, '5': 9, '10': 'ventureId'},
    {
      '1': 'items',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.EndorseRequest.Item',
      '10': 'items'
    },
    {'1': 'note', '3': 4, '4': 1, '5': 9, '10': 'note'},
  ],
  '3': [EndorseRequest_Item$json],
};

@$core.Deprecated('Use endorseRequestDescriptor instead')
const EndorseRequest_Item$json = {
  '1': 'Item',
  '2': [
    {'1': 'skill_id', '3': 1, '4': 1, '5': 9, '10': 'skillId'},
    {'1': 'evidence_id', '3': 2, '4': 1, '5': 9, '10': 'evidenceId'},
  ],
};

/// Descriptor for `EndorseRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List endorseRequestDescriptor = $convert.base64Decode(
    'Cg5FbmRvcnNlUmVxdWVzdBIfCgtlbmRvcnNlZV9pZBgBIAEoCVIKZW5kb3JzZWVJZBIdCgp2ZW'
    '50dXJlX2lkGAIgASgJUgl2ZW50dXJlSWQSOwoFaXRlbXMYAyADKAsyJS5za2lsaWVudC53b3Jr'
    'LnYxLkVuZG9yc2VSZXF1ZXN0Lkl0ZW1SBWl0ZW1zEhIKBG5vdGUYBCABKAlSBG5vdGUaQgoESX'
    'RlbRIZCghza2lsbF9pZBgBIAEoCVIHc2tpbGxJZBIfCgtldmlkZW5jZV9pZBgCIAEoCVIKZXZp'
    'ZGVuY2VJZA==');

@$core.Deprecated('Use endorseResponseDescriptor instead')
const EndorseResponse$json = {
  '1': 'EndorseResponse',
  '2': [
    {'1': 'given', '3': 1, '4': 1, '5': 5, '10': 'given'},
  ],
};

/// Descriptor for `EndorseResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List endorseResponseDescriptor = $convert
    .base64Decode('Cg9FbmRvcnNlUmVzcG9uc2USFAoFZ2l2ZW4YASABKAVSBWdpdmVu');

@$core.Deprecated('Use hideEndorsementRequestDescriptor instead')
const HideEndorsementRequest$json = {
  '1': 'HideEndorsementRequest',
  '2': [
    {'1': 'endorsement_id', '3': 1, '4': 1, '5': 9, '10': 'endorsementId'},
    {'1': 'hidden', '3': 2, '4': 1, '5': 8, '10': 'hidden'},
  ],
};

/// Descriptor for `HideEndorsementRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hideEndorsementRequestDescriptor =
    $convert.base64Decode(
        'ChZIaWRlRW5kb3JzZW1lbnRSZXF1ZXN0EiUKDmVuZG9yc2VtZW50X2lkGAEgASgJUg1lbmRvcn'
        'NlbWVudElkEhYKBmhpZGRlbhgCIAEoCFIGaGlkZGVu');

@$core.Deprecated('Use hideEndorsementResponseDescriptor instead')
const HideEndorsementResponse$json = {
  '1': 'HideEndorsementResponse',
  '2': [
    {'1': 'hidden', '3': 1, '4': 1, '5': 8, '10': 'hidden'},
  ],
};

/// Descriptor for `HideEndorsementResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hideEndorsementResponseDescriptor =
    $convert.base64Decode(
        'ChdIaWRlRW5kb3JzZW1lbnRSZXNwb25zZRIWCgZoaWRkZW4YASABKAhSBmhpZGRlbg==');

@$core.Deprecated('Use endorseOptionsRequestDescriptor instead')
const EndorseOptionsRequest$json = {
  '1': 'EndorseOptionsRequest',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
  ],
};

/// Descriptor for `EndorseOptionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List endorseOptionsRequestDescriptor = $convert.base64Decode(
    'ChVFbmRvcnNlT3B0aW9uc1JlcXVlc3QSHQoKdmVudHVyZV9pZBgBIAEoCVIJdmVudHVyZUlk');

@$core.Deprecated('Use endorseOptionsResponseDescriptor instead')
const EndorseOptionsResponse$json = {
  '1': 'EndorseOptionsResponse',
  '2': [
    {'1': 'month_left', '3': 1, '4': 1, '5': 5, '10': 'monthLeft'},
    {'1': 'teammates_json', '3': 2, '4': 1, '5': 9, '10': 'teammatesJson'},
  ],
};

/// Descriptor for `EndorseOptionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List endorseOptionsResponseDescriptor =
    $convert.base64Decode(
        'ChZFbmRvcnNlT3B0aW9uc1Jlc3BvbnNlEh0KCm1vbnRoX2xlZnQYASABKAVSCW1vbnRoTGVmdB'
        'IlCg50ZWFtbWF0ZXNfanNvbhgCIAEoCVINdGVhbW1hdGVzSnNvbg==');

@$core.Deprecated('Use endorsementsForRequestDescriptor instead')
const EndorsementsForRequest$json = {
  '1': 'EndorsementsForRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `EndorsementsForRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List endorsementsForRequestDescriptor =
    $convert.base64Decode(
        'ChZFbmRvcnNlbWVudHNGb3JSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZA==');

@$core.Deprecated('Use endorsementsForResponseDescriptor instead')
const EndorsementsForResponse$json = {
  '1': 'EndorsementsForResponse',
  '2': [
    {
      '1': 'endorsements',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.EndorsementsForResponse.Entry',
      '10': 'endorsements'
    },
  ],
  '3': [EndorsementsForResponse_Entry$json],
};

@$core.Deprecated('Use endorsementsForResponseDescriptor instead')
const EndorsementsForResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'skill_id', '3': 2, '4': 1, '5': 9, '10': 'skillId'},
    {'1': 'skill_name', '3': 3, '4': 1, '5': 9, '10': 'skillName'},
    {'1': 'endorser_id', '3': 4, '4': 1, '5': 9, '10': 'endorserId'},
    {'1': 'endorser_visible', '3': 5, '4': 1, '5': 8, '10': 'endorserVisible'},
    {'1': 'venture_id', '3': 6, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'venture_title', '3': 7, '4': 1, '5': 9, '10': 'ventureTitle'},
    {'1': 'note', '3': 8, '4': 1, '5': 9, '10': 'note'},
    {'1': 'has_evidence', '3': 9, '4': 1, '5': 8, '10': 'hasEvidence'},
    {'1': 'hidden', '3': 10, '4': 1, '5': 8, '10': 'hidden'},
    {'1': 'created_at', '3': 11, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'endorser_kind', '3': 12, '4': 1, '5': 9, '10': 'endorserKind'},
  ],
};

/// Descriptor for `EndorsementsForResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List endorsementsForResponseDescriptor = $convert.base64Decode(
    'ChdFbmRvcnNlbWVudHNGb3JSZXNwb25zZRJTCgxlbmRvcnNlbWVudHMYASADKAsyLy5za2lsaW'
    'VudC53b3JrLnYxLkVuZG9yc2VtZW50c0ZvclJlc3BvbnNlLkVudHJ5UgxlbmRvcnNlbWVudHMa'
    '9AIKBUVudHJ5Eg4KAmlkGAEgASgJUgJpZBIZCghza2lsbF9pZBgCIAEoCVIHc2tpbGxJZBIdCg'
    'pza2lsbF9uYW1lGAMgASgJUglza2lsbE5hbWUSHwoLZW5kb3JzZXJfaWQYBCABKAlSCmVuZG9y'
    'c2VySWQSKQoQZW5kb3JzZXJfdmlzaWJsZRgFIAEoCFIPZW5kb3JzZXJWaXNpYmxlEh0KCnZlbn'
    'R1cmVfaWQYBiABKAlSCXZlbnR1cmVJZBIjCg12ZW50dXJlX3RpdGxlGAcgASgJUgx2ZW50dXJl'
    'VGl0bGUSEgoEbm90ZRgIIAEoCVIEbm90ZRIhCgxoYXNfZXZpZGVuY2UYCSABKAhSC2hhc0V2aW'
    'RlbmNlEhYKBmhpZGRlbhgKIAEoCFIGaGlkZGVuEh0KCmNyZWF0ZWRfYXQYCyABKAlSCWNyZWF0'
    'ZWRBdBIjCg1lbmRvcnNlcl9raW5kGAwgASgJUgxlbmRvcnNlcktpbmQ=');

@$core.Deprecated('Use submitCredentialRequestDescriptor instead')
const SubmitCredentialRequest$json = {
  '1': 'SubmitCredentialRequest',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'issuer', '3': 3, '4': 1, '5': 9, '10': 'issuer'},
    {'1': 'issued_on', '3': 4, '4': 1, '5': 9, '10': 'issuedOn'},
    {'1': 'expires_on', '3': 5, '4': 1, '5': 9, '10': 'expiresOn'},
    {'1': 'verify_url', '3': 6, '4': 1, '5': 9, '10': 'verifyUrl'},
  ],
};

/// Descriptor for `SubmitCredentialRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List submitCredentialRequestDescriptor = $convert.base64Decode(
    'ChdTdWJtaXRDcmVkZW50aWFsUmVxdWVzdBISCgRwYXRoGAEgASgJUgRwYXRoEhQKBXRpdGxlGA'
    'IgASgJUgV0aXRsZRIWCgZpc3N1ZXIYAyABKAlSBmlzc3VlchIbCglpc3N1ZWRfb24YBCABKAlS'
    'CGlzc3VlZE9uEh0KCmV4cGlyZXNfb24YBSABKAlSCWV4cGlyZXNPbhIdCgp2ZXJpZnlfdXJsGA'
    'YgASgJUgl2ZXJpZnlVcmw=');

@$core.Deprecated('Use submitCredentialResponseDescriptor instead')
const SubmitCredentialResponse$json = {
  '1': 'SubmitCredentialResponse',
  '2': [
    {'1': 'credential_id', '3': 1, '4': 1, '5': 9, '10': 'credentialId'},
  ],
};

/// Descriptor for `SubmitCredentialResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List submitCredentialResponseDescriptor =
    $convert.base64Decode(
        'ChhTdWJtaXRDcmVkZW50aWFsUmVzcG9uc2USIwoNY3JlZGVudGlhbF9pZBgBIAEoCVIMY3JlZG'
        'VudGlhbElk');

@$core.Deprecated('Use deleteCredentialRequestDescriptor instead')
const DeleteCredentialRequest$json = {
  '1': 'DeleteCredentialRequest',
  '2': [
    {'1': 'credential_id', '3': 1, '4': 1, '5': 9, '10': 'credentialId'},
  ],
};

/// Descriptor for `DeleteCredentialRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteCredentialRequestDescriptor =
    $convert.base64Decode(
        'ChdEZWxldGVDcmVkZW50aWFsUmVxdWVzdBIjCg1jcmVkZW50aWFsX2lkGAEgASgJUgxjcmVkZW'
        '50aWFsSWQ=');

@$core.Deprecated('Use deleteCredentialResponseDescriptor instead')
const DeleteCredentialResponse$json = {
  '1': 'DeleteCredentialResponse',
};

/// Descriptor for `DeleteCredentialResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteCredentialResponseDescriptor =
    $convert.base64Decode('ChhEZWxldGVDcmVkZW50aWFsUmVzcG9uc2U=');

@$core.Deprecated('Use myCredentialsRequestDescriptor instead')
const MyCredentialsRequest$json = {
  '1': 'MyCredentialsRequest',
};

/// Descriptor for `MyCredentialsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myCredentialsRequestDescriptor =
    $convert.base64Decode('ChRNeUNyZWRlbnRpYWxzUmVxdWVzdA==');

@$core.Deprecated('Use credentialDescriptor instead')
const Credential$json = {
  '1': 'Credential',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'issuer', '3': 3, '4': 1, '5': 9, '10': 'issuer'},
    {'1': 'issued_on', '3': 4, '4': 1, '5': 9, '10': 'issuedOn'},
    {'1': 'expires_on', '3': 5, '4': 1, '5': 9, '10': 'expiresOn'},
    {'1': 'verify_url', '3': 6, '4': 1, '5': 9, '10': 'verifyUrl'},
    {'1': 'file_type', '3': 7, '4': 1, '5': 9, '10': 'fileType'},
    {'1': 'status', '3': 8, '4': 1, '5': 9, '10': 'status'},
    {'1': 'review_reason', '3': 9, '4': 1, '5': 9, '10': 'reviewReason'},
    {'1': 'recognised', '3': 10, '4': 1, '5': 8, '10': 'recognised'},
    {'1': 'created_at', '3': 11, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `Credential`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List credentialDescriptor = $convert.base64Decode(
    'CgpDcmVkZW50aWFsEg4KAmlkGAEgASgJUgJpZBIUCgV0aXRsZRgCIAEoCVIFdGl0bGUSFgoGaX'
    'NzdWVyGAMgASgJUgZpc3N1ZXISGwoJaXNzdWVkX29uGAQgASgJUghpc3N1ZWRPbhIdCgpleHBp'
    'cmVzX29uGAUgASgJUglleHBpcmVzT24SHQoKdmVyaWZ5X3VybBgGIAEoCVIJdmVyaWZ5VXJsEh'
    'sKCWZpbGVfdHlwZRgHIAEoCVIIZmlsZVR5cGUSFgoGc3RhdHVzGAggASgJUgZzdGF0dXMSIwoN'
    'cmV2aWV3X3JlYXNvbhgJIAEoCVIMcmV2aWV3UmVhc29uEh4KCnJlY29nbmlzZWQYCiABKAhSCn'
    'JlY29nbmlzZWQSHQoKY3JlYXRlZF9hdBgLIAEoCVIJY3JlYXRlZEF0');

@$core.Deprecated('Use myCredentialsResponseDescriptor instead')
const MyCredentialsResponse$json = {
  '1': 'MyCredentialsResponse',
  '2': [
    {
      '1': 'credentials',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.Credential',
      '10': 'credentials'
    },
  ],
};

/// Descriptor for `MyCredentialsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myCredentialsResponseDescriptor = $convert.base64Decode(
    'ChVNeUNyZWRlbnRpYWxzUmVzcG9uc2USPgoLY3JlZGVudGlhbHMYASADKAsyHC5za2lsaWVudC'
    '53b3JrLnYxLkNyZWRlbnRpYWxSC2NyZWRlbnRpYWxz');

@$core.Deprecated('Use credentialsForRequestDescriptor instead')
const CredentialsForRequest$json = {
  '1': 'CredentialsForRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `CredentialsForRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List credentialsForRequestDescriptor =
    $convert.base64Decode(
        'ChVDcmVkZW50aWFsc0ZvclJlcXVlc3QSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklk');

@$core.Deprecated('Use credentialsForResponseDescriptor instead')
const CredentialsForResponse$json = {
  '1': 'CredentialsForResponse',
  '2': [
    {
      '1': 'credentials',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.Credential',
      '10': 'credentials'
    },
  ],
};

/// Descriptor for `CredentialsForResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List credentialsForResponseDescriptor =
    $convert.base64Decode(
        'ChZDcmVkZW50aWFsc0ZvclJlc3BvbnNlEj4KC2NyZWRlbnRpYWxzGAEgAygLMhwuc2tpbGllbn'
        'Qud29yay52MS5DcmVkZW50aWFsUgtjcmVkZW50aWFscw==');

@$core.Deprecated('Use opsReviewCredentialRequestDescriptor instead')
const OpsReviewCredentialRequest$json = {
  '1': 'OpsReviewCredentialRequest',
  '2': [
    {'1': 'credential_id', '3': 1, '4': 1, '5': 9, '10': 'credentialId'},
    {'1': 'approve', '3': 2, '4': 1, '5': 8, '10': 'approve'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'issuer_id', '3': 4, '4': 1, '5': 9, '10': 'issuerId'},
  ],
};

/// Descriptor for `OpsReviewCredentialRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsReviewCredentialRequestDescriptor =
    $convert.base64Decode(
        'ChpPcHNSZXZpZXdDcmVkZW50aWFsUmVxdWVzdBIjCg1jcmVkZW50aWFsX2lkGAEgASgJUgxjcm'
        'VkZW50aWFsSWQSGAoHYXBwcm92ZRgCIAEoCFIHYXBwcm92ZRIWCgZyZWFzb24YAyABKAlSBnJl'
        'YXNvbhIbCglpc3N1ZXJfaWQYBCABKAlSCGlzc3Vlcklk');

@$core.Deprecated('Use opsResolveReviewFlagRequestDescriptor instead')
const OpsResolveReviewFlagRequest$json = {
  '1': 'OpsResolveReviewFlagRequest',
  '2': [
    {'1': 'flag_id', '3': 1, '4': 1, '5': 9, '10': 'flagId'},
    {'1': 'upheld', '3': 2, '4': 1, '5': 8, '10': 'upheld'},
    {'1': 'note', '3': 3, '4': 1, '5': 9, '10': 'note'},
  ],
};

/// Descriptor for `OpsResolveReviewFlagRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsResolveReviewFlagRequestDescriptor =
    $convert.base64Decode(
        'ChtPcHNSZXNvbHZlUmV2aWV3RmxhZ1JlcXVlc3QSFwoHZmxhZ19pZBgBIAEoCVIGZmxhZ0lkEh'
        'YKBnVwaGVsZBgCIAEoCFIGdXBoZWxkEhIKBG5vdGUYAyABKAlSBG5vdGU=');

@$core.Deprecated('Use searchVenturesResponseDescriptor instead')
const SearchVenturesResponse$json = {
  '1': 'SearchVenturesResponse',
  '2': [
    {
      '1': 'ventures',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.VentureSummary',
      '10': 'ventures'
    },
  ],
};

/// Descriptor for `SearchVenturesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchVenturesResponseDescriptor =
    $convert.base64Decode(
        'ChZTZWFyY2hWZW50dXJlc1Jlc3BvbnNlEjwKCHZlbnR1cmVzGAEgAygLMiAuc2tpbGllbnQud2'
        '9yay52MS5WZW50dXJlU3VtbWFyeVIIdmVudHVyZXM=');

@$core.Deprecated('Use followedVentureUpdatesResponseDescriptor instead')
const FollowedVentureUpdatesResponse$json = {
  '1': 'FollowedVentureUpdatesResponse',
  '2': [
    {
      '1': 'updates',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.VentureUpdate',
      '10': 'updates'
    },
  ],
};

/// Descriptor for `FollowedVentureUpdatesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List followedVentureUpdatesResponseDescriptor =
    $convert.base64Decode(
        'Ch5Gb2xsb3dlZFZlbnR1cmVVcGRhdGVzUmVzcG9uc2USOQoHdXBkYXRlcxgBIAMoCzIfLnNraW'
        'xpZW50LndvcmsudjEuVmVudHVyZVVwZGF0ZVIHdXBkYXRlcw==');

@$core.Deprecated('Use correctContributionResponseDescriptor instead')
const CorrectContributionResponse$json = {
  '1': 'CorrectContributionResponse',
  '2': [
    {'1': 'contribution_id', '3': 1, '4': 1, '5': 9, '10': 'contributionId'},
  ],
};

/// Descriptor for `CorrectContributionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List correctContributionResponseDescriptor =
    $convert.base64Decode(
        'ChtDb3JyZWN0Q29udHJpYnV0aW9uUmVzcG9uc2USJwoPY29udHJpYnV0aW9uX2lkGAEgASgJUg'
        '5jb250cmlidXRpb25JZA==');

@$core.Deprecated('Use opsCredentialQueueRequestDescriptor instead')
const OpsCredentialQueueRequest$json = {
  '1': 'OpsCredentialQueueRequest',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `OpsCredentialQueueRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsCredentialQueueRequestDescriptor =
    $convert.base64Decode(
        'ChlPcHNDcmVkZW50aWFsUXVldWVSZXF1ZXN0EhYKBnN0YXR1cxgBIAEoCVIGc3RhdHVz');

@$core.Deprecated('Use opsCredentialQueueResponseDescriptor instead')
const OpsCredentialQueueResponse$json = {
  '1': 'OpsCredentialQueueResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsCredentialQueueResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsCredentialQueueResponseDescriptor =
    $convert.base64Decode(
        'ChpPcHNDcmVkZW50aWFsUXVldWVSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use opsCredentialCaseRequestDescriptor instead')
const OpsCredentialCaseRequest$json = {
  '1': 'OpsCredentialCaseRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `OpsCredentialCaseRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsCredentialCaseRequestDescriptor = $convert
    .base64Decode('ChhPcHNDcmVkZW50aWFsQ2FzZVJlcXVlc3QSDgoCaWQYASABKAlSAmlk');

@$core.Deprecated('Use opsCredentialCaseResponseDescriptor instead')
const OpsCredentialCaseResponse$json = {
  '1': 'OpsCredentialCaseResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsCredentialCaseResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsCredentialCaseResponseDescriptor =
    $convert.base64Decode(
        'ChlPcHNDcmVkZW50aWFsQ2FzZVJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use opsClaimCredentialRequestDescriptor instead')
const OpsClaimCredentialRequest$json = {
  '1': 'OpsClaimCredentialRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'claim', '3': 2, '4': 1, '5': 8, '10': 'claim'},
  ],
};

/// Descriptor for `OpsClaimCredentialRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsClaimCredentialRequestDescriptor =
    $convert.base64Decode(
        'ChlPcHNDbGFpbUNyZWRlbnRpYWxSZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZBIUCgVjbGFpbRgCIA'
        'EoCFIFY2xhaW0=');

@$core.Deprecated('Use opsClaimCredentialResponseDescriptor instead')
const OpsClaimCredentialResponse$json = {
  '1': 'OpsClaimCredentialResponse',
  '2': [
    {'1': 'ok', '3': 1, '4': 1, '5': 8, '10': 'ok'},
  ],
};

/// Descriptor for `OpsClaimCredentialResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsClaimCredentialResponseDescriptor =
    $convert.base64Decode(
        'ChpPcHNDbGFpbUNyZWRlbnRpYWxSZXNwb25zZRIOCgJvaxgBIAEoCFICb2s=');

@$core.Deprecated('Use opsReviewCredentialResponseDescriptor instead')
const OpsReviewCredentialResponse$json = {
  '1': 'OpsReviewCredentialResponse',
  '2': [
    {'1': 'ok', '3': 1, '4': 1, '5': 8, '10': 'ok'},
  ],
};

/// Descriptor for `OpsReviewCredentialResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsReviewCredentialResponseDescriptor =
    $convert.base64Decode(
        'ChtPcHNSZXZpZXdDcmVkZW50aWFsUmVzcG9uc2USDgoCb2sYASABKAhSAm9r');

@$core.Deprecated('Use opsReviewFlagQueueRequestDescriptor instead')
const OpsReviewFlagQueueRequest$json = {
  '1': 'OpsReviewFlagQueueRequest',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `OpsReviewFlagQueueRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsReviewFlagQueueRequestDescriptor =
    $convert.base64Decode(
        'ChlPcHNSZXZpZXdGbGFnUXVldWVSZXF1ZXN0EhYKBnN0YXR1cxgBIAEoCVIGc3RhdHVz');

@$core.Deprecated('Use opsReviewFlagQueueResponseDescriptor instead')
const OpsReviewFlagQueueResponse$json = {
  '1': 'OpsReviewFlagQueueResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsReviewFlagQueueResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsReviewFlagQueueResponseDescriptor =
    $convert.base64Decode(
        'ChpPcHNSZXZpZXdGbGFnUXVldWVSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use opsReviewFlagCaseRequestDescriptor instead')
const OpsReviewFlagCaseRequest$json = {
  '1': 'OpsReviewFlagCaseRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `OpsReviewFlagCaseRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsReviewFlagCaseRequestDescriptor = $convert
    .base64Decode('ChhPcHNSZXZpZXdGbGFnQ2FzZVJlcXVlc3QSDgoCaWQYASABKAlSAmlk');

@$core.Deprecated('Use opsReviewFlagCaseResponseDescriptor instead')
const OpsReviewFlagCaseResponse$json = {
  '1': 'OpsReviewFlagCaseResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsReviewFlagCaseResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsReviewFlagCaseResponseDescriptor =
    $convert.base64Decode(
        'ChlPcHNSZXZpZXdGbGFnQ2FzZVJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use opsClaimReviewFlagRequestDescriptor instead')
const OpsClaimReviewFlagRequest$json = {
  '1': 'OpsClaimReviewFlagRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'claim', '3': 2, '4': 1, '5': 8, '10': 'claim'},
  ],
};

/// Descriptor for `OpsClaimReviewFlagRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsClaimReviewFlagRequestDescriptor =
    $convert.base64Decode(
        'ChlPcHNDbGFpbVJldmlld0ZsYWdSZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZBIUCgVjbGFpbRgCIA'
        'EoCFIFY2xhaW0=');

@$core.Deprecated('Use opsClaimReviewFlagResponseDescriptor instead')
const OpsClaimReviewFlagResponse$json = {
  '1': 'OpsClaimReviewFlagResponse',
  '2': [
    {'1': 'ok', '3': 1, '4': 1, '5': 8, '10': 'ok'},
  ],
};

/// Descriptor for `OpsClaimReviewFlagResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsClaimReviewFlagResponseDescriptor =
    $convert.base64Decode(
        'ChpPcHNDbGFpbVJldmlld0ZsYWdSZXNwb25zZRIOCgJvaxgBIAEoCFICb2s=');

@$core.Deprecated('Use opsResolveReviewFlagResponseDescriptor instead')
const OpsResolveReviewFlagResponse$json = {
  '1': 'OpsResolveReviewFlagResponse',
  '2': [
    {'1': 'ok', '3': 1, '4': 1, '5': 8, '10': 'ok'},
  ],
};

/// Descriptor for `OpsResolveReviewFlagResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsResolveReviewFlagResponseDescriptor =
    $convert.base64Decode(
        'ChxPcHNSZXNvbHZlUmV2aWV3RmxhZ1Jlc3BvbnNlEg4KAm9rGAEgASgIUgJvaw==');

@$core.Deprecated('Use cvFactsRequestDescriptor instead')
const CvFactsRequest$json = {
  '1': 'CvFactsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `CvFactsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cvFactsRequestDescriptor = $convert
    .base64Decode('Cg5DdkZhY3RzUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQ=');

@$core.Deprecated('Use cvFactsResponseDescriptor instead')
const CvFactsResponse$json = {
  '1': 'CvFactsResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `CvFactsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cvFactsResponseDescriptor = $convert
    .base64Decode('Cg9DdkZhY3RzUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use noticeFactsRequestDescriptor instead')
const NoticeFactsRequest$json = {
  '1': 'NoticeFactsRequest',
  '2': [
    {'1': 'venture_ids', '3': 1, '4': 3, '5': 9, '10': 'ventureIds'},
    {'1': 'skill_ids', '3': 2, '4': 3, '5': 9, '10': 'skillIds'},
    {'1': 'credential_ids', '3': 3, '4': 3, '5': 9, '10': 'credentialIds'},
  ],
  '9': [
    {'1': 4, '2': 5},
    {'1': 5, '2': 6},
    {'1': 6, '2': 7},
  ],
};

/// Descriptor for `NoticeFactsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List noticeFactsRequestDescriptor = $convert.base64Decode(
    'ChJOb3RpY2VGYWN0c1JlcXVlc3QSHwoLdmVudHVyZV9pZHMYASADKAlSCnZlbnR1cmVJZHMSGw'
    'oJc2tpbGxfaWRzGAIgAygJUghza2lsbElkcxIlCg5jcmVkZW50aWFsX2lkcxgDIAMoCVINY3Jl'
    'ZGVudGlhbElkc0oECAQQBUoECAUQBkoECAYQBw==');

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse$json = {
  '1': 'NoticeFactsResponse',
  '2': [
    {
      '1': 'ventures',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.NoticeFactsResponse.Venture',
      '10': 'ventures'
    },
    {
      '1': 'skills',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.NoticeFactsResponse.Named',
      '10': 'skills'
    },
    {
      '1': 'credentials',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.NoticeFactsResponse.Credential',
      '10': 'credentials'
    },
  ],
  '3': [
    NoticeFactsResponse_Named$json,
    NoticeFactsResponse_Credential$json,
    NoticeFactsResponse_Venture$json
  ],
  '9': [
    {'1': 4, '2': 5},
    {'1': 5, '2': 6},
    {'1': 6, '2': 7},
  ],
};

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse_Named$json = {
  '1': 'Named',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
  ],
};

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse_Credential$json = {
  '1': 'Credential',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'review_reason', '3': 3, '4': 1, '5': 9, '10': 'reviewReason'},
  ],
};

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse_Venture$json = {
  '1': 'Venture',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'owner_id', '3': 3, '4': 1, '5': 9, '10': 'ownerId'},
    {'1': 'member_ids', '3': 4, '4': 3, '5': 9, '10': 'memberIds'},
  ],
};

/// Descriptor for `NoticeFactsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List noticeFactsResponseDescriptor = $convert.base64Decode(
    'ChNOb3RpY2VGYWN0c1Jlc3BvbnNlEkkKCHZlbnR1cmVzGAEgAygLMi0uc2tpbGllbnQud29yay'
    '52MS5Ob3RpY2VGYWN0c1Jlc3BvbnNlLlZlbnR1cmVSCHZlbnR1cmVzEkMKBnNraWxscxgCIAMo'
    'CzIrLnNraWxpZW50LndvcmsudjEuTm90aWNlRmFjdHNSZXNwb25zZS5OYW1lZFIGc2tpbGxzEl'
    'IKC2NyZWRlbnRpYWxzGAMgAygLMjAuc2tpbGllbnQud29yay52MS5Ob3RpY2VGYWN0c1Jlc3Bv'
    'bnNlLkNyZWRlbnRpYWxSC2NyZWRlbnRpYWxzGisKBU5hbWVkEg4KAmlkGAEgASgJUgJpZBISCg'
    'RuYW1lGAIgASgJUgRuYW1lGlcKCkNyZWRlbnRpYWwSDgoCaWQYASABKAlSAmlkEhQKBXRpdGxl'
    'GAIgASgJUgV0aXRsZRIjCg1yZXZpZXdfcmVhc29uGAMgASgJUgxyZXZpZXdSZWFzb24aaQoHVm'
    'VudHVyZRIOCgJpZBgBIAEoCVICaWQSFAoFdGl0bGUYAiABKAlSBXRpdGxlEhkKCG93bmVyX2lk'
    'GAMgASgJUgdvd25lcklkEh0KCm1lbWJlcl9pZHMYBCADKAlSCW1lbWJlcklkc0oECAQQBUoECA'
    'UQBkoECAYQBw==');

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
      '6': '.skilient.work.v1.ReportTargetsRequest.Target',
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
    'ChRSZXBvcnRUYXJnZXRzUmVxdWVzdBIbCgl2aWV3ZXJfaWQYASABKAlSCHZpZXdlcklkEkcKB3'
    'RhcmdldHMYAiADKAsyLS5za2lsaWVudC53b3JrLnYxLlJlcG9ydFRhcmdldHNSZXF1ZXN0LlRh'
    'cmdldFIHdGFyZ2V0cxosCgZUYXJnZXQSEgoEdHlwZRgBIAEoCVIEdHlwZRIOCgJpZBgCIAEoCV'
    'ICaWQ=');

@$core.Deprecated('Use reportTargetsResponseDescriptor instead')
const ReportTargetsResponse$json = {
  '1': 'ReportTargetsResponse',
  '2': [
    {
      '1': 'facts',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.ReportTargetsResponse.Fact',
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
    'ChVSZXBvcnRUYXJnZXRzUmVzcG9uc2USQgoFZmFjdHMYASADKAsyLC5za2lsaWVudC53b3JrLn'
    'YxLlJlcG9ydFRhcmdldHNSZXNwb25zZS5GYWN0UgVmYWN0cxqnAQoERmFjdBISCgR0eXBlGAEg'
    'ASgJUgR0eXBlEg4KAmlkGAIgASgJUgJpZBIeCgpyZXBvcnRhYmxlGAMgASgIUgpyZXBvcnRhYm'
    'xlEhkKCG93bmVyX2lkGAQgASgJUgdvd25lcklkEiMKDXNuYXBzaG90X2pzb24YBSABKAlSDHNu'
    'YXBzaG90SnNvbhIbCglhdXRob3JfaWQYBiABKAlSCGF1dGhvcklk');

@$core.Deprecated('Use appealSubjectsRequestDescriptor instead')
const AppealSubjectsRequest$json = {
  '1': 'AppealSubjectsRequest',
  '2': [
    {
      '1': 'subjects',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.AppealSubjectsRequest.Subject',
      '10': 'subjects'
    },
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
  ],
  '3': [AppealSubjectsRequest_Subject$json],
};

@$core.Deprecated('Use appealSubjectsRequestDescriptor instead')
const AppealSubjectsRequest_Subject$json = {
  '1': 'Subject',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 9, '10': 'type'},
    {'1': 'id', '3': 2, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `AppealSubjectsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appealSubjectsRequestDescriptor = $convert.base64Decode(
    'ChVBcHBlYWxTdWJqZWN0c1JlcXVlc3QSSwoIc3ViamVjdHMYASADKAsyLy5za2lsaWVudC53b3'
    'JrLnYxLkFwcGVhbFN1YmplY3RzUmVxdWVzdC5TdWJqZWN0UghzdWJqZWN0cxIXCgd1c2VyX2lk'
    'GAIgASgJUgZ1c2VySWQaLQoHU3ViamVjdBISCgR0eXBlGAEgASgJUgR0eXBlEg4KAmlkGAIgAS'
    'gJUgJpZA==');

@$core.Deprecated('Use appealSubjectsResponseDescriptor instead')
const AppealSubjectsResponse$json = {
  '1': 'AppealSubjectsResponse',
  '2': [
    {
      '1': 'subjects',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.AppealSubjectsResponse.Subject',
      '10': 'subjects'
    },
  ],
  '3': [AppealSubjectsResponse_Subject$json],
};

@$core.Deprecated('Use appealSubjectsResponseDescriptor instead')
const AppealSubjectsResponse_Subject$json = {
  '1': 'Subject',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 9, '10': 'type'},
    {'1': 'id', '3': 2, '4': 1, '5': 9, '10': 'id'},
    {'1': 'owner_id', '3': 3, '4': 1, '5': 9, '10': 'ownerId'},
    {'1': 'staff_id', '3': 4, '4': 1, '5': 9, '10': 'staffId'},
    {'1': 'decided_at', '3': 5, '4': 1, '5': 9, '10': 'decidedAt'},
    {'1': 'decider_role', '3': 6, '4': 1, '5': 9, '10': 'deciderRole'},
    {'1': 'summary_json', '3': 7, '4': 1, '5': 9, '10': 'summaryJson'},
  ],
};

/// Descriptor for `AppealSubjectsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appealSubjectsResponseDescriptor = $convert.base64Decode(
    'ChZBcHBlYWxTdWJqZWN0c1Jlc3BvbnNlEkwKCHN1YmplY3RzGAEgAygLMjAuc2tpbGllbnQud2'
    '9yay52MS5BcHBlYWxTdWJqZWN0c1Jlc3BvbnNlLlN1YmplY3RSCHN1YmplY3RzGsgBCgdTdWJq'
    'ZWN0EhIKBHR5cGUYASABKAlSBHR5cGUSDgoCaWQYAiABKAlSAmlkEhkKCG93bmVyX2lkGAMgAS'
    'gJUgdvd25lcklkEhkKCHN0YWZmX2lkGAQgASgJUgdzdGFmZklkEh0KCmRlY2lkZWRfYXQYBSAB'
    'KAlSCWRlY2lkZWRBdBIhCgxkZWNpZGVyX3JvbGUYBiABKAlSC2RlY2lkZXJSb2xlEiEKDHN1bW'
    '1hcnlfanNvbhgHIAEoCVILc3VtbWFyeUpzb24=');

@$core.Deprecated('Use openingItemsRequestDescriptor instead')
const OpeningItemsRequest$json = {
  '1': 'OpeningItemsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'categories', '3': 2, '4': 3, '5': 9, '10': 'categories'},
  ],
};

/// Descriptor for `OpeningItemsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List openingItemsRequestDescriptor = $convert.base64Decode(
    'ChNPcGVuaW5nSXRlbXNSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBIeCgpjYXRlZ2'
    '9yaWVzGAIgAygJUgpjYXRlZ29yaWVz');

@$core.Deprecated('Use openingItemsResponseDescriptor instead')
const OpeningItemsResponse$json = {
  '1': 'OpeningItemsResponse',
  '2': [
    {
      '1': 'items',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.OpeningItemsResponse.Item',
      '10': 'items'
    },
  ],
  '3': [OpeningItemsResponse_Item$json],
};

@$core.Deprecated('Use openingItemsResponseDescriptor instead')
const OpeningItemsResponse_Item$json = {
  '1': 'Item',
  '2': [
    {'1': 'category', '3': 1, '4': 1, '5': 9, '10': 'category'},
    {'1': 'id', '3': 2, '4': 1, '5': 9, '10': 'id'},
    {'1': 'kind', '3': 3, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'title', '3': 4, '4': 1, '5': 9, '10': 'title'},
    {'1': 'host', '3': 5, '4': 1, '5': 9, '10': 'host'},
    {'1': 'detail', '3': 6, '4': 1, '5': 9, '10': 'detail'},
    {'1': 'href', '3': 7, '4': 1, '5': 9, '10': 'href'},
    {'1': 'deadline', '3': 8, '4': 1, '5': 9, '10': 'deadline'},
    {'1': 'created_at', '3': 9, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'matched', '3': 10, '4': 1, '5': 8, '10': 'matched'},
  ],
};

/// Descriptor for `OpeningItemsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List openingItemsResponseDescriptor = $convert.base64Decode(
    'ChRPcGVuaW5nSXRlbXNSZXNwb25zZRJBCgVpdGVtcxgBIAMoCzIrLnNraWxpZW50Lndvcmsudj'
    'EuT3BlbmluZ0l0ZW1zUmVzcG9uc2UuSXRlbVIFaXRlbXMa8QEKBEl0ZW0SGgoIY2F0ZWdvcnkY'
    'ASABKAlSCGNhdGVnb3J5Eg4KAmlkGAIgASgJUgJpZBISCgRraW5kGAMgASgJUgRraW5kEhQKBX'
    'RpdGxlGAQgASgJUgV0aXRsZRISCgRob3N0GAUgASgJUgRob3N0EhYKBmRldGFpbBgGIAEoCVIG'
    'ZGV0YWlsEhIKBGhyZWYYByABKAlSBGhyZWYSGgoIZGVhZGxpbmUYCCABKAlSCGRlYWRsaW5lEh'
    '0KCmNyZWF0ZWRfYXQYCSABKAlSCWNyZWF0ZWRBdBIYCgdtYXRjaGVkGAogASgIUgdtYXRjaGVk');

@$core.Deprecated('Use githubLoginOfRequestDescriptor instead')
const GithubLoginOfRequest$json = {
  '1': 'GithubLoginOfRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `GithubLoginOfRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List githubLoginOfRequestDescriptor =
    $convert.base64Decode(
        'ChRHaXRodWJMb2dpbk9mUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQ=');

@$core.Deprecated('Use githubLoginOfResponseDescriptor instead')
const GithubLoginOfResponse$json = {
  '1': 'GithubLoginOfResponse',
  '2': [
    {'1': 'login', '3': 1, '4': 1, '5': 9, '10': 'login'},
  ],
};

/// Descriptor for `GithubLoginOfResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List githubLoginOfResponseDescriptor =
    $convert.base64Decode(
        'ChVHaXRodWJMb2dpbk9mUmVzcG9uc2USFAoFbG9naW4YASABKAlSBWxvZ2lu');

@$core.Deprecated('Use claimedSkillsRequestDescriptor instead')
const ClaimedSkillsRequest$json = {
  '1': 'ClaimedSkillsRequest',
};

/// Descriptor for `ClaimedSkillsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List claimedSkillsRequestDescriptor =
    $convert.base64Decode('ChRDbGFpbWVkU2tpbGxzUmVxdWVzdA==');

@$core.Deprecated('Use claimedSkillsResponseDescriptor instead')
const ClaimedSkillsResponse$json = {
  '1': 'ClaimedSkillsResponse',
  '2': [
    {'1': 'skill_ids', '3': 1, '4': 3, '5': 9, '10': 'skillIds'},
  ],
};

/// Descriptor for `ClaimedSkillsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List claimedSkillsResponseDescriptor = $convert.base64Decode(
    'ChVDbGFpbWVkU2tpbGxzUmVzcG9uc2USGwoJc2tpbGxfaWRzGAEgAygJUghza2lsbElkcw==');

@$core.Deprecated('Use setClaimedSkillsRequestDescriptor instead')
const SetClaimedSkillsRequest$json = {
  '1': 'SetClaimedSkillsRequest',
  '2': [
    {'1': 'skill_ids', '3': 1, '4': 3, '5': 9, '10': 'skillIds'},
  ],
};

/// Descriptor for `SetClaimedSkillsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setClaimedSkillsRequestDescriptor =
    $convert.base64Decode(
        'ChdTZXRDbGFpbWVkU2tpbGxzUmVxdWVzdBIbCglza2lsbF9pZHMYASADKAlSCHNraWxsSWRz');

@$core.Deprecated('Use setClaimedSkillsResponseDescriptor instead')
const SetClaimedSkillsResponse$json = {
  '1': 'SetClaimedSkillsResponse',
  '2': [
    {'1': 'skill_ids', '3': 1, '4': 3, '5': 9, '10': 'skillIds'},
  ],
};

/// Descriptor for `SetClaimedSkillsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setClaimedSkillsResponseDescriptor =
    $convert.base64Decode(
        'ChhTZXRDbGFpbWVkU2tpbGxzUmVzcG9uc2USGwoJc2tpbGxfaWRzGAEgAygJUghza2lsbElkcw'
        '==');

@$core.Deprecated('Use myContributionsRequestDescriptor instead')
const MyContributionsRequest$json = {
  '1': 'MyContributionsRequest',
};

/// Descriptor for `MyContributionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myContributionsRequestDescriptor =
    $convert.base64Decode('ChZNeUNvbnRyaWJ1dGlvbnNSZXF1ZXN0');

@$core.Deprecated('Use myContributionsResponseDescriptor instead')
const MyContributionsResponse$json = {
  '1': 'MyContributionsResponse',
  '2': [
    {
      '1': 'contributions',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.Contribution',
      '10': 'contributions'
    },
    {
      '1': 'venture_titles',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.MyContributionsResponse.VentureTitlesEntry',
      '10': 'ventureTitles'
    },
  ],
  '3': [MyContributionsResponse_VentureTitlesEntry$json],
};

@$core.Deprecated('Use myContributionsResponseDescriptor instead')
const MyContributionsResponse_VentureTitlesEntry$json = {
  '1': 'VentureTitlesEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `MyContributionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myContributionsResponseDescriptor = $convert.base64Decode(
    'ChdNeUNvbnRyaWJ1dGlvbnNSZXNwb25zZRJECg1jb250cmlidXRpb25zGAEgAygLMh4uc2tpbG'
    'llbnQud29yay52MS5Db250cmlidXRpb25SDWNvbnRyaWJ1dGlvbnMSYwoOdmVudHVyZV90aXRs'
    'ZXMYAiADKAsyPC5za2lsaWVudC53b3JrLnYxLk15Q29udHJpYnV0aW9uc1Jlc3BvbnNlLlZlbn'
    'R1cmVUaXRsZXNFbnRyeVINdmVudHVyZVRpdGxlcxpAChJWZW50dXJlVGl0bGVzRW50cnkSEAoD'
    'a2V5GAEgASgJUgNrZXkSFAoFdmFsdWUYAiABKAlSBXZhbHVlOgI4AQ==');

@$core.Deprecated('Use endorsementsGivenRequestDescriptor instead')
const EndorsementsGivenRequest$json = {
  '1': 'EndorsementsGivenRequest',
};

/// Descriptor for `EndorsementsGivenRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List endorsementsGivenRequestDescriptor =
    $convert.base64Decode('ChhFbmRvcnNlbWVudHNHaXZlblJlcXVlc3Q=');

@$core.Deprecated('Use endorsementsGivenResponseDescriptor instead')
const EndorsementsGivenResponse$json = {
  '1': 'EndorsementsGivenResponse',
  '2': [
    {
      '1': 'endorsements',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.EndorsementsGivenResponse.Entry',
      '10': 'endorsements'
    },
  ],
  '3': [EndorsementsGivenResponse_Entry$json],
};

@$core.Deprecated('Use endorsementsGivenResponseDescriptor instead')
const EndorsementsGivenResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'endorsee_id', '3': 2, '4': 1, '5': 9, '10': 'endorseeId'},
    {'1': 'skill_id', '3': 3, '4': 1, '5': 9, '10': 'skillId'},
    {'1': 'venture_id', '3': 4, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'created_at', '3': 5, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `EndorsementsGivenResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List endorsementsGivenResponseDescriptor = $convert.base64Decode(
    'ChlFbmRvcnNlbWVudHNHaXZlblJlc3BvbnNlElUKDGVuZG9yc2VtZW50cxgBIAMoCzIxLnNraW'
    'xpZW50LndvcmsudjEuRW5kb3JzZW1lbnRzR2l2ZW5SZXNwb25zZS5FbnRyeVIMZW5kb3JzZW1l'
    'bnRzGpEBCgVFbnRyeRIOCgJpZBgBIAEoCVICaWQSHwoLZW5kb3JzZWVfaWQYAiABKAlSCmVuZG'
    '9yc2VlSWQSGQoIc2tpbGxfaWQYAyABKAlSB3NraWxsSWQSHQoKdmVudHVyZV9pZBgEIAEoCVIJ'
    'dmVudHVyZUlkEh0KCmNyZWF0ZWRfYXQYBSABKAlSCWNyZWF0ZWRBdA==');

@$core.Deprecated('Use opsSkillsRequestDescriptor instead')
const OpsSkillsRequest$json = {
  '1': 'OpsSkillsRequest',
};

/// Descriptor for `OpsSkillsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsSkillsRequestDescriptor =
    $convert.base64Decode('ChBPcHNTa2lsbHNSZXF1ZXN0');

@$core.Deprecated('Use opsSkillsResponseDescriptor instead')
const OpsSkillsResponse$json = {
  '1': 'OpsSkillsResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsSkillsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsSkillsResponseDescriptor = $convert
    .base64Decode('ChFPcHNTa2lsbHNSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use opsEditSkillRequestDescriptor instead')
const OpsEditSkillRequest$json = {
  '1': 'OpsEditSkillRequest',
  '2': [
    {'1': 'action', '3': 1, '4': 1, '5': 9, '10': 'action'},
    {'1': 'id', '3': 2, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
    {'1': 'category', '3': 4, '4': 1, '5': 9, '10': 'category'},
    {'1': 'parent', '3': 5, '4': 1, '5': 9, '10': 'parent'},
    {'1': 'reason', '3': 6, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `OpsEditSkillRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsEditSkillRequestDescriptor = $convert.base64Decode(
    'ChNPcHNFZGl0U2tpbGxSZXF1ZXN0EhYKBmFjdGlvbhgBIAEoCVIGYWN0aW9uEg4KAmlkGAIgAS'
    'gJUgJpZBISCgRuYW1lGAMgASgJUgRuYW1lEhoKCGNhdGVnb3J5GAQgASgJUghjYXRlZ29yeRIW'
    'CgZwYXJlbnQYBSABKAlSBnBhcmVudBIWCgZyZWFzb24YBiABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use opsEditSkillResponseDescriptor instead')
const OpsEditSkillResponse$json = {
  '1': 'OpsEditSkillResponse',
};

/// Descriptor for `OpsEditSkillResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsEditSkillResponseDescriptor =
    $convert.base64Decode('ChRPcHNFZGl0U2tpbGxSZXNwb25zZQ==');

@$core.Deprecated('Use opsRecomputeSkillsRequestDescriptor instead')
const OpsRecomputeSkillsRequest$json = {
  '1': 'OpsRecomputeSkillsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `OpsRecomputeSkillsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsRecomputeSkillsRequestDescriptor =
    $convert.base64Decode(
        'ChlPcHNSZWNvbXB1dGVTa2lsbHNSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBIWCg'
        'ZyZWFzb24YAiABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use opsRecomputeSkillsResponseDescriptor instead')
const OpsRecomputeSkillsResponse$json = {
  '1': 'OpsRecomputeSkillsResponse',
};

/// Descriptor for `OpsRecomputeSkillsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsRecomputeSkillsResponseDescriptor =
    $convert.base64Decode('ChpPcHNSZWNvbXB1dGVTa2lsbHNSZXNwb25zZQ==');

@$core.Deprecated('Use opsGithubResyncRequestDescriptor instead')
const OpsGithubResyncRequest$json = {
  '1': 'OpsGithubResyncRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `OpsGithubResyncRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsGithubResyncRequestDescriptor =
    $convert.base64Decode(
        'ChZPcHNHaXRodWJSZXN5bmNSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBIWCgZyZW'
        'Fzb24YAiABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use opsGithubResyncResponseDescriptor instead')
const OpsGithubResyncResponse$json = {
  '1': 'OpsGithubResyncResponse',
  '2': [
    {'1': 'queued', '3': 1, '4': 1, '5': 3, '10': 'queued'},
  ],
};

/// Descriptor for `OpsGithubResyncResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsGithubResyncResponseDescriptor =
    $convert.base64Decode(
        'ChdPcHNHaXRodWJSZXN5bmNSZXNwb25zZRIWCgZxdWV1ZWQYASABKANSBnF1ZXVlZA==');

@$core.Deprecated('Use createIdeaRequestDescriptor instead')
const CreateIdeaRequest$json = {
  '1': 'CreateIdeaRequest',
  '2': [
    {'1': 'title', '3': 1, '4': 1, '5': 9, '10': 'title'},
    {'1': 'problem', '3': 2, '4': 1, '5': 9, '10': 'problem'},
    {'1': 'skill_ids', '3': 3, '4': 3, '5': 9, '10': 'skillIds'},
    {'1': 'team_size', '3': 4, '4': 1, '5': 5, '10': 'teamSize'},
    {'1': 'link', '3': 5, '4': 1, '5': 9, '10': 'link'},
    {'1': 'image_path', '3': 6, '4': 1, '5': 9, '10': 'imagePath'},
  ],
};

/// Descriptor for `CreateIdeaRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createIdeaRequestDescriptor = $convert.base64Decode(
    'ChFDcmVhdGVJZGVhUmVxdWVzdBIUCgV0aXRsZRgBIAEoCVIFdGl0bGUSGAoHcHJvYmxlbRgCIA'
    'EoCVIHcHJvYmxlbRIbCglza2lsbF9pZHMYAyADKAlSCHNraWxsSWRzEhsKCXRlYW1fc2l6ZRgE'
    'IAEoBVIIdGVhbVNpemUSEgoEbGluaxgFIAEoCVIEbGluaxIdCgppbWFnZV9wYXRoGAYgASgJUg'
    'lpbWFnZVBhdGg=');

@$core.Deprecated('Use createIdeaResponseDescriptor instead')
const CreateIdeaResponse$json = {
  '1': 'CreateIdeaResponse',
  '2': [
    {'1': 'idea_id', '3': 1, '4': 1, '5': 9, '10': 'ideaId'},
  ],
};

/// Descriptor for `CreateIdeaResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createIdeaResponseDescriptor =
    $convert.base64Decode(
        'ChJDcmVhdGVJZGVhUmVzcG9uc2USFwoHaWRlYV9pZBgBIAEoCVIGaWRlYUlk');

@$core.Deprecated('Use updateIdeaStatusRequestDescriptor instead')
const UpdateIdeaStatusRequest$json = {
  '1': 'UpdateIdeaStatusRequest',
  '2': [
    {'1': 'idea_id', '3': 1, '4': 1, '5': 9, '10': 'ideaId'},
    {'1': 'status', '3': 2, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `UpdateIdeaStatusRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateIdeaStatusRequestDescriptor =
    $convert.base64Decode(
        'ChdVcGRhdGVJZGVhU3RhdHVzUmVxdWVzdBIXCgdpZGVhX2lkGAEgASgJUgZpZGVhSWQSFgoGc3'
        'RhdHVzGAIgASgJUgZzdGF0dXM=');

@$core.Deprecated('Use updateIdeaStatusResponseDescriptor instead')
const UpdateIdeaStatusResponse$json = {
  '1': 'UpdateIdeaStatusResponse',
};

/// Descriptor for `UpdateIdeaStatusResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateIdeaStatusResponseDescriptor =
    $convert.base64Decode('ChhVcGRhdGVJZGVhU3RhdHVzUmVzcG9uc2U=');

@$core.Deprecated('Use ideaSummaryDescriptor instead')
const IdeaSummary$json = {
  '1': 'IdeaSummary',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'author_id', '3': 2, '4': 1, '5': 9, '10': 'authorId'},
    {'1': 'university_id', '3': 3, '4': 1, '5': 9, '10': 'universityId'},
    {'1': 'title', '3': 4, '4': 1, '5': 9, '10': 'title'},
    {'1': 'problem', '3': 5, '4': 1, '5': 9, '10': 'problem'},
    {'1': 'skill_ids', '3': 6, '4': 3, '5': 9, '10': 'skillIds'},
    {'1': 'team_size', '3': 7, '4': 1, '5': 5, '10': 'teamSize'},
    {'1': 'link', '3': 8, '4': 1, '5': 9, '10': 'link'},
    {'1': 'image_path', '3': 9, '4': 1, '5': 9, '10': 'imagePath'},
    {'1': 'status', '3': 10, '4': 1, '5': 9, '10': 'status'},
    {'1': 'score', '3': 11, '4': 1, '5': 5, '10': 'score'},
    {'1': 'my_vote', '3': 12, '4': 1, '5': 5, '10': 'myVote'},
    {'1': 'teams_count', '3': 13, '4': 1, '5': 5, '10': 'teamsCount'},
    {'1': 'comments_count', '3': 14, '4': 1, '5': 5, '10': 'commentsCount'},
    {'1': 'created_at', '3': 15, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `IdeaSummary`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ideaSummaryDescriptor = $convert.base64Decode(
    'CgtJZGVhU3VtbWFyeRIOCgJpZBgBIAEoCVICaWQSGwoJYXV0aG9yX2lkGAIgASgJUghhdXRob3'
    'JJZBIjCg11bml2ZXJzaXR5X2lkGAMgASgJUgx1bml2ZXJzaXR5SWQSFAoFdGl0bGUYBCABKAlS'
    'BXRpdGxlEhgKB3Byb2JsZW0YBSABKAlSB3Byb2JsZW0SGwoJc2tpbGxfaWRzGAYgAygJUghza2'
    'lsbElkcxIbCgl0ZWFtX3NpemUYByABKAVSCHRlYW1TaXplEhIKBGxpbmsYCCABKAlSBGxpbmsS'
    'HQoKaW1hZ2VfcGF0aBgJIAEoCVIJaW1hZ2VQYXRoEhYKBnN0YXR1cxgKIAEoCVIGc3RhdHVzEh'
    'QKBXNjb3JlGAsgASgFUgVzY29yZRIXCgdteV92b3RlGAwgASgFUgZteVZvdGUSHwoLdGVhbXNf'
    'Y291bnQYDSABKAVSCnRlYW1zQ291bnQSJQoOY29tbWVudHNfY291bnQYDiABKAVSDWNvbW1lbn'
    'RzQ291bnQSHQoKY3JlYXRlZF9hdBgPIAEoCVIJY3JlYXRlZEF0');

@$core.Deprecated('Use listIdeasRequestDescriptor instead')
const ListIdeasRequest$json = {
  '1': 'ListIdeasRequest',
  '2': [
    {'1': 'sort', '3': 1, '4': 1, '5': 9, '10': 'sort'},
    {'1': 'skill_id', '3': 2, '4': 1, '5': 9, '10': 'skillId'},
    {'1': 'q', '3': 3, '4': 1, '5': 9, '10': 'q'},
    {'1': 'limit', '3': 4, '4': 1, '5': 5, '10': 'limit'},
    {'1': 'offset', '3': 5, '4': 1, '5': 5, '10': 'offset'},
  ],
};

/// Descriptor for `ListIdeasRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listIdeasRequestDescriptor = $convert.base64Decode(
    'ChBMaXN0SWRlYXNSZXF1ZXN0EhIKBHNvcnQYASABKAlSBHNvcnQSGQoIc2tpbGxfaWQYAiABKA'
    'lSB3NraWxsSWQSDAoBcRgDIAEoCVIBcRIUCgVsaW1pdBgEIAEoBVIFbGltaXQSFgoGb2Zmc2V0'
    'GAUgASgFUgZvZmZzZXQ=');

@$core.Deprecated('Use listIdeasResponseDescriptor instead')
const ListIdeasResponse$json = {
  '1': 'ListIdeasResponse',
  '2': [
    {
      '1': 'ideas',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.IdeaSummary',
      '10': 'ideas'
    },
  ],
};

/// Descriptor for `ListIdeasResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listIdeasResponseDescriptor = $convert.base64Decode(
    'ChFMaXN0SWRlYXNSZXNwb25zZRIzCgVpZGVhcxgBIAMoCzIdLnNraWxpZW50LndvcmsudjEuSW'
    'RlYVN1bW1hcnlSBWlkZWFz');

@$core.Deprecated('Use ideaCommentDescriptor instead')
const IdeaComment$json = {
  '1': 'IdeaComment',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'idea_id', '3': 2, '4': 1, '5': 9, '10': 'ideaId'},
    {'1': 'author_id', '3': 3, '4': 1, '5': 9, '10': 'authorId'},
    {'1': 'parent_id', '3': 4, '4': 1, '5': 9, '10': 'parentId'},
    {'1': 'body', '3': 5, '4': 1, '5': 9, '10': 'body'},
    {'1': 'created_at', '3': 6, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `IdeaComment`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ideaCommentDescriptor = $convert.base64Decode(
    'CgtJZGVhQ29tbWVudBIOCgJpZBgBIAEoCVICaWQSFwoHaWRlYV9pZBgCIAEoCVIGaWRlYUlkEh'
    'sKCWF1dGhvcl9pZBgDIAEoCVIIYXV0aG9ySWQSGwoJcGFyZW50X2lkGAQgASgJUghwYXJlbnRJ'
    'ZBISCgRib2R5GAUgASgJUgRib2R5Eh0KCmNyZWF0ZWRfYXQYBiABKAlSCWNyZWF0ZWRBdA==');

@$core.Deprecated('Use ideaTeamDescriptor instead')
const IdeaTeam$json = {
  '1': 'IdeaTeam',
  '2': [
    {'1': 'venture_id', '3': 1, '4': 1, '5': 9, '10': 'ventureId'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'status', '3': 3, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `IdeaTeam`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ideaTeamDescriptor = $convert.base64Decode(
    'CghJZGVhVGVhbRIdCgp2ZW50dXJlX2lkGAEgASgJUgl2ZW50dXJlSWQSFAoFdGl0bGUYAiABKA'
    'lSBXRpdGxlEhYKBnN0YXR1cxgDIAEoCVIGc3RhdHVz');

@$core.Deprecated('Use getIdeaRequestDescriptor instead')
const GetIdeaRequest$json = {
  '1': 'GetIdeaRequest',
  '2': [
    {'1': 'idea_id', '3': 1, '4': 1, '5': 9, '10': 'ideaId'},
  ],
};

/// Descriptor for `GetIdeaRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getIdeaRequestDescriptor = $convert
    .base64Decode('Cg5HZXRJZGVhUmVxdWVzdBIXCgdpZGVhX2lkGAEgASgJUgZpZGVhSWQ=');

@$core.Deprecated('Use getIdeaResponseDescriptor instead')
const GetIdeaResponse$json = {
  '1': 'GetIdeaResponse',
  '2': [
    {
      '1': 'idea',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.skilient.work.v1.IdeaSummary',
      '10': 'idea'
    },
    {
      '1': 'comments',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.IdeaComment',
      '10': 'comments'
    },
    {
      '1': 'teams',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.skilient.work.v1.IdeaTeam',
      '10': 'teams'
    },
  ],
};

/// Descriptor for `GetIdeaResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getIdeaResponseDescriptor = $convert.base64Decode(
    'Cg9HZXRJZGVhUmVzcG9uc2USMQoEaWRlYRgBIAEoCzIdLnNraWxpZW50LndvcmsudjEuSWRlYV'
    'N1bW1hcnlSBGlkZWESOQoIY29tbWVudHMYAiADKAsyHS5za2lsaWVudC53b3JrLnYxLklkZWFD'
    'b21tZW50Ughjb21tZW50cxIwCgV0ZWFtcxgDIAMoCzIaLnNraWxpZW50LndvcmsudjEuSWRlYV'
    'RlYW1SBXRlYW1z');

@$core.Deprecated('Use voteIdeaRequestDescriptor instead')
const VoteIdeaRequest$json = {
  '1': 'VoteIdeaRequest',
  '2': [
    {'1': 'idea_id', '3': 1, '4': 1, '5': 9, '10': 'ideaId'},
    {'1': 'value', '3': 2, '4': 1, '5': 5, '10': 'value'},
  ],
};

/// Descriptor for `VoteIdeaRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List voteIdeaRequestDescriptor = $convert.base64Decode(
    'Cg9Wb3RlSWRlYVJlcXVlc3QSFwoHaWRlYV9pZBgBIAEoCVIGaWRlYUlkEhQKBXZhbHVlGAIgAS'
    'gFUgV2YWx1ZQ==');

@$core.Deprecated('Use voteIdeaResponseDescriptor instead')
const VoteIdeaResponse$json = {
  '1': 'VoteIdeaResponse',
  '2': [
    {'1': 'score', '3': 1, '4': 1, '5': 5, '10': 'score'},
    {'1': 'my_vote', '3': 2, '4': 1, '5': 5, '10': 'myVote'},
  ],
};

/// Descriptor for `VoteIdeaResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List voteIdeaResponseDescriptor = $convert.base64Decode(
    'ChBWb3RlSWRlYVJlc3BvbnNlEhQKBXNjb3JlGAEgASgFUgVzY29yZRIXCgdteV92b3RlGAIgAS'
    'gFUgZteVZvdGU=');

@$core.Deprecated('Use addIdeaCommentRequestDescriptor instead')
const AddIdeaCommentRequest$json = {
  '1': 'AddIdeaCommentRequest',
  '2': [
    {'1': 'idea_id', '3': 1, '4': 1, '5': 9, '10': 'ideaId'},
    {'1': 'parent_id', '3': 2, '4': 1, '5': 9, '10': 'parentId'},
    {'1': 'body', '3': 3, '4': 1, '5': 9, '10': 'body'},
  ],
};

/// Descriptor for `AddIdeaCommentRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addIdeaCommentRequestDescriptor = $convert.base64Decode(
    'ChVBZGRJZGVhQ29tbWVudFJlcXVlc3QSFwoHaWRlYV9pZBgBIAEoCVIGaWRlYUlkEhsKCXBhcm'
    'VudF9pZBgCIAEoCVIIcGFyZW50SWQSEgoEYm9keRgDIAEoCVIEYm9keQ==');

@$core.Deprecated('Use addIdeaCommentResponseDescriptor instead')
const AddIdeaCommentResponse$json = {
  '1': 'AddIdeaCommentResponse',
  '2': [
    {'1': 'comment_id', '3': 1, '4': 1, '5': 9, '10': 'commentId'},
  ],
};

/// Descriptor for `AddIdeaCommentResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addIdeaCommentResponseDescriptor =
    $convert.base64Decode(
        'ChZBZGRJZGVhQ29tbWVudFJlc3BvbnNlEh0KCmNvbW1lbnRfaWQYASABKAlSCWNvbW1lbnRJZA'
        '==');

@$core.Deprecated('Use deleteIdeaCommentRequestDescriptor instead')
const DeleteIdeaCommentRequest$json = {
  '1': 'DeleteIdeaCommentRequest',
  '2': [
    {'1': 'comment_id', '3': 1, '4': 1, '5': 9, '10': 'commentId'},
  ],
};

/// Descriptor for `DeleteIdeaCommentRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteIdeaCommentRequestDescriptor =
    $convert.base64Decode(
        'ChhEZWxldGVJZGVhQ29tbWVudFJlcXVlc3QSHQoKY29tbWVudF9pZBgBIAEoCVIJY29tbWVudE'
        'lk');

@$core.Deprecated('Use deleteIdeaCommentResponseDescriptor instead')
const DeleteIdeaCommentResponse$json = {
  '1': 'DeleteIdeaCommentResponse',
};

/// Descriptor for `DeleteIdeaCommentResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteIdeaCommentResponseDescriptor =
    $convert.base64Decode('ChlEZWxldGVJZGVhQ29tbWVudFJlc3BvbnNl');

const $core.Map<$core.String, $core.dynamic> WorkServiceBase$json = {
  '1': 'WorkService',
  '2': [
    {
      '1': 'CreateVenture',
      '2': '.skilient.work.v1.CreateVentureRequest',
      '3': '.skilient.work.v1.CreateVentureResponse'
    },
    {
      '1': 'UpdateVenture',
      '2': '.skilient.work.v1.UpdateVentureRequest',
      '3': '.skilient.work.v1.UpdateVentureResponse'
    },
    {
      '1': 'TransitionVenture',
      '2': '.skilient.work.v1.TransitionVentureRequest',
      '3': '.skilient.work.v1.TransitionVentureResponse'
    },
    {
      '1': 'GetVenture',
      '2': '.skilient.work.v1.GetVentureRequest',
      '3': '.skilient.work.v1.GetVentureResponse'
    },
    {
      '1': 'BrowseVentures',
      '2': '.skilient.work.v1.BrowseVenturesRequest',
      '3': '.skilient.work.v1.BrowseVenturesResponse'
    },
    {
      '1': 'SearchVentures',
      '2': '.skilient.work.v1.SearchVenturesRequest',
      '3': '.skilient.work.v1.SearchVenturesResponse'
    },
    {
      '1': 'ProfileVentures',
      '2': '.skilient.work.v1.ProfileVenturesRequest',
      '3': '.skilient.work.v1.ProfileVenturesResponse'
    },
    {
      '1': 'VentureUpdates',
      '2': '.skilient.work.v1.VentureUpdatesRequest',
      '3': '.skilient.work.v1.VentureUpdatesResponse'
    },
    {
      '1': 'FollowedVentureUpdates',
      '2': '.skilient.work.v1.FollowedVentureUpdatesRequest',
      '3': '.skilient.work.v1.FollowedVentureUpdatesResponse'
    },
    {
      '1': 'Deliverables',
      '2': '.skilient.work.v1.DeliverablesRequest',
      '3': '.skilient.work.v1.DeliverablesResponse'
    },
    {
      '1': 'OwnerInvites',
      '2': '.skilient.work.v1.OwnerInvitesRequest',
      '3': '.skilient.work.v1.OwnerInvitesResponse'
    },
    {
      '1': 'MyRequests',
      '2': '.skilient.work.v1.MyRequestsRequest',
      '3': '.skilient.work.v1.MyRequestsResponse'
    },
    {
      '1': 'ApplyToVenture',
      '2': '.skilient.work.v1.ApplyToVentureRequest',
      '3': '.skilient.work.v1.ApplyToVentureResponse'
    },
    {
      '1': 'DecideApplication',
      '2': '.skilient.work.v1.DecideApplicationRequest',
      '3': '.skilient.work.v1.DecideApplicationResponse'
    },
    {
      '1': 'WithdrawApplication',
      '2': '.skilient.work.v1.WithdrawApplicationRequest',
      '3': '.skilient.work.v1.WithdrawApplicationResponse'
    },
    {
      '1': 'AddApplicationMessage',
      '2': '.skilient.work.v1.AddApplicationMessageRequest',
      '3': '.skilient.work.v1.AddApplicationMessageResponse'
    },
    {
      '1': 'InviteToVenture',
      '2': '.skilient.work.v1.InviteToVentureRequest',
      '3': '.skilient.work.v1.InviteToVentureResponse'
    },
    {
      '1': 'RespondInvite',
      '2': '.skilient.work.v1.RespondInviteRequest',
      '3': '.skilient.work.v1.RespondInviteResponse'
    },
    {
      '1': 'RevokeInvite',
      '2': '.skilient.work.v1.RevokeInviteRequest',
      '3': '.skilient.work.v1.RevokeInviteResponse'
    },
    {
      '1': 'MarkRequestsSeen',
      '2': '.skilient.work.v1.MarkRequestsSeenRequest',
      '3': '.skilient.work.v1.MarkRequestsSeenResponse'
    },
    {
      '1': 'LeaveVenture',
      '2': '.skilient.work.v1.LeaveVentureRequest',
      '3': '.skilient.work.v1.LeaveVentureResponse'
    },
    {
      '1': 'RemoveVentureMember',
      '2': '.skilient.work.v1.RemoveVentureMemberRequest',
      '3': '.skilient.work.v1.RemoveVentureMemberResponse'
    },
    {
      '1': 'SetMemberRole',
      '2': '.skilient.work.v1.SetMemberRoleRequest',
      '3': '.skilient.work.v1.SetMemberRoleResponse'
    },
    {
      '1': 'TransferVentureOwnership',
      '2': '.skilient.work.v1.TransferVentureOwnershipRequest',
      '3': '.skilient.work.v1.TransferVentureOwnershipResponse'
    },
    {
      '1': 'SaveVentureRole',
      '2': '.skilient.work.v1.SaveVentureRoleRequest',
      '3': '.skilient.work.v1.SaveVentureRoleResponse'
    },
    {
      '1': 'DeleteVentureRole',
      '2': '.skilient.work.v1.DeleteVentureRoleRequest',
      '3': '.skilient.work.v1.DeleteVentureRoleResponse'
    },
    {
      '1': 'SetVentureQuestions',
      '2': '.skilient.work.v1.SetVentureQuestionsRequest',
      '3': '.skilient.work.v1.SetVentureQuestionsResponse'
    },
    {
      '1': 'AddVentureDeliverable',
      '2': '.skilient.work.v1.AddVentureDeliverableRequest',
      '3': '.skilient.work.v1.AddVentureDeliverableResponse'
    },
    {
      '1': 'RemoveVentureDeliverable',
      '2': '.skilient.work.v1.RemoveVentureDeliverableRequest',
      '3': '.skilient.work.v1.RemoveVentureDeliverableResponse'
    },
    {
      '1': 'FollowVenture',
      '2': '.skilient.work.v1.FollowVentureRequest',
      '3': '.skilient.work.v1.FollowVentureResponse'
    },
    {
      '1': 'PostVentureUpdate',
      '2': '.skilient.work.v1.PostVentureUpdateRequest',
      '3': '.skilient.work.v1.PostVentureUpdateResponse'
    },
    {
      '1': 'DeleteVentureUpdate',
      '2': '.skilient.work.v1.DeleteVentureUpdateRequest',
      '3': '.skilient.work.v1.DeleteVentureUpdateResponse'
    },
    {
      '1': 'LogContribution',
      '2': '.skilient.work.v1.LogContributionRequest',
      '3': '.skilient.work.v1.LogContributionResponse'
    },
    {
      '1': 'CorrectContribution',
      '2': '.skilient.work.v1.CorrectContributionRequest',
      '3': '.skilient.work.v1.CorrectContributionResponse'
    },
    {
      '1': 'ConfirmContribution',
      '2': '.skilient.work.v1.ConfirmContributionRequest',
      '3': '.skilient.work.v1.ConfirmContributionResponse'
    },
    {
      '1': 'Contributions',
      '2': '.skilient.work.v1.ContributionsRequest',
      '3': '.skilient.work.v1.ContributionsResponse'
    },
    {
      '1': 'VerifiedContributors',
      '2': '.skilient.work.v1.VerifiedContributorsRequest',
      '3': '.skilient.work.v1.VerifiedContributorsResponse'
    },
    {
      '1': 'ContributionSummary',
      '2': '.skilient.work.v1.ContributionSummaryRequest',
      '3': '.skilient.work.v1.ContributionSummaryResponse'
    },
    {
      '1': 'ConnectGithub',
      '2': '.skilient.work.v1.ConnectGithubRequest',
      '3': '.skilient.work.v1.ConnectGithubResponse'
    },
    {
      '1': 'DisconnectGithub',
      '2': '.skilient.work.v1.DisconnectGithubRequest',
      '3': '.skilient.work.v1.DisconnectGithubResponse'
    },
    {
      '1': 'RequestGithubResync',
      '2': '.skilient.work.v1.RequestGithubResyncRequest',
      '3': '.skilient.work.v1.RequestGithubResyncResponse'
    },
    {
      '1': 'SetRepoExcluded',
      '2': '.skilient.work.v1.SetRepoExcludedRequest',
      '3': '.skilient.work.v1.SetRepoExcludedResponse'
    },
    {
      '1': 'GithubOverview',
      '2': '.skilient.work.v1.GithubOverviewRequest',
      '3': '.skilient.work.v1.GithubOverviewResponse'
    },
    {
      '1': 'OwnerRepos',
      '2': '.skilient.work.v1.OwnerReposRequest',
      '3': '.skilient.work.v1.OwnerReposResponse'
    },
    {
      '1': 'LinkVentureRepo',
      '2': '.skilient.work.v1.LinkVentureRepoRequest',
      '3': '.skilient.work.v1.LinkVentureRepoResponse'
    },
    {
      '1': 'RecordGithubWebhook',
      '2': '.skilient.work.v1.RecordGithubWebhookRequest',
      '3': '.skilient.work.v1.RecordGithubWebhookResponse'
    },
    {
      '1': 'MySkills',
      '2': '.skilient.work.v1.MySkillsRequest',
      '3': '.skilient.work.v1.MySkillsResponse'
    },
    {
      '1': 'SkillEvidence',
      '2': '.skilient.work.v1.SkillEvidenceRequest',
      '3': '.skilient.work.v1.SkillEvidenceResponse'
    },
    {
      '1': 'SkillCatalogue',
      '2': '.skilient.work.v1.SkillCatalogueRequest',
      '3': '.skilient.work.v1.SkillCatalogueResponse'
    },
    {
      '1': 'SkillsOf',
      '2': '.skilient.work.v1.SkillsOfRequest',
      '3': '.skilient.work.v1.SkillsOfResponse'
    },
    {
      '1': 'Endorse',
      '2': '.skilient.work.v1.EndorseRequest',
      '3': '.skilient.work.v1.EndorseResponse'
    },
    {
      '1': 'HideEndorsement',
      '2': '.skilient.work.v1.HideEndorsementRequest',
      '3': '.skilient.work.v1.HideEndorsementResponse'
    },
    {
      '1': 'EndorseOptions',
      '2': '.skilient.work.v1.EndorseOptionsRequest',
      '3': '.skilient.work.v1.EndorseOptionsResponse'
    },
    {
      '1': 'EndorsementsFor',
      '2': '.skilient.work.v1.EndorsementsForRequest',
      '3': '.skilient.work.v1.EndorsementsForResponse'
    },
    {
      '1': 'SubmitCredential',
      '2': '.skilient.work.v1.SubmitCredentialRequest',
      '3': '.skilient.work.v1.SubmitCredentialResponse'
    },
    {
      '1': 'DeleteCredential',
      '2': '.skilient.work.v1.DeleteCredentialRequest',
      '3': '.skilient.work.v1.DeleteCredentialResponse'
    },
    {
      '1': 'MyCredentials',
      '2': '.skilient.work.v1.MyCredentialsRequest',
      '3': '.skilient.work.v1.MyCredentialsResponse'
    },
    {
      '1': 'CredentialsFor',
      '2': '.skilient.work.v1.CredentialsForRequest',
      '3': '.skilient.work.v1.CredentialsForResponse'
    },
    {
      '1': 'GithubLoginOf',
      '2': '.skilient.work.v1.GithubLoginOfRequest',
      '3': '.skilient.work.v1.GithubLoginOfResponse'
    },
    {
      '1': 'ClaimedSkills',
      '2': '.skilient.work.v1.ClaimedSkillsRequest',
      '3': '.skilient.work.v1.ClaimedSkillsResponse'
    },
    {
      '1': 'SetClaimedSkills',
      '2': '.skilient.work.v1.SetClaimedSkillsRequest',
      '3': '.skilient.work.v1.SetClaimedSkillsResponse'
    },
    {
      '1': 'MyContributions',
      '2': '.skilient.work.v1.MyContributionsRequest',
      '3': '.skilient.work.v1.MyContributionsResponse'
    },
    {
      '1': 'EndorsementsGiven',
      '2': '.skilient.work.v1.EndorsementsGivenRequest',
      '3': '.skilient.work.v1.EndorsementsGivenResponse'
    },
    {
      '1': 'OpsSkills',
      '2': '.skilient.work.v1.OpsSkillsRequest',
      '3': '.skilient.work.v1.OpsSkillsResponse'
    },
    {
      '1': 'OpsEditSkill',
      '2': '.skilient.work.v1.OpsEditSkillRequest',
      '3': '.skilient.work.v1.OpsEditSkillResponse'
    },
    {
      '1': 'OpsRecomputeSkills',
      '2': '.skilient.work.v1.OpsRecomputeSkillsRequest',
      '3': '.skilient.work.v1.OpsRecomputeSkillsResponse'
    },
    {
      '1': 'OpsGithubResync',
      '2': '.skilient.work.v1.OpsGithubResyncRequest',
      '3': '.skilient.work.v1.OpsGithubResyncResponse'
    },
    {
      '1': 'OpsCredentialQueue',
      '2': '.skilient.work.v1.OpsCredentialQueueRequest',
      '3': '.skilient.work.v1.OpsCredentialQueueResponse'
    },
    {
      '1': 'OpsCredentialCase',
      '2': '.skilient.work.v1.OpsCredentialCaseRequest',
      '3': '.skilient.work.v1.OpsCredentialCaseResponse'
    },
    {
      '1': 'OpsClaimCredential',
      '2': '.skilient.work.v1.OpsClaimCredentialRequest',
      '3': '.skilient.work.v1.OpsClaimCredentialResponse'
    },
    {
      '1': 'OpsReviewCredential',
      '2': '.skilient.work.v1.OpsReviewCredentialRequest',
      '3': '.skilient.work.v1.OpsReviewCredentialResponse'
    },
    {
      '1': 'OpsReviewFlagQueue',
      '2': '.skilient.work.v1.OpsReviewFlagQueueRequest',
      '3': '.skilient.work.v1.OpsReviewFlagQueueResponse'
    },
    {
      '1': 'OpsReviewFlagCase',
      '2': '.skilient.work.v1.OpsReviewFlagCaseRequest',
      '3': '.skilient.work.v1.OpsReviewFlagCaseResponse'
    },
    {
      '1': 'OpsClaimReviewFlag',
      '2': '.skilient.work.v1.OpsClaimReviewFlagRequest',
      '3': '.skilient.work.v1.OpsClaimReviewFlagResponse'
    },
    {
      '1': 'OpsResolveReviewFlag',
      '2': '.skilient.work.v1.OpsResolveReviewFlagRequest',
      '3': '.skilient.work.v1.OpsResolveReviewFlagResponse'
    },
    {
      '1': 'VentureCards',
      '2': '.skilient.work.v1.VentureCardsRequest',
      '3': '.skilient.work.v1.VentureCardsResponse'
    },
    {
      '1': 'VentureTitles',
      '2': '.skilient.work.v1.VentureTitlesRequest',
      '3': '.skilient.work.v1.VentureTitlesResponse'
    },
    {
      '1': 'CvFacts',
      '2': '.skilient.work.v1.CvFactsRequest',
      '3': '.skilient.work.v1.CvFactsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'NoticeFacts',
      '2': '.skilient.work.v1.NoticeFactsRequest',
      '3': '.skilient.work.v1.NoticeFactsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ReportTargets',
      '2': '.skilient.work.v1.ReportTargetsRequest',
      '3': '.skilient.work.v1.ReportTargetsResponse'
    },
    {
      '1': 'AppealSubjects',
      '2': '.skilient.work.v1.AppealSubjectsRequest',
      '3': '.skilient.work.v1.AppealSubjectsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'OpeningItems',
      '2': '.skilient.work.v1.OpeningItemsRequest',
      '3': '.skilient.work.v1.OpeningItemsResponse'
    },
    {
      '1': 'CreateIdea',
      '2': '.skilient.work.v1.CreateIdeaRequest',
      '3': '.skilient.work.v1.CreateIdeaResponse'
    },
    {
      '1': 'UpdateIdeaStatus',
      '2': '.skilient.work.v1.UpdateIdeaStatusRequest',
      '3': '.skilient.work.v1.UpdateIdeaStatusResponse'
    },
    {
      '1': 'ListIdeas',
      '2': '.skilient.work.v1.ListIdeasRequest',
      '3': '.skilient.work.v1.ListIdeasResponse',
      '4': {'34': 1},
    },
    {
      '1': 'GetIdea',
      '2': '.skilient.work.v1.GetIdeaRequest',
      '3': '.skilient.work.v1.GetIdeaResponse',
      '4': {'34': 1},
    },
    {
      '1': 'VoteIdea',
      '2': '.skilient.work.v1.VoteIdeaRequest',
      '3': '.skilient.work.v1.VoteIdeaResponse'
    },
    {
      '1': 'AddIdeaComment',
      '2': '.skilient.work.v1.AddIdeaCommentRequest',
      '3': '.skilient.work.v1.AddIdeaCommentResponse'
    },
    {
      '1': 'DeleteIdeaComment',
      '2': '.skilient.work.v1.DeleteIdeaCommentRequest',
      '3': '.skilient.work.v1.DeleteIdeaCommentResponse'
    },
  ],
};

@$core.Deprecated('Use workServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    WorkServiceBase$messageJson = {
  '.skilient.work.v1.CreateVentureRequest': CreateVentureRequest$json,
  '.skilient.work.v1.RoleInput': RoleInput$json,
  '.skilient.work.v1.CreateVentureResponse': CreateVentureResponse$json,
  '.skilient.work.v1.UpdateVentureRequest': UpdateVentureRequest$json,
  '.skilient.work.v1.UpdateVentureResponse': UpdateVentureResponse$json,
  '.skilient.work.v1.TransitionVentureRequest': TransitionVentureRequest$json,
  '.skilient.work.v1.TransitionVentureResponse': TransitionVentureResponse$json,
  '.skilient.work.v1.GetVentureRequest': GetVentureRequest$json,
  '.skilient.work.v1.GetVentureResponse': GetVentureResponse$json,
  '.skilient.work.v1.Venture': Venture$json,
  '.skilient.work.v1.TeamMember': TeamMember$json,
  '.skilient.work.v1.VentureRole': VentureRole$json,
  '.skilient.work.v1.VentureQuestion': VentureQuestion$json,
  '.skilient.work.v1.BrowseVenturesRequest': BrowseVenturesRequest$json,
  '.skilient.work.v1.BrowseVenturesResponse': BrowseVenturesResponse$json,
  '.skilient.work.v1.VentureSummary': VentureSummary$json,
  '.skilient.work.v1.SearchVenturesRequest': SearchVenturesRequest$json,
  '.skilient.work.v1.SearchVenturesResponse': SearchVenturesResponse$json,
  '.skilient.work.v1.ProfileVenturesRequest': ProfileVenturesRequest$json,
  '.skilient.work.v1.ProfileVenturesResponse': ProfileVenturesResponse$json,
  '.skilient.work.v1.ProfileVenturesResponse.Entry':
      ProfileVenturesResponse_Entry$json,
  '.skilient.work.v1.VentureUpdatesRequest': VentureUpdatesRequest$json,
  '.skilient.work.v1.VentureUpdatesResponse': VentureUpdatesResponse$json,
  '.skilient.work.v1.VentureUpdate': VentureUpdate$json,
  '.skilient.work.v1.Media': Media$json,
  '.skilient.work.v1.FollowedVentureUpdatesRequest':
      FollowedVentureUpdatesRequest$json,
  '.skilient.work.v1.FollowedVentureUpdatesResponse':
      FollowedVentureUpdatesResponse$json,
  '.skilient.work.v1.DeliverablesRequest': DeliverablesRequest$json,
  '.skilient.work.v1.DeliverablesResponse': DeliverablesResponse$json,
  '.skilient.work.v1.DeliverablesResponse.Entry':
      DeliverablesResponse_Entry$json,
  '.skilient.work.v1.OwnerInvitesRequest': OwnerInvitesRequest$json,
  '.skilient.work.v1.OwnerInvitesResponse': OwnerInvitesResponse$json,
  '.skilient.work.v1.OwnerInvitesResponse.Entry':
      OwnerInvitesResponse_Entry$json,
  '.skilient.work.v1.MyRequestsRequest': MyRequestsRequest$json,
  '.skilient.work.v1.MyRequestsResponse': MyRequestsResponse$json,
  '.skilient.work.v1.MyRequestsResponse.Application':
      MyRequestsResponse_Application$json,
  '.skilient.work.v1.MyRequestsResponse.Message':
      MyRequestsResponse_Message$json,
  '.skilient.work.v1.MyRequestsResponse.Invite': MyRequestsResponse_Invite$json,
  '.skilient.work.v1.ApplyToVentureRequest': ApplyToVentureRequest$json,
  '.skilient.work.v1.ApplyToVentureResponse': ApplyToVentureResponse$json,
  '.skilient.work.v1.DecideApplicationRequest': DecideApplicationRequest$json,
  '.skilient.work.v1.DecideApplicationResponse': DecideApplicationResponse$json,
  '.skilient.work.v1.WithdrawApplicationRequest':
      WithdrawApplicationRequest$json,
  '.skilient.work.v1.WithdrawApplicationResponse':
      WithdrawApplicationResponse$json,
  '.skilient.work.v1.AddApplicationMessageRequest':
      AddApplicationMessageRequest$json,
  '.skilient.work.v1.AddApplicationMessageResponse':
      AddApplicationMessageResponse$json,
  '.skilient.work.v1.InviteToVentureRequest': InviteToVentureRequest$json,
  '.skilient.work.v1.InviteToVentureResponse': InviteToVentureResponse$json,
  '.skilient.work.v1.RespondInviteRequest': RespondInviteRequest$json,
  '.skilient.work.v1.RespondInviteResponse': RespondInviteResponse$json,
  '.skilient.work.v1.RevokeInviteRequest': RevokeInviteRequest$json,
  '.skilient.work.v1.RevokeInviteResponse': RevokeInviteResponse$json,
  '.skilient.work.v1.MarkRequestsSeenRequest': MarkRequestsSeenRequest$json,
  '.skilient.work.v1.MarkRequestsSeenResponse': MarkRequestsSeenResponse$json,
  '.skilient.work.v1.LeaveVentureRequest': LeaveVentureRequest$json,
  '.skilient.work.v1.LeaveVentureResponse': LeaveVentureResponse$json,
  '.skilient.work.v1.RemoveVentureMemberRequest':
      RemoveVentureMemberRequest$json,
  '.skilient.work.v1.RemoveVentureMemberResponse':
      RemoveVentureMemberResponse$json,
  '.skilient.work.v1.SetMemberRoleRequest': SetMemberRoleRequest$json,
  '.skilient.work.v1.SetMemberRoleResponse': SetMemberRoleResponse$json,
  '.skilient.work.v1.TransferVentureOwnershipRequest':
      TransferVentureOwnershipRequest$json,
  '.skilient.work.v1.TransferVentureOwnershipResponse':
      TransferVentureOwnershipResponse$json,
  '.skilient.work.v1.SaveVentureRoleRequest': SaveVentureRoleRequest$json,
  '.skilient.work.v1.SaveVentureRoleResponse': SaveVentureRoleResponse$json,
  '.skilient.work.v1.DeleteVentureRoleRequest': DeleteVentureRoleRequest$json,
  '.skilient.work.v1.DeleteVentureRoleResponse': DeleteVentureRoleResponse$json,
  '.skilient.work.v1.SetVentureQuestionsRequest':
      SetVentureQuestionsRequest$json,
  '.skilient.work.v1.SetVentureQuestionsResponse':
      SetVentureQuestionsResponse$json,
  '.skilient.work.v1.AddVentureDeliverableRequest':
      AddVentureDeliverableRequest$json,
  '.skilient.work.v1.AddVentureDeliverableResponse':
      AddVentureDeliverableResponse$json,
  '.skilient.work.v1.RemoveVentureDeliverableRequest':
      RemoveVentureDeliverableRequest$json,
  '.skilient.work.v1.RemoveVentureDeliverableResponse':
      RemoveVentureDeliverableResponse$json,
  '.skilient.work.v1.FollowVentureRequest': FollowVentureRequest$json,
  '.skilient.work.v1.FollowVentureResponse': FollowVentureResponse$json,
  '.skilient.work.v1.PostVentureUpdateRequest': PostVentureUpdateRequest$json,
  '.skilient.work.v1.PostVentureUpdateResponse': PostVentureUpdateResponse$json,
  '.skilient.work.v1.DeleteVentureUpdateRequest':
      DeleteVentureUpdateRequest$json,
  '.skilient.work.v1.DeleteVentureUpdateResponse':
      DeleteVentureUpdateResponse$json,
  '.skilient.work.v1.LogContributionRequest': LogContributionRequest$json,
  '.skilient.work.v1.LogContributionResponse': LogContributionResponse$json,
  '.skilient.work.v1.CorrectContributionRequest':
      CorrectContributionRequest$json,
  '.skilient.work.v1.CorrectContributionResponse':
      CorrectContributionResponse$json,
  '.skilient.work.v1.ConfirmContributionRequest':
      ConfirmContributionRequest$json,
  '.skilient.work.v1.ConfirmContributionResponse':
      ConfirmContributionResponse$json,
  '.skilient.work.v1.ContributionsRequest': ContributionsRequest$json,
  '.skilient.work.v1.ContributionsResponse': ContributionsResponse$json,
  '.skilient.work.v1.Contribution': Contribution$json,
  '.skilient.work.v1.VerifiedContributorsRequest':
      VerifiedContributorsRequest$json,
  '.skilient.work.v1.VerifiedContributorsResponse':
      VerifiedContributorsResponse$json,
  '.skilient.work.v1.ContributionSummaryRequest':
      ContributionSummaryRequest$json,
  '.skilient.work.v1.ContributionSummaryResponse':
      ContributionSummaryResponse$json,
  '.skilient.work.v1.ContributionSummaryResponse.Entry':
      ContributionSummaryResponse_Entry$json,
  '.skilient.work.v1.ConnectGithubRequest': ConnectGithubRequest$json,
  '.skilient.work.v1.ConnectGithubResponse': ConnectGithubResponse$json,
  '.skilient.work.v1.DisconnectGithubRequest': DisconnectGithubRequest$json,
  '.skilient.work.v1.DisconnectGithubResponse': DisconnectGithubResponse$json,
  '.skilient.work.v1.RequestGithubResyncRequest':
      RequestGithubResyncRequest$json,
  '.skilient.work.v1.RequestGithubResyncResponse':
      RequestGithubResyncResponse$json,
  '.skilient.work.v1.SetRepoExcludedRequest': SetRepoExcludedRequest$json,
  '.skilient.work.v1.SetRepoExcludedResponse': SetRepoExcludedResponse$json,
  '.skilient.work.v1.GithubOverviewRequest': GithubOverviewRequest$json,
  '.skilient.work.v1.GithubOverviewResponse': GithubOverviewResponse$json,
  '.skilient.work.v1.GithubOverviewResponse.Sync':
      GithubOverviewResponse_Sync$json,
  '.skilient.work.v1.GithubOverviewResponse.Repo':
      GithubOverviewResponse_Repo$json,
  '.skilient.work.v1.OwnerReposRequest': OwnerReposRequest$json,
  '.skilient.work.v1.OwnerReposResponse': OwnerReposResponse$json,
  '.skilient.work.v1.OwnerReposResponse.Repo': OwnerReposResponse_Repo$json,
  '.skilient.work.v1.LinkVentureRepoRequest': LinkVentureRepoRequest$json,
  '.skilient.work.v1.LinkVentureRepoResponse': LinkVentureRepoResponse$json,
  '.skilient.work.v1.RecordGithubWebhookRequest':
      RecordGithubWebhookRequest$json,
  '.skilient.work.v1.RecordGithubWebhookResponse':
      RecordGithubWebhookResponse$json,
  '.skilient.work.v1.MySkillsRequest': MySkillsRequest$json,
  '.skilient.work.v1.MySkillsResponse': MySkillsResponse$json,
  '.skilient.work.v1.SkillLevel': SkillLevel$json,
  '.skilient.work.v1.SkillEvidenceRequest': SkillEvidenceRequest$json,
  '.skilient.work.v1.SkillEvidenceResponse': SkillEvidenceResponse$json,
  '.skilient.work.v1.SkillEvidenceResponse.Item':
      SkillEvidenceResponse_Item$json,
  '.skilient.work.v1.SkillEvidenceResponse.Proof':
      SkillEvidenceResponse_Proof$json,
  '.skilient.work.v1.SkillCatalogueRequest': SkillCatalogueRequest$json,
  '.skilient.work.v1.SkillCatalogueResponse': SkillCatalogueResponse$json,
  '.skilient.work.v1.SkillCatalogueResponse.Skill':
      SkillCatalogueResponse_Skill$json,
  '.skilient.work.v1.SkillsOfRequest': SkillsOfRequest$json,
  '.skilient.work.v1.SkillsOfResponse': SkillsOfResponse$json,
  '.skilient.work.v1.SkillsOfResponse.Entry': SkillsOfResponse_Entry$json,
  '.skilient.work.v1.EndorseRequest': EndorseRequest$json,
  '.skilient.work.v1.EndorseRequest.Item': EndorseRequest_Item$json,
  '.skilient.work.v1.EndorseResponse': EndorseResponse$json,
  '.skilient.work.v1.HideEndorsementRequest': HideEndorsementRequest$json,
  '.skilient.work.v1.HideEndorsementResponse': HideEndorsementResponse$json,
  '.skilient.work.v1.EndorseOptionsRequest': EndorseOptionsRequest$json,
  '.skilient.work.v1.EndorseOptionsResponse': EndorseOptionsResponse$json,
  '.skilient.work.v1.EndorsementsForRequest': EndorsementsForRequest$json,
  '.skilient.work.v1.EndorsementsForResponse': EndorsementsForResponse$json,
  '.skilient.work.v1.EndorsementsForResponse.Entry':
      EndorsementsForResponse_Entry$json,
  '.skilient.work.v1.SubmitCredentialRequest': SubmitCredentialRequest$json,
  '.skilient.work.v1.SubmitCredentialResponse': SubmitCredentialResponse$json,
  '.skilient.work.v1.DeleteCredentialRequest': DeleteCredentialRequest$json,
  '.skilient.work.v1.DeleteCredentialResponse': DeleteCredentialResponse$json,
  '.skilient.work.v1.MyCredentialsRequest': MyCredentialsRequest$json,
  '.skilient.work.v1.MyCredentialsResponse': MyCredentialsResponse$json,
  '.skilient.work.v1.Credential': Credential$json,
  '.skilient.work.v1.CredentialsForRequest': CredentialsForRequest$json,
  '.skilient.work.v1.CredentialsForResponse': CredentialsForResponse$json,
  '.skilient.work.v1.GithubLoginOfRequest': GithubLoginOfRequest$json,
  '.skilient.work.v1.GithubLoginOfResponse': GithubLoginOfResponse$json,
  '.skilient.work.v1.ClaimedSkillsRequest': ClaimedSkillsRequest$json,
  '.skilient.work.v1.ClaimedSkillsResponse': ClaimedSkillsResponse$json,
  '.skilient.work.v1.SetClaimedSkillsRequest': SetClaimedSkillsRequest$json,
  '.skilient.work.v1.SetClaimedSkillsResponse': SetClaimedSkillsResponse$json,
  '.skilient.work.v1.MyContributionsRequest': MyContributionsRequest$json,
  '.skilient.work.v1.MyContributionsResponse': MyContributionsResponse$json,
  '.skilient.work.v1.MyContributionsResponse.VentureTitlesEntry':
      MyContributionsResponse_VentureTitlesEntry$json,
  '.skilient.work.v1.EndorsementsGivenRequest': EndorsementsGivenRequest$json,
  '.skilient.work.v1.EndorsementsGivenResponse': EndorsementsGivenResponse$json,
  '.skilient.work.v1.EndorsementsGivenResponse.Entry':
      EndorsementsGivenResponse_Entry$json,
  '.skilient.work.v1.OpsSkillsRequest': OpsSkillsRequest$json,
  '.skilient.work.v1.OpsSkillsResponse': OpsSkillsResponse$json,
  '.skilient.work.v1.OpsEditSkillRequest': OpsEditSkillRequest$json,
  '.skilient.work.v1.OpsEditSkillResponse': OpsEditSkillResponse$json,
  '.skilient.work.v1.OpsRecomputeSkillsRequest': OpsRecomputeSkillsRequest$json,
  '.skilient.work.v1.OpsRecomputeSkillsResponse':
      OpsRecomputeSkillsResponse$json,
  '.skilient.work.v1.OpsGithubResyncRequest': OpsGithubResyncRequest$json,
  '.skilient.work.v1.OpsGithubResyncResponse': OpsGithubResyncResponse$json,
  '.skilient.work.v1.OpsCredentialQueueRequest': OpsCredentialQueueRequest$json,
  '.skilient.work.v1.OpsCredentialQueueResponse':
      OpsCredentialQueueResponse$json,
  '.skilient.work.v1.OpsCredentialCaseRequest': OpsCredentialCaseRequest$json,
  '.skilient.work.v1.OpsCredentialCaseResponse': OpsCredentialCaseResponse$json,
  '.skilient.work.v1.OpsClaimCredentialRequest': OpsClaimCredentialRequest$json,
  '.skilient.work.v1.OpsClaimCredentialResponse':
      OpsClaimCredentialResponse$json,
  '.skilient.work.v1.OpsReviewCredentialRequest':
      OpsReviewCredentialRequest$json,
  '.skilient.work.v1.OpsReviewCredentialResponse':
      OpsReviewCredentialResponse$json,
  '.skilient.work.v1.OpsReviewFlagQueueRequest': OpsReviewFlagQueueRequest$json,
  '.skilient.work.v1.OpsReviewFlagQueueResponse':
      OpsReviewFlagQueueResponse$json,
  '.skilient.work.v1.OpsReviewFlagCaseRequest': OpsReviewFlagCaseRequest$json,
  '.skilient.work.v1.OpsReviewFlagCaseResponse': OpsReviewFlagCaseResponse$json,
  '.skilient.work.v1.OpsClaimReviewFlagRequest': OpsClaimReviewFlagRequest$json,
  '.skilient.work.v1.OpsClaimReviewFlagResponse':
      OpsClaimReviewFlagResponse$json,
  '.skilient.work.v1.OpsResolveReviewFlagRequest':
      OpsResolveReviewFlagRequest$json,
  '.skilient.work.v1.OpsResolveReviewFlagResponse':
      OpsResolveReviewFlagResponse$json,
  '.skilient.work.v1.VentureCardsRequest': VentureCardsRequest$json,
  '.skilient.work.v1.VentureCardsResponse': VentureCardsResponse$json,
  '.skilient.work.v1.VentureCardsResponse.Card': VentureCardsResponse_Card$json,
  '.skilient.work.v1.VentureCardsResponse.Role': VentureCardsResponse_Role$json,
  '.skilient.work.v1.VentureCardsResponse.Member':
      VentureCardsResponse_Member$json,
  '.skilient.work.v1.VentureTitlesRequest': VentureTitlesRequest$json,
  '.skilient.work.v1.VentureTitlesResponse': VentureTitlesResponse$json,
  '.skilient.work.v1.VentureTitlesResponse.Entry':
      VentureTitlesResponse_Entry$json,
  '.skilient.work.v1.CvFactsRequest': CvFactsRequest$json,
  '.skilient.work.v1.CvFactsResponse': CvFactsResponse$json,
  '.skilient.work.v1.NoticeFactsRequest': NoticeFactsRequest$json,
  '.skilient.work.v1.NoticeFactsResponse': NoticeFactsResponse$json,
  '.skilient.work.v1.NoticeFactsResponse.Venture':
      NoticeFactsResponse_Venture$json,
  '.skilient.work.v1.NoticeFactsResponse.Named': NoticeFactsResponse_Named$json,
  '.skilient.work.v1.NoticeFactsResponse.Credential':
      NoticeFactsResponse_Credential$json,
  '.skilient.work.v1.ReportTargetsRequest': ReportTargetsRequest$json,
  '.skilient.work.v1.ReportTargetsRequest.Target':
      ReportTargetsRequest_Target$json,
  '.skilient.work.v1.ReportTargetsResponse': ReportTargetsResponse$json,
  '.skilient.work.v1.ReportTargetsResponse.Fact':
      ReportTargetsResponse_Fact$json,
  '.skilient.work.v1.AppealSubjectsRequest': AppealSubjectsRequest$json,
  '.skilient.work.v1.AppealSubjectsRequest.Subject':
      AppealSubjectsRequest_Subject$json,
  '.skilient.work.v1.AppealSubjectsResponse': AppealSubjectsResponse$json,
  '.skilient.work.v1.AppealSubjectsResponse.Subject':
      AppealSubjectsResponse_Subject$json,
  '.skilient.work.v1.OpeningItemsRequest': OpeningItemsRequest$json,
  '.skilient.work.v1.OpeningItemsResponse': OpeningItemsResponse$json,
  '.skilient.work.v1.OpeningItemsResponse.Item': OpeningItemsResponse_Item$json,
  '.skilient.work.v1.CreateIdeaRequest': CreateIdeaRequest$json,
  '.skilient.work.v1.CreateIdeaResponse': CreateIdeaResponse$json,
  '.skilient.work.v1.UpdateIdeaStatusRequest': UpdateIdeaStatusRequest$json,
  '.skilient.work.v1.UpdateIdeaStatusResponse': UpdateIdeaStatusResponse$json,
  '.skilient.work.v1.ListIdeasRequest': ListIdeasRequest$json,
  '.skilient.work.v1.ListIdeasResponse': ListIdeasResponse$json,
  '.skilient.work.v1.IdeaSummary': IdeaSummary$json,
  '.skilient.work.v1.GetIdeaRequest': GetIdeaRequest$json,
  '.skilient.work.v1.GetIdeaResponse': GetIdeaResponse$json,
  '.skilient.work.v1.IdeaComment': IdeaComment$json,
  '.skilient.work.v1.IdeaTeam': IdeaTeam$json,
  '.skilient.work.v1.VoteIdeaRequest': VoteIdeaRequest$json,
  '.skilient.work.v1.VoteIdeaResponse': VoteIdeaResponse$json,
  '.skilient.work.v1.AddIdeaCommentRequest': AddIdeaCommentRequest$json,
  '.skilient.work.v1.AddIdeaCommentResponse': AddIdeaCommentResponse$json,
  '.skilient.work.v1.DeleteIdeaCommentRequest': DeleteIdeaCommentRequest$json,
  '.skilient.work.v1.DeleteIdeaCommentResponse': DeleteIdeaCommentResponse$json,
};

/// Descriptor for `WorkService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List workServiceDescriptor = $convert.base64Decode(
    'CgtXb3JrU2VydmljZRJgCg1DcmVhdGVWZW50dXJlEiYuc2tpbGllbnQud29yay52MS5DcmVhdG'
    'VWZW50dXJlUmVxdWVzdBonLnNraWxpZW50LndvcmsudjEuQ3JlYXRlVmVudHVyZVJlc3BvbnNl'
    'EmAKDVVwZGF0ZVZlbnR1cmUSJi5za2lsaWVudC53b3JrLnYxLlVwZGF0ZVZlbnR1cmVSZXF1ZX'
    'N0Gicuc2tpbGllbnQud29yay52MS5VcGRhdGVWZW50dXJlUmVzcG9uc2USbAoRVHJhbnNpdGlv'
    'blZlbnR1cmUSKi5za2lsaWVudC53b3JrLnYxLlRyYW5zaXRpb25WZW50dXJlUmVxdWVzdBorLn'
    'NraWxpZW50LndvcmsudjEuVHJhbnNpdGlvblZlbnR1cmVSZXNwb25zZRJXCgpHZXRWZW50dXJl'
    'EiMuc2tpbGllbnQud29yay52MS5HZXRWZW50dXJlUmVxdWVzdBokLnNraWxpZW50Lndvcmsudj'
    'EuR2V0VmVudHVyZVJlc3BvbnNlEmMKDkJyb3dzZVZlbnR1cmVzEicuc2tpbGllbnQud29yay52'
    'MS5Ccm93c2VWZW50dXJlc1JlcXVlc3QaKC5za2lsaWVudC53b3JrLnYxLkJyb3dzZVZlbnR1cm'
    'VzUmVzcG9uc2USYwoOU2VhcmNoVmVudHVyZXMSJy5za2lsaWVudC53b3JrLnYxLlNlYXJjaFZl'
    'bnR1cmVzUmVxdWVzdBooLnNraWxpZW50LndvcmsudjEuU2VhcmNoVmVudHVyZXNSZXNwb25zZR'
    'JmCg9Qcm9maWxlVmVudHVyZXMSKC5za2lsaWVudC53b3JrLnYxLlByb2ZpbGVWZW50dXJlc1Jl'
    'cXVlc3QaKS5za2lsaWVudC53b3JrLnYxLlByb2ZpbGVWZW50dXJlc1Jlc3BvbnNlEmMKDlZlbn'
    'R1cmVVcGRhdGVzEicuc2tpbGllbnQud29yay52MS5WZW50dXJlVXBkYXRlc1JlcXVlc3QaKC5z'
    'a2lsaWVudC53b3JrLnYxLlZlbnR1cmVVcGRhdGVzUmVzcG9uc2USewoWRm9sbG93ZWRWZW50dX'
    'JlVXBkYXRlcxIvLnNraWxpZW50LndvcmsudjEuRm9sbG93ZWRWZW50dXJlVXBkYXRlc1JlcXVl'
    'c3QaMC5za2lsaWVudC53b3JrLnYxLkZvbGxvd2VkVmVudHVyZVVwZGF0ZXNSZXNwb25zZRJdCg'
    'xEZWxpdmVyYWJsZXMSJS5za2lsaWVudC53b3JrLnYxLkRlbGl2ZXJhYmxlc1JlcXVlc3QaJi5z'
    'a2lsaWVudC53b3JrLnYxLkRlbGl2ZXJhYmxlc1Jlc3BvbnNlEl0KDE93bmVySW52aXRlcxIlLn'
    'NraWxpZW50LndvcmsudjEuT3duZXJJbnZpdGVzUmVxdWVzdBomLnNraWxpZW50LndvcmsudjEu'
    'T3duZXJJbnZpdGVzUmVzcG9uc2USVwoKTXlSZXF1ZXN0cxIjLnNraWxpZW50LndvcmsudjEuTX'
    'lSZXF1ZXN0c1JlcXVlc3QaJC5za2lsaWVudC53b3JrLnYxLk15UmVxdWVzdHNSZXNwb25zZRJj'
    'Cg5BcHBseVRvVmVudHVyZRInLnNraWxpZW50LndvcmsudjEuQXBwbHlUb1ZlbnR1cmVSZXF1ZX'
    'N0Giguc2tpbGllbnQud29yay52MS5BcHBseVRvVmVudHVyZVJlc3BvbnNlEmwKEURlY2lkZUFw'
    'cGxpY2F0aW9uEiouc2tpbGllbnQud29yay52MS5EZWNpZGVBcHBsaWNhdGlvblJlcXVlc3QaKy'
    '5za2lsaWVudC53b3JrLnYxLkRlY2lkZUFwcGxpY2F0aW9uUmVzcG9uc2UScgoTV2l0aGRyYXdB'
    'cHBsaWNhdGlvbhIsLnNraWxpZW50LndvcmsudjEuV2l0aGRyYXdBcHBsaWNhdGlvblJlcXVlc3'
    'QaLS5za2lsaWVudC53b3JrLnYxLldpdGhkcmF3QXBwbGljYXRpb25SZXNwb25zZRJ4ChVBZGRB'
    'cHBsaWNhdGlvbk1lc3NhZ2USLi5za2lsaWVudC53b3JrLnYxLkFkZEFwcGxpY2F0aW9uTWVzc2'
    'FnZVJlcXVlc3QaLy5za2lsaWVudC53b3JrLnYxLkFkZEFwcGxpY2F0aW9uTWVzc2FnZVJlc3Bv'
    'bnNlEmYKD0ludml0ZVRvVmVudHVyZRIoLnNraWxpZW50LndvcmsudjEuSW52aXRlVG9WZW50dX'
    'JlUmVxdWVzdBopLnNraWxpZW50LndvcmsudjEuSW52aXRlVG9WZW50dXJlUmVzcG9uc2USYAoN'
    'UmVzcG9uZEludml0ZRImLnNraWxpZW50LndvcmsudjEuUmVzcG9uZEludml0ZVJlcXVlc3QaJy'
    '5za2lsaWVudC53b3JrLnYxLlJlc3BvbmRJbnZpdGVSZXNwb25zZRJdCgxSZXZva2VJbnZpdGUS'
    'JS5za2lsaWVudC53b3JrLnYxLlJldm9rZUludml0ZVJlcXVlc3QaJi5za2lsaWVudC53b3JrLn'
    'YxLlJldm9rZUludml0ZVJlc3BvbnNlEmkKEE1hcmtSZXF1ZXN0c1NlZW4SKS5za2lsaWVudC53'
    'b3JrLnYxLk1hcmtSZXF1ZXN0c1NlZW5SZXF1ZXN0Giouc2tpbGllbnQud29yay52MS5NYXJrUm'
    'VxdWVzdHNTZWVuUmVzcG9uc2USXQoMTGVhdmVWZW50dXJlEiUuc2tpbGllbnQud29yay52MS5M'
    'ZWF2ZVZlbnR1cmVSZXF1ZXN0GiYuc2tpbGllbnQud29yay52MS5MZWF2ZVZlbnR1cmVSZXNwb2'
    '5zZRJyChNSZW1vdmVWZW50dXJlTWVtYmVyEiwuc2tpbGllbnQud29yay52MS5SZW1vdmVWZW50'
    'dXJlTWVtYmVyUmVxdWVzdBotLnNraWxpZW50LndvcmsudjEuUmVtb3ZlVmVudHVyZU1lbWJlcl'
    'Jlc3BvbnNlEmAKDVNldE1lbWJlclJvbGUSJi5za2lsaWVudC53b3JrLnYxLlNldE1lbWJlclJv'
    'bGVSZXF1ZXN0Gicuc2tpbGllbnQud29yay52MS5TZXRNZW1iZXJSb2xlUmVzcG9uc2USgQEKGF'
    'RyYW5zZmVyVmVudHVyZU93bmVyc2hpcBIxLnNraWxpZW50LndvcmsudjEuVHJhbnNmZXJWZW50'
    'dXJlT3duZXJzaGlwUmVxdWVzdBoyLnNraWxpZW50LndvcmsudjEuVHJhbnNmZXJWZW50dXJlT3'
    'duZXJzaGlwUmVzcG9uc2USZgoPU2F2ZVZlbnR1cmVSb2xlEiguc2tpbGllbnQud29yay52MS5T'
    'YXZlVmVudHVyZVJvbGVSZXF1ZXN0Gikuc2tpbGllbnQud29yay52MS5TYXZlVmVudHVyZVJvbG'
    'VSZXNwb25zZRJsChFEZWxldGVWZW50dXJlUm9sZRIqLnNraWxpZW50LndvcmsudjEuRGVsZXRl'
    'VmVudHVyZVJvbGVSZXF1ZXN0Gisuc2tpbGllbnQud29yay52MS5EZWxldGVWZW50dXJlUm9sZV'
    'Jlc3BvbnNlEnIKE1NldFZlbnR1cmVRdWVzdGlvbnMSLC5za2lsaWVudC53b3JrLnYxLlNldFZl'
    'bnR1cmVRdWVzdGlvbnNSZXF1ZXN0Gi0uc2tpbGllbnQud29yay52MS5TZXRWZW50dXJlUXVlc3'
    'Rpb25zUmVzcG9uc2USeAoVQWRkVmVudHVyZURlbGl2ZXJhYmxlEi4uc2tpbGllbnQud29yay52'
    'MS5BZGRWZW50dXJlRGVsaXZlcmFibGVSZXF1ZXN0Gi8uc2tpbGllbnQud29yay52MS5BZGRWZW'
    '50dXJlRGVsaXZlcmFibGVSZXNwb25zZRKBAQoYUmVtb3ZlVmVudHVyZURlbGl2ZXJhYmxlEjEu'
    'c2tpbGllbnQud29yay52MS5SZW1vdmVWZW50dXJlRGVsaXZlcmFibGVSZXF1ZXN0GjIuc2tpbG'
    'llbnQud29yay52MS5SZW1vdmVWZW50dXJlRGVsaXZlcmFibGVSZXNwb25zZRJgCg1Gb2xsb3dW'
    'ZW50dXJlEiYuc2tpbGllbnQud29yay52MS5Gb2xsb3dWZW50dXJlUmVxdWVzdBonLnNraWxpZW'
    '50LndvcmsudjEuRm9sbG93VmVudHVyZVJlc3BvbnNlEmwKEVBvc3RWZW50dXJlVXBkYXRlEiou'
    'c2tpbGllbnQud29yay52MS5Qb3N0VmVudHVyZVVwZGF0ZVJlcXVlc3QaKy5za2lsaWVudC53b3'
    'JrLnYxLlBvc3RWZW50dXJlVXBkYXRlUmVzcG9uc2UScgoTRGVsZXRlVmVudHVyZVVwZGF0ZRIs'
    'LnNraWxpZW50LndvcmsudjEuRGVsZXRlVmVudHVyZVVwZGF0ZVJlcXVlc3QaLS5za2lsaWVudC'
    '53b3JrLnYxLkRlbGV0ZVZlbnR1cmVVcGRhdGVSZXNwb25zZRJmCg9Mb2dDb250cmlidXRpb24S'
    'KC5za2lsaWVudC53b3JrLnYxLkxvZ0NvbnRyaWJ1dGlvblJlcXVlc3QaKS5za2lsaWVudC53b3'
    'JrLnYxLkxvZ0NvbnRyaWJ1dGlvblJlc3BvbnNlEnIKE0NvcnJlY3RDb250cmlidXRpb24SLC5z'
    'a2lsaWVudC53b3JrLnYxLkNvcnJlY3RDb250cmlidXRpb25SZXF1ZXN0Gi0uc2tpbGllbnQud2'
    '9yay52MS5Db3JyZWN0Q29udHJpYnV0aW9uUmVzcG9uc2UScgoTQ29uZmlybUNvbnRyaWJ1dGlv'
    'bhIsLnNraWxpZW50LndvcmsudjEuQ29uZmlybUNvbnRyaWJ1dGlvblJlcXVlc3QaLS5za2lsaW'
    'VudC53b3JrLnYxLkNvbmZpcm1Db250cmlidXRpb25SZXNwb25zZRJgCg1Db250cmlidXRpb25z'
    'EiYuc2tpbGllbnQud29yay52MS5Db250cmlidXRpb25zUmVxdWVzdBonLnNraWxpZW50Lndvcm'
    'sudjEuQ29udHJpYnV0aW9uc1Jlc3BvbnNlEnUKFFZlcmlmaWVkQ29udHJpYnV0b3JzEi0uc2tp'
    'bGllbnQud29yay52MS5WZXJpZmllZENvbnRyaWJ1dG9yc1JlcXVlc3QaLi5za2lsaWVudC53b3'
    'JrLnYxLlZlcmlmaWVkQ29udHJpYnV0b3JzUmVzcG9uc2UScgoTQ29udHJpYnV0aW9uU3VtbWFy'
    'eRIsLnNraWxpZW50LndvcmsudjEuQ29udHJpYnV0aW9uU3VtbWFyeVJlcXVlc3QaLS5za2lsaW'
    'VudC53b3JrLnYxLkNvbnRyaWJ1dGlvblN1bW1hcnlSZXNwb25zZRJgCg1Db25uZWN0R2l0aHVi'
    'EiYuc2tpbGllbnQud29yay52MS5Db25uZWN0R2l0aHViUmVxdWVzdBonLnNraWxpZW50Lndvcm'
    'sudjEuQ29ubmVjdEdpdGh1YlJlc3BvbnNlEmkKEERpc2Nvbm5lY3RHaXRodWISKS5za2lsaWVu'
    'dC53b3JrLnYxLkRpc2Nvbm5lY3RHaXRodWJSZXF1ZXN0Giouc2tpbGllbnQud29yay52MS5EaX'
    'Njb25uZWN0R2l0aHViUmVzcG9uc2UScgoTUmVxdWVzdEdpdGh1YlJlc3luYxIsLnNraWxpZW50'
    'LndvcmsudjEuUmVxdWVzdEdpdGh1YlJlc3luY1JlcXVlc3QaLS5za2lsaWVudC53b3JrLnYxLl'
    'JlcXVlc3RHaXRodWJSZXN5bmNSZXNwb25zZRJmCg9TZXRSZXBvRXhjbHVkZWQSKC5za2lsaWVu'
    'dC53b3JrLnYxLlNldFJlcG9FeGNsdWRlZFJlcXVlc3QaKS5za2lsaWVudC53b3JrLnYxLlNldF'
    'JlcG9FeGNsdWRlZFJlc3BvbnNlEmMKDkdpdGh1Yk92ZXJ2aWV3Eicuc2tpbGllbnQud29yay52'
    'MS5HaXRodWJPdmVydmlld1JlcXVlc3QaKC5za2lsaWVudC53b3JrLnYxLkdpdGh1Yk92ZXJ2aW'
    'V3UmVzcG9uc2USVwoKT3duZXJSZXBvcxIjLnNraWxpZW50LndvcmsudjEuT3duZXJSZXBvc1Jl'
    'cXVlc3QaJC5za2lsaWVudC53b3JrLnYxLk93bmVyUmVwb3NSZXNwb25zZRJmCg9MaW5rVmVudH'
    'VyZVJlcG8SKC5za2lsaWVudC53b3JrLnYxLkxpbmtWZW50dXJlUmVwb1JlcXVlc3QaKS5za2ls'
    'aWVudC53b3JrLnYxLkxpbmtWZW50dXJlUmVwb1Jlc3BvbnNlEnIKE1JlY29yZEdpdGh1YldlYm'
    'hvb2sSLC5za2lsaWVudC53b3JrLnYxLlJlY29yZEdpdGh1YldlYmhvb2tSZXF1ZXN0Gi0uc2tp'
    'bGllbnQud29yay52MS5SZWNvcmRHaXRodWJXZWJob29rUmVzcG9uc2USUQoITXlTa2lsbHMSIS'
    '5za2lsaWVudC53b3JrLnYxLk15U2tpbGxzUmVxdWVzdBoiLnNraWxpZW50LndvcmsudjEuTXlT'
    'a2lsbHNSZXNwb25zZRJgCg1Ta2lsbEV2aWRlbmNlEiYuc2tpbGllbnQud29yay52MS5Ta2lsbE'
    'V2aWRlbmNlUmVxdWVzdBonLnNraWxpZW50LndvcmsudjEuU2tpbGxFdmlkZW5jZVJlc3BvbnNl'
    'EmMKDlNraWxsQ2F0YWxvZ3VlEicuc2tpbGllbnQud29yay52MS5Ta2lsbENhdGFsb2d1ZVJlcX'
    'Vlc3QaKC5za2lsaWVudC53b3JrLnYxLlNraWxsQ2F0YWxvZ3VlUmVzcG9uc2USUQoIU2tpbGxz'
    'T2YSIS5za2lsaWVudC53b3JrLnYxLlNraWxsc09mUmVxdWVzdBoiLnNraWxpZW50Lndvcmsudj'
    'EuU2tpbGxzT2ZSZXNwb25zZRJOCgdFbmRvcnNlEiAuc2tpbGllbnQud29yay52MS5FbmRvcnNl'
    'UmVxdWVzdBohLnNraWxpZW50LndvcmsudjEuRW5kb3JzZVJlc3BvbnNlEmYKD0hpZGVFbmRvcn'
    'NlbWVudBIoLnNraWxpZW50LndvcmsudjEuSGlkZUVuZG9yc2VtZW50UmVxdWVzdBopLnNraWxp'
    'ZW50LndvcmsudjEuSGlkZUVuZG9yc2VtZW50UmVzcG9uc2USYwoORW5kb3JzZU9wdGlvbnMSJy'
    '5za2lsaWVudC53b3JrLnYxLkVuZG9yc2VPcHRpb25zUmVxdWVzdBooLnNraWxpZW50Lndvcmsu'
    'djEuRW5kb3JzZU9wdGlvbnNSZXNwb25zZRJmCg9FbmRvcnNlbWVudHNGb3ISKC5za2lsaWVudC'
    '53b3JrLnYxLkVuZG9yc2VtZW50c0ZvclJlcXVlc3QaKS5za2lsaWVudC53b3JrLnYxLkVuZG9y'
    'c2VtZW50c0ZvclJlc3BvbnNlEmkKEFN1Ym1pdENyZWRlbnRpYWwSKS5za2lsaWVudC53b3JrLn'
    'YxLlN1Ym1pdENyZWRlbnRpYWxSZXF1ZXN0Giouc2tpbGllbnQud29yay52MS5TdWJtaXRDcmVk'
    'ZW50aWFsUmVzcG9uc2USaQoQRGVsZXRlQ3JlZGVudGlhbBIpLnNraWxpZW50LndvcmsudjEuRG'
    'VsZXRlQ3JlZGVudGlhbFJlcXVlc3QaKi5za2lsaWVudC53b3JrLnYxLkRlbGV0ZUNyZWRlbnRp'
    'YWxSZXNwb25zZRJgCg1NeUNyZWRlbnRpYWxzEiYuc2tpbGllbnQud29yay52MS5NeUNyZWRlbn'
    'RpYWxzUmVxdWVzdBonLnNraWxpZW50LndvcmsudjEuTXlDcmVkZW50aWFsc1Jlc3BvbnNlEmMK'
    'DkNyZWRlbnRpYWxzRm9yEicuc2tpbGllbnQud29yay52MS5DcmVkZW50aWFsc0ZvclJlcXVlc3'
    'QaKC5za2lsaWVudC53b3JrLnYxLkNyZWRlbnRpYWxzRm9yUmVzcG9uc2USYAoNR2l0aHViTG9n'
    'aW5PZhImLnNraWxpZW50LndvcmsudjEuR2l0aHViTG9naW5PZlJlcXVlc3QaJy5za2lsaWVudC'
    '53b3JrLnYxLkdpdGh1YkxvZ2luT2ZSZXNwb25zZRJgCg1DbGFpbWVkU2tpbGxzEiYuc2tpbGll'
    'bnQud29yay52MS5DbGFpbWVkU2tpbGxzUmVxdWVzdBonLnNraWxpZW50LndvcmsudjEuQ2xhaW'
    '1lZFNraWxsc1Jlc3BvbnNlEmkKEFNldENsYWltZWRTa2lsbHMSKS5za2lsaWVudC53b3JrLnYx'
    'LlNldENsYWltZWRTa2lsbHNSZXF1ZXN0Giouc2tpbGllbnQud29yay52MS5TZXRDbGFpbWVkU2'
    'tpbGxzUmVzcG9uc2USZgoPTXlDb250cmlidXRpb25zEiguc2tpbGllbnQud29yay52MS5NeUNv'
    'bnRyaWJ1dGlvbnNSZXF1ZXN0Gikuc2tpbGllbnQud29yay52MS5NeUNvbnRyaWJ1dGlvbnNSZX'
    'Nwb25zZRJsChFFbmRvcnNlbWVudHNHaXZlbhIqLnNraWxpZW50LndvcmsudjEuRW5kb3JzZW1l'
    'bnRzR2l2ZW5SZXF1ZXN0Gisuc2tpbGllbnQud29yay52MS5FbmRvcnNlbWVudHNHaXZlblJlc3'
    'BvbnNlElQKCU9wc1NraWxscxIiLnNraWxpZW50LndvcmsudjEuT3BzU2tpbGxzUmVxdWVzdBoj'
    'LnNraWxpZW50LndvcmsudjEuT3BzU2tpbGxzUmVzcG9uc2USXQoMT3BzRWRpdFNraWxsEiUuc2'
    'tpbGllbnQud29yay52MS5PcHNFZGl0U2tpbGxSZXF1ZXN0GiYuc2tpbGllbnQud29yay52MS5P'
    'cHNFZGl0U2tpbGxSZXNwb25zZRJvChJPcHNSZWNvbXB1dGVTa2lsbHMSKy5za2lsaWVudC53b3'
    'JrLnYxLk9wc1JlY29tcHV0ZVNraWxsc1JlcXVlc3QaLC5za2lsaWVudC53b3JrLnYxLk9wc1Jl'
    'Y29tcHV0ZVNraWxsc1Jlc3BvbnNlEmYKD09wc0dpdGh1YlJlc3luYxIoLnNraWxpZW50Lndvcm'
    'sudjEuT3BzR2l0aHViUmVzeW5jUmVxdWVzdBopLnNraWxpZW50LndvcmsudjEuT3BzR2l0aHVi'
    'UmVzeW5jUmVzcG9uc2USbwoST3BzQ3JlZGVudGlhbFF1ZXVlEisuc2tpbGllbnQud29yay52MS'
    '5PcHNDcmVkZW50aWFsUXVldWVSZXF1ZXN0Giwuc2tpbGllbnQud29yay52MS5PcHNDcmVkZW50'
    'aWFsUXVldWVSZXNwb25zZRJsChFPcHNDcmVkZW50aWFsQ2FzZRIqLnNraWxpZW50Lndvcmsudj'
    'EuT3BzQ3JlZGVudGlhbENhc2VSZXF1ZXN0Gisuc2tpbGllbnQud29yay52MS5PcHNDcmVkZW50'
    'aWFsQ2FzZVJlc3BvbnNlEm8KEk9wc0NsYWltQ3JlZGVudGlhbBIrLnNraWxpZW50Lndvcmsudj'
    'EuT3BzQ2xhaW1DcmVkZW50aWFsUmVxdWVzdBosLnNraWxpZW50LndvcmsudjEuT3BzQ2xhaW1D'
    'cmVkZW50aWFsUmVzcG9uc2UScgoTT3BzUmV2aWV3Q3JlZGVudGlhbBIsLnNraWxpZW50Lndvcm'
    'sudjEuT3BzUmV2aWV3Q3JlZGVudGlhbFJlcXVlc3QaLS5za2lsaWVudC53b3JrLnYxLk9wc1Jl'
    'dmlld0NyZWRlbnRpYWxSZXNwb25zZRJvChJPcHNSZXZpZXdGbGFnUXVldWUSKy5za2lsaWVudC'
    '53b3JrLnYxLk9wc1Jldmlld0ZsYWdRdWV1ZVJlcXVlc3QaLC5za2lsaWVudC53b3JrLnYxLk9w'
    'c1Jldmlld0ZsYWdRdWV1ZVJlc3BvbnNlEmwKEU9wc1Jldmlld0ZsYWdDYXNlEiouc2tpbGllbn'
    'Qud29yay52MS5PcHNSZXZpZXdGbGFnQ2FzZVJlcXVlc3QaKy5za2lsaWVudC53b3JrLnYxLk9w'
    'c1Jldmlld0ZsYWdDYXNlUmVzcG9uc2USbwoST3BzQ2xhaW1SZXZpZXdGbGFnEisuc2tpbGllbn'
    'Qud29yay52MS5PcHNDbGFpbVJldmlld0ZsYWdSZXF1ZXN0Giwuc2tpbGllbnQud29yay52MS5P'
    'cHNDbGFpbVJldmlld0ZsYWdSZXNwb25zZRJ1ChRPcHNSZXNvbHZlUmV2aWV3RmxhZxItLnNraW'
    'xpZW50LndvcmsudjEuT3BzUmVzb2x2ZVJldmlld0ZsYWdSZXF1ZXN0Gi4uc2tpbGllbnQud29y'
    'ay52MS5PcHNSZXNvbHZlUmV2aWV3RmxhZ1Jlc3BvbnNlEl0KDFZlbnR1cmVDYXJkcxIlLnNraW'
    'xpZW50LndvcmsudjEuVmVudHVyZUNhcmRzUmVxdWVzdBomLnNraWxpZW50LndvcmsudjEuVmVu'
    'dHVyZUNhcmRzUmVzcG9uc2USYAoNVmVudHVyZVRpdGxlcxImLnNraWxpZW50LndvcmsudjEuVm'
    'VudHVyZVRpdGxlc1JlcXVlc3QaJy5za2lsaWVudC53b3JrLnYxLlZlbnR1cmVUaXRsZXNSZXNw'
    'b25zZRJTCgdDdkZhY3RzEiAuc2tpbGllbnQud29yay52MS5DdkZhY3RzUmVxdWVzdBohLnNraW'
    'xpZW50LndvcmsudjEuQ3ZGYWN0c1Jlc3BvbnNlIgOQAgESXwoLTm90aWNlRmFjdHMSJC5za2ls'
    'aWVudC53b3JrLnYxLk5vdGljZUZhY3RzUmVxdWVzdBolLnNraWxpZW50LndvcmsudjEuTm90aW'
    'NlRmFjdHNSZXNwb25zZSIDkAIBEmAKDVJlcG9ydFRhcmdldHMSJi5za2lsaWVudC53b3JrLnYx'
    'LlJlcG9ydFRhcmdldHNSZXF1ZXN0Gicuc2tpbGllbnQud29yay52MS5SZXBvcnRUYXJnZXRzUm'
    'VzcG9uc2USaAoOQXBwZWFsU3ViamVjdHMSJy5za2lsaWVudC53b3JrLnYxLkFwcGVhbFN1Ympl'
    'Y3RzUmVxdWVzdBooLnNraWxpZW50LndvcmsudjEuQXBwZWFsU3ViamVjdHNSZXNwb25zZSIDkA'
    'IBEl0KDE9wZW5pbmdJdGVtcxIlLnNraWxpZW50LndvcmsudjEuT3BlbmluZ0l0ZW1zUmVxdWVz'
    'dBomLnNraWxpZW50LndvcmsudjEuT3BlbmluZ0l0ZW1zUmVzcG9uc2USVwoKQ3JlYXRlSWRlYR'
    'IjLnNraWxpZW50LndvcmsudjEuQ3JlYXRlSWRlYVJlcXVlc3QaJC5za2lsaWVudC53b3JrLnYx'
    'LkNyZWF0ZUlkZWFSZXNwb25zZRJpChBVcGRhdGVJZGVhU3RhdHVzEikuc2tpbGllbnQud29yay'
    '52MS5VcGRhdGVJZGVhU3RhdHVzUmVxdWVzdBoqLnNraWxpZW50LndvcmsudjEuVXBkYXRlSWRl'
    'YVN0YXR1c1Jlc3BvbnNlElkKCUxpc3RJZGVhcxIiLnNraWxpZW50LndvcmsudjEuTGlzdElkZW'
    'FzUmVxdWVzdBojLnNraWxpZW50LndvcmsudjEuTGlzdElkZWFzUmVzcG9uc2UiA5ACARJTCgdH'
    'ZXRJZGVhEiAuc2tpbGllbnQud29yay52MS5HZXRJZGVhUmVxdWVzdBohLnNraWxpZW50Lndvcm'
    'sudjEuR2V0SWRlYVJlc3BvbnNlIgOQAgESUQoIVm90ZUlkZWESIS5za2lsaWVudC53b3JrLnYx'
    'LlZvdGVJZGVhUmVxdWVzdBoiLnNraWxpZW50LndvcmsudjEuVm90ZUlkZWFSZXNwb25zZRJjCg'
    '5BZGRJZGVhQ29tbWVudBInLnNraWxpZW50LndvcmsudjEuQWRkSWRlYUNvbW1lbnRSZXF1ZXN0'
    'Giguc2tpbGllbnQud29yay52MS5BZGRJZGVhQ29tbWVudFJlc3BvbnNlEmwKEURlbGV0ZUlkZW'
    'FDb21tZW50Eiouc2tpbGllbnQud29yay52MS5EZWxldGVJZGVhQ29tbWVudFJlcXVlc3QaKy5z'
    'a2lsaWVudC53b3JrLnYxLkRlbGV0ZUlkZWFDb21tZW50UmVzcG9uc2U=');
