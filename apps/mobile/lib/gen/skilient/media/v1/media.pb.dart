// This is a generated file - do not edit.
//
// Generated from skilient/media/v1/media.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class CreateUploadRequest extends $pb.GeneratedMessage {
  factory CreateUploadRequest({
    $core.String? bucket,
    $core.String? mime,
    $fixnum.Int64? bytes,
    $core.String? folder,
  }) {
    final result = CreateUploadRequest._();
    if (bucket != null) result.bucket = bucket;
    if (mime != null) result.mime = mime;
    if (bytes != null) result.bytes = bytes;
    if (folder != null) result.folder = folder;
    return result;
  }

  CreateUploadRequest._();

  factory CreateUploadRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateUploadRequest()..mergeFromBuffer(data, registry);
  factory CreateUploadRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateUploadRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateUploadRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.media.v1'),
      createEmptyInstance: CreateUploadRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'bucket')
    ..aOS(2, _omitFieldNames ? '' : 'mime')
    ..aInt64(3, _omitFieldNames ? '' : 'bytes')
    ..aOS(4, _omitFieldNames ? '' : 'folder')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateUploadRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateUploadRequest copyWith(void Function(CreateUploadRequest) updates) =>
      super.copyWith((message) => updates(message as CreateUploadRequest))
          as CreateUploadRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CreateUploadRequest() / CreateUploadRequest.new instead')
  static CreateUploadRequest create() => CreateUploadRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateUploadRequest._();
  @$core.override
  CreateUploadRequest createEmptyInstance() => CreateUploadRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateUploadRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateUploadRequest>(
          CreateUploadRequest.$_createMessage);
  static CreateUploadRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get bucket => $_getSZ(0);
  @$pb.TagNumber(1)
  set bucket($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBucket() => $_has(0);
  @$pb.TagNumber(1)
  void clearBucket() => $_clearField(1);

  /// image/webp or application/pdf, as the bucket allows.
  @$pb.TagNumber(2)
  $core.String get mime => $_getSZ(1);
  @$pb.TagNumber(2)
  set mime($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMime() => $_has(1);
  @$pb.TagNumber(2)
  void clearMime() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get bytes => $_getI64(2);
  @$pb.TagNumber(3)
  set bytes($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBytes() => $_has(2);
  @$pb.TagNumber(3)
  void clearBytes() => $_clearField(3);

  /// Group buckets only (a chat thread, `event/registration` for receipts, a society, an organisation or a
  /// university); the others use the uploader's folder.
  @$pb.TagNumber(4)
  $core.String get folder => $_getSZ(3);
  @$pb.TagNumber(4)
  set folder($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasFolder() => $_has(3);
  @$pb.TagNumber(4)
  void clearFolder() => $_clearField(4);
}

class CreateUploadResponse extends $pb.GeneratedMessage {
  factory CreateUploadResponse({
    $core.String? path,
    $core.String? url,
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? headers,
    $core.String? expiresAt,
  }) {
    final result = CreateUploadResponse._();
    if (path != null) result.path = path;
    if (url != null) result.url = url;
    if (headers != null) result.headers.addEntries(headers);
    if (expiresAt != null) result.expiresAt = expiresAt;
    return result;
  }

  CreateUploadResponse._();

  factory CreateUploadResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateUploadResponse()..mergeFromBuffer(data, registry);
  factory CreateUploadResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateUploadResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateUploadResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.media.v1'),
      createEmptyInstance: CreateUploadResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aOS(2, _omitFieldNames ? '' : 'url')
    ..m<$core.String, $core.String>(3, _omitFieldNames ? '' : 'headers',
        entryClassName: 'CreateUploadResponse.HeadersEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('skilient.media.v1'))
    ..aOS(4, _omitFieldNames ? '' : 'expiresAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateUploadResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateUploadResponse copyWith(void Function(CreateUploadResponse) updates) =>
      super.copyWith((message) => updates(message as CreateUploadResponse))
          as CreateUploadResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateUploadResponse() / CreateUploadResponse.new instead')
  static CreateUploadResponse create() => CreateUploadResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreateUploadResponse._();
  @$core.override
  CreateUploadResponse createEmptyInstance() => CreateUploadResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateUploadResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateUploadResponse>(
          CreateUploadResponse.$_createMessage);
  static CreateUploadResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get url => $_getSZ(1);
  @$pb.TagNumber(2)
  set url($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUrl() => $_has(1);
  @$pb.TagNumber(2)
  void clearUrl() => $_clearField(2);

  /// Headers the PUT must send.
  @$pb.TagNumber(3)
  $pb.PbMap<$core.String, $core.String> get headers => $_getMap(2);

  @$pb.TagNumber(4)
  $core.String get expiresAt => $_getSZ(3);
  @$pb.TagNumber(4)
  set expiresAt($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasExpiresAt() => $_has(3);
  @$pb.TagNumber(4)
  void clearExpiresAt() => $_clearField(4);
}

class PutFileRequest extends $pb.GeneratedMessage {
  factory PutFileRequest({
    $core.String? bucket,
    $core.String? path,
    $core.String? ownerId,
    $core.String? mime,
    $core.List<$core.int>? data,
  }) {
    final result = PutFileRequest._();
    if (bucket != null) result.bucket = bucket;
    if (path != null) result.path = path;
    if (ownerId != null) result.ownerId = ownerId;
    if (mime != null) result.mime = mime;
    if (data != null) result.data = data;
    return result;
  }

  PutFileRequest._();

  factory PutFileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PutFileRequest()..mergeFromBuffer(data, registry);
  factory PutFileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PutFileRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PutFileRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.media.v1'),
      createEmptyInstance: PutFileRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'bucket')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOS(3, _omitFieldNames ? '' : 'ownerId')
    ..aOS(4, _omitFieldNames ? '' : 'mime')
    ..a<$core.List<$core.int>>(
        5, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PutFileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PutFileRequest copyWith(void Function(PutFileRequest) updates) =>
      super.copyWith((message) => updates(message as PutFileRequest))
          as PutFileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PutFileRequest() / PutFileRequest.new instead')
  static PutFileRequest create() => PutFileRequest._();
  static $pb.GeneratedMessage $_createMessage() => PutFileRequest._();
  @$core.override
  PutFileRequest createEmptyInstance() => PutFileRequest._();
  @$core.pragma('dart2js:noInline')
  static PutFileRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PutFileRequest>(
          PutFileRequest.$_createMessage);
  static PutFileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get bucket => $_getSZ(0);
  @$pb.TagNumber(1)
  set bucket($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBucket() => $_has(0);
  @$pb.TagNumber(1)
  void clearBucket() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get ownerId => $_getSZ(2);
  @$pb.TagNumber(3)
  set ownerId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOwnerId() => $_has(2);
  @$pb.TagNumber(3)
  void clearOwnerId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get mime => $_getSZ(3);
  @$pb.TagNumber(4)
  set mime($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMime() => $_has(3);
  @$pb.TagNumber(4)
  void clearMime() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.List<$core.int> get data => $_getN(4);
  @$pb.TagNumber(5)
  set data($core.List<$core.int> value) => $_setBytes(4, value);
  @$pb.TagNumber(5)
  $core.bool hasData() => $_has(4);
  @$pb.TagNumber(5)
  void clearData() => $_clearField(5);
}

class PutFileResponse extends $pb.GeneratedMessage {
  factory PutFileResponse() => PutFileResponse._();

  PutFileResponse._();

  factory PutFileResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PutFileResponse()..mergeFromBuffer(data, registry);
  factory PutFileResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PutFileResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PutFileResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.media.v1'),
      createEmptyInstance: PutFileResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PutFileResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PutFileResponse copyWith(void Function(PutFileResponse) updates) =>
      super.copyWith((message) => updates(message as PutFileResponse))
          as PutFileResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PutFileResponse() / PutFileResponse.new instead')
  static PutFileResponse create() => PutFileResponse._();
  static $pb.GeneratedMessage $_createMessage() => PutFileResponse._();
  @$core.override
  PutFileResponse createEmptyInstance() => PutFileResponse._();
  @$core.pragma('dart2js:noInline')
  static PutFileResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PutFileResponse>(
          PutFileResponse.$_createMessage);
  static PutFileResponse? _defaultInstance;
}

class CheckFilesRequest extends $pb.GeneratedMessage {
  factory CheckFilesRequest({
    $core.String? bucket,
    $core.Iterable<$core.String>? paths,
  }) {
    final result = CheckFilesRequest._();
    if (bucket != null) result.bucket = bucket;
    if (paths != null) result.paths.addAll(paths);
    return result;
  }

  CheckFilesRequest._();

  factory CheckFilesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckFilesRequest()..mergeFromBuffer(data, registry);
  factory CheckFilesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckFilesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckFilesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.media.v1'),
      createEmptyInstance: CheckFilesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'bucket')
    ..pPS(2, _omitFieldNames ? '' : 'paths')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckFilesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckFilesRequest copyWith(void Function(CheckFilesRequest) updates) =>
      super.copyWith((message) => updates(message as CheckFilesRequest))
          as CheckFilesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CheckFilesRequest() / CheckFilesRequest.new instead')
  static CheckFilesRequest create() => CheckFilesRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckFilesRequest._();
  @$core.override
  CheckFilesRequest createEmptyInstance() => CheckFilesRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckFilesRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CheckFilesRequest>(
          CheckFilesRequest.$_createMessage);
  static CheckFilesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get bucket => $_getSZ(0);
  @$pb.TagNumber(1)
  set bucket($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBucket() => $_has(0);
  @$pb.TagNumber(1)
  void clearBucket() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get paths => $_getList(1);
}

class CheckFilesResponse_File extends $pb.GeneratedMessage {
  factory CheckFilesResponse_File({
    $core.String? path,
    $core.bool? stored,
    $core.String? ownerId,
    $core.String? mime,
    $fixnum.Int64? bytes,
  }) {
    final result = CheckFilesResponse_File._();
    if (path != null) result.path = path;
    if (stored != null) result.stored = stored;
    if (ownerId != null) result.ownerId = ownerId;
    if (mime != null) result.mime = mime;
    if (bytes != null) result.bytes = bytes;
    return result;
  }

  CheckFilesResponse_File._();

  factory CheckFilesResponse_File.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckFilesResponse_File()..mergeFromBuffer(data, registry);
  factory CheckFilesResponse_File.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckFilesResponse_File()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckFilesResponse.File',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.media.v1'),
      createEmptyInstance: CheckFilesResponse_File.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aOB(2, _omitFieldNames ? '' : 'stored')
    ..aOS(3, _omitFieldNames ? '' : 'ownerId')
    ..aOS(4, _omitFieldNames ? '' : 'mime')
    ..aInt64(5, _omitFieldNames ? '' : 'bytes')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckFilesResponse_File clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckFilesResponse_File copyWith(
          void Function(CheckFilesResponse_File) updates) =>
      super.copyWith((message) => updates(message as CheckFilesResponse_File))
          as CheckFilesResponse_File;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckFilesResponse_File() / CheckFilesResponse_File.new instead')
  static CheckFilesResponse_File create() => CheckFilesResponse_File._();
  static $pb.GeneratedMessage $_createMessage() => CheckFilesResponse_File._();
  @$core.override
  CheckFilesResponse_File createEmptyInstance() => CheckFilesResponse_File._();
  @$core.pragma('dart2js:noInline')
  static CheckFilesResponse_File getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckFilesResponse_File>(
          CheckFilesResponse_File.$_createMessage);
  static CheckFilesResponse_File? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  /// False: no such file (never uploaded, or deleted).
  @$pb.TagNumber(2)
  $core.bool get stored => $_getBF(1);
  @$pb.TagNumber(2)
  set stored($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStored() => $_has(1);
  @$pb.TagNumber(2)
  void clearStored() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get ownerId => $_getSZ(2);
  @$pb.TagNumber(3)
  set ownerId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOwnerId() => $_has(2);
  @$pb.TagNumber(3)
  void clearOwnerId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get mime => $_getSZ(3);
  @$pb.TagNumber(4)
  set mime($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMime() => $_has(3);
  @$pb.TagNumber(4)
  void clearMime() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get bytes => $_getI64(4);
  @$pb.TagNumber(5)
  set bytes($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBytes() => $_has(4);
  @$pb.TagNumber(5)
  void clearBytes() => $_clearField(5);
}

class CheckFilesResponse extends $pb.GeneratedMessage {
  factory CheckFilesResponse({
    $core.Iterable<CheckFilesResponse_File>? files,
  }) {
    final result = CheckFilesResponse._();
    if (files != null) result.files.addAll(files);
    return result;
  }

  CheckFilesResponse._();

  factory CheckFilesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckFilesResponse()..mergeFromBuffer(data, registry);
  factory CheckFilesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckFilesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckFilesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.media.v1'),
      createEmptyInstance: CheckFilesResponse.$_createMessage)
    ..pPM<CheckFilesResponse_File>(1, _omitFieldNames ? '' : 'files',
        subBuilder: CheckFilesResponse_File.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckFilesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckFilesResponse copyWith(void Function(CheckFilesResponse) updates) =>
      super.copyWith((message) => updates(message as CheckFilesResponse))
          as CheckFilesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CheckFilesResponse() / CheckFilesResponse.new instead')
  static CheckFilesResponse create() => CheckFilesResponse._();
  static $pb.GeneratedMessage $_createMessage() => CheckFilesResponse._();
  @$core.override
  CheckFilesResponse createEmptyInstance() => CheckFilesResponse._();
  @$core.pragma('dart2js:noInline')
  static CheckFilesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckFilesResponse>(
          CheckFilesResponse.$_createMessage);
  static CheckFilesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<CheckFilesResponse_File> get files => $_getList(0);
}

class DownloadLinksRequest extends $pb.GeneratedMessage {
  factory DownloadLinksRequest({
    $core.String? bucket,
    $core.Iterable<$core.String>? paths,
    $core.int? ttlSeconds,
  }) {
    final result = DownloadLinksRequest._();
    if (bucket != null) result.bucket = bucket;
    if (paths != null) result.paths.addAll(paths);
    if (ttlSeconds != null) result.ttlSeconds = ttlSeconds;
    return result;
  }

  DownloadLinksRequest._();

  factory DownloadLinksRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DownloadLinksRequest()..mergeFromBuffer(data, registry);
  factory DownloadLinksRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DownloadLinksRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DownloadLinksRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.media.v1'),
      createEmptyInstance: DownloadLinksRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'bucket')
    ..pPS(2, _omitFieldNames ? '' : 'paths')
    ..aI(3, _omitFieldNames ? '' : 'ttlSeconds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DownloadLinksRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DownloadLinksRequest copyWith(void Function(DownloadLinksRequest) updates) =>
      super.copyWith((message) => updates(message as DownloadLinksRequest))
          as DownloadLinksRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DownloadLinksRequest() / DownloadLinksRequest.new instead')
  static DownloadLinksRequest create() => DownloadLinksRequest._();
  static $pb.GeneratedMessage $_createMessage() => DownloadLinksRequest._();
  @$core.override
  DownloadLinksRequest createEmptyInstance() => DownloadLinksRequest._();
  @$core.pragma('dart2js:noInline')
  static DownloadLinksRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DownloadLinksRequest>(
          DownloadLinksRequest.$_createMessage);
  static DownloadLinksRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get bucket => $_getSZ(0);
  @$pb.TagNumber(1)
  set bucket($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBucket() => $_has(0);
  @$pb.TagNumber(1)
  void clearBucket() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get paths => $_getList(1);

  /// 60 to 3600; 0 means 600.
  @$pb.TagNumber(3)
  $core.int get ttlSeconds => $_getIZ(2);
  @$pb.TagNumber(3)
  set ttlSeconds($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTtlSeconds() => $_has(2);
  @$pb.TagNumber(3)
  void clearTtlSeconds() => $_clearField(3);
}

class DownloadLinksResponse_Link extends $pb.GeneratedMessage {
  factory DownloadLinksResponse_Link({
    $core.String? path,
    $core.String? url,
  }) {
    final result = DownloadLinksResponse_Link._();
    if (path != null) result.path = path;
    if (url != null) result.url = url;
    return result;
  }

  DownloadLinksResponse_Link._();

  factory DownloadLinksResponse_Link.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DownloadLinksResponse_Link()..mergeFromBuffer(data, registry);
  factory DownloadLinksResponse_Link.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DownloadLinksResponse_Link()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DownloadLinksResponse.Link',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.media.v1'),
      createEmptyInstance: DownloadLinksResponse_Link.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aOS(2, _omitFieldNames ? '' : 'url')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DownloadLinksResponse_Link clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DownloadLinksResponse_Link copyWith(
          void Function(DownloadLinksResponse_Link) updates) =>
      super.copyWith(
              (message) => updates(message as DownloadLinksResponse_Link))
          as DownloadLinksResponse_Link;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DownloadLinksResponse_Link() / DownloadLinksResponse_Link.new instead')
  static DownloadLinksResponse_Link create() => DownloadLinksResponse_Link._();
  static $pb.GeneratedMessage $_createMessage() =>
      DownloadLinksResponse_Link._();
  @$core.override
  DownloadLinksResponse_Link createEmptyInstance() =>
      DownloadLinksResponse_Link._();
  @$core.pragma('dart2js:noInline')
  static DownloadLinksResponse_Link getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DownloadLinksResponse_Link>(
          DownloadLinksResponse_Link.$_createMessage);
  static DownloadLinksResponse_Link? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get url => $_getSZ(1);
  @$pb.TagNumber(2)
  set url($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUrl() => $_has(1);
  @$pb.TagNumber(2)
  void clearUrl() => $_clearField(2);
}

class DownloadLinksResponse extends $pb.GeneratedMessage {
  factory DownloadLinksResponse({
    $core.Iterable<DownloadLinksResponse_Link>? links,
  }) {
    final result = DownloadLinksResponse._();
    if (links != null) result.links.addAll(links);
    return result;
  }

  DownloadLinksResponse._();

  factory DownloadLinksResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DownloadLinksResponse()..mergeFromBuffer(data, registry);
  factory DownloadLinksResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DownloadLinksResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DownloadLinksResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.media.v1'),
      createEmptyInstance: DownloadLinksResponse.$_createMessage)
    ..pPM<DownloadLinksResponse_Link>(1, _omitFieldNames ? '' : 'links',
        subBuilder: DownloadLinksResponse_Link.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DownloadLinksResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DownloadLinksResponse copyWith(
          void Function(DownloadLinksResponse) updates) =>
      super.copyWith((message) => updates(message as DownloadLinksResponse))
          as DownloadLinksResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DownloadLinksResponse() / DownloadLinksResponse.new instead')
  static DownloadLinksResponse create() => DownloadLinksResponse._();
  static $pb.GeneratedMessage $_createMessage() => DownloadLinksResponse._();
  @$core.override
  DownloadLinksResponse createEmptyInstance() => DownloadLinksResponse._();
  @$core.pragma('dart2js:noInline')
  static DownloadLinksResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DownloadLinksResponse>(
          DownloadLinksResponse.$_createMessage);
  static DownloadLinksResponse? _defaultInstance;

  /// Only the paths the caller may read that are stored.
  @$pb.TagNumber(1)
  $pb.PbList<DownloadLinksResponse_Link> get links => $_getList(0);
}

class StorageUsageRequest extends $pb.GeneratedMessage {
  factory StorageUsageRequest() => StorageUsageRequest._();

  StorageUsageRequest._();

  factory StorageUsageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StorageUsageRequest()..mergeFromBuffer(data, registry);
  factory StorageUsageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StorageUsageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StorageUsageRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.media.v1'),
      createEmptyInstance: StorageUsageRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StorageUsageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StorageUsageRequest copyWith(void Function(StorageUsageRequest) updates) =>
      super.copyWith((message) => updates(message as StorageUsageRequest))
          as StorageUsageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use StorageUsageRequest() / StorageUsageRequest.new instead')
  static StorageUsageRequest create() => StorageUsageRequest._();
  static $pb.GeneratedMessage $_createMessage() => StorageUsageRequest._();
  @$core.override
  StorageUsageRequest createEmptyInstance() => StorageUsageRequest._();
  @$core.pragma('dart2js:noInline')
  static StorageUsageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StorageUsageRequest>(
          StorageUsageRequest.$_createMessage);
  static StorageUsageRequest? _defaultInstance;
}

class StorageUsageResponse_Bucket extends $pb.GeneratedMessage {
  factory StorageUsageResponse_Bucket({
    $core.String? bucket,
    $fixnum.Int64? objects,
    $fixnum.Int64? bytes,
  }) {
    final result = StorageUsageResponse_Bucket._();
    if (bucket != null) result.bucket = bucket;
    if (objects != null) result.objects = objects;
    if (bytes != null) result.bytes = bytes;
    return result;
  }

  StorageUsageResponse_Bucket._();

  factory StorageUsageResponse_Bucket.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StorageUsageResponse_Bucket()..mergeFromBuffer(data, registry);
  factory StorageUsageResponse_Bucket.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StorageUsageResponse_Bucket()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StorageUsageResponse.Bucket',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.media.v1'),
      createEmptyInstance: StorageUsageResponse_Bucket.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'bucket')
    ..aInt64(2, _omitFieldNames ? '' : 'objects')
    ..aInt64(3, _omitFieldNames ? '' : 'bytes')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StorageUsageResponse_Bucket clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StorageUsageResponse_Bucket copyWith(
          void Function(StorageUsageResponse_Bucket) updates) =>
      super.copyWith(
              (message) => updates(message as StorageUsageResponse_Bucket))
          as StorageUsageResponse_Bucket;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StorageUsageResponse_Bucket() / StorageUsageResponse_Bucket.new instead')
  static StorageUsageResponse_Bucket create() =>
      StorageUsageResponse_Bucket._();
  static $pb.GeneratedMessage $_createMessage() =>
      StorageUsageResponse_Bucket._();
  @$core.override
  StorageUsageResponse_Bucket createEmptyInstance() =>
      StorageUsageResponse_Bucket._();
  @$core.pragma('dart2js:noInline')
  static StorageUsageResponse_Bucket getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StorageUsageResponse_Bucket>(
          StorageUsageResponse_Bucket.$_createMessage);
  static StorageUsageResponse_Bucket? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get bucket => $_getSZ(0);
  @$pb.TagNumber(1)
  set bucket($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBucket() => $_has(0);
  @$pb.TagNumber(1)
  void clearBucket() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get objects => $_getI64(1);
  @$pb.TagNumber(2)
  set objects($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasObjects() => $_has(1);
  @$pb.TagNumber(2)
  void clearObjects() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get bytes => $_getI64(2);
  @$pb.TagNumber(3)
  set bytes($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBytes() => $_has(2);
  @$pb.TagNumber(3)
  void clearBytes() => $_clearField(3);
}

class StorageUsageResponse extends $pb.GeneratedMessage {
  factory StorageUsageResponse({
    $core.Iterable<StorageUsageResponse_Bucket>? buckets,
    $fixnum.Int64? quotaBytes,
  }) {
    final result = StorageUsageResponse._();
    if (buckets != null) result.buckets.addAll(buckets);
    if (quotaBytes != null) result.quotaBytes = quotaBytes;
    return result;
  }

  StorageUsageResponse._();

  factory StorageUsageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StorageUsageResponse()..mergeFromBuffer(data, registry);
  factory StorageUsageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StorageUsageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StorageUsageResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.media.v1'),
      createEmptyInstance: StorageUsageResponse.$_createMessage)
    ..pPM<StorageUsageResponse_Bucket>(1, _omitFieldNames ? '' : 'buckets',
        subBuilder: StorageUsageResponse_Bucket.$_createMessage)
    ..aInt64(2, _omitFieldNames ? '' : 'quotaBytes')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StorageUsageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StorageUsageResponse copyWith(void Function(StorageUsageResponse) updates) =>
      super.copyWith((message) => updates(message as StorageUsageResponse))
          as StorageUsageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StorageUsageResponse() / StorageUsageResponse.new instead')
  static StorageUsageResponse create() => StorageUsageResponse._();
  static $pb.GeneratedMessage $_createMessage() => StorageUsageResponse._();
  @$core.override
  StorageUsageResponse createEmptyInstance() => StorageUsageResponse._();
  @$core.pragma('dart2js:noInline')
  static StorageUsageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StorageUsageResponse>(
          StorageUsageResponse.$_createMessage);
  static StorageUsageResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<StorageUsageResponse_Bucket> get buckets => $_getList(0);

  @$pb.TagNumber(2)
  $fixnum.Int64 get quotaBytes => $_getI64(1);
  @$pb.TagNumber(2)
  set quotaBytes($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQuotaBytes() => $_has(1);
  @$pb.TagNumber(2)
  void clearQuotaBytes() => $_clearField(2);
}

/// media: signed upload and download links, one row per file with its owner and bucket, the file checks other
/// services make before they attach a file (content's posts, messaging's chat images, community's proofs, media
/// and receipts, work's credentials and venture updates, credentials' CV exports), private buckets readable only by
/// their owner or by whoever the owning service allows, and deleting unused files (the storage-cleanup rules, one
/// per bucket) (docs/azure/prd.md, "Platform services"; docs/azure/media-function-bins.md). Image re-encoding stays
/// in web at the floor; media signs and records.
///
/// A path is `<folder>/<uuid>.<webp|pdf>` (event receipts: `<event>/<registration>/<uuid>.<ext>`). For the buckets
/// people own, the first folder is the uploader; for chat images, receipts and the group buckets it is the group,
/// and the owning service checks the group when it attaches the file (CheckFiles returns the uploader).
class MediaServiceApi {
  final $pb.RpcClient _client;

  MediaServiceApi(this._client);

  /// CreateUpload: a signed link to PUT one file (web, as the uploader). The reply is not kept for retries.
  $async.Future<CreateUploadResponse> createUpload(
          $pb.ClientContext? ctx, CreateUploadRequest request) =>
      _client.invoke<CreateUploadResponse>(
          ctx, 'MediaService', 'CreateUpload', request, CreateUploadResponse());

  /// PutFile: a service stores bytes it made (credentials' render job). Owner and path come from the caller.
  $async.Future<PutFileResponse> putFile(
          $pb.ClientContext? ctx, PutFileRequest request) =>
      _client.invoke<PutFileResponse>(
          ctx, 'MediaService', 'PutFile', request, PutFileResponse());

  /// CheckFiles: what media knows about files (owner, type, size, stored); a file uploaded since its link was made
  /// is confirmed against the store first. Services only. At most 50 paths.
  $async.Future<CheckFilesResponse> checkFiles(
          $pb.ClientContext? ctx, CheckFilesRequest request) =>
      _client.invoke<CheckFilesResponse>(
          ctx, 'MediaService', 'CheckFiles', request, CheckFilesResponse());

  /// DownloadLinks: signed links to read files. Web: only the caller's own files of a private bucket (public
  /// buckets: anyone). Services: any file, for readers they have authorised. At most 50 paths. One database trip.
  $async.Future<DownloadLinksResponse> downloadLinks(
          $pb.ClientContext? ctx, DownloadLinksRequest request) =>
      _client.invoke<DownloadLinksResponse>(ctx, 'MediaService',
          'DownloadLinks', request, DownloadLinksResponse());

  /// StorageUsage: files and bytes per bucket (staff with two-factor). One database trip.
  $async.Future<StorageUsageResponse> storageUsage(
          $pb.ClientContext? ctx, StorageUsageRequest request) =>
      _client.invoke<StorageUsageResponse>(
          ctx, 'MediaService', 'StorageUsage', request, StorageUsageResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
