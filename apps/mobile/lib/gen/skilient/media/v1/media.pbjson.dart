// This is a generated file - do not edit.
//
// Generated from skilient/media/v1/media.proto.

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

@$core.Deprecated('Use createUploadRequestDescriptor instead')
const CreateUploadRequest$json = {
  '1': 'CreateUploadRequest',
  '2': [
    {'1': 'bucket', '3': 1, '4': 1, '5': 9, '10': 'bucket'},
    {'1': 'mime', '3': 2, '4': 1, '5': 9, '10': 'mime'},
    {'1': 'bytes', '3': 3, '4': 1, '5': 3, '10': 'bytes'},
    {'1': 'folder', '3': 4, '4': 1, '5': 9, '10': 'folder'},
  ],
};

/// Descriptor for `CreateUploadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createUploadRequestDescriptor = $convert.base64Decode(
    'ChNDcmVhdGVVcGxvYWRSZXF1ZXN0EhYKBmJ1Y2tldBgBIAEoCVIGYnVja2V0EhIKBG1pbWUYAi'
    'ABKAlSBG1pbWUSFAoFYnl0ZXMYAyABKANSBWJ5dGVzEhYKBmZvbGRlchgEIAEoCVIGZm9sZGVy');

@$core.Deprecated('Use createUploadResponseDescriptor instead')
const CreateUploadResponse$json = {
  '1': 'CreateUploadResponse',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'url', '3': 2, '4': 1, '5': 9, '10': 'url'},
    {
      '1': 'headers',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.skilient.media.v1.CreateUploadResponse.HeadersEntry',
      '10': 'headers'
    },
    {'1': 'expires_at', '3': 4, '4': 1, '5': 9, '10': 'expiresAt'},
  ],
  '3': [CreateUploadResponse_HeadersEntry$json],
};

@$core.Deprecated('Use createUploadResponseDescriptor instead')
const CreateUploadResponse_HeadersEntry$json = {
  '1': 'HeadersEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `CreateUploadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createUploadResponseDescriptor = $convert.base64Decode(
    'ChRDcmVhdGVVcGxvYWRSZXNwb25zZRISCgRwYXRoGAEgASgJUgRwYXRoEhAKA3VybBgCIAEoCV'
    'IDdXJsEk4KB2hlYWRlcnMYAyADKAsyNC5za2lsaWVudC5tZWRpYS52MS5DcmVhdGVVcGxvYWRS'
    'ZXNwb25zZS5IZWFkZXJzRW50cnlSB2hlYWRlcnMSHQoKZXhwaXJlc19hdBgEIAEoCVIJZXhwaX'
    'Jlc0F0GjoKDEhlYWRlcnNFbnRyeRIQCgNrZXkYASABKAlSA2tleRIUCgV2YWx1ZRgCIAEoCVIF'
    'dmFsdWU6AjgB');

@$core.Deprecated('Use putFileRequestDescriptor instead')
const PutFileRequest$json = {
  '1': 'PutFileRequest',
  '2': [
    {'1': 'bucket', '3': 1, '4': 1, '5': 9, '10': 'bucket'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'owner_id', '3': 3, '4': 1, '5': 9, '10': 'ownerId'},
    {'1': 'mime', '3': 4, '4': 1, '5': 9, '10': 'mime'},
    {'1': 'data', '3': 5, '4': 1, '5': 12, '10': 'data'},
  ],
};

/// Descriptor for `PutFileRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List putFileRequestDescriptor = $convert.base64Decode(
    'Cg5QdXRGaWxlUmVxdWVzdBIWCgZidWNrZXQYASABKAlSBmJ1Y2tldBISCgRwYXRoGAIgASgJUg'
    'RwYXRoEhkKCG93bmVyX2lkGAMgASgJUgdvd25lcklkEhIKBG1pbWUYBCABKAlSBG1pbWUSEgoE'
    'ZGF0YRgFIAEoDFIEZGF0YQ==');

@$core.Deprecated('Use putFileResponseDescriptor instead')
const PutFileResponse$json = {
  '1': 'PutFileResponse',
};

/// Descriptor for `PutFileResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List putFileResponseDescriptor =
    $convert.base64Decode('Cg9QdXRGaWxlUmVzcG9uc2U=');

@$core.Deprecated('Use checkFilesRequestDescriptor instead')
const CheckFilesRequest$json = {
  '1': 'CheckFilesRequest',
  '2': [
    {'1': 'bucket', '3': 1, '4': 1, '5': 9, '10': 'bucket'},
    {'1': 'paths', '3': 2, '4': 3, '5': 9, '10': 'paths'},
  ],
};

/// Descriptor for `CheckFilesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkFilesRequestDescriptor = $convert.base64Decode(
    'ChFDaGVja0ZpbGVzUmVxdWVzdBIWCgZidWNrZXQYASABKAlSBmJ1Y2tldBIUCgVwYXRocxgCIA'
    'MoCVIFcGF0aHM=');

@$core.Deprecated('Use checkFilesResponseDescriptor instead')
const CheckFilesResponse$json = {
  '1': 'CheckFilesResponse',
  '2': [
    {
      '1': 'files',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.media.v1.CheckFilesResponse.File',
      '10': 'files'
    },
  ],
  '3': [CheckFilesResponse_File$json],
};

@$core.Deprecated('Use checkFilesResponseDescriptor instead')
const CheckFilesResponse_File$json = {
  '1': 'File',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'stored', '3': 2, '4': 1, '5': 8, '10': 'stored'},
    {'1': 'owner_id', '3': 3, '4': 1, '5': 9, '10': 'ownerId'},
    {'1': 'mime', '3': 4, '4': 1, '5': 9, '10': 'mime'},
    {'1': 'bytes', '3': 5, '4': 1, '5': 3, '10': 'bytes'},
  ],
};

/// Descriptor for `CheckFilesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkFilesResponseDescriptor = $convert.base64Decode(
    'ChJDaGVja0ZpbGVzUmVzcG9uc2USQAoFZmlsZXMYASADKAsyKi5za2lsaWVudC5tZWRpYS52MS'
    '5DaGVja0ZpbGVzUmVzcG9uc2UuRmlsZVIFZmlsZXMadwoERmlsZRISCgRwYXRoGAEgASgJUgRw'
    'YXRoEhYKBnN0b3JlZBgCIAEoCFIGc3RvcmVkEhkKCG93bmVyX2lkGAMgASgJUgdvd25lcklkEh'
    'IKBG1pbWUYBCABKAlSBG1pbWUSFAoFYnl0ZXMYBSABKANSBWJ5dGVz');

@$core.Deprecated('Use downloadLinksRequestDescriptor instead')
const DownloadLinksRequest$json = {
  '1': 'DownloadLinksRequest',
  '2': [
    {'1': 'bucket', '3': 1, '4': 1, '5': 9, '10': 'bucket'},
    {'1': 'paths', '3': 2, '4': 3, '5': 9, '10': 'paths'},
    {'1': 'ttl_seconds', '3': 3, '4': 1, '5': 5, '10': 'ttlSeconds'},
  ],
};

/// Descriptor for `DownloadLinksRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List downloadLinksRequestDescriptor = $convert.base64Decode(
    'ChREb3dubG9hZExpbmtzUmVxdWVzdBIWCgZidWNrZXQYASABKAlSBmJ1Y2tldBIUCgVwYXRocx'
    'gCIAMoCVIFcGF0aHMSHwoLdHRsX3NlY29uZHMYAyABKAVSCnR0bFNlY29uZHM=');

@$core.Deprecated('Use downloadLinksResponseDescriptor instead')
const DownloadLinksResponse$json = {
  '1': 'DownloadLinksResponse',
  '2': [
    {
      '1': 'links',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.media.v1.DownloadLinksResponse.Link',
      '10': 'links'
    },
  ],
  '3': [DownloadLinksResponse_Link$json],
};

@$core.Deprecated('Use downloadLinksResponseDescriptor instead')
const DownloadLinksResponse_Link$json = {
  '1': 'Link',
  '2': [
    {'1': 'path', '3': 1, '4': 1, '5': 9, '10': 'path'},
    {'1': 'url', '3': 2, '4': 1, '5': 9, '10': 'url'},
  ],
};

/// Descriptor for `DownloadLinksResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List downloadLinksResponseDescriptor = $convert.base64Decode(
    'ChVEb3dubG9hZExpbmtzUmVzcG9uc2USQwoFbGlua3MYASADKAsyLS5za2lsaWVudC5tZWRpYS'
    '52MS5Eb3dubG9hZExpbmtzUmVzcG9uc2UuTGlua1IFbGlua3MaLAoETGluaxISCgRwYXRoGAEg'
    'ASgJUgRwYXRoEhAKA3VybBgCIAEoCVIDdXJs');

@$core.Deprecated('Use storageUsageRequestDescriptor instead')
const StorageUsageRequest$json = {
  '1': 'StorageUsageRequest',
};

/// Descriptor for `StorageUsageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List storageUsageRequestDescriptor =
    $convert.base64Decode('ChNTdG9yYWdlVXNhZ2VSZXF1ZXN0');

@$core.Deprecated('Use storageUsageResponseDescriptor instead')
const StorageUsageResponse$json = {
  '1': 'StorageUsageResponse',
  '2': [
    {
      '1': 'buckets',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.media.v1.StorageUsageResponse.Bucket',
      '10': 'buckets'
    },
    {'1': 'quota_bytes', '3': 2, '4': 1, '5': 3, '10': 'quotaBytes'},
  ],
  '3': [StorageUsageResponse_Bucket$json],
};

@$core.Deprecated('Use storageUsageResponseDescriptor instead')
const StorageUsageResponse_Bucket$json = {
  '1': 'Bucket',
  '2': [
    {'1': 'bucket', '3': 1, '4': 1, '5': 9, '10': 'bucket'},
    {'1': 'objects', '3': 2, '4': 1, '5': 3, '10': 'objects'},
    {'1': 'bytes', '3': 3, '4': 1, '5': 3, '10': 'bytes'},
  ],
};

/// Descriptor for `StorageUsageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List storageUsageResponseDescriptor = $convert.base64Decode(
    'ChRTdG9yYWdlVXNhZ2VSZXNwb25zZRJICgdidWNrZXRzGAEgAygLMi4uc2tpbGllbnQubWVkaW'
    'EudjEuU3RvcmFnZVVzYWdlUmVzcG9uc2UuQnVja2V0UgdidWNrZXRzEh8KC3F1b3RhX2J5dGVz'
    'GAIgASgDUgpxdW90YUJ5dGVzGlAKBkJ1Y2tldBIWCgZidWNrZXQYASABKAlSBmJ1Y2tldBIYCg'
    'dvYmplY3RzGAIgASgDUgdvYmplY3RzEhQKBWJ5dGVzGAMgASgDUgVieXRlcw==');

const $core.Map<$core.String, $core.dynamic> MediaServiceBase$json = {
  '1': 'MediaService',
  '2': [
    {
      '1': 'CreateUpload',
      '2': '.skilient.media.v1.CreateUploadRequest',
      '3': '.skilient.media.v1.CreateUploadResponse'
    },
    {
      '1': 'PutFile',
      '2': '.skilient.media.v1.PutFileRequest',
      '3': '.skilient.media.v1.PutFileResponse'
    },
    {
      '1': 'CheckFiles',
      '2': '.skilient.media.v1.CheckFilesRequest',
      '3': '.skilient.media.v1.CheckFilesResponse'
    },
    {
      '1': 'DownloadLinks',
      '2': '.skilient.media.v1.DownloadLinksRequest',
      '3': '.skilient.media.v1.DownloadLinksResponse',
      '4': {'34': 1},
    },
    {
      '1': 'StorageUsage',
      '2': '.skilient.media.v1.StorageUsageRequest',
      '3': '.skilient.media.v1.StorageUsageResponse',
      '4': {'34': 1},
    },
  ],
};

@$core.Deprecated('Use mediaServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    MediaServiceBase$messageJson = {
  '.skilient.media.v1.CreateUploadRequest': CreateUploadRequest$json,
  '.skilient.media.v1.CreateUploadResponse': CreateUploadResponse$json,
  '.skilient.media.v1.CreateUploadResponse.HeadersEntry':
      CreateUploadResponse_HeadersEntry$json,
  '.skilient.media.v1.PutFileRequest': PutFileRequest$json,
  '.skilient.media.v1.PutFileResponse': PutFileResponse$json,
  '.skilient.media.v1.CheckFilesRequest': CheckFilesRequest$json,
  '.skilient.media.v1.CheckFilesResponse': CheckFilesResponse$json,
  '.skilient.media.v1.CheckFilesResponse.File': CheckFilesResponse_File$json,
  '.skilient.media.v1.DownloadLinksRequest': DownloadLinksRequest$json,
  '.skilient.media.v1.DownloadLinksResponse': DownloadLinksResponse$json,
  '.skilient.media.v1.DownloadLinksResponse.Link':
      DownloadLinksResponse_Link$json,
  '.skilient.media.v1.StorageUsageRequest': StorageUsageRequest$json,
  '.skilient.media.v1.StorageUsageResponse': StorageUsageResponse$json,
  '.skilient.media.v1.StorageUsageResponse.Bucket':
      StorageUsageResponse_Bucket$json,
};

/// Descriptor for `MediaService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List mediaServiceDescriptor = $convert.base64Decode(
    'CgxNZWRpYVNlcnZpY2USXwoMQ3JlYXRlVXBsb2FkEiYuc2tpbGllbnQubWVkaWEudjEuQ3JlYX'
    'RlVXBsb2FkUmVxdWVzdBonLnNraWxpZW50Lm1lZGlhLnYxLkNyZWF0ZVVwbG9hZFJlc3BvbnNl'
    'ElAKB1B1dEZpbGUSIS5za2lsaWVudC5tZWRpYS52MS5QdXRGaWxlUmVxdWVzdBoiLnNraWxpZW'
    '50Lm1lZGlhLnYxLlB1dEZpbGVSZXNwb25zZRJZCgpDaGVja0ZpbGVzEiQuc2tpbGllbnQubWVk'
    'aWEudjEuQ2hlY2tGaWxlc1JlcXVlc3QaJS5za2lsaWVudC5tZWRpYS52MS5DaGVja0ZpbGVzUm'
    'VzcG9uc2USZwoNRG93bmxvYWRMaW5rcxInLnNraWxpZW50Lm1lZGlhLnYxLkRvd25sb2FkTGlu'
    'a3NSZXF1ZXN0Giguc2tpbGllbnQubWVkaWEudjEuRG93bmxvYWRMaW5rc1Jlc3BvbnNlIgOQAg'
    'ESZAoMU3RvcmFnZVVzYWdlEiYuc2tpbGllbnQubWVkaWEudjEuU3RvcmFnZVVzYWdlUmVxdWVz'
    'dBonLnNraWxpZW50Lm1lZGlhLnYxLlN0b3JhZ2VVc2FnZVJlc3BvbnNlIgOQAgE=');
