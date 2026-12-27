// This is a generated file - do not edit.
//
// Generated from skilient/credentials/v1/credentials.proto.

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

@$core.Deprecated('Use myCvRequestDescriptor instead')
const MyCvRequest$json = {
  '1': 'MyCvRequest',
};

/// Descriptor for `MyCvRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myCvRequestDescriptor =
    $convert.base64Decode('CgtNeUN2UmVxdWVzdA==');

@$core.Deprecated('Use myCvResponseDescriptor instead')
const MyCvResponse$json = {
  '1': 'MyCvResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `MyCvResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myCvResponseDescriptor =
    $convert.base64Decode('CgxNeUN2UmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use cvExportRightsRequestDescriptor instead')
const CvExportRightsRequest$json = {
  '1': 'CvExportRightsRequest',
};

/// Descriptor for `CvExportRightsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cvExportRightsRequestDescriptor =
    $convert.base64Decode('ChVDdkV4cG9ydFJpZ2h0c1JlcXVlc3Q=');

@$core.Deprecated('Use cvExportRightsResponseDescriptor instead')
const CvExportRightsResponse$json = {
  '1': 'CvExportRightsResponse',
  '2': [
    {'1': 'pdf_export', '3': 1, '4': 1, '5': 8, '10': 'pdfExport'},
    {'1': 'templates', '3': 2, '4': 1, '5': 8, '10': 'templates'},
    {'1': 'refresh_on_demand', '3': 3, '4': 1, '5': 8, '10': 'refreshOnDemand'},
  ],
};

/// Descriptor for `CvExportRightsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cvExportRightsResponseDescriptor = $convert.base64Decode(
    'ChZDdkV4cG9ydFJpZ2h0c1Jlc3BvbnNlEh0KCnBkZl9leHBvcnQYASABKAhSCXBkZkV4cG9ydB'
    'IcCgl0ZW1wbGF0ZXMYAiABKAhSCXRlbXBsYXRlcxIqChFyZWZyZXNoX29uX2RlbWFuZBgDIAEo'
    'CFIPcmVmcmVzaE9uRGVtYW5k');

@$core.Deprecated('Use saveCvSettingsRequestDescriptor instead')
const SaveCvSettingsRequest$json = {
  '1': 'SaveCvSettingsRequest',
  '2': [
    {'1': 'sections', '3': 1, '4': 3, '5': 9, '10': 'sections'},
    {
      '1': 'show_percentile',
      '3': 2,
      '4': 1,
      '5': 8,
      '9': 0,
      '10': 'showPercentile',
      '17': true
    },
    {'1': 'show_email', '3': 3, '4': 1, '5': 8, '10': 'showEmail'},
    {'1': 'visibility', '3': 4, '4': 1, '5': 9, '10': 'visibility'},
  ],
  '8': [
    {'1': '_show_percentile'},
  ],
};

/// Descriptor for `SaveCvSettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveCvSettingsRequestDescriptor = $convert.base64Decode(
    'ChVTYXZlQ3ZTZXR0aW5nc1JlcXVlc3QSGgoIc2VjdGlvbnMYASADKAlSCHNlY3Rpb25zEiwKD3'
    'Nob3dfcGVyY2VudGlsZRgCIAEoCEgAUg5zaG93UGVyY2VudGlsZYgBARIdCgpzaG93X2VtYWls'
    'GAMgASgIUglzaG93RW1haWwSHgoKdmlzaWJpbGl0eRgEIAEoCVIKdmlzaWJpbGl0eUISChBfc2'
    'hvd19wZXJjZW50aWxl');

@$core.Deprecated('Use saveCvSettingsResponseDescriptor instead')
const SaveCvSettingsResponse$json = {
  '1': 'SaveCvSettingsResponse',
};

/// Descriptor for `SaveCvSettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveCvSettingsResponseDescriptor =
    $convert.base64Decode('ChZTYXZlQ3ZTZXR0aW5nc1Jlc3BvbnNl');

@$core.Deprecated('Use issueCvRequestDescriptor instead')
const IssueCvRequest$json = {
  '1': 'IssueCvRequest',
  '2': [
    {'1': 'action', '3': 1, '4': 1, '5': 9, '10': 'action'},
  ],
};

/// Descriptor for `IssueCvRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List issueCvRequestDescriptor = $convert
    .base64Decode('Cg5Jc3N1ZUN2UmVxdWVzdBIWCgZhY3Rpb24YASABKAlSBmFjdGlvbg==');

@$core.Deprecated('Use issueCvResponseDescriptor instead')
const IssueCvResponse$json = {
  '1': 'IssueCvResponse',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
    {'1': 'code', '3': 2, '4': 1, '5': 9, '10': 'code'},
  ],
};

/// Descriptor for `IssueCvResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List issueCvResponseDescriptor = $convert.base64Decode(
    'Cg9Jc3N1ZUN2UmVzcG9uc2USFgoGc3RhdHVzGAEgASgJUgZzdGF0dXMSEgoEY29kZRgCIAEoCV'
    'IEY29kZQ==');

@$core.Deprecated('Use revokeCvRequestDescriptor instead')
const RevokeCvRequest$json = {
  '1': 'RevokeCvRequest',
  '2': [
    {'1': 'record_id', '3': 1, '4': 1, '5': 9, '10': 'recordId'},
  ],
};

/// Descriptor for `RevokeCvRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List revokeCvRequestDescriptor = $convert.base64Decode(
    'Cg9SZXZva2VDdlJlcXVlc3QSGwoJcmVjb3JkX2lkGAEgASgJUghyZWNvcmRJZA==');

@$core.Deprecated('Use revokeCvResponseDescriptor instead')
const RevokeCvResponse$json = {
  '1': 'RevokeCvResponse',
};

/// Descriptor for `RevokeCvResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List revokeCvResponseDescriptor =
    $convert.base64Decode('ChBSZXZva2VDdlJlc3BvbnNl');

@$core.Deprecated('Use createCvShareLinkRequestDescriptor instead')
const CreateCvShareLinkRequest$json = {
  '1': 'CreateCvShareLinkRequest',
  '2': [
    {'1': 'label', '3': 1, '4': 1, '5': 9, '10': 'label'},
    {'1': 'days', '3': 2, '4': 1, '5': 5, '10': 'days'},
  ],
};

/// Descriptor for `CreateCvShareLinkRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createCvShareLinkRequestDescriptor =
    $convert.base64Decode(
        'ChhDcmVhdGVDdlNoYXJlTGlua1JlcXVlc3QSFAoFbGFiZWwYASABKAlSBWxhYmVsEhIKBGRheX'
        'MYAiABKAVSBGRheXM=');

@$core.Deprecated('Use createCvShareLinkResponseDescriptor instead')
const CreateCvShareLinkResponse$json = {
  '1': 'CreateCvShareLinkResponse',
  '2': [
    {'1': 'link_id', '3': 1, '4': 1, '5': 9, '10': 'linkId'},
    {'1': 'token', '3': 2, '4': 1, '5': 9, '10': 'token'},
  ],
};

/// Descriptor for `CreateCvShareLinkResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createCvShareLinkResponseDescriptor =
    $convert.base64Decode(
        'ChlDcmVhdGVDdlNoYXJlTGlua1Jlc3BvbnNlEhcKB2xpbmtfaWQYASABKAlSBmxpbmtJZBIUCg'
        'V0b2tlbhgCIAEoCVIFdG9rZW4=');

@$core.Deprecated('Use revokeCvShareLinkRequestDescriptor instead')
const RevokeCvShareLinkRequest$json = {
  '1': 'RevokeCvShareLinkRequest',
  '2': [
    {'1': 'link_id', '3': 1, '4': 1, '5': 9, '10': 'linkId'},
  ],
};

/// Descriptor for `RevokeCvShareLinkRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List revokeCvShareLinkRequestDescriptor =
    $convert.base64Decode(
        'ChhSZXZva2VDdlNoYXJlTGlua1JlcXVlc3QSFwoHbGlua19pZBgBIAEoCVIGbGlua0lk');

@$core.Deprecated('Use revokeCvShareLinkResponseDescriptor instead')
const RevokeCvShareLinkResponse$json = {
  '1': 'RevokeCvShareLinkResponse',
};

/// Descriptor for `RevokeCvShareLinkResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List revokeCvShareLinkResponseDescriptor =
    $convert.base64Decode('ChlSZXZva2VDdlNoYXJlTGlua1Jlc3BvbnNl');

@$core.Deprecated('Use openSharedCvRequestDescriptor instead')
const OpenSharedCvRequest$json = {
  '1': 'OpenSharedCvRequest',
  '2': [
    {'1': 'token', '3': 1, '4': 1, '5': 9, '10': 'token'},
    {'1': 'viewer_key', '3': 2, '4': 1, '5': 9, '10': 'viewerKey'},
  ],
};

/// Descriptor for `OpenSharedCvRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List openSharedCvRequestDescriptor = $convert.base64Decode(
    'ChNPcGVuU2hhcmVkQ3ZSZXF1ZXN0EhQKBXRva2VuGAEgASgJUgV0b2tlbhIdCgp2aWV3ZXJfa2'
    'V5GAIgASgJUgl2aWV3ZXJLZXk=');

@$core.Deprecated('Use openSharedCvResponseDescriptor instead')
const OpenSharedCvResponse$json = {
  '1': 'OpenSharedCvResponse',
  '2': [
    {'1': 'state', '3': 1, '4': 1, '5': 9, '10': 'state'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
    {'1': 'code', '3': 3, '4': 1, '5': 9, '10': 'code'},
    {'1': 'issued_at', '3': 4, '4': 1, '5': 9, '10': 'issuedAt'},
    {'1': 'expires_at', '3': 5, '4': 1, '5': 9, '10': 'expiresAt'},
    {'1': 'key_id', '3': 6, '4': 1, '5': 9, '10': 'keyId'},
    {'1': 'snapshot_json', '3': 7, '4': 1, '5': 9, '10': 'snapshotJson'},
    {'1': 'snapshot_hash', '3': 8, '4': 1, '5': 9, '10': 'snapshotHash'},
    {'1': 'signature', '3': 9, '4': 1, '5': 9, '10': 'signature'},
  ],
};

/// Descriptor for `OpenSharedCvResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List openSharedCvResponseDescriptor = $convert.base64Decode(
    'ChRPcGVuU2hhcmVkQ3ZSZXNwb25zZRIUCgVzdGF0ZRgBIAEoCVIFc3RhdGUSGgoIdXNlcm5hbW'
    'UYAiABKAlSCHVzZXJuYW1lEhIKBGNvZGUYAyABKAlSBGNvZGUSGwoJaXNzdWVkX2F0GAQgASgJ'
    'Ughpc3N1ZWRBdBIdCgpleHBpcmVzX2F0GAUgASgJUglleHBpcmVzQXQSFQoGa2V5X2lkGAYgAS'
    'gJUgVrZXlJZBIjCg1zbmFwc2hvdF9qc29uGAcgASgJUgxzbmFwc2hvdEpzb24SIwoNc25hcHNo'
    'b3RfaGFzaBgIIAEoCVIMc25hcHNob3RIYXNoEhwKCXNpZ25hdHVyZRgJIAEoCVIJc2lnbmF0dX'
    'Jl');

@$core.Deprecated('Use verifyCvRequestDescriptor instead')
const VerifyCvRequest$json = {
  '1': 'VerifyCvRequest',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
    {'1': 'pdf_hash', '3': 2, '4': 1, '5': 9, '10': 'pdfHash'},
  ],
};

/// Descriptor for `VerifyCvRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifyCvRequestDescriptor = $convert.base64Decode(
    'Cg9WZXJpZnlDdlJlcXVlc3QSEgoEY29kZRgBIAEoCVIEY29kZRIZCghwZGZfaGFzaBgCIAEoCV'
    'IHcGRmSGFzaA==');

@$core.Deprecated('Use verifyCvResponseDescriptor instead')
const VerifyCvResponse$json = {
  '1': 'VerifyCvResponse',
  '2': [
    {'1': 'found', '3': 1, '4': 1, '5': 8, '10': 'found'},
    {'1': 'code', '3': 2, '4': 1, '5': 9, '10': 'code'},
    {'1': 'issued_at', '3': 3, '4': 1, '5': 9, '10': 'issuedAt'},
    {'1': 'expires_at', '3': 4, '4': 1, '5': 9, '10': 'expiresAt'},
    {'1': 'revoked_at', '3': 5, '4': 1, '5': 9, '10': 'revokedAt'},
    {'1': 'superseded_at', '3': 6, '4': 1, '5': 9, '10': 'supersededAt'},
    {'1': 'key_id', '3': 7, '4': 1, '5': 9, '10': 'keyId'},
    {'1': 'public_key', '3': 8, '4': 1, '5': 9, '10': 'publicKey'},
    {'1': 'snapshot_json', '3': 9, '4': 1, '5': 9, '10': 'snapshotJson'},
    {'1': 'snapshot_hash', '3': 10, '4': 1, '5': 9, '10': 'snapshotHash'},
    {'1': 'signature', '3': 11, '4': 1, '5': 9, '10': 'signature'},
    {'1': 'pdf_checked', '3': 12, '4': 1, '5': 8, '10': 'pdfChecked'},
    {
      '1': 'pdf_matches',
      '3': 13,
      '4': 1,
      '5': 8,
      '9': 0,
      '10': 'pdfMatches',
      '17': true
    },
  ],
  '8': [
    {'1': '_pdf_matches'},
  ],
};

/// Descriptor for `VerifyCvResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifyCvResponseDescriptor = $convert.base64Decode(
    'ChBWZXJpZnlDdlJlc3BvbnNlEhQKBWZvdW5kGAEgASgIUgVmb3VuZBISCgRjb2RlGAIgASgJUg'
    'Rjb2RlEhsKCWlzc3VlZF9hdBgDIAEoCVIIaXNzdWVkQXQSHQoKZXhwaXJlc19hdBgEIAEoCVIJ'
    'ZXhwaXJlc0F0Eh0KCnJldm9rZWRfYXQYBSABKAlSCXJldm9rZWRBdBIjCg1zdXBlcnNlZGVkX2'
    'F0GAYgASgJUgxzdXBlcnNlZGVkQXQSFQoGa2V5X2lkGAcgASgJUgVrZXlJZBIdCgpwdWJsaWNf'
    'a2V5GAggASgJUglwdWJsaWNLZXkSIwoNc25hcHNob3RfanNvbhgJIAEoCVIMc25hcHNob3RKc2'
    '9uEiMKDXNuYXBzaG90X2hhc2gYCiABKAlSDHNuYXBzaG90SGFzaBIcCglzaWduYXR1cmUYCyAB'
    'KAlSCXNpZ25hdHVyZRIfCgtwZGZfY2hlY2tlZBgMIAEoCFIKcGRmQ2hlY2tlZBIkCgtwZGZfbW'
    'F0Y2hlcxgNIAEoCEgAUgpwZGZNYXRjaGVziAEBQg4KDF9wZGZfbWF0Y2hlcw==');

@$core.Deprecated('Use recordCvExportRequestDescriptor instead')
const RecordCvExportRequest$json = {
  '1': 'RecordCvExportRequest',
  '2': [
    {'1': 'export_id', '3': 1, '4': 1, '5': 9, '10': 'exportId'},
    {'1': 'record_id', '3': 2, '4': 1, '5': 9, '10': 'recordId'},
    {'1': 'template', '3': 3, '4': 1, '5': 9, '10': 'template'},
    {'1': 'paper', '3': 4, '4': 1, '5': 9, '10': 'paper'},
    {'1': 'pdf_hash', '3': 5, '4': 1, '5': 9, '10': 'pdfHash'},
    {'1': 'bytes', '3': 6, '4': 1, '5': 5, '10': 'bytes'},
    {'1': 'mac', '3': 7, '4': 1, '5': 9, '10': 'mac'},
  ],
};

/// Descriptor for `RecordCvExportRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordCvExportRequestDescriptor = $convert.base64Decode(
    'ChVSZWNvcmRDdkV4cG9ydFJlcXVlc3QSGwoJZXhwb3J0X2lkGAEgASgJUghleHBvcnRJZBIbCg'
    'lyZWNvcmRfaWQYAiABKAlSCHJlY29yZElkEhoKCHRlbXBsYXRlGAMgASgJUgh0ZW1wbGF0ZRIU'
    'CgVwYXBlchgEIAEoCVIFcGFwZXISGQoIcGRmX2hhc2gYBSABKAlSB3BkZkhhc2gSFAoFYnl0ZX'
    'MYBiABKAVSBWJ5dGVzEhAKA21hYxgHIAEoCVIDbWFj');

@$core.Deprecated('Use recordCvExportResponseDescriptor instead')
const RecordCvExportResponse$json = {
  '1': 'RecordCvExportResponse',
};

/// Descriptor for `RecordCvExportResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordCvExportResponseDescriptor =
    $convert.base64Decode('ChZSZWNvcmRDdkV4cG9ydFJlc3BvbnNl');

@$core.Deprecated('Use publicKeysRequestDescriptor instead')
const PublicKeysRequest$json = {
  '1': 'PublicKeysRequest',
};

/// Descriptor for `PublicKeysRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List publicKeysRequestDescriptor =
    $convert.base64Decode('ChFQdWJsaWNLZXlzUmVxdWVzdA==');

@$core.Deprecated('Use publicKeysResponseDescriptor instead')
const PublicKeysResponse$json = {
  '1': 'PublicKeysResponse',
  '2': [
    {'1': 'document', '3': 1, '4': 1, '5': 9, '10': 'document'},
  ],
};

/// Descriptor for `PublicKeysResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List publicKeysResponseDescriptor =
    $convert.base64Decode(
        'ChJQdWJsaWNLZXlzUmVzcG9uc2USGgoIZG9jdW1lbnQYASABKAlSCGRvY3VtZW50');

@$core.Deprecated('Use requestPdfRequestDescriptor instead')
const RequestPdfRequest$json = {
  '1': 'RequestPdfRequest',
  '2': [
    {'1': 'kind', '3': 1, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'record_id', '3': 2, '4': 1, '5': 9, '10': 'recordId'},
    {'1': 'entry_id', '3': 3, '4': 1, '5': 9, '10': 'entryId'},
    {'1': 'template', '3': 4, '4': 1, '5': 9, '10': 'template'},
    {'1': 'paper', '3': 5, '4': 1, '5': 9, '10': 'paper'},
  ],
};

/// Descriptor for `RequestPdfRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestPdfRequestDescriptor = $convert.base64Decode(
    'ChFSZXF1ZXN0UGRmUmVxdWVzdBISCgRraW5kGAEgASgJUgRraW5kEhsKCXJlY29yZF9pZBgCIA'
    'EoCVIIcmVjb3JkSWQSGQoIZW50cnlfaWQYAyABKAlSB2VudHJ5SWQSGgoIdGVtcGxhdGUYBCAB'
    'KAlSCHRlbXBsYXRlEhQKBXBhcGVyGAUgASgJUgVwYXBlcg==');

@$core.Deprecated('Use requestPdfResponseDescriptor instead')
const RequestPdfResponse$json = {
  '1': 'RequestPdfResponse',
  '2': [
    {'1': 'job_id', '3': 1, '4': 1, '5': 9, '10': 'jobId'},
  ],
};

/// Descriptor for `RequestPdfResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestPdfResponseDescriptor =
    $convert.base64Decode(
        'ChJSZXF1ZXN0UGRmUmVzcG9uc2USFQoGam9iX2lkGAEgASgJUgVqb2JJZA==');

@$core.Deprecated('Use pdfStatusRequestDescriptor instead')
const PdfStatusRequest$json = {
  '1': 'PdfStatusRequest',
  '2': [
    {'1': 'job_id', '3': 1, '4': 1, '5': 9, '10': 'jobId'},
  ],
};

/// Descriptor for `PdfStatusRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pdfStatusRequestDescriptor = $convert
    .base64Decode('ChBQZGZTdGF0dXNSZXF1ZXN0EhUKBmpvYl9pZBgBIAEoCVIFam9iSWQ=');

@$core.Deprecated('Use pdfStatusResponseDescriptor instead')
const PdfStatusResponse$json = {
  '1': 'PdfStatusResponse',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
    {'1': 'path', '3': 2, '4': 1, '5': 9, '10': 'path'},
    {'1': 'pdf_hash', '3': 3, '4': 1, '5': 9, '10': 'pdfHash'},
  ],
};

/// Descriptor for `PdfStatusResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pdfStatusResponseDescriptor = $convert.base64Decode(
    'ChFQZGZTdGF0dXNSZXNwb25zZRIWCgZzdGF0dXMYASABKAlSBnN0YXR1cxISCgRwYXRoGAIgAS'
    'gJUgRwYXRoEhkKCHBkZl9oYXNoGAMgASgJUgdwZGZIYXNo');

@$core.Deprecated('Use opsCvRecordsRequestDescriptor instead')
const OpsCvRecordsRequest$json = {
  '1': 'OpsCvRecordsRequest',
  '2': [
    {'1': 'query', '3': 1, '4': 1, '5': 9, '10': 'query'},
  ],
};

/// Descriptor for `OpsCvRecordsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsCvRecordsRequestDescriptor =
    $convert.base64Decode(
        'ChNPcHNDdlJlY29yZHNSZXF1ZXN0EhQKBXF1ZXJ5GAEgASgJUgVxdWVyeQ==');

@$core.Deprecated('Use opsCvRecordsResponseDescriptor instead')
const OpsCvRecordsResponse$json = {
  '1': 'OpsCvRecordsResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsCvRecordsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsCvRecordsResponseDescriptor = $convert
    .base64Decode('ChRPcHNDdlJlY29yZHNSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use opsRevokeCvRequestDescriptor instead')
const OpsRevokeCvRequest$json = {
  '1': 'OpsRevokeCvRequest',
  '2': [
    {'1': 'record_id', '3': 1, '4': 1, '5': 9, '10': 'recordId'},
    {'1': 'all', '3': 2, '4': 1, '5': 8, '10': 'all'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `OpsRevokeCvRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsRevokeCvRequestDescriptor = $convert.base64Decode(
    'ChJPcHNSZXZva2VDdlJlcXVlc3QSGwoJcmVjb3JkX2lkGAEgASgJUghyZWNvcmRJZBIQCgNhbG'
    'wYAiABKAhSA2FsbBIWCgZyZWFzb24YAyABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use opsRevokeCvResponseDescriptor instead')
const OpsRevokeCvResponse$json = {
  '1': 'OpsRevokeCvResponse',
  '2': [
    {'1': 'revoked', '3': 1, '4': 1, '5': 5, '10': 'revoked'},
  ],
};

/// Descriptor for `OpsRevokeCvResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsRevokeCvResponseDescriptor =
    $convert.base64Decode(
        'ChNPcHNSZXZva2VDdlJlc3BvbnNlEhgKB3Jldm9rZWQYASABKAVSB3Jldm9rZWQ=');

@$core.Deprecated('Use myRecordRequestDescriptor instead')
const MyRecordRequest$json = {
  '1': 'MyRecordRequest',
};

/// Descriptor for `MyRecordRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myRecordRequestDescriptor =
    $convert.base64Decode('Cg9NeVJlY29yZFJlcXVlc3Q=');

@$core.Deprecated('Use myRecordResponseDescriptor instead')
const MyRecordResponse$json = {
  '1': 'MyRecordResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `MyRecordResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myRecordResponseDescriptor = $convert
    .base64Decode('ChBNeVJlY29yZFJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use setRecordDisplayRequestDescriptor instead')
const SetRecordDisplayRequest$json = {
  '1': 'SetRecordDisplayRequest',
  '2': [
    {'1': 'entry_id', '3': 1, '4': 1, '5': 9, '10': 'entryId'},
    {'1': 'pinned', '3': 2, '4': 1, '5': 8, '10': 'pinned'},
    {'1': 'hidden', '3': 3, '4': 1, '5': 8, '10': 'hidden'},
  ],
};

/// Descriptor for `SetRecordDisplayRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setRecordDisplayRequestDescriptor =
    $convert.base64Decode(
        'ChdTZXRSZWNvcmREaXNwbGF5UmVxdWVzdBIZCghlbnRyeV9pZBgBIAEoCVIHZW50cnlJZBIWCg'
        'ZwaW5uZWQYAiABKAhSBnBpbm5lZBIWCgZoaWRkZW4YAyABKAhSBmhpZGRlbg==');

@$core.Deprecated('Use setRecordDisplayResponseDescriptor instead')
const SetRecordDisplayResponse$json = {
  '1': 'SetRecordDisplayResponse',
};

/// Descriptor for `SetRecordDisplayResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setRecordDisplayResponseDescriptor =
    $convert.base64Decode('ChhTZXRSZWNvcmREaXNwbGF5UmVzcG9uc2U=');

@$core.Deprecated('Use reportRecordMistakeRequestDescriptor instead')
const ReportRecordMistakeRequest$json = {
  '1': 'ReportRecordMistakeRequest',
  '2': [
    {'1': 'entry_id', '3': 1, '4': 1, '5': 9, '10': 'entryId'},
    {'1': 'note', '3': 2, '4': 1, '5': 9, '10': 'note'},
  ],
};

/// Descriptor for `ReportRecordMistakeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reportRecordMistakeRequestDescriptor =
    $convert.base64Decode(
        'ChpSZXBvcnRSZWNvcmRNaXN0YWtlUmVxdWVzdBIZCghlbnRyeV9pZBgBIAEoCVIHZW50cnlJZB'
        'ISCgRub3RlGAIgASgJUgRub3Rl');

@$core.Deprecated('Use reportRecordMistakeResponseDescriptor instead')
const ReportRecordMistakeResponse$json = {
  '1': 'ReportRecordMistakeResponse',
  '2': [
    {'1': 'correction_id', '3': 1, '4': 1, '5': 9, '10': 'correctionId'},
  ],
};

/// Descriptor for `ReportRecordMistakeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reportRecordMistakeResponseDescriptor =
    $convert.base64Decode(
        'ChtSZXBvcnRSZWNvcmRNaXN0YWtlUmVzcG9uc2USIwoNY29ycmVjdGlvbl9pZBgBIAEoCVIMY2'
        '9ycmVjdGlvbklk');

@$core.Deprecated('Use createRecordShareLinkRequestDescriptor instead')
const CreateRecordShareLinkRequest$json = {
  '1': 'CreateRecordShareLinkRequest',
  '2': [
    {'1': 'label', '3': 1, '4': 1, '5': 9, '10': 'label'},
    {'1': 'days', '3': 2, '4': 1, '5': 5, '10': 'days'},
  ],
};

/// Descriptor for `CreateRecordShareLinkRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createRecordShareLinkRequestDescriptor =
    $convert.base64Decode(
        'ChxDcmVhdGVSZWNvcmRTaGFyZUxpbmtSZXF1ZXN0EhQKBWxhYmVsGAEgASgJUgVsYWJlbBISCg'
        'RkYXlzGAIgASgFUgRkYXlz');

@$core.Deprecated('Use createRecordShareLinkResponseDescriptor instead')
const CreateRecordShareLinkResponse$json = {
  '1': 'CreateRecordShareLinkResponse',
  '2': [
    {'1': 'link_id', '3': 1, '4': 1, '5': 9, '10': 'linkId'},
    {'1': 'token', '3': 2, '4': 1, '5': 9, '10': 'token'},
  ],
};

/// Descriptor for `CreateRecordShareLinkResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createRecordShareLinkResponseDescriptor =
    $convert.base64Decode(
        'Ch1DcmVhdGVSZWNvcmRTaGFyZUxpbmtSZXNwb25zZRIXCgdsaW5rX2lkGAEgASgJUgZsaW5rSW'
        'QSFAoFdG9rZW4YAiABKAlSBXRva2Vu');

@$core.Deprecated('Use revokeRecordShareLinkRequestDescriptor instead')
const RevokeRecordShareLinkRequest$json = {
  '1': 'RevokeRecordShareLinkRequest',
  '2': [
    {'1': 'link_id', '3': 1, '4': 1, '5': 9, '10': 'linkId'},
  ],
};

/// Descriptor for `RevokeRecordShareLinkRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List revokeRecordShareLinkRequestDescriptor =
    $convert.base64Decode(
        'ChxSZXZva2VSZWNvcmRTaGFyZUxpbmtSZXF1ZXN0EhcKB2xpbmtfaWQYASABKAlSBmxpbmtJZA'
        '==');

@$core.Deprecated('Use revokeRecordShareLinkResponseDescriptor instead')
const RevokeRecordShareLinkResponse$json = {
  '1': 'RevokeRecordShareLinkResponse',
};

/// Descriptor for `RevokeRecordShareLinkResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List revokeRecordShareLinkResponseDescriptor =
    $convert.base64Decode('Ch1SZXZva2VSZWNvcmRTaGFyZUxpbmtSZXNwb25zZQ==');

@$core.Deprecated('Use openRecordShareRequestDescriptor instead')
const OpenRecordShareRequest$json = {
  '1': 'OpenRecordShareRequest',
  '2': [
    {'1': 'token', '3': 1, '4': 1, '5': 9, '10': 'token'},
    {'1': 'viewer_key', '3': 2, '4': 1, '5': 9, '10': 'viewerKey'},
  ],
};

/// Descriptor for `OpenRecordShareRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List openRecordShareRequestDescriptor =
    $convert.base64Decode(
        'ChZPcGVuUmVjb3JkU2hhcmVSZXF1ZXN0EhQKBXRva2VuGAEgASgJUgV0b2tlbhIdCgp2aWV3ZX'
        'Jfa2V5GAIgASgJUgl2aWV3ZXJLZXk=');

@$core.Deprecated('Use openRecordShareResponseDescriptor instead')
const OpenRecordShareResponse$json = {
  '1': 'OpenRecordShareResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpenRecordShareResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List openRecordShareResponseDescriptor =
    $convert.base64Decode(
        'ChdPcGVuUmVjb3JkU2hhcmVSZXNwb25zZRISCgRqc29uGAEgASgJUgRqc29u');

@$core.Deprecated('Use recordHighlightsRequestDescriptor instead')
const RecordHighlightsRequest$json = {
  '1': 'RecordHighlightsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `RecordHighlightsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordHighlightsRequestDescriptor =
    $convert.base64Decode(
        'ChdSZWNvcmRIaWdobGlnaHRzUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQ=');

@$core.Deprecated('Use recordHighlightsResponseDescriptor instead')
const RecordHighlightsResponse$json = {
  '1': 'RecordHighlightsResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `RecordHighlightsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordHighlightsResponseDescriptor =
    $convert.base64Decode(
        'ChhSZWNvcmRIaWdobGlnaHRzUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use recordWaitingRequestDescriptor instead')
const RecordWaitingRequest$json = {
  '1': 'RecordWaitingRequest',
};

/// Descriptor for `RecordWaitingRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordWaitingRequestDescriptor =
    $convert.base64Decode('ChRSZWNvcmRXYWl0aW5nUmVxdWVzdA==');

@$core.Deprecated('Use recordWaitingResponseDescriptor instead')
const RecordWaitingResponse$json = {
  '1': 'RecordWaitingResponse',
  '2': [
    {'1': 'count', '3': 1, '4': 1, '5': 5, '10': 'count'},
  ],
};

/// Descriptor for `RecordWaitingResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordWaitingResponseDescriptor =
    $convert.base64Decode(
        'ChVSZWNvcmRXYWl0aW5nUmVzcG9uc2USFAoFY291bnQYASABKAVSBWNvdW50');

@$core.Deprecated('Use claimRecordEntriesRequestDescriptor instead')
const ClaimRecordEntriesRequest$json = {
  '1': 'ClaimRecordEntriesRequest',
};

/// Descriptor for `ClaimRecordEntriesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List claimRecordEntriesRequestDescriptor =
    $convert.base64Decode('ChlDbGFpbVJlY29yZEVudHJpZXNSZXF1ZXN0');

@$core.Deprecated('Use claimRecordEntriesResponseDescriptor instead')
const ClaimRecordEntriesResponse$json = {
  '1': 'ClaimRecordEntriesResponse',
  '2': [
    {'1': 'claimed', '3': 1, '4': 1, '5': 5, '10': 'claimed'},
  ],
};

/// Descriptor for `ClaimRecordEntriesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List claimRecordEntriesResponseDescriptor =
    $convert.base64Decode(
        'ChpDbGFpbVJlY29yZEVudHJpZXNSZXNwb25zZRIYCgdjbGFpbWVkGAEgASgFUgdjbGFpbWVk');

@$core.Deprecated('Use saveCvActivitiesRequestDescriptor instead')
const SaveCvActivitiesRequest$json = {
  '1': 'SaveCvActivitiesRequest',
  '2': [
    {'1': 'entry_ids', '3': 1, '4': 3, '5': 9, '10': 'entryIds'},
  ],
};

/// Descriptor for `SaveCvActivitiesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveCvActivitiesRequestDescriptor =
    $convert.base64Decode(
        'ChdTYXZlQ3ZBY3Rpdml0aWVzUmVxdWVzdBIbCgllbnRyeV9pZHMYASADKAlSCGVudHJ5SWRz');

@$core.Deprecated('Use saveCvActivitiesResponseDescriptor instead')
const SaveCvActivitiesResponse$json = {
  '1': 'SaveCvActivitiesResponse',
};

/// Descriptor for `SaveCvActivitiesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveCvActivitiesResponseDescriptor =
    $convert.base64Decode('ChhTYXZlQ3ZBY3Rpdml0aWVzUmVzcG9uc2U=');

@$core.Deprecated('Use cvActivityOptionsRequestDescriptor instead')
const CvActivityOptionsRequest$json = {
  '1': 'CvActivityOptionsRequest',
};

/// Descriptor for `CvActivityOptionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cvActivityOptionsRequestDescriptor =
    $convert.base64Decode('ChhDdkFjdGl2aXR5T3B0aW9uc1JlcXVlc3Q=');

@$core.Deprecated('Use cvActivityOptionsResponseDescriptor instead')
const CvActivityOptionsResponse$json = {
  '1': 'CvActivityOptionsResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `CvActivityOptionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cvActivityOptionsResponseDescriptor =
    $convert.base64Decode(
        'ChlDdkFjdGl2aXR5T3B0aW9uc1Jlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use myEntriesRequestDescriptor instead')
const MyEntriesRequest$json = {
  '1': 'MyEntriesRequest',
  '2': [
    {'1': 'entry_ids', '3': 1, '4': 3, '5': 9, '10': 'entryIds'},
    {'1': 'source_ids', '3': 2, '4': 3, '5': 9, '10': 'sourceIds'},
  ],
};

/// Descriptor for `MyEntriesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myEntriesRequestDescriptor = $convert.base64Decode(
    'ChBNeUVudHJpZXNSZXF1ZXN0EhsKCWVudHJ5X2lkcxgBIAMoCVIIZW50cnlJZHMSHQoKc291cm'
    'NlX2lkcxgCIAMoCVIJc291cmNlSWRz');

@$core.Deprecated('Use myEntriesResponseDescriptor instead')
const MyEntriesResponse$json = {
  '1': 'MyEntriesResponse',
  '2': [
    {
      '1': 'entries',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.credentials.v1.MyEntriesResponse.Entry',
      '10': 'entries'
    },
  ],
  '3': [MyEntriesResponse_Entry$json],
};

@$core.Deprecated('Use myEntriesResponseDescriptor instead')
const MyEntriesResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'kind', '3': 2, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'source_id', '3': 3, '4': 1, '5': 9, '10': 'sourceId'},
    {'1': 'title', '3': 4, '4': 1, '5': 9, '10': 'title'},
    {'1': 'issuer_name', '3': 5, '4': 1, '5': 9, '10': 'issuerName'},
    {'1': 'line', '3': 6, '4': 1, '5': 9, '10': 'line'},
    {'1': 'code', '3': 7, '4': 1, '5': 9, '10': 'code'},
    {'1': 'status', '3': 8, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `MyEntriesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List myEntriesResponseDescriptor = $convert.base64Decode(
    'ChFNeUVudHJpZXNSZXNwb25zZRJKCgdlbnRyaWVzGAEgAygLMjAuc2tpbGllbnQuY3JlZGVudG'
    'lhbHMudjEuTXlFbnRyaWVzUmVzcG9uc2UuRW50cnlSB2VudHJpZXMavwEKBUVudHJ5Eg4KAmlk'
    'GAEgASgJUgJpZBISCgRraW5kGAIgASgJUgRraW5kEhsKCXNvdXJjZV9pZBgDIAEoCVIIc291cm'
    'NlSWQSFAoFdGl0bGUYBCABKAlSBXRpdGxlEh8KC2lzc3Vlcl9uYW1lGAUgASgJUgppc3N1ZXJO'
    'YW1lEhIKBGxpbmUYBiABKAlSBGxpbmUSEgoEY29kZRgHIAEoCVIEY29kZRIWCgZzdGF0dXMYCC'
    'ABKAlSBnN0YXR1cw==');

@$core.Deprecated('Use recordPdfExportRequestDescriptor instead')
const RecordPdfExportRequest$json = {
  '1': 'RecordPdfExportRequest',
  '2': [
    {'1': 'export_id', '3': 1, '4': 1, '5': 9, '10': 'exportId'},
    {'1': 'kind', '3': 2, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'entry_id', '3': 3, '4': 1, '5': 9, '10': 'entryId'},
    {'1': 'codes', '3': 4, '4': 3, '5': 9, '10': 'codes'},
    {'1': 'pdf_hash', '3': 5, '4': 1, '5': 9, '10': 'pdfHash'},
    {'1': 'bytes', '3': 6, '4': 1, '5': 5, '10': 'bytes'},
    {'1': 'mac', '3': 7, '4': 1, '5': 9, '10': 'mac'},
  ],
};

/// Descriptor for `RecordPdfExportRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordPdfExportRequestDescriptor = $convert.base64Decode(
    'ChZSZWNvcmRQZGZFeHBvcnRSZXF1ZXN0EhsKCWV4cG9ydF9pZBgBIAEoCVIIZXhwb3J0SWQSEg'
    'oEa2luZBgCIAEoCVIEa2luZBIZCghlbnRyeV9pZBgDIAEoCVIHZW50cnlJZBIUCgVjb2RlcxgE'
    'IAMoCVIFY29kZXMSGQoIcGRmX2hhc2gYBSABKAlSB3BkZkhhc2gSFAoFYnl0ZXMYBiABKAVSBW'
    'J5dGVzEhAKA21hYxgHIAEoCVIDbWFj');

@$core.Deprecated('Use recordPdfExportResponseDescriptor instead')
const RecordPdfExportResponse$json = {
  '1': 'RecordPdfExportResponse',
};

/// Descriptor for `RecordPdfExportResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordPdfExportResponseDescriptor =
    $convert.base64Decode('ChdSZWNvcmRQZGZFeHBvcnRSZXNwb25zZQ==');

@$core.Deprecated('Use verifyRecordEntryRequestDescriptor instead')
const VerifyRecordEntryRequest$json = {
  '1': 'VerifyRecordEntryRequest',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
  ],
};

/// Descriptor for `VerifyRecordEntryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifyRecordEntryRequestDescriptor =
    $convert.base64Decode(
        'ChhWZXJpZnlSZWNvcmRFbnRyeVJlcXVlc3QSEgoEY29kZRgBIAEoCVIEY29kZQ==');

@$core.Deprecated('Use verifyRecordEntryResponseDescriptor instead')
const VerifyRecordEntryResponse$json = {
  '1': 'VerifyRecordEntryResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `VerifyRecordEntryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifyRecordEntryResponseDescriptor =
    $convert.base64Decode(
        'ChlWZXJpZnlSZWNvcmRFbnRyeVJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use verifyRecordTranscriptRequestDescriptor instead')
const VerifyRecordTranscriptRequest$json = {
  '1': 'VerifyRecordTranscriptRequest',
  '2': [
    {'1': 'export_id', '3': 1, '4': 1, '5': 9, '10': 'exportId'},
  ],
};

/// Descriptor for `VerifyRecordTranscriptRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifyRecordTranscriptRequestDescriptor =
    $convert.base64Decode(
        'Ch1WZXJpZnlSZWNvcmRUcmFuc2NyaXB0UmVxdWVzdBIbCglleHBvcnRfaWQYASABKAlSCGV4cG'
        '9ydElk');

@$core.Deprecated('Use verifyRecordTranscriptResponseDescriptor instead')
const VerifyRecordTranscriptResponse$json = {
  '1': 'VerifyRecordTranscriptResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `VerifyRecordTranscriptResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List verifyRecordTranscriptResponseDescriptor =
    $convert.base64Decode(
        'Ch5WZXJpZnlSZWNvcmRUcmFuc2NyaXB0UmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use societyRecordPageRequestDescriptor instead')
const SocietyRecordPageRequest$json = {
  '1': 'SocietyRecordPageRequest',
  '2': [
    {'1': 'society_id', '3': 1, '4': 1, '5': 9, '10': 'societyId'},
  ],
};

/// Descriptor for `SocietyRecordPageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyRecordPageRequestDescriptor =
    $convert.base64Decode(
        'ChhTb2NpZXR5UmVjb3JkUGFnZVJlcXVlc3QSHQoKc29jaWV0eV9pZBgBIAEoCVIJc29jaWV0eU'
        'lk');

@$core.Deprecated('Use societyRecordPageResponseDescriptor instead')
const SocietyRecordPageResponse$json = {
  '1': 'SocietyRecordPageResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `SocietyRecordPageResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List societyRecordPageResponseDescriptor =
    $convert.base64Decode(
        'ChlTb2NpZXR5UmVjb3JkUGFnZVJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use confirmRecordEntryRequestDescriptor instead')
const ConfirmRecordEntryRequest$json = {
  '1': 'ConfirmRecordEntryRequest',
  '2': [
    {'1': 'entry_id', '3': 1, '4': 1, '5': 9, '10': 'entryId'},
  ],
};

/// Descriptor for `ConfirmRecordEntryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmRecordEntryRequestDescriptor =
    $convert.base64Decode(
        'ChlDb25maXJtUmVjb3JkRW50cnlSZXF1ZXN0EhkKCGVudHJ5X2lkGAEgASgJUgdlbnRyeUlk');

@$core.Deprecated('Use confirmRecordEntryResponseDescriptor instead')
const ConfirmRecordEntryResponse$json = {
  '1': 'ConfirmRecordEntryResponse',
};

/// Descriptor for `ConfirmRecordEntryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmRecordEntryResponseDescriptor =
    $convert.base64Decode('ChpDb25maXJtUmVjb3JkRW50cnlSZXNwb25zZQ==');

@$core.Deprecated('Use correctRecordEntryRequestDescriptor instead')
const CorrectRecordEntryRequest$json = {
  '1': 'CorrectRecordEntryRequest',
  '2': [
    {'1': 'entry_id', '3': 1, '4': 1, '5': 9, '10': 'entryId'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'line', '3': 3, '4': 1, '5': 9, '10': 'line'},
    {'1': 'place', '3': 4, '4': 1, '5': 5, '9': 0, '10': 'place', '17': true},
    {'1': 'hours', '3': 5, '4': 1, '5': 1, '9': 1, '10': 'hours', '17': true},
    {'1': 'note', '3': 6, '4': 1, '5': 9, '10': 'note'},
  ],
  '8': [
    {'1': '_place'},
    {'1': '_hours'},
  ],
};

/// Descriptor for `CorrectRecordEntryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List correctRecordEntryRequestDescriptor = $convert.base64Decode(
    'ChlDb3JyZWN0UmVjb3JkRW50cnlSZXF1ZXN0EhkKCGVudHJ5X2lkGAEgASgJUgdlbnRyeUlkEh'
    'QKBXRpdGxlGAIgASgJUgV0aXRsZRISCgRsaW5lGAMgASgJUgRsaW5lEhkKBXBsYWNlGAQgASgF'
    'SABSBXBsYWNliAEBEhkKBWhvdXJzGAUgASgBSAFSBWhvdXJziAEBEhIKBG5vdGUYBiABKAlSBG'
    '5vdGVCCAoGX3BsYWNlQggKBl9ob3Vycw==');

@$core.Deprecated('Use correctRecordEntryResponseDescriptor instead')
const CorrectRecordEntryResponse$json = {
  '1': 'CorrectRecordEntryResponse',
  '2': [
    {'1': 'entry_id', '3': 1, '4': 1, '5': 9, '10': 'entryId'},
  ],
};

/// Descriptor for `CorrectRecordEntryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List correctRecordEntryResponseDescriptor =
    $convert.base64Decode(
        'ChpDb3JyZWN0UmVjb3JkRW50cnlSZXNwb25zZRIZCghlbnRyeV9pZBgBIAEoCVIHZW50cnlJZA'
        '==');

@$core.Deprecated('Use declineRecordMistakeRequestDescriptor instead')
const DeclineRecordMistakeRequest$json = {
  '1': 'DeclineRecordMistakeRequest',
  '2': [
    {'1': 'correction_id', '3': 1, '4': 1, '5': 9, '10': 'correctionId'},
    {'1': 'note', '3': 2, '4': 1, '5': 9, '10': 'note'},
  ],
};

/// Descriptor for `DeclineRecordMistakeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List declineRecordMistakeRequestDescriptor =
    $convert.base64Decode(
        'ChtEZWNsaW5lUmVjb3JkTWlzdGFrZVJlcXVlc3QSIwoNY29ycmVjdGlvbl9pZBgBIAEoCVIMY2'
        '9ycmVjdGlvbklkEhIKBG5vdGUYAiABKAlSBG5vdGU=');

@$core.Deprecated('Use declineRecordMistakeResponseDescriptor instead')
const DeclineRecordMistakeResponse$json = {
  '1': 'DeclineRecordMistakeResponse',
};

/// Descriptor for `DeclineRecordMistakeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List declineRecordMistakeResponseDescriptor =
    $convert.base64Decode('ChxEZWNsaW5lUmVjb3JkTWlzdGFrZVJlc3BvbnNl');

@$core.Deprecated('Use revokeRecordEntryRequestDescriptor instead')
const RevokeRecordEntryRequest$json = {
  '1': 'RevokeRecordEntryRequest',
  '2': [
    {'1': 'entry_id', '3': 1, '4': 1, '5': 9, '10': 'entryId'},
    {'1': 'category', '3': 2, '4': 1, '5': 9, '10': 'category'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `RevokeRecordEntryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List revokeRecordEntryRequestDescriptor =
    $convert.base64Decode(
        'ChhSZXZva2VSZWNvcmRFbnRyeVJlcXVlc3QSGQoIZW50cnlfaWQYASABKAlSB2VudHJ5SWQSGg'
        'oIY2F0ZWdvcnkYAiABKAlSCGNhdGVnb3J5EhYKBnJlYXNvbhgDIAEoCVIGcmVhc29u');

@$core.Deprecated('Use revokeRecordEntryResponseDescriptor instead')
const RevokeRecordEntryResponse$json = {
  '1': 'RevokeRecordEntryResponse',
};

/// Descriptor for `RevokeRecordEntryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List revokeRecordEntryResponseDescriptor =
    $convert.base64Decode('ChlSZXZva2VSZWNvcmRFbnRyeVJlc3BvbnNl');

@$core.Deprecated('Use opsRecordEntryRequestDescriptor instead')
const OpsRecordEntryRequest$json = {
  '1': 'OpsRecordEntryRequest',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 9, '10': 'code'},
  ],
};

/// Descriptor for `OpsRecordEntryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsRecordEntryRequestDescriptor =
    $convert.base64Decode(
        'ChVPcHNSZWNvcmRFbnRyeVJlcXVlc3QSEgoEY29kZRgBIAEoCVIEY29kZQ==');

@$core.Deprecated('Use opsRecordEntryResponseDescriptor instead')
const OpsRecordEntryResponse$json = {
  '1': 'OpsRecordEntryResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `OpsRecordEntryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List opsRecordEntryResponseDescriptor =
    $convert.base64Decode(
        'ChZPcHNSZWNvcmRFbnRyeVJlc3BvbnNlEhIKBGpzb24YASABKAlSBGpzb24=');

@$core.Deprecated('Use noticeFactsRequestDescriptor instead')
const NoticeFactsRequest$json = {
  '1': 'NoticeFactsRequest',
  '2': [
    {'1': 'entry_ids', '3': 1, '4': 3, '5': 9, '10': 'entryIds'},
    {'1': 'correction_ids', '3': 2, '4': 3, '5': 9, '10': 'correctionIds'},
    {'1': 'record_ids', '3': 3, '4': 3, '5': 9, '10': 'recordIds'},
  ],
};

/// Descriptor for `NoticeFactsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List noticeFactsRequestDescriptor = $convert.base64Decode(
    'ChJOb3RpY2VGYWN0c1JlcXVlc3QSGwoJZW50cnlfaWRzGAEgAygJUghlbnRyeUlkcxIlCg5jb3'
    'JyZWN0aW9uX2lkcxgCIAMoCVINY29ycmVjdGlvbklkcxIdCgpyZWNvcmRfaWRzGAMgAygJUgly'
    'ZWNvcmRJZHM=');

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse$json = {
  '1': 'NoticeFactsResponse',
  '2': [
    {
      '1': 'entries',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.credentials.v1.NoticeFactsResponse.Entry',
      '10': 'entries'
    },
    {
      '1': 'corrections',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.skilient.credentials.v1.NoticeFactsResponse.Correction',
      '10': 'corrections'
    },
    {
      '1': 'records',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.skilient.credentials.v1.NoticeFactsResponse.Cv',
      '10': 'records'
    },
  ],
  '3': [
    NoticeFactsResponse_Entry$json,
    NoticeFactsResponse_Correction$json,
    NoticeFactsResponse_Cv$json
  ],
};

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse_Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'kind', '3': 2, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'issuer', '3': 4, '4': 1, '5': 9, '10': 'issuer'},
    {'1': 'code', '3': 5, '4': 1, '5': 9, '10': 'code'},
    {'1': 'date', '3': 6, '4': 1, '5': 9, '10': 'date'},
    {'1': 'corrected', '3': 7, '4': 1, '5': 8, '10': 'corrected'},
    {'1': 'revoke_reason', '3': 8, '4': 1, '5': 9, '10': 'revokeReason'},
    {'1': 'issuer_id', '3': 9, '4': 1, '5': 9, '10': 'issuerId'},
  ],
};

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse_Correction$json = {
  '1': 'Correction',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'note', '3': 2, '4': 1, '5': 9, '10': 'note'},
  ],
};

@$core.Deprecated('Use noticeFactsResponseDescriptor instead')
const NoticeFactsResponse_Cv$json = {
  '1': 'Cv',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'code', '3': 2, '4': 1, '5': 9, '10': 'code'},
    {'1': 'version', '3': 3, '4': 1, '5': 5, '10': 'version'},
  ],
};

/// Descriptor for `NoticeFactsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List noticeFactsResponseDescriptor = $convert.base64Decode(
    'ChNOb3RpY2VGYWN0c1Jlc3BvbnNlEkwKB2VudHJpZXMYASADKAsyMi5za2lsaWVudC5jcmVkZW'
    '50aWFscy52MS5Ob3RpY2VGYWN0c1Jlc3BvbnNlLkVudHJ5UgdlbnRyaWVzElkKC2NvcnJlY3Rp'
    'b25zGAIgAygLMjcuc2tpbGllbnQuY3JlZGVudGlhbHMudjEuTm90aWNlRmFjdHNSZXNwb25zZS'
    '5Db3JyZWN0aW9uUgtjb3JyZWN0aW9ucxJJCgdyZWNvcmRzGAMgAygLMi8uc2tpbGllbnQuY3Jl'
    'ZGVudGlhbHMudjEuTm90aWNlRmFjdHNSZXNwb25zZS5DdlIHcmVjb3JkcxrhAQoFRW50cnkSDg'
    'oCaWQYASABKAlSAmlkEhIKBGtpbmQYAiABKAlSBGtpbmQSFAoFdGl0bGUYAyABKAlSBXRpdGxl'
    'EhYKBmlzc3VlchgEIAEoCVIGaXNzdWVyEhIKBGNvZGUYBSABKAlSBGNvZGUSEgoEZGF0ZRgGIA'
    'EoCVIEZGF0ZRIcCgljb3JyZWN0ZWQYByABKAhSCWNvcnJlY3RlZBIjCg1yZXZva2VfcmVhc29u'
    'GAggASgJUgxyZXZva2VSZWFzb24SGwoJaXNzdWVyX2lkGAkgASgJUghpc3N1ZXJJZBowCgpDb3'
    'JyZWN0aW9uEg4KAmlkGAEgASgJUgJpZBISCgRub3RlGAIgASgJUgRub3RlGkIKAkN2Eg4KAmlk'
    'GAEgASgJUgJpZBISCgRjb2RlGAIgASgJUgRjb2RlEhgKB3ZlcnNpb24YAyABKAVSB3ZlcnNpb2'
    '4=');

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
      '6': '.skilient.credentials.v1.ReportTargetsRequest.Target',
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
    'ChRSZXBvcnRUYXJnZXRzUmVxdWVzdBIbCgl2aWV3ZXJfaWQYASABKAlSCHZpZXdlcklkEk4KB3'
    'RhcmdldHMYAiADKAsyNC5za2lsaWVudC5jcmVkZW50aWFscy52MS5SZXBvcnRUYXJnZXRzUmVx'
    'dWVzdC5UYXJnZXRSB3RhcmdldHMaLAoGVGFyZ2V0EhIKBHR5cGUYASABKAlSBHR5cGUSDgoCaW'
    'QYAiABKAlSAmlk');

@$core.Deprecated('Use reportTargetsResponseDescriptor instead')
const ReportTargetsResponse$json = {
  '1': 'ReportTargetsResponse',
  '2': [
    {
      '1': 'facts',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.credentials.v1.ReportTargetsResponse.Fact',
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
    'ChVSZXBvcnRUYXJnZXRzUmVzcG9uc2USSQoFZmFjdHMYASADKAsyMy5za2lsaWVudC5jcmVkZW'
    '50aWFscy52MS5SZXBvcnRUYXJnZXRzUmVzcG9uc2UuRmFjdFIFZmFjdHMapwEKBEZhY3QSEgoE'
    'dHlwZRgBIAEoCVIEdHlwZRIOCgJpZBgCIAEoCVICaWQSHgoKcmVwb3J0YWJsZRgDIAEoCFIKcm'
    'Vwb3J0YWJsZRIZCghvd25lcl9pZBgEIAEoCVIHb3duZXJJZBIjCg1zbmFwc2hvdF9qc29uGAUg'
    'ASgJUgxzbmFwc2hvdEpzb24SGwoJYXV0aG9yX2lkGAYgASgJUghhdXRob3JJZA==');

@$core.Deprecated('Use appealSubjectsRequestDescriptor instead')
const AppealSubjectsRequest$json = {
  '1': 'AppealSubjectsRequest',
  '2': [
    {
      '1': 'subjects',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.credentials.v1.AppealSubjectsRequest.Subject',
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
    'ChVBcHBlYWxTdWJqZWN0c1JlcXVlc3QSUgoIc3ViamVjdHMYASADKAsyNi5za2lsaWVudC5jcm'
    'VkZW50aWFscy52MS5BcHBlYWxTdWJqZWN0c1JlcXVlc3QuU3ViamVjdFIIc3ViamVjdHMSFwoH'
    'dXNlcl9pZBgCIAEoCVIGdXNlcklkGi0KB1N1YmplY3QSEgoEdHlwZRgBIAEoCVIEdHlwZRIOCg'
    'JpZBgCIAEoCVICaWQ=');

@$core.Deprecated('Use appealSubjectsResponseDescriptor instead')
const AppealSubjectsResponse$json = {
  '1': 'AppealSubjectsResponse',
  '2': [
    {
      '1': 'subjects',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.skilient.credentials.v1.AppealSubjectsResponse.Subject',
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
    'ChZBcHBlYWxTdWJqZWN0c1Jlc3BvbnNlElMKCHN1YmplY3RzGAEgAygLMjcuc2tpbGllbnQuY3'
    'JlZGVudGlhbHMudjEuQXBwZWFsU3ViamVjdHNSZXNwb25zZS5TdWJqZWN0UghzdWJqZWN0cxrI'
    'AQoHU3ViamVjdBISCgR0eXBlGAEgASgJUgR0eXBlEg4KAmlkGAIgASgJUgJpZBIZCghvd25lcl'
    '9pZBgDIAEoCVIHb3duZXJJZBIZCghzdGFmZl9pZBgEIAEoCVIHc3RhZmZJZBIdCgpkZWNpZGVk'
    'X2F0GAUgASgJUglkZWNpZGVkQXQSIQoMZGVjaWRlcl9yb2xlGAYgASgJUgtkZWNpZGVyUm9sZR'
    'IhCgxzdW1tYXJ5X2pzb24YByABKAlSC3N1bW1hcnlKc29u');

@$core.Deprecated('Use recruiterCvRequestDescriptor instead')
const RecruiterCvRequest$json = {
  '1': 'RecruiterCvRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'code', '3': 2, '4': 1, '5': 9, '10': 'code'},
  ],
};

/// Descriptor for `RecruiterCvRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recruiterCvRequestDescriptor = $convert.base64Decode(
    'ChJSZWNydWl0ZXJDdlJlcXVlc3QSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklkEhIKBGNvZGUYAi'
    'ABKAlSBGNvZGU=');

@$core.Deprecated('Use recruiterCvResponseDescriptor instead')
const RecruiterCvResponse$json = {
  '1': 'RecruiterCvResponse',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'cv_json', '3': 2, '4': 1, '5': 9, '10': 'cvJson'},
    {'1': 'latest_code', '3': 3, '4': 1, '5': 9, '10': 'latestCode'},
    {'1': 'shared', '3': 4, '4': 1, '5': 8, '10': 'shared'},
    {'1': 'record_json', '3': 5, '4': 1, '5': 9, '10': 'recordJson'},
  ],
};

/// Descriptor for `RecruiterCvResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recruiterCvResponseDescriptor = $convert.base64Decode(
    'ChNSZWNydWl0ZXJDdlJlc3BvbnNlEhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBIXCgdjdl9qc2'
    '9uGAIgASgJUgZjdkpzb24SHwoLbGF0ZXN0X2NvZGUYAyABKAlSCmxhdGVzdENvZGUSFgoGc2hh'
    'cmVkGAQgASgIUgZzaGFyZWQSHwoLcmVjb3JkX2pzb24YBSABKAlSCnJlY29yZEpzb24=');

@$core.Deprecated('Use checkRateLimitRequestDescriptor instead')
const CheckRateLimitRequest$json = {
  '1': 'CheckRateLimitRequest',
  '2': [
    {'1': 'scope', '3': 1, '4': 1, '5': 9, '10': 'scope'},
    {'1': 'subject_hash', '3': 2, '4': 1, '5': 9, '10': 'subjectHash'},
  ],
};

/// Descriptor for `CheckRateLimitRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkRateLimitRequestDescriptor = $convert.base64Decode(
    'ChVDaGVja1JhdGVMaW1pdFJlcXVlc3QSFAoFc2NvcGUYASABKAlSBXNjb3BlEiEKDHN1YmplY3'
    'RfaGFzaBgCIAEoCVILc3ViamVjdEhhc2g=');

@$core.Deprecated('Use checkRateLimitResponseDescriptor instead')
const CheckRateLimitResponse$json = {
  '1': 'CheckRateLimitResponse',
  '2': [
    {'1': 'allowed', '3': 1, '4': 1, '5': 8, '10': 'allowed'},
  ],
};

/// Descriptor for `CheckRateLimitResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List checkRateLimitResponseDescriptor =
    $convert.base64Decode(
        'ChZDaGVja1JhdGVMaW1pdFJlc3BvbnNlEhgKB2FsbG93ZWQYASABKAhSB2FsbG93ZWQ=');

@$core.Deprecated('Use profileCertificatesRequestDescriptor instead')
const ProfileCertificatesRequest$json = {
  '1': 'ProfileCertificatesRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `ProfileCertificatesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List profileCertificatesRequestDescriptor =
    $convert.base64Decode(
        'ChpQcm9maWxlQ2VydGlmaWNhdGVzUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQ=');

@$core.Deprecated('Use profileCertificatesResponseDescriptor instead')
const ProfileCertificatesResponse$json = {
  '1': 'ProfileCertificatesResponse',
  '2': [
    {'1': 'json', '3': 1, '4': 1, '5': 9, '10': 'json'},
  ],
};

/// Descriptor for `ProfileCertificatesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List profileCertificatesResponseDescriptor =
    $convert.base64Decode(
        'ChtQcm9maWxlQ2VydGlmaWNhdGVzUmVzcG9uc2USEgoEanNvbhgBIAEoCVIEanNvbg==');

@$core.Deprecated('Use startClaimEmailRequestDescriptor instead')
const StartClaimEmailRequest$json = {
  '1': 'StartClaimEmailRequest',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
  ],
};

/// Descriptor for `StartClaimEmailRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startClaimEmailRequestDescriptor =
    $convert.base64Decode(
        'ChZTdGFydENsYWltRW1haWxSZXF1ZXN0EhQKBWVtYWlsGAEgASgJUgVlbWFpbA==');

@$core.Deprecated('Use startClaimEmailResponseDescriptor instead')
const StartClaimEmailResponse$json = {
  '1': 'StartClaimEmailResponse',
  '2': [
    {'1': 'challenge_id', '3': 1, '4': 1, '5': 9, '10': 'challengeId'},
  ],
};

/// Descriptor for `StartClaimEmailResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startClaimEmailResponseDescriptor =
    $convert.base64Decode(
        'ChdTdGFydENsYWltRW1haWxSZXNwb25zZRIhCgxjaGFsbGVuZ2VfaWQYASABKAlSC2NoYWxsZW'
        '5nZUlk');

@$core.Deprecated('Use confirmClaimEmailRequestDescriptor instead')
const ConfirmClaimEmailRequest$json = {
  '1': 'ConfirmClaimEmailRequest',
  '2': [
    {'1': 'challenge_id', '3': 1, '4': 1, '5': 9, '10': 'challengeId'},
    {'1': 'email', '3': 2, '4': 1, '5': 9, '10': 'email'},
    {'1': 'code', '3': 3, '4': 1, '5': 9, '10': 'code'},
  ],
};

/// Descriptor for `ConfirmClaimEmailRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmClaimEmailRequestDescriptor =
    $convert.base64Decode(
        'ChhDb25maXJtQ2xhaW1FbWFpbFJlcXVlc3QSIQoMY2hhbGxlbmdlX2lkGAEgASgJUgtjaGFsbG'
        'VuZ2VJZBIUCgVlbWFpbBgCIAEoCVIFZW1haWwSEgoEY29kZRgDIAEoCVIEY29kZQ==');

@$core.Deprecated('Use confirmClaimEmailResponseDescriptor instead')
const ConfirmClaimEmailResponse$json = {
  '1': 'ConfirmClaimEmailResponse',
  '2': [
    {'1': 'claimed', '3': 1, '4': 1, '5': 5, '10': 'claimed'},
  ],
};

/// Descriptor for `ConfirmClaimEmailResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmClaimEmailResponseDescriptor =
    $convert.base64Decode(
        'ChlDb25maXJtQ2xhaW1FbWFpbFJlc3BvbnNlEhgKB2NsYWltZWQYASABKAVSB2NsYWltZWQ=');

const $core.Map<$core.String, $core.dynamic> CredentialsServiceBase$json = {
  '1': 'CredentialsService',
  '2': [
    {
      '1': 'MyCv',
      '2': '.skilient.credentials.v1.MyCvRequest',
      '3': '.skilient.credentials.v1.MyCvResponse'
    },
    {
      '1': 'CvExportRights',
      '2': '.skilient.credentials.v1.CvExportRightsRequest',
      '3': '.skilient.credentials.v1.CvExportRightsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SaveCvSettings',
      '2': '.skilient.credentials.v1.SaveCvSettingsRequest',
      '3': '.skilient.credentials.v1.SaveCvSettingsResponse'
    },
    {
      '1': 'IssueCv',
      '2': '.skilient.credentials.v1.IssueCvRequest',
      '3': '.skilient.credentials.v1.IssueCvResponse'
    },
    {
      '1': 'RevokeCv',
      '2': '.skilient.credentials.v1.RevokeCvRequest',
      '3': '.skilient.credentials.v1.RevokeCvResponse'
    },
    {
      '1': 'CreateCvShareLink',
      '2': '.skilient.credentials.v1.CreateCvShareLinkRequest',
      '3': '.skilient.credentials.v1.CreateCvShareLinkResponse'
    },
    {
      '1': 'RevokeCvShareLink',
      '2': '.skilient.credentials.v1.RevokeCvShareLinkRequest',
      '3': '.skilient.credentials.v1.RevokeCvShareLinkResponse'
    },
    {
      '1': 'OpenSharedCv',
      '2': '.skilient.credentials.v1.OpenSharedCvRequest',
      '3': '.skilient.credentials.v1.OpenSharedCvResponse'
    },
    {
      '1': 'VerifyCv',
      '2': '.skilient.credentials.v1.VerifyCvRequest',
      '3': '.skilient.credentials.v1.VerifyCvResponse',
      '4': {'34': 1},
    },
    {
      '1': 'RecordCvExport',
      '2': '.skilient.credentials.v1.RecordCvExportRequest',
      '3': '.skilient.credentials.v1.RecordCvExportResponse'
    },
    {
      '1': 'PublicKeys',
      '2': '.skilient.credentials.v1.PublicKeysRequest',
      '3': '.skilient.credentials.v1.PublicKeysResponse',
      '4': {'34': 1},
    },
    {
      '1': 'RequestPdf',
      '2': '.skilient.credentials.v1.RequestPdfRequest',
      '3': '.skilient.credentials.v1.RequestPdfResponse'
    },
    {
      '1': 'PdfStatus',
      '2': '.skilient.credentials.v1.PdfStatusRequest',
      '3': '.skilient.credentials.v1.PdfStatusResponse',
      '4': {'34': 1},
    },
    {
      '1': 'OpsCvRecords',
      '2': '.skilient.credentials.v1.OpsCvRecordsRequest',
      '3': '.skilient.credentials.v1.OpsCvRecordsResponse'
    },
    {
      '1': 'OpsRevokeCv',
      '2': '.skilient.credentials.v1.OpsRevokeCvRequest',
      '3': '.skilient.credentials.v1.OpsRevokeCvResponse'
    },
    {
      '1': 'MyRecord',
      '2': '.skilient.credentials.v1.MyRecordRequest',
      '3': '.skilient.credentials.v1.MyRecordResponse'
    },
    {
      '1': 'SetRecordDisplay',
      '2': '.skilient.credentials.v1.SetRecordDisplayRequest',
      '3': '.skilient.credentials.v1.SetRecordDisplayResponse'
    },
    {
      '1': 'ReportRecordMistake',
      '2': '.skilient.credentials.v1.ReportRecordMistakeRequest',
      '3': '.skilient.credentials.v1.ReportRecordMistakeResponse'
    },
    {
      '1': 'CreateRecordShareLink',
      '2': '.skilient.credentials.v1.CreateRecordShareLinkRequest',
      '3': '.skilient.credentials.v1.CreateRecordShareLinkResponse'
    },
    {
      '1': 'RevokeRecordShareLink',
      '2': '.skilient.credentials.v1.RevokeRecordShareLinkRequest',
      '3': '.skilient.credentials.v1.RevokeRecordShareLinkResponse'
    },
    {
      '1': 'OpenRecordShare',
      '2': '.skilient.credentials.v1.OpenRecordShareRequest',
      '3': '.skilient.credentials.v1.OpenRecordShareResponse'
    },
    {
      '1': 'RecordHighlights',
      '2': '.skilient.credentials.v1.RecordHighlightsRequest',
      '3': '.skilient.credentials.v1.RecordHighlightsResponse'
    },
    {
      '1': 'ProfileCertificates',
      '2': '.skilient.credentials.v1.ProfileCertificatesRequest',
      '3': '.skilient.credentials.v1.ProfileCertificatesResponse',
      '4': {'34': 1},
    },
    {
      '1': 'RecordWaiting',
      '2': '.skilient.credentials.v1.RecordWaitingRequest',
      '3': '.skilient.credentials.v1.RecordWaitingResponse'
    },
    {
      '1': 'ClaimRecordEntries',
      '2': '.skilient.credentials.v1.ClaimRecordEntriesRequest',
      '3': '.skilient.credentials.v1.ClaimRecordEntriesResponse'
    },
    {
      '1': 'StartClaimEmail',
      '2': '.skilient.credentials.v1.StartClaimEmailRequest',
      '3': '.skilient.credentials.v1.StartClaimEmailResponse'
    },
    {
      '1': 'ConfirmClaimEmail',
      '2': '.skilient.credentials.v1.ConfirmClaimEmailRequest',
      '3': '.skilient.credentials.v1.ConfirmClaimEmailResponse'
    },
    {
      '1': 'SaveCvActivities',
      '2': '.skilient.credentials.v1.SaveCvActivitiesRequest',
      '3': '.skilient.credentials.v1.SaveCvActivitiesResponse'
    },
    {
      '1': 'CvActivityOptions',
      '2': '.skilient.credentials.v1.CvActivityOptionsRequest',
      '3': '.skilient.credentials.v1.CvActivityOptionsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'MyEntries',
      '2': '.skilient.credentials.v1.MyEntriesRequest',
      '3': '.skilient.credentials.v1.MyEntriesResponse',
      '4': {'34': 1},
    },
    {
      '1': 'RecordPdfExport',
      '2': '.skilient.credentials.v1.RecordPdfExportRequest',
      '3': '.skilient.credentials.v1.RecordPdfExportResponse'
    },
    {
      '1': 'VerifyRecordEntry',
      '2': '.skilient.credentials.v1.VerifyRecordEntryRequest',
      '3': '.skilient.credentials.v1.VerifyRecordEntryResponse',
      '4': {'34': 1},
    },
    {
      '1': 'VerifyRecordTranscript',
      '2': '.skilient.credentials.v1.VerifyRecordTranscriptRequest',
      '3': '.skilient.credentials.v1.VerifyRecordTranscriptResponse',
      '4': {'34': 1},
    },
    {
      '1': 'SocietyRecordPage',
      '2': '.skilient.credentials.v1.SocietyRecordPageRequest',
      '3': '.skilient.credentials.v1.SocietyRecordPageResponse'
    },
    {
      '1': 'ConfirmRecordEntry',
      '2': '.skilient.credentials.v1.ConfirmRecordEntryRequest',
      '3': '.skilient.credentials.v1.ConfirmRecordEntryResponse'
    },
    {
      '1': 'CorrectRecordEntry',
      '2': '.skilient.credentials.v1.CorrectRecordEntryRequest',
      '3': '.skilient.credentials.v1.CorrectRecordEntryResponse'
    },
    {
      '1': 'DeclineRecordMistake',
      '2': '.skilient.credentials.v1.DeclineRecordMistakeRequest',
      '3': '.skilient.credentials.v1.DeclineRecordMistakeResponse'
    },
    {
      '1': 'RevokeRecordEntry',
      '2': '.skilient.credentials.v1.RevokeRecordEntryRequest',
      '3': '.skilient.credentials.v1.RevokeRecordEntryResponse'
    },
    {
      '1': 'OpsRecordEntry',
      '2': '.skilient.credentials.v1.OpsRecordEntryRequest',
      '3': '.skilient.credentials.v1.OpsRecordEntryResponse'
    },
    {
      '1': 'NoticeFacts',
      '2': '.skilient.credentials.v1.NoticeFactsRequest',
      '3': '.skilient.credentials.v1.NoticeFactsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'ReportTargets',
      '2': '.skilient.credentials.v1.ReportTargetsRequest',
      '3': '.skilient.credentials.v1.ReportTargetsResponse'
    },
    {
      '1': 'AppealSubjects',
      '2': '.skilient.credentials.v1.AppealSubjectsRequest',
      '3': '.skilient.credentials.v1.AppealSubjectsResponse',
      '4': {'34': 1},
    },
    {
      '1': 'RecruiterCv',
      '2': '.skilient.credentials.v1.RecruiterCvRequest',
      '3': '.skilient.credentials.v1.RecruiterCvResponse'
    },
    {
      '1': 'CheckRateLimit',
      '2': '.skilient.credentials.v1.CheckRateLimitRequest',
      '3': '.skilient.credentials.v1.CheckRateLimitResponse'
    },
  ],
};

@$core.Deprecated('Use credentialsServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    CredentialsServiceBase$messageJson = {
  '.skilient.credentials.v1.MyCvRequest': MyCvRequest$json,
  '.skilient.credentials.v1.MyCvResponse': MyCvResponse$json,
  '.skilient.credentials.v1.CvExportRightsRequest': CvExportRightsRequest$json,
  '.skilient.credentials.v1.CvExportRightsResponse':
      CvExportRightsResponse$json,
  '.skilient.credentials.v1.SaveCvSettingsRequest': SaveCvSettingsRequest$json,
  '.skilient.credentials.v1.SaveCvSettingsResponse':
      SaveCvSettingsResponse$json,
  '.skilient.credentials.v1.IssueCvRequest': IssueCvRequest$json,
  '.skilient.credentials.v1.IssueCvResponse': IssueCvResponse$json,
  '.skilient.credentials.v1.RevokeCvRequest': RevokeCvRequest$json,
  '.skilient.credentials.v1.RevokeCvResponse': RevokeCvResponse$json,
  '.skilient.credentials.v1.CreateCvShareLinkRequest':
      CreateCvShareLinkRequest$json,
  '.skilient.credentials.v1.CreateCvShareLinkResponse':
      CreateCvShareLinkResponse$json,
  '.skilient.credentials.v1.RevokeCvShareLinkRequest':
      RevokeCvShareLinkRequest$json,
  '.skilient.credentials.v1.RevokeCvShareLinkResponse':
      RevokeCvShareLinkResponse$json,
  '.skilient.credentials.v1.OpenSharedCvRequest': OpenSharedCvRequest$json,
  '.skilient.credentials.v1.OpenSharedCvResponse': OpenSharedCvResponse$json,
  '.skilient.credentials.v1.VerifyCvRequest': VerifyCvRequest$json,
  '.skilient.credentials.v1.VerifyCvResponse': VerifyCvResponse$json,
  '.skilient.credentials.v1.RecordCvExportRequest': RecordCvExportRequest$json,
  '.skilient.credentials.v1.RecordCvExportResponse':
      RecordCvExportResponse$json,
  '.skilient.credentials.v1.PublicKeysRequest': PublicKeysRequest$json,
  '.skilient.credentials.v1.PublicKeysResponse': PublicKeysResponse$json,
  '.skilient.credentials.v1.RequestPdfRequest': RequestPdfRequest$json,
  '.skilient.credentials.v1.RequestPdfResponse': RequestPdfResponse$json,
  '.skilient.credentials.v1.PdfStatusRequest': PdfStatusRequest$json,
  '.skilient.credentials.v1.PdfStatusResponse': PdfStatusResponse$json,
  '.skilient.credentials.v1.OpsCvRecordsRequest': OpsCvRecordsRequest$json,
  '.skilient.credentials.v1.OpsCvRecordsResponse': OpsCvRecordsResponse$json,
  '.skilient.credentials.v1.OpsRevokeCvRequest': OpsRevokeCvRequest$json,
  '.skilient.credentials.v1.OpsRevokeCvResponse': OpsRevokeCvResponse$json,
  '.skilient.credentials.v1.MyRecordRequest': MyRecordRequest$json,
  '.skilient.credentials.v1.MyRecordResponse': MyRecordResponse$json,
  '.skilient.credentials.v1.SetRecordDisplayRequest':
      SetRecordDisplayRequest$json,
  '.skilient.credentials.v1.SetRecordDisplayResponse':
      SetRecordDisplayResponse$json,
  '.skilient.credentials.v1.ReportRecordMistakeRequest':
      ReportRecordMistakeRequest$json,
  '.skilient.credentials.v1.ReportRecordMistakeResponse':
      ReportRecordMistakeResponse$json,
  '.skilient.credentials.v1.CreateRecordShareLinkRequest':
      CreateRecordShareLinkRequest$json,
  '.skilient.credentials.v1.CreateRecordShareLinkResponse':
      CreateRecordShareLinkResponse$json,
  '.skilient.credentials.v1.RevokeRecordShareLinkRequest':
      RevokeRecordShareLinkRequest$json,
  '.skilient.credentials.v1.RevokeRecordShareLinkResponse':
      RevokeRecordShareLinkResponse$json,
  '.skilient.credentials.v1.OpenRecordShareRequest':
      OpenRecordShareRequest$json,
  '.skilient.credentials.v1.OpenRecordShareResponse':
      OpenRecordShareResponse$json,
  '.skilient.credentials.v1.RecordHighlightsRequest':
      RecordHighlightsRequest$json,
  '.skilient.credentials.v1.RecordHighlightsResponse':
      RecordHighlightsResponse$json,
  '.skilient.credentials.v1.ProfileCertificatesRequest':
      ProfileCertificatesRequest$json,
  '.skilient.credentials.v1.ProfileCertificatesResponse':
      ProfileCertificatesResponse$json,
  '.skilient.credentials.v1.RecordWaitingRequest': RecordWaitingRequest$json,
  '.skilient.credentials.v1.RecordWaitingResponse': RecordWaitingResponse$json,
  '.skilient.credentials.v1.ClaimRecordEntriesRequest':
      ClaimRecordEntriesRequest$json,
  '.skilient.credentials.v1.ClaimRecordEntriesResponse':
      ClaimRecordEntriesResponse$json,
  '.skilient.credentials.v1.StartClaimEmailRequest':
      StartClaimEmailRequest$json,
  '.skilient.credentials.v1.StartClaimEmailResponse':
      StartClaimEmailResponse$json,
  '.skilient.credentials.v1.ConfirmClaimEmailRequest':
      ConfirmClaimEmailRequest$json,
  '.skilient.credentials.v1.ConfirmClaimEmailResponse':
      ConfirmClaimEmailResponse$json,
  '.skilient.credentials.v1.SaveCvActivitiesRequest':
      SaveCvActivitiesRequest$json,
  '.skilient.credentials.v1.SaveCvActivitiesResponse':
      SaveCvActivitiesResponse$json,
  '.skilient.credentials.v1.CvActivityOptionsRequest':
      CvActivityOptionsRequest$json,
  '.skilient.credentials.v1.CvActivityOptionsResponse':
      CvActivityOptionsResponse$json,
  '.skilient.credentials.v1.MyEntriesRequest': MyEntriesRequest$json,
  '.skilient.credentials.v1.MyEntriesResponse': MyEntriesResponse$json,
  '.skilient.credentials.v1.MyEntriesResponse.Entry':
      MyEntriesResponse_Entry$json,
  '.skilient.credentials.v1.RecordPdfExportRequest':
      RecordPdfExportRequest$json,
  '.skilient.credentials.v1.RecordPdfExportResponse':
      RecordPdfExportResponse$json,
  '.skilient.credentials.v1.VerifyRecordEntryRequest':
      VerifyRecordEntryRequest$json,
  '.skilient.credentials.v1.VerifyRecordEntryResponse':
      VerifyRecordEntryResponse$json,
  '.skilient.credentials.v1.VerifyRecordTranscriptRequest':
      VerifyRecordTranscriptRequest$json,
  '.skilient.credentials.v1.VerifyRecordTranscriptResponse':
      VerifyRecordTranscriptResponse$json,
  '.skilient.credentials.v1.SocietyRecordPageRequest':
      SocietyRecordPageRequest$json,
  '.skilient.credentials.v1.SocietyRecordPageResponse':
      SocietyRecordPageResponse$json,
  '.skilient.credentials.v1.ConfirmRecordEntryRequest':
      ConfirmRecordEntryRequest$json,
  '.skilient.credentials.v1.ConfirmRecordEntryResponse':
      ConfirmRecordEntryResponse$json,
  '.skilient.credentials.v1.CorrectRecordEntryRequest':
      CorrectRecordEntryRequest$json,
  '.skilient.credentials.v1.CorrectRecordEntryResponse':
      CorrectRecordEntryResponse$json,
  '.skilient.credentials.v1.DeclineRecordMistakeRequest':
      DeclineRecordMistakeRequest$json,
  '.skilient.credentials.v1.DeclineRecordMistakeResponse':
      DeclineRecordMistakeResponse$json,
  '.skilient.credentials.v1.RevokeRecordEntryRequest':
      RevokeRecordEntryRequest$json,
  '.skilient.credentials.v1.RevokeRecordEntryResponse':
      RevokeRecordEntryResponse$json,
  '.skilient.credentials.v1.OpsRecordEntryRequest': OpsRecordEntryRequest$json,
  '.skilient.credentials.v1.OpsRecordEntryResponse':
      OpsRecordEntryResponse$json,
  '.skilient.credentials.v1.NoticeFactsRequest': NoticeFactsRequest$json,
  '.skilient.credentials.v1.NoticeFactsResponse': NoticeFactsResponse$json,
  '.skilient.credentials.v1.NoticeFactsResponse.Entry':
      NoticeFactsResponse_Entry$json,
  '.skilient.credentials.v1.NoticeFactsResponse.Correction':
      NoticeFactsResponse_Correction$json,
  '.skilient.credentials.v1.NoticeFactsResponse.Cv':
      NoticeFactsResponse_Cv$json,
  '.skilient.credentials.v1.ReportTargetsRequest': ReportTargetsRequest$json,
  '.skilient.credentials.v1.ReportTargetsRequest.Target':
      ReportTargetsRequest_Target$json,
  '.skilient.credentials.v1.ReportTargetsResponse': ReportTargetsResponse$json,
  '.skilient.credentials.v1.ReportTargetsResponse.Fact':
      ReportTargetsResponse_Fact$json,
  '.skilient.credentials.v1.AppealSubjectsRequest': AppealSubjectsRequest$json,
  '.skilient.credentials.v1.AppealSubjectsRequest.Subject':
      AppealSubjectsRequest_Subject$json,
  '.skilient.credentials.v1.AppealSubjectsResponse':
      AppealSubjectsResponse$json,
  '.skilient.credentials.v1.AppealSubjectsResponse.Subject':
      AppealSubjectsResponse_Subject$json,
  '.skilient.credentials.v1.RecruiterCvRequest': RecruiterCvRequest$json,
  '.skilient.credentials.v1.RecruiterCvResponse': RecruiterCvResponse$json,
  '.skilient.credentials.v1.CheckRateLimitRequest': CheckRateLimitRequest$json,
  '.skilient.credentials.v1.CheckRateLimitResponse':
      CheckRateLimitResponse$json,
};

/// Descriptor for `CredentialsService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List credentialsServiceDescriptor = $convert.base64Decode(
    'ChJDcmVkZW50aWFsc1NlcnZpY2USUwoETXlDdhIkLnNraWxpZW50LmNyZWRlbnRpYWxzLnYxLk'
    '15Q3ZSZXF1ZXN0GiUuc2tpbGllbnQuY3JlZGVudGlhbHMudjEuTXlDdlJlc3BvbnNlEnYKDkN2'
    'RXhwb3J0UmlnaHRzEi4uc2tpbGllbnQuY3JlZGVudGlhbHMudjEuQ3ZFeHBvcnRSaWdodHNSZX'
    'F1ZXN0Gi8uc2tpbGllbnQuY3JlZGVudGlhbHMudjEuQ3ZFeHBvcnRSaWdodHNSZXNwb25zZSID'
    'kAIBEnEKDlNhdmVDdlNldHRpbmdzEi4uc2tpbGllbnQuY3JlZGVudGlhbHMudjEuU2F2ZUN2U2'
    'V0dGluZ3NSZXF1ZXN0Gi8uc2tpbGllbnQuY3JlZGVudGlhbHMudjEuU2F2ZUN2U2V0dGluZ3NS'
    'ZXNwb25zZRJcCgdJc3N1ZUN2Eicuc2tpbGllbnQuY3JlZGVudGlhbHMudjEuSXNzdWVDdlJlcX'
    'Vlc3QaKC5za2lsaWVudC5jcmVkZW50aWFscy52MS5Jc3N1ZUN2UmVzcG9uc2USXwoIUmV2b2tl'
    'Q3YSKC5za2lsaWVudC5jcmVkZW50aWFscy52MS5SZXZva2VDdlJlcXVlc3QaKS5za2lsaWVudC'
    '5jcmVkZW50aWFscy52MS5SZXZva2VDdlJlc3BvbnNlEnoKEUNyZWF0ZUN2U2hhcmVMaW5rEjEu'
    'c2tpbGllbnQuY3JlZGVudGlhbHMudjEuQ3JlYXRlQ3ZTaGFyZUxpbmtSZXF1ZXN0GjIuc2tpbG'
    'llbnQuY3JlZGVudGlhbHMudjEuQ3JlYXRlQ3ZTaGFyZUxpbmtSZXNwb25zZRJ6ChFSZXZva2VD'
    'dlNoYXJlTGluaxIxLnNraWxpZW50LmNyZWRlbnRpYWxzLnYxLlJldm9rZUN2U2hhcmVMaW5rUm'
    'VxdWVzdBoyLnNraWxpZW50LmNyZWRlbnRpYWxzLnYxLlJldm9rZUN2U2hhcmVMaW5rUmVzcG9u'
    'c2USawoMT3BlblNoYXJlZEN2Eiwuc2tpbGllbnQuY3JlZGVudGlhbHMudjEuT3BlblNoYXJlZE'
    'N2UmVxdWVzdBotLnNraWxpZW50LmNyZWRlbnRpYWxzLnYxLk9wZW5TaGFyZWRDdlJlc3BvbnNl'
    'EmQKCFZlcmlmeUN2Eiguc2tpbGllbnQuY3JlZGVudGlhbHMudjEuVmVyaWZ5Q3ZSZXF1ZXN0Gi'
    'kuc2tpbGllbnQuY3JlZGVudGlhbHMudjEuVmVyaWZ5Q3ZSZXNwb25zZSIDkAIBEnEKDlJlY29y'
    'ZEN2RXhwb3J0Ei4uc2tpbGllbnQuY3JlZGVudGlhbHMudjEuUmVjb3JkQ3ZFeHBvcnRSZXF1ZX'
    'N0Gi8uc2tpbGllbnQuY3JlZGVudGlhbHMudjEuUmVjb3JkQ3ZFeHBvcnRSZXNwb25zZRJqCgpQ'
    'dWJsaWNLZXlzEiouc2tpbGllbnQuY3JlZGVudGlhbHMudjEuUHVibGljS2V5c1JlcXVlc3QaKy'
    '5za2lsaWVudC5jcmVkZW50aWFscy52MS5QdWJsaWNLZXlzUmVzcG9uc2UiA5ACARJlCgpSZXF1'
    'ZXN0UGRmEiouc2tpbGllbnQuY3JlZGVudGlhbHMudjEuUmVxdWVzdFBkZlJlcXVlc3QaKy5za2'
    'lsaWVudC5jcmVkZW50aWFscy52MS5SZXF1ZXN0UGRmUmVzcG9uc2USZwoJUGRmU3RhdHVzEiku'
    'c2tpbGllbnQuY3JlZGVudGlhbHMudjEuUGRmU3RhdHVzUmVxdWVzdBoqLnNraWxpZW50LmNyZW'
    'RlbnRpYWxzLnYxLlBkZlN0YXR1c1Jlc3BvbnNlIgOQAgESawoMT3BzQ3ZSZWNvcmRzEiwuc2tp'
    'bGllbnQuY3JlZGVudGlhbHMudjEuT3BzQ3ZSZWNvcmRzUmVxdWVzdBotLnNraWxpZW50LmNyZW'
    'RlbnRpYWxzLnYxLk9wc0N2UmVjb3Jkc1Jlc3BvbnNlEmgKC09wc1Jldm9rZUN2Eisuc2tpbGll'
    'bnQuY3JlZGVudGlhbHMudjEuT3BzUmV2b2tlQ3ZSZXF1ZXN0Giwuc2tpbGllbnQuY3JlZGVudG'
    'lhbHMudjEuT3BzUmV2b2tlQ3ZSZXNwb25zZRJfCghNeVJlY29yZBIoLnNraWxpZW50LmNyZWRl'
    'bnRpYWxzLnYxLk15UmVjb3JkUmVxdWVzdBopLnNraWxpZW50LmNyZWRlbnRpYWxzLnYxLk15Um'
    'Vjb3JkUmVzcG9uc2USdwoQU2V0UmVjb3JkRGlzcGxheRIwLnNraWxpZW50LmNyZWRlbnRpYWxz'
    'LnYxLlNldFJlY29yZERpc3BsYXlSZXF1ZXN0GjEuc2tpbGllbnQuY3JlZGVudGlhbHMudjEuU2'
    'V0UmVjb3JkRGlzcGxheVJlc3BvbnNlEoABChNSZXBvcnRSZWNvcmRNaXN0YWtlEjMuc2tpbGll'
    'bnQuY3JlZGVudGlhbHMudjEuUmVwb3J0UmVjb3JkTWlzdGFrZVJlcXVlc3QaNC5za2lsaWVudC'
    '5jcmVkZW50aWFscy52MS5SZXBvcnRSZWNvcmRNaXN0YWtlUmVzcG9uc2UShgEKFUNyZWF0ZVJl'
    'Y29yZFNoYXJlTGluaxI1LnNraWxpZW50LmNyZWRlbnRpYWxzLnYxLkNyZWF0ZVJlY29yZFNoYX'
    'JlTGlua1JlcXVlc3QaNi5za2lsaWVudC5jcmVkZW50aWFscy52MS5DcmVhdGVSZWNvcmRTaGFy'
    'ZUxpbmtSZXNwb25zZRKGAQoVUmV2b2tlUmVjb3JkU2hhcmVMaW5rEjUuc2tpbGllbnQuY3JlZG'
    'VudGlhbHMudjEuUmV2b2tlUmVjb3JkU2hhcmVMaW5rUmVxdWVzdBo2LnNraWxpZW50LmNyZWRl'
    'bnRpYWxzLnYxLlJldm9rZVJlY29yZFNoYXJlTGlua1Jlc3BvbnNlEnQKD09wZW5SZWNvcmRTaG'
    'FyZRIvLnNraWxpZW50LmNyZWRlbnRpYWxzLnYxLk9wZW5SZWNvcmRTaGFyZVJlcXVlc3QaMC5z'
    'a2lsaWVudC5jcmVkZW50aWFscy52MS5PcGVuUmVjb3JkU2hhcmVSZXNwb25zZRJ3ChBSZWNvcm'
    'RIaWdobGlnaHRzEjAuc2tpbGllbnQuY3JlZGVudGlhbHMudjEuUmVjb3JkSGlnaGxpZ2h0c1Jl'
    'cXVlc3QaMS5za2lsaWVudC5jcmVkZW50aWFscy52MS5SZWNvcmRIaWdobGlnaHRzUmVzcG9uc2'
    'UShQEKE1Byb2ZpbGVDZXJ0aWZpY2F0ZXMSMy5za2lsaWVudC5jcmVkZW50aWFscy52MS5Qcm9m'
    'aWxlQ2VydGlmaWNhdGVzUmVxdWVzdBo0LnNraWxpZW50LmNyZWRlbnRpYWxzLnYxLlByb2ZpbG'
    'VDZXJ0aWZpY2F0ZXNSZXNwb25zZSIDkAIBEm4KDVJlY29yZFdhaXRpbmcSLS5za2lsaWVudC5j'
    'cmVkZW50aWFscy52MS5SZWNvcmRXYWl0aW5nUmVxdWVzdBouLnNraWxpZW50LmNyZWRlbnRpYW'
    'xzLnYxLlJlY29yZFdhaXRpbmdSZXNwb25zZRJ9ChJDbGFpbVJlY29yZEVudHJpZXMSMi5za2ls'
    'aWVudC5jcmVkZW50aWFscy52MS5DbGFpbVJlY29yZEVudHJpZXNSZXF1ZXN0GjMuc2tpbGllbn'
    'QuY3JlZGVudGlhbHMudjEuQ2xhaW1SZWNvcmRFbnRyaWVzUmVzcG9uc2USdAoPU3RhcnRDbGFp'
    'bUVtYWlsEi8uc2tpbGllbnQuY3JlZGVudGlhbHMudjEuU3RhcnRDbGFpbUVtYWlsUmVxdWVzdB'
    'owLnNraWxpZW50LmNyZWRlbnRpYWxzLnYxLlN0YXJ0Q2xhaW1FbWFpbFJlc3BvbnNlEnoKEUNv'
    'bmZpcm1DbGFpbUVtYWlsEjEuc2tpbGllbnQuY3JlZGVudGlhbHMudjEuQ29uZmlybUNsYWltRW'
    '1haWxSZXF1ZXN0GjIuc2tpbGllbnQuY3JlZGVudGlhbHMudjEuQ29uZmlybUNsYWltRW1haWxS'
    'ZXNwb25zZRJ3ChBTYXZlQ3ZBY3Rpdml0aWVzEjAuc2tpbGllbnQuY3JlZGVudGlhbHMudjEuU2'
    'F2ZUN2QWN0aXZpdGllc1JlcXVlc3QaMS5za2lsaWVudC5jcmVkZW50aWFscy52MS5TYXZlQ3ZB'
    'Y3Rpdml0aWVzUmVzcG9uc2USfwoRQ3ZBY3Rpdml0eU9wdGlvbnMSMS5za2lsaWVudC5jcmVkZW'
    '50aWFscy52MS5DdkFjdGl2aXR5T3B0aW9uc1JlcXVlc3QaMi5za2lsaWVudC5jcmVkZW50aWFs'
    'cy52MS5DdkFjdGl2aXR5T3B0aW9uc1Jlc3BvbnNlIgOQAgESZwoJTXlFbnRyaWVzEikuc2tpbG'
    'llbnQuY3JlZGVudGlhbHMudjEuTXlFbnRyaWVzUmVxdWVzdBoqLnNraWxpZW50LmNyZWRlbnRp'
    'YWxzLnYxLk15RW50cmllc1Jlc3BvbnNlIgOQAgESdAoPUmVjb3JkUGRmRXhwb3J0Ei8uc2tpbG'
    'llbnQuY3JlZGVudGlhbHMudjEuUmVjb3JkUGRmRXhwb3J0UmVxdWVzdBowLnNraWxpZW50LmNy'
    'ZWRlbnRpYWxzLnYxLlJlY29yZFBkZkV4cG9ydFJlc3BvbnNlEn8KEVZlcmlmeVJlY29yZEVudH'
    'J5EjEuc2tpbGllbnQuY3JlZGVudGlhbHMudjEuVmVyaWZ5UmVjb3JkRW50cnlSZXF1ZXN0GjIu'
    'c2tpbGllbnQuY3JlZGVudGlhbHMudjEuVmVyaWZ5UmVjb3JkRW50cnlSZXNwb25zZSIDkAIBEo'
    '4BChZWZXJpZnlSZWNvcmRUcmFuc2NyaXB0EjYuc2tpbGllbnQuY3JlZGVudGlhbHMudjEuVmVy'
    'aWZ5UmVjb3JkVHJhbnNjcmlwdFJlcXVlc3QaNy5za2lsaWVudC5jcmVkZW50aWFscy52MS5WZX'
    'JpZnlSZWNvcmRUcmFuc2NyaXB0UmVzcG9uc2UiA5ACARJ6ChFTb2NpZXR5UmVjb3JkUGFnZRIx'
    'LnNraWxpZW50LmNyZWRlbnRpYWxzLnYxLlNvY2lldHlSZWNvcmRQYWdlUmVxdWVzdBoyLnNraW'
    'xpZW50LmNyZWRlbnRpYWxzLnYxLlNvY2lldHlSZWNvcmRQYWdlUmVzcG9uc2USfQoSQ29uZmly'
    'bVJlY29yZEVudHJ5EjIuc2tpbGllbnQuY3JlZGVudGlhbHMudjEuQ29uZmlybVJlY29yZEVudH'
    'J5UmVxdWVzdBozLnNraWxpZW50LmNyZWRlbnRpYWxzLnYxLkNvbmZpcm1SZWNvcmRFbnRyeVJl'
    'c3BvbnNlEn0KEkNvcnJlY3RSZWNvcmRFbnRyeRIyLnNraWxpZW50LmNyZWRlbnRpYWxzLnYxLk'
    'NvcnJlY3RSZWNvcmRFbnRyeVJlcXVlc3QaMy5za2lsaWVudC5jcmVkZW50aWFscy52MS5Db3Jy'
    'ZWN0UmVjb3JkRW50cnlSZXNwb25zZRKDAQoURGVjbGluZVJlY29yZE1pc3Rha2USNC5za2lsaW'
    'VudC5jcmVkZW50aWFscy52MS5EZWNsaW5lUmVjb3JkTWlzdGFrZVJlcXVlc3QaNS5za2lsaWVu'
    'dC5jcmVkZW50aWFscy52MS5EZWNsaW5lUmVjb3JkTWlzdGFrZVJlc3BvbnNlEnoKEVJldm9rZV'
    'JlY29yZEVudHJ5EjEuc2tpbGllbnQuY3JlZGVudGlhbHMudjEuUmV2b2tlUmVjb3JkRW50cnlS'
    'ZXF1ZXN0GjIuc2tpbGllbnQuY3JlZGVudGlhbHMudjEuUmV2b2tlUmVjb3JkRW50cnlSZXNwb2'
    '5zZRJxCg5PcHNSZWNvcmRFbnRyeRIuLnNraWxpZW50LmNyZWRlbnRpYWxzLnYxLk9wc1JlY29y'
    'ZEVudHJ5UmVxdWVzdBovLnNraWxpZW50LmNyZWRlbnRpYWxzLnYxLk9wc1JlY29yZEVudHJ5Um'
    'VzcG9uc2USbQoLTm90aWNlRmFjdHMSKy5za2lsaWVudC5jcmVkZW50aWFscy52MS5Ob3RpY2VG'
    'YWN0c1JlcXVlc3QaLC5za2lsaWVudC5jcmVkZW50aWFscy52MS5Ob3RpY2VGYWN0c1Jlc3Bvbn'
    'NlIgOQAgESbgoNUmVwb3J0VGFyZ2V0cxItLnNraWxpZW50LmNyZWRlbnRpYWxzLnYxLlJlcG9y'
    'dFRhcmdldHNSZXF1ZXN0Gi4uc2tpbGllbnQuY3JlZGVudGlhbHMudjEuUmVwb3J0VGFyZ2V0c1'
    'Jlc3BvbnNlEnYKDkFwcGVhbFN1YmplY3RzEi4uc2tpbGllbnQuY3JlZGVudGlhbHMudjEuQXBw'
    'ZWFsU3ViamVjdHNSZXF1ZXN0Gi8uc2tpbGllbnQuY3JlZGVudGlhbHMudjEuQXBwZWFsU3Viam'
    'VjdHNSZXNwb25zZSIDkAIBEmgKC1JlY3J1aXRlckN2Eisuc2tpbGllbnQuY3JlZGVudGlhbHMu'
    'djEuUmVjcnVpdGVyQ3ZSZXF1ZXN0Giwuc2tpbGllbnQuY3JlZGVudGlhbHMudjEuUmVjcnVpdG'
    'VyQ3ZSZXNwb25zZRJxCg5DaGVja1JhdGVMaW1pdBIuLnNraWxpZW50LmNyZWRlbnRpYWxzLnYx'
    'LkNoZWNrUmF0ZUxpbWl0UmVxdWVzdBovLnNraWxpZW50LmNyZWRlbnRpYWxzLnYxLkNoZWNrUm'
    'F0ZUxpbWl0UmVzcG9uc2U=');
