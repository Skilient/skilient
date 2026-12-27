// This is a generated file - do not edit.
//
// Generated from skilient/community/v1/community.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class SocietyNameCheckRequest extends $pb.GeneratedMessage {
  factory SocietyNameCheckRequest({
    $core.String? name,
  }) {
    final result = SocietyNameCheckRequest._();
    if (name != null) result.name = name;
    return result;
  }

  SocietyNameCheckRequest._();

  factory SocietyNameCheckRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyNameCheckRequest()..mergeFromBuffer(data, registry);
  factory SocietyNameCheckRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyNameCheckRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyNameCheckRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SocietyNameCheckRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyNameCheckRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyNameCheckRequest copyWith(
          void Function(SocietyNameCheckRequest) updates) =>
      super.copyWith((message) => updates(message as SocietyNameCheckRequest))
          as SocietyNameCheckRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SocietyNameCheckRequest() / SocietyNameCheckRequest.new instead')
  static SocietyNameCheckRequest create() => SocietyNameCheckRequest._();
  static $pb.GeneratedMessage $_createMessage() => SocietyNameCheckRequest._();
  @$core.override
  SocietyNameCheckRequest createEmptyInstance() => SocietyNameCheckRequest._();
  @$core.pragma('dart2js:noInline')
  static SocietyNameCheckRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyNameCheckRequest>(
          SocietyNameCheckRequest.$_createMessage);
  static SocietyNameCheckRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);
}

class SocietyNameCheckResponse extends $pb.GeneratedMessage {
  factory SocietyNameCheckResponse({
    $core.String? json,
  }) {
    final result = SocietyNameCheckResponse._();
    if (json != null) result.json = json;
    return result;
  }

  SocietyNameCheckResponse._();

  factory SocietyNameCheckResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyNameCheckResponse()..mergeFromBuffer(data, registry);
  factory SocietyNameCheckResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyNameCheckResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyNameCheckResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SocietyNameCheckResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyNameCheckResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyNameCheckResponse copyWith(
          void Function(SocietyNameCheckResponse) updates) =>
      super.copyWith((message) => updates(message as SocietyNameCheckResponse))
          as SocietyNameCheckResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SocietyNameCheckResponse() / SocietyNameCheckResponse.new instead')
  static SocietyNameCheckResponse create() => SocietyNameCheckResponse._();
  static $pb.GeneratedMessage $_createMessage() => SocietyNameCheckResponse._();
  @$core.override
  SocietyNameCheckResponse createEmptyInstance() =>
      SocietyNameCheckResponse._();
  @$core.pragma('dart2js:noInline')
  static SocietyNameCheckResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyNameCheckResponse>(
          SocietyNameCheckResponse.$_createMessage);
  static SocietyNameCheckResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class RequestSocietyRequest extends $pb.GeneratedMessage {
  factory RequestSocietyRequest({
    $core.String? name,
    $core.String? category,
    $core.String? about,
    $core.String? proofPath,
    $core.String? proofUrl,
    $core.bool? officeBearer,
  }) {
    final result = RequestSocietyRequest._();
    if (name != null) result.name = name;
    if (category != null) result.category = category;
    if (about != null) result.about = about;
    if (proofPath != null) result.proofPath = proofPath;
    if (proofUrl != null) result.proofUrl = proofUrl;
    if (officeBearer != null) result.officeBearer = officeBearer;
    return result;
  }

  RequestSocietyRequest._();

  factory RequestSocietyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestSocietyRequest()..mergeFromBuffer(data, registry);
  factory RequestSocietyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestSocietyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestSocietyRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: RequestSocietyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'category')
    ..aOS(3, _omitFieldNames ? '' : 'about')
    ..aOS(4, _omitFieldNames ? '' : 'proofPath')
    ..aOS(5, _omitFieldNames ? '' : 'proofUrl')
    ..aOB(6, _omitFieldNames ? '' : 'officeBearer')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestSocietyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestSocietyRequest copyWith(
          void Function(RequestSocietyRequest) updates) =>
      super.copyWith((message) => updates(message as RequestSocietyRequest))
          as RequestSocietyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RequestSocietyRequest() / RequestSocietyRequest.new instead')
  static RequestSocietyRequest create() => RequestSocietyRequest._();
  static $pb.GeneratedMessage $_createMessage() => RequestSocietyRequest._();
  @$core.override
  RequestSocietyRequest createEmptyInstance() => RequestSocietyRequest._();
  @$core.pragma('dart2js:noInline')
  static RequestSocietyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestSocietyRequest>(
          RequestSocietyRequest.$_createMessage);
  static RequestSocietyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get category => $_getSZ(1);
  @$pb.TagNumber(2)
  set category($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCategory() => $_has(1);
  @$pb.TagNumber(2)
  void clearCategory() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get about => $_getSZ(2);
  @$pb.TagNumber(3)
  set about($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAbout() => $_has(2);
  @$pb.TagNumber(3)
  void clearAbout() => $_clearField(3);

  /// society-documents/{user}/{uuid}.pdf|webp, uploaded through media.
  @$pb.TagNumber(4)
  $core.String get proofPath => $_getSZ(3);
  @$pb.TagNumber(4)
  set proofPath($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasProofPath() => $_has(3);
  @$pb.TagNumber(4)
  void clearProofPath() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get proofUrl => $_getSZ(4);
  @$pb.TagNumber(5)
  set proofUrl($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasProofUrl() => $_has(4);
  @$pb.TagNumber(5)
  void clearProofUrl() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get officeBearer => $_getBF(5);
  @$pb.TagNumber(6)
  set officeBearer($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasOfficeBearer() => $_has(5);
  @$pb.TagNumber(6)
  void clearOfficeBearer() => $_clearField(6);
}

class RequestSocietyResponse extends $pb.GeneratedMessage {
  factory RequestSocietyResponse({
    $core.String? societyId,
  }) {
    final result = RequestSocietyResponse._();
    if (societyId != null) result.societyId = societyId;
    return result;
  }

  RequestSocietyResponse._();

  factory RequestSocietyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestSocietyResponse()..mergeFromBuffer(data, registry);
  factory RequestSocietyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestSocietyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestSocietyResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: RequestSocietyResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestSocietyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestSocietyResponse copyWith(
          void Function(RequestSocietyResponse) updates) =>
      super.copyWith((message) => updates(message as RequestSocietyResponse))
          as RequestSocietyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RequestSocietyResponse() / RequestSocietyResponse.new instead')
  static RequestSocietyResponse create() => RequestSocietyResponse._();
  static $pb.GeneratedMessage $_createMessage() => RequestSocietyResponse._();
  @$core.override
  RequestSocietyResponse createEmptyInstance() => RequestSocietyResponse._();
  @$core.pragma('dart2js:noInline')
  static RequestSocietyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestSocietyResponse>(
          RequestSocietyResponse.$_createMessage);
  static RequestSocietyResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);
}

class ResubmitSocietyRequest extends $pb.GeneratedMessage {
  factory ResubmitSocietyRequest({
    $core.String? societyId,
    $core.String? about,
    $core.String? category,
    $core.String? proofPath,
    $core.String? proofUrl,
  }) {
    final result = ResubmitSocietyRequest._();
    if (societyId != null) result.societyId = societyId;
    if (about != null) result.about = about;
    if (category != null) result.category = category;
    if (proofPath != null) result.proofPath = proofPath;
    if (proofUrl != null) result.proofUrl = proofUrl;
    return result;
  }

  ResubmitSocietyRequest._();

  factory ResubmitSocietyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResubmitSocietyRequest()..mergeFromBuffer(data, registry);
  factory ResubmitSocietyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResubmitSocietyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResubmitSocietyRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ResubmitSocietyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..aOS(2, _omitFieldNames ? '' : 'about')
    ..aOS(3, _omitFieldNames ? '' : 'category')
    ..aOS(4, _omitFieldNames ? '' : 'proofPath')
    ..aOS(5, _omitFieldNames ? '' : 'proofUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResubmitSocietyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResubmitSocietyRequest copyWith(
          void Function(ResubmitSocietyRequest) updates) =>
      super.copyWith((message) => updates(message as ResubmitSocietyRequest))
          as ResubmitSocietyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResubmitSocietyRequest() / ResubmitSocietyRequest.new instead')
  static ResubmitSocietyRequest create() => ResubmitSocietyRequest._();
  static $pb.GeneratedMessage $_createMessage() => ResubmitSocietyRequest._();
  @$core.override
  ResubmitSocietyRequest createEmptyInstance() => ResubmitSocietyRequest._();
  @$core.pragma('dart2js:noInline')
  static ResubmitSocietyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResubmitSocietyRequest>(
          ResubmitSocietyRequest.$_createMessage);
  static ResubmitSocietyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get about => $_getSZ(1);
  @$pb.TagNumber(2)
  set about($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAbout() => $_has(1);
  @$pb.TagNumber(2)
  void clearAbout() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get category => $_getSZ(2);
  @$pb.TagNumber(3)
  set category($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCategory() => $_has(2);
  @$pb.TagNumber(3)
  void clearCategory() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get proofPath => $_getSZ(3);
  @$pb.TagNumber(4)
  set proofPath($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasProofPath() => $_has(3);
  @$pb.TagNumber(4)
  void clearProofPath() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get proofUrl => $_getSZ(4);
  @$pb.TagNumber(5)
  set proofUrl($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasProofUrl() => $_has(4);
  @$pb.TagNumber(5)
  void clearProofUrl() => $_clearField(5);
}

class ResubmitSocietyResponse extends $pb.GeneratedMessage {
  factory ResubmitSocietyResponse() => ResubmitSocietyResponse._();

  ResubmitSocietyResponse._();

  factory ResubmitSocietyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResubmitSocietyResponse()..mergeFromBuffer(data, registry);
  factory ResubmitSocietyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResubmitSocietyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResubmitSocietyResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ResubmitSocietyResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResubmitSocietyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResubmitSocietyResponse copyWith(
          void Function(ResubmitSocietyResponse) updates) =>
      super.copyWith((message) => updates(message as ResubmitSocietyResponse))
          as ResubmitSocietyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResubmitSocietyResponse() / ResubmitSocietyResponse.new instead')
  static ResubmitSocietyResponse create() => ResubmitSocietyResponse._();
  static $pb.GeneratedMessage $_createMessage() => ResubmitSocietyResponse._();
  @$core.override
  ResubmitSocietyResponse createEmptyInstance() => ResubmitSocietyResponse._();
  @$core.pragma('dart2js:noInline')
  static ResubmitSocietyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResubmitSocietyResponse>(
          ResubmitSocietyResponse.$_createMessage);
  static ResubmitSocietyResponse? _defaultInstance;
}

class MySocietyRequestsRequest extends $pb.GeneratedMessage {
  factory MySocietyRequestsRequest() => MySocietyRequestsRequest._();

  MySocietyRequestsRequest._();

  factory MySocietyRequestsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySocietyRequestsRequest()..mergeFromBuffer(data, registry);
  factory MySocietyRequestsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySocietyRequestsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MySocietyRequestsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: MySocietyRequestsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySocietyRequestsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySocietyRequestsRequest copyWith(
          void Function(MySocietyRequestsRequest) updates) =>
      super.copyWith((message) => updates(message as MySocietyRequestsRequest))
          as MySocietyRequestsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MySocietyRequestsRequest() / MySocietyRequestsRequest.new instead')
  static MySocietyRequestsRequest create() => MySocietyRequestsRequest._();
  static $pb.GeneratedMessage $_createMessage() => MySocietyRequestsRequest._();
  @$core.override
  MySocietyRequestsRequest createEmptyInstance() =>
      MySocietyRequestsRequest._();
  @$core.pragma('dart2js:noInline')
  static MySocietyRequestsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MySocietyRequestsRequest>(
          MySocietyRequestsRequest.$_createMessage);
  static MySocietyRequestsRequest? _defaultInstance;
}

class MySocietyRequestsResponse extends $pb.GeneratedMessage {
  factory MySocietyRequestsResponse({
    $core.String? json,
  }) {
    final result = MySocietyRequestsResponse._();
    if (json != null) result.json = json;
    return result;
  }

  MySocietyRequestsResponse._();

  factory MySocietyRequestsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySocietyRequestsResponse()..mergeFromBuffer(data, registry);
  factory MySocietyRequestsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySocietyRequestsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MySocietyRequestsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: MySocietyRequestsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySocietyRequestsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySocietyRequestsResponse copyWith(
          void Function(MySocietyRequestsResponse) updates) =>
      super.copyWith((message) => updates(message as MySocietyRequestsResponse))
          as MySocietyRequestsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MySocietyRequestsResponse() / MySocietyRequestsResponse.new instead')
  static MySocietyRequestsResponse create() => MySocietyRequestsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      MySocietyRequestsResponse._();
  @$core.override
  MySocietyRequestsResponse createEmptyInstance() =>
      MySocietyRequestsResponse._();
  @$core.pragma('dart2js:noInline')
  static MySocietyRequestsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MySocietyRequestsResponse>(
          MySocietyRequestsResponse.$_createMessage);
  static MySocietyRequestsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class SetSocietyImagesRequest extends $pb.GeneratedMessage {
  factory SetSocietyImagesRequest({
    $core.String? societyId,
    $core.String? logoPath,
    $core.String? coverPath,
  }) {
    final result = SetSocietyImagesRequest._();
    if (societyId != null) result.societyId = societyId;
    if (logoPath != null) result.logoPath = logoPath;
    if (coverPath != null) result.coverPath = coverPath;
    return result;
  }

  SetSocietyImagesRequest._();

  factory SetSocietyImagesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetSocietyImagesRequest()..mergeFromBuffer(data, registry);
  factory SetSocietyImagesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetSocietyImagesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetSocietyImagesRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SetSocietyImagesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..aOS(2, _omitFieldNames ? '' : 'logoPath')
    ..aOS(3, _omitFieldNames ? '' : 'coverPath')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetSocietyImagesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetSocietyImagesRequest copyWith(
          void Function(SetSocietyImagesRequest) updates) =>
      super.copyWith((message) => updates(message as SetSocietyImagesRequest))
          as SetSocietyImagesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetSocietyImagesRequest() / SetSocietyImagesRequest.new instead')
  static SetSocietyImagesRequest create() => SetSocietyImagesRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetSocietyImagesRequest._();
  @$core.override
  SetSocietyImagesRequest createEmptyInstance() => SetSocietyImagesRequest._();
  @$core.pragma('dart2js:noInline')
  static SetSocietyImagesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetSocietyImagesRequest>(
          SetSocietyImagesRequest.$_createMessage);
  static SetSocietyImagesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get logoPath => $_getSZ(1);
  @$pb.TagNumber(2)
  set logoPath($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLogoPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearLogoPath() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get coverPath => $_getSZ(2);
  @$pb.TagNumber(3)
  set coverPath($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCoverPath() => $_has(2);
  @$pb.TagNumber(3)
  void clearCoverPath() => $_clearField(3);
}

class SetSocietyImagesResponse extends $pb.GeneratedMessage {
  factory SetSocietyImagesResponse() => SetSocietyImagesResponse._();

  SetSocietyImagesResponse._();

  factory SetSocietyImagesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetSocietyImagesResponse()..mergeFromBuffer(data, registry);
  factory SetSocietyImagesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetSocietyImagesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetSocietyImagesResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SetSocietyImagesResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetSocietyImagesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetSocietyImagesResponse copyWith(
          void Function(SetSocietyImagesResponse) updates) =>
      super.copyWith((message) => updates(message as SetSocietyImagesResponse))
          as SetSocietyImagesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetSocietyImagesResponse() / SetSocietyImagesResponse.new instead')
  static SetSocietyImagesResponse create() => SetSocietyImagesResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetSocietyImagesResponse._();
  @$core.override
  SetSocietyImagesResponse createEmptyInstance() =>
      SetSocietyImagesResponse._();
  @$core.pragma('dart2js:noInline')
  static SetSocietyImagesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetSocietyImagesResponse>(
          SetSocietyImagesResponse.$_createMessage);
  static SetSocietyImagesResponse? _defaultInstance;
}

class UpdateSocietyRequest extends $pb.GeneratedMessage {
  factory UpdateSocietyRequest({
    $core.String? societyId,
    $core.String? about,
    $core.String? category,
  }) {
    final result = UpdateSocietyRequest._();
    if (societyId != null) result.societyId = societyId;
    if (about != null) result.about = about;
    if (category != null) result.category = category;
    return result;
  }

  UpdateSocietyRequest._();

  factory UpdateSocietyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateSocietyRequest()..mergeFromBuffer(data, registry);
  factory UpdateSocietyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateSocietyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateSocietyRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: UpdateSocietyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..aOS(2, _omitFieldNames ? '' : 'about')
    ..aOS(3, _omitFieldNames ? '' : 'category')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateSocietyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateSocietyRequest copyWith(void Function(UpdateSocietyRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateSocietyRequest))
          as UpdateSocietyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateSocietyRequest() / UpdateSocietyRequest.new instead')
  static UpdateSocietyRequest create() => UpdateSocietyRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateSocietyRequest._();
  @$core.override
  UpdateSocietyRequest createEmptyInstance() => UpdateSocietyRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateSocietyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateSocietyRequest>(
          UpdateSocietyRequest.$_createMessage);
  static UpdateSocietyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get about => $_getSZ(1);
  @$pb.TagNumber(2)
  set about($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAbout() => $_has(1);
  @$pb.TagNumber(2)
  void clearAbout() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get category => $_getSZ(2);
  @$pb.TagNumber(3)
  set category($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCategory() => $_has(2);
  @$pb.TagNumber(3)
  void clearCategory() => $_clearField(3);
}

class UpdateSocietyResponse extends $pb.GeneratedMessage {
  factory UpdateSocietyResponse() => UpdateSocietyResponse._();

  UpdateSocietyResponse._();

  factory UpdateSocietyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateSocietyResponse()..mergeFromBuffer(data, registry);
  factory UpdateSocietyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateSocietyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateSocietyResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: UpdateSocietyResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateSocietyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateSocietyResponse copyWith(
          void Function(UpdateSocietyResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateSocietyResponse))
          as UpdateSocietyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateSocietyResponse() / UpdateSocietyResponse.new instead')
  static UpdateSocietyResponse create() => UpdateSocietyResponse._();
  static $pb.GeneratedMessage $_createMessage() => UpdateSocietyResponse._();
  @$core.override
  UpdateSocietyResponse createEmptyInstance() => UpdateSocietyResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateSocietyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateSocietyResponse>(
          UpdateSocietyResponse.$_createMessage);
  static UpdateSocietyResponse? _defaultInstance;
}

class SetMembershipModeRequest extends $pb.GeneratedMessage {
  factory SetMembershipModeRequest({
    $core.String? societyId,
    $core.String? mode,
  }) {
    final result = SetMembershipModeRequest._();
    if (societyId != null) result.societyId = societyId;
    if (mode != null) result.mode = mode;
    return result;
  }

  SetMembershipModeRequest._();

  factory SetMembershipModeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetMembershipModeRequest()..mergeFromBuffer(data, registry);
  factory SetMembershipModeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetMembershipModeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetMembershipModeRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SetMembershipModeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..aOS(2, _omitFieldNames ? '' : 'mode')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetMembershipModeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetMembershipModeRequest copyWith(
          void Function(SetMembershipModeRequest) updates) =>
      super.copyWith((message) => updates(message as SetMembershipModeRequest))
          as SetMembershipModeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetMembershipModeRequest() / SetMembershipModeRequest.new instead')
  static SetMembershipModeRequest create() => SetMembershipModeRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetMembershipModeRequest._();
  @$core.override
  SetMembershipModeRequest createEmptyInstance() =>
      SetMembershipModeRequest._();
  @$core.pragma('dart2js:noInline')
  static SetMembershipModeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetMembershipModeRequest>(
          SetMembershipModeRequest.$_createMessage);
  static SetMembershipModeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);

  /// open | request | inductions.
  @$pb.TagNumber(2)
  $core.String get mode => $_getSZ(1);
  @$pb.TagNumber(2)
  set mode($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMode() => $_has(1);
  @$pb.TagNumber(2)
  void clearMode() => $_clearField(2);
}

class SetMembershipModeResponse extends $pb.GeneratedMessage {
  factory SetMembershipModeResponse() => SetMembershipModeResponse._();

  SetMembershipModeResponse._();

  factory SetMembershipModeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetMembershipModeResponse()..mergeFromBuffer(data, registry);
  factory SetMembershipModeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetMembershipModeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetMembershipModeResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SetMembershipModeResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetMembershipModeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetMembershipModeResponse copyWith(
          void Function(SetMembershipModeResponse) updates) =>
      super.copyWith((message) => updates(message as SetMembershipModeResponse))
          as SetMembershipModeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetMembershipModeResponse() / SetMembershipModeResponse.new instead')
  static SetMembershipModeResponse create() => SetMembershipModeResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SetMembershipModeResponse._();
  @$core.override
  SetMembershipModeResponse createEmptyInstance() =>
      SetMembershipModeResponse._();
  @$core.pragma('dart2js:noInline')
  static SetMembershipModeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetMembershipModeResponse>(
          SetMembershipModeResponse.$_createMessage);
  static SetMembershipModeResponse? _defaultInstance;
}

class SocietiesDirectoryRequest extends $pb.GeneratedMessage {
  factory SocietiesDirectoryRequest({
    $core.String? query,
    $core.String? category,
  }) {
    final result = SocietiesDirectoryRequest._();
    if (query != null) result.query = query;
    if (category != null) result.category = category;
    return result;
  }

  SocietiesDirectoryRequest._();

  factory SocietiesDirectoryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietiesDirectoryRequest()..mergeFromBuffer(data, registry);
  factory SocietiesDirectoryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietiesDirectoryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietiesDirectoryRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SocietiesDirectoryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'query')
    ..aOS(2, _omitFieldNames ? '' : 'category')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietiesDirectoryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietiesDirectoryRequest copyWith(
          void Function(SocietiesDirectoryRequest) updates) =>
      super.copyWith((message) => updates(message as SocietiesDirectoryRequest))
          as SocietiesDirectoryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SocietiesDirectoryRequest() / SocietiesDirectoryRequest.new instead')
  static SocietiesDirectoryRequest create() => SocietiesDirectoryRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SocietiesDirectoryRequest._();
  @$core.override
  SocietiesDirectoryRequest createEmptyInstance() =>
      SocietiesDirectoryRequest._();
  @$core.pragma('dart2js:noInline')
  static SocietiesDirectoryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietiesDirectoryRequest>(
          SocietiesDirectoryRequest.$_createMessage);
  static SocietiesDirectoryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get query => $_getSZ(0);
  @$pb.TagNumber(1)
  set query($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQuery() => $_has(0);
  @$pb.TagNumber(1)
  void clearQuery() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get category => $_getSZ(1);
  @$pb.TagNumber(2)
  set category($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCategory() => $_has(1);
  @$pb.TagNumber(2)
  void clearCategory() => $_clearField(2);
}

class SocietiesDirectoryResponse extends $pb.GeneratedMessage {
  factory SocietiesDirectoryResponse({
    $core.String? json,
  }) {
    final result = SocietiesDirectoryResponse._();
    if (json != null) result.json = json;
    return result;
  }

  SocietiesDirectoryResponse._();

  factory SocietiesDirectoryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietiesDirectoryResponse()..mergeFromBuffer(data, registry);
  factory SocietiesDirectoryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietiesDirectoryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietiesDirectoryResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SocietiesDirectoryResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietiesDirectoryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietiesDirectoryResponse copyWith(
          void Function(SocietiesDirectoryResponse) updates) =>
      super.copyWith(
              (message) => updates(message as SocietiesDirectoryResponse))
          as SocietiesDirectoryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SocietiesDirectoryResponse() / SocietiesDirectoryResponse.new instead')
  static SocietiesDirectoryResponse create() => SocietiesDirectoryResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SocietiesDirectoryResponse._();
  @$core.override
  SocietiesDirectoryResponse createEmptyInstance() =>
      SocietiesDirectoryResponse._();
  @$core.pragma('dart2js:noInline')
  static SocietiesDirectoryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietiesDirectoryResponse>(
          SocietiesDirectoryResponse.$_createMessage);
  static SocietiesDirectoryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class SocietyPageRequest extends $pb.GeneratedMessage {
  factory SocietyPageRequest({
    $core.String? slug,
  }) {
    final result = SocietyPageRequest._();
    if (slug != null) result.slug = slug;
    return result;
  }

  SocietyPageRequest._();

  factory SocietyPageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyPageRequest()..mergeFromBuffer(data, registry);
  factory SocietyPageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyPageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyPageRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SocietyPageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'slug')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyPageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyPageRequest copyWith(void Function(SocietyPageRequest) updates) =>
      super.copyWith((message) => updates(message as SocietyPageRequest))
          as SocietyPageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SocietyPageRequest() / SocietyPageRequest.new instead')
  static SocietyPageRequest create() => SocietyPageRequest._();
  static $pb.GeneratedMessage $_createMessage() => SocietyPageRequest._();
  @$core.override
  SocietyPageRequest createEmptyInstance() => SocietyPageRequest._();
  @$core.pragma('dart2js:noInline')
  static SocietyPageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyPageRequest>(
          SocietyPageRequest.$_createMessage);
  static SocietyPageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get slug => $_getSZ(0);
  @$pb.TagNumber(1)
  set slug($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSlug() => $_has(0);
  @$pb.TagNumber(1)
  void clearSlug() => $_clearField(1);
}

class SocietyPageResponse extends $pb.GeneratedMessage {
  factory SocietyPageResponse({
    $core.String? json,
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? tiers,
  }) {
    final result = SocietyPageResponse._();
    if (json != null) result.json = json;
    if (tiers != null) result.tiers.addEntries(tiers);
    return result;
  }

  SocietyPageResponse._();

  factory SocietyPageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyPageResponse()..mergeFromBuffer(data, registry);
  factory SocietyPageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyPageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyPageResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SocietyPageResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..m<$core.String, $core.String>(2, _omitFieldNames ? '' : 'tiers',
        entryClassName: 'SocietyPageResponse.TiersEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('skilient.community.v1'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyPageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyPageResponse copyWith(void Function(SocietyPageResponse) updates) =>
      super.copyWith((message) => updates(message as SocietyPageResponse))
          as SocietyPageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SocietyPageResponse() / SocietyPageResponse.new instead')
  static SocietyPageResponse create() => SocietyPageResponse._();
  static $pb.GeneratedMessage $_createMessage() => SocietyPageResponse._();
  @$core.override
  SocietyPageResponse createEmptyInstance() => SocietyPageResponse._();
  @$core.pragma('dart2js:noInline')
  static SocietyPageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyPageResponse>(
          SocietyPageResponse.$_createMessage);
  static SocietyPageResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbMap<$core.String, $core.String> get tiers => $_getMap(1);
}

class SocietyManageRequest extends $pb.GeneratedMessage {
  factory SocietyManageRequest({
    $core.String? societyId,
  }) {
    final result = SocietyManageRequest._();
    if (societyId != null) result.societyId = societyId;
    return result;
  }

  SocietyManageRequest._();

  factory SocietyManageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyManageRequest()..mergeFromBuffer(data, registry);
  factory SocietyManageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyManageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyManageRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SocietyManageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyManageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyManageRequest copyWith(void Function(SocietyManageRequest) updates) =>
      super.copyWith((message) => updates(message as SocietyManageRequest))
          as SocietyManageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SocietyManageRequest() / SocietyManageRequest.new instead')
  static SocietyManageRequest create() => SocietyManageRequest._();
  static $pb.GeneratedMessage $_createMessage() => SocietyManageRequest._();
  @$core.override
  SocietyManageRequest createEmptyInstance() => SocietyManageRequest._();
  @$core.pragma('dart2js:noInline')
  static SocietyManageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyManageRequest>(
          SocietyManageRequest.$_createMessage);
  static SocietyManageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);
}

class SocietyManageResponse extends $pb.GeneratedMessage {
  factory SocietyManageResponse({
    $core.String? json,
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? tiers,
  }) {
    final result = SocietyManageResponse._();
    if (json != null) result.json = json;
    if (tiers != null) result.tiers.addEntries(tiers);
    return result;
  }

  SocietyManageResponse._();

  factory SocietyManageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyManageResponse()..mergeFromBuffer(data, registry);
  factory SocietyManageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyManageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyManageResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SocietyManageResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..m<$core.String, $core.String>(2, _omitFieldNames ? '' : 'tiers',
        entryClassName: 'SocietyManageResponse.TiersEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('skilient.community.v1'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyManageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyManageResponse copyWith(
          void Function(SocietyManageResponse) updates) =>
      super.copyWith((message) => updates(message as SocietyManageResponse))
          as SocietyManageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SocietyManageResponse() / SocietyManageResponse.new instead')
  static SocietyManageResponse create() => SocietyManageResponse._();
  static $pb.GeneratedMessage $_createMessage() => SocietyManageResponse._();
  @$core.override
  SocietyManageResponse createEmptyInstance() => SocietyManageResponse._();
  @$core.pragma('dart2js:noInline')
  static SocietyManageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyManageResponse>(
          SocietyManageResponse.$_createMessage);
  static SocietyManageResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbMap<$core.String, $core.String> get tiers => $_getMap(1);
}

class FollowSocietyRequest extends $pb.GeneratedMessage {
  factory FollowSocietyRequest({
    $core.String? societyId,
    $core.bool? on,
  }) {
    final result = FollowSocietyRequest._();
    if (societyId != null) result.societyId = societyId;
    if (on != null) result.on = on;
    return result;
  }

  FollowSocietyRequest._();

  factory FollowSocietyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FollowSocietyRequest()..mergeFromBuffer(data, registry);
  factory FollowSocietyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FollowSocietyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FollowSocietyRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: FollowSocietyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..aOB(2, _omitFieldNames ? '' : 'on')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FollowSocietyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FollowSocietyRequest copyWith(void Function(FollowSocietyRequest) updates) =>
      super.copyWith((message) => updates(message as FollowSocietyRequest))
          as FollowSocietyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FollowSocietyRequest() / FollowSocietyRequest.new instead')
  static FollowSocietyRequest create() => FollowSocietyRequest._();
  static $pb.GeneratedMessage $_createMessage() => FollowSocietyRequest._();
  @$core.override
  FollowSocietyRequest createEmptyInstance() => FollowSocietyRequest._();
  @$core.pragma('dart2js:noInline')
  static FollowSocietyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FollowSocietyRequest>(
          FollowSocietyRequest.$_createMessage);
  static FollowSocietyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get on => $_getBF(1);
  @$pb.TagNumber(2)
  set on($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOn() => $_has(1);
  @$pb.TagNumber(2)
  void clearOn() => $_clearField(2);
}

class FollowSocietyResponse extends $pb.GeneratedMessage {
  factory FollowSocietyResponse() => FollowSocietyResponse._();

  FollowSocietyResponse._();

  factory FollowSocietyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FollowSocietyResponse()..mergeFromBuffer(data, registry);
  factory FollowSocietyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FollowSocietyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FollowSocietyResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: FollowSocietyResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FollowSocietyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FollowSocietyResponse copyWith(
          void Function(FollowSocietyResponse) updates) =>
      super.copyWith((message) => updates(message as FollowSocietyResponse))
          as FollowSocietyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FollowSocietyResponse() / FollowSocietyResponse.new instead')
  static FollowSocietyResponse create() => FollowSocietyResponse._();
  static $pb.GeneratedMessage $_createMessage() => FollowSocietyResponse._();
  @$core.override
  FollowSocietyResponse createEmptyInstance() => FollowSocietyResponse._();
  @$core.pragma('dart2js:noInline')
  static FollowSocietyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FollowSocietyResponse>(
          FollowSocietyResponse.$_createMessage);
  static FollowSocietyResponse? _defaultInstance;
}

class JoinSocietyRequest extends $pb.GeneratedMessage {
  factory JoinSocietyRequest({
    $core.String? societyId,
  }) {
    final result = JoinSocietyRequest._();
    if (societyId != null) result.societyId = societyId;
    return result;
  }

  JoinSocietyRequest._();

  factory JoinSocietyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      JoinSocietyRequest()..mergeFromBuffer(data, registry);
  factory JoinSocietyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      JoinSocietyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'JoinSocietyRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: JoinSocietyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  JoinSocietyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  JoinSocietyRequest copyWith(void Function(JoinSocietyRequest) updates) =>
      super.copyWith((message) => updates(message as JoinSocietyRequest))
          as JoinSocietyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use JoinSocietyRequest() / JoinSocietyRequest.new instead')
  static JoinSocietyRequest create() => JoinSocietyRequest._();
  static $pb.GeneratedMessage $_createMessage() => JoinSocietyRequest._();
  @$core.override
  JoinSocietyRequest createEmptyInstance() => JoinSocietyRequest._();
  @$core.pragma('dart2js:noInline')
  static JoinSocietyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<JoinSocietyRequest>(
          JoinSocietyRequest.$_createMessage);
  static JoinSocietyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);
}

class JoinSocietyResponse extends $pb.GeneratedMessage {
  factory JoinSocietyResponse({
    $core.String? result,
  }) {
    final result$ = JoinSocietyResponse._();
    if (result != null) result$.result = result;
    return result$;
  }

  JoinSocietyResponse._();

  factory JoinSocietyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      JoinSocietyResponse()..mergeFromBuffer(data, registry);
  factory JoinSocietyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      JoinSocietyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'JoinSocietyResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: JoinSocietyResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'result')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  JoinSocietyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  JoinSocietyResponse copyWith(void Function(JoinSocietyResponse) updates) =>
      super.copyWith((message) => updates(message as JoinSocietyResponse))
          as JoinSocietyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use JoinSocietyResponse() / JoinSocietyResponse.new instead')
  static JoinSocietyResponse create() => JoinSocietyResponse._();
  static $pb.GeneratedMessage $_createMessage() => JoinSocietyResponse._();
  @$core.override
  JoinSocietyResponse createEmptyInstance() => JoinSocietyResponse._();
  @$core.pragma('dart2js:noInline')
  static JoinSocietyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<JoinSocietyResponse>(
          JoinSocietyResponse.$_createMessage);
  static JoinSocietyResponse? _defaultInstance;

  /// member | requested.
  @$pb.TagNumber(1)
  $core.String get result => $_getSZ(0);
  @$pb.TagNumber(1)
  set result($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasResult() => $_has(0);
  @$pb.TagNumber(1)
  void clearResult() => $_clearField(1);
}

class DecideJoinRequestRequest extends $pb.GeneratedMessage {
  factory DecideJoinRequestRequest({
    $core.String? societyId,
    $core.String? userId,
    $core.bool? accept,
  }) {
    final result = DecideJoinRequestRequest._();
    if (societyId != null) result.societyId = societyId;
    if (userId != null) result.userId = userId;
    if (accept != null) result.accept = accept;
    return result;
  }

  DecideJoinRequestRequest._();

  factory DecideJoinRequestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideJoinRequestRequest()..mergeFromBuffer(data, registry);
  factory DecideJoinRequestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideJoinRequestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DecideJoinRequestRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: DecideJoinRequestRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..aOS(2, _omitFieldNames ? '' : 'userId')
    ..aOB(3, _omitFieldNames ? '' : 'accept')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideJoinRequestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideJoinRequestRequest copyWith(
          void Function(DecideJoinRequestRequest) updates) =>
      super.copyWith((message) => updates(message as DecideJoinRequestRequest))
          as DecideJoinRequestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DecideJoinRequestRequest() / DecideJoinRequestRequest.new instead')
  static DecideJoinRequestRequest create() => DecideJoinRequestRequest._();
  static $pb.GeneratedMessage $_createMessage() => DecideJoinRequestRequest._();
  @$core.override
  DecideJoinRequestRequest createEmptyInstance() =>
      DecideJoinRequestRequest._();
  @$core.pragma('dart2js:noInline')
  static DecideJoinRequestRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DecideJoinRequestRequest>(
          DecideJoinRequestRequest.$_createMessage);
  static DecideJoinRequestRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get userId => $_getSZ(1);
  @$pb.TagNumber(2)
  set userId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUserId() => $_has(1);
  @$pb.TagNumber(2)
  void clearUserId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get accept => $_getBF(2);
  @$pb.TagNumber(3)
  set accept($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAccept() => $_has(2);
  @$pb.TagNumber(3)
  void clearAccept() => $_clearField(3);
}

class DecideJoinRequestResponse extends $pb.GeneratedMessage {
  factory DecideJoinRequestResponse() => DecideJoinRequestResponse._();

  DecideJoinRequestResponse._();

  factory DecideJoinRequestResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideJoinRequestResponse()..mergeFromBuffer(data, registry);
  factory DecideJoinRequestResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideJoinRequestResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DecideJoinRequestResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: DecideJoinRequestResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideJoinRequestResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideJoinRequestResponse copyWith(
          void Function(DecideJoinRequestResponse) updates) =>
      super.copyWith((message) => updates(message as DecideJoinRequestResponse))
          as DecideJoinRequestResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DecideJoinRequestResponse() / DecideJoinRequestResponse.new instead')
  static DecideJoinRequestResponse create() => DecideJoinRequestResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      DecideJoinRequestResponse._();
  @$core.override
  DecideJoinRequestResponse createEmptyInstance() =>
      DecideJoinRequestResponse._();
  @$core.pragma('dart2js:noInline')
  static DecideJoinRequestResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DecideJoinRequestResponse>(
          DecideJoinRequestResponse.$_createMessage);
  static DecideJoinRequestResponse? _defaultInstance;
}

class LeaveSocietyRequest extends $pb.GeneratedMessage {
  factory LeaveSocietyRequest({
    $core.String? societyId,
  }) {
    final result = LeaveSocietyRequest._();
    if (societyId != null) result.societyId = societyId;
    return result;
  }

  LeaveSocietyRequest._();

  factory LeaveSocietyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaveSocietyRequest()..mergeFromBuffer(data, registry);
  factory LeaveSocietyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaveSocietyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LeaveSocietyRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: LeaveSocietyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaveSocietyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaveSocietyRequest copyWith(void Function(LeaveSocietyRequest) updates) =>
      super.copyWith((message) => updates(message as LeaveSocietyRequest))
          as LeaveSocietyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use LeaveSocietyRequest() / LeaveSocietyRequest.new instead')
  static LeaveSocietyRequest create() => LeaveSocietyRequest._();
  static $pb.GeneratedMessage $_createMessage() => LeaveSocietyRequest._();
  @$core.override
  LeaveSocietyRequest createEmptyInstance() => LeaveSocietyRequest._();
  @$core.pragma('dart2js:noInline')
  static LeaveSocietyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LeaveSocietyRequest>(
          LeaveSocietyRequest.$_createMessage);
  static LeaveSocietyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);
}

class LeaveSocietyResponse extends $pb.GeneratedMessage {
  factory LeaveSocietyResponse() => LeaveSocietyResponse._();

  LeaveSocietyResponse._();

  factory LeaveSocietyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaveSocietyResponse()..mergeFromBuffer(data, registry);
  factory LeaveSocietyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaveSocietyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LeaveSocietyResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: LeaveSocietyResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaveSocietyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaveSocietyResponse copyWith(void Function(LeaveSocietyResponse) updates) =>
      super.copyWith((message) => updates(message as LeaveSocietyResponse))
          as LeaveSocietyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LeaveSocietyResponse() / LeaveSocietyResponse.new instead')
  static LeaveSocietyResponse create() => LeaveSocietyResponse._();
  static $pb.GeneratedMessage $_createMessage() => LeaveSocietyResponse._();
  @$core.override
  LeaveSocietyResponse createEmptyInstance() => LeaveSocietyResponse._();
  @$core.pragma('dart2js:noInline')
  static LeaveSocietyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LeaveSocietyResponse>(
          LeaveSocietyResponse.$_createMessage);
  static LeaveSocietyResponse? _defaultInstance;
}

class InviteOfficerRequest extends $pb.GeneratedMessage {
  factory InviteOfficerRequest({
    $core.String? societyId,
    $core.String? username,
    $core.String? title,
    $core.String? termStart,
    $core.String? termEnd,
  }) {
    final result = InviteOfficerRequest._();
    if (societyId != null) result.societyId = societyId;
    if (username != null) result.username = username;
    if (title != null) result.title = title;
    if (termStart != null) result.termStart = termStart;
    if (termEnd != null) result.termEnd = termEnd;
    return result;
  }

  InviteOfficerRequest._();

  factory InviteOfficerRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InviteOfficerRequest()..mergeFromBuffer(data, registry);
  factory InviteOfficerRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InviteOfficerRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'InviteOfficerRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: InviteOfficerRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..aOS(2, _omitFieldNames ? '' : 'username')
    ..aOS(3, _omitFieldNames ? '' : 'title')
    ..aOS(4, _omitFieldNames ? '' : 'termStart')
    ..aOS(5, _omitFieldNames ? '' : 'termEnd')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InviteOfficerRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InviteOfficerRequest copyWith(void Function(InviteOfficerRequest) updates) =>
      super.copyWith((message) => updates(message as InviteOfficerRequest))
          as InviteOfficerRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use InviteOfficerRequest() / InviteOfficerRequest.new instead')
  static InviteOfficerRequest create() => InviteOfficerRequest._();
  static $pb.GeneratedMessage $_createMessage() => InviteOfficerRequest._();
  @$core.override
  InviteOfficerRequest createEmptyInstance() => InviteOfficerRequest._();
  @$core.pragma('dart2js:noInline')
  static InviteOfficerRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<InviteOfficerRequest>(
          InviteOfficerRequest.$_createMessage);
  static InviteOfficerRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get username => $_getSZ(1);
  @$pb.TagNumber(2)
  set username($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUsername() => $_has(1);
  @$pb.TagNumber(2)
  void clearUsername() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get title => $_getSZ(2);
  @$pb.TagNumber(3)
  set title($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTitle() => $_has(2);
  @$pb.TagNumber(3)
  void clearTitle() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get termStart => $_getSZ(3);
  @$pb.TagNumber(4)
  set termStart($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTermStart() => $_has(3);
  @$pb.TagNumber(4)
  void clearTermStart() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get termEnd => $_getSZ(4);
  @$pb.TagNumber(5)
  set termEnd($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTermEnd() => $_has(4);
  @$pb.TagNumber(5)
  void clearTermEnd() => $_clearField(5);
}

class InviteOfficerResponse extends $pb.GeneratedMessage {
  factory InviteOfficerResponse({
    $core.String? inviteId,
  }) {
    final result = InviteOfficerResponse._();
    if (inviteId != null) result.inviteId = inviteId;
    return result;
  }

  InviteOfficerResponse._();

  factory InviteOfficerResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InviteOfficerResponse()..mergeFromBuffer(data, registry);
  factory InviteOfficerResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InviteOfficerResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'InviteOfficerResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: InviteOfficerResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'inviteId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InviteOfficerResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InviteOfficerResponse copyWith(
          void Function(InviteOfficerResponse) updates) =>
      super.copyWith((message) => updates(message as InviteOfficerResponse))
          as InviteOfficerResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use InviteOfficerResponse() / InviteOfficerResponse.new instead')
  static InviteOfficerResponse create() => InviteOfficerResponse._();
  static $pb.GeneratedMessage $_createMessage() => InviteOfficerResponse._();
  @$core.override
  InviteOfficerResponse createEmptyInstance() => InviteOfficerResponse._();
  @$core.pragma('dart2js:noInline')
  static InviteOfficerResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<InviteOfficerResponse>(
          InviteOfficerResponse.$_createMessage);
  static InviteOfficerResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get inviteId => $_getSZ(0);
  @$pb.TagNumber(1)
  set inviteId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasInviteId() => $_has(0);
  @$pb.TagNumber(1)
  void clearInviteId() => $_clearField(1);
}

class OfferHandoverRequest extends $pb.GeneratedMessage {
  factory OfferHandoverRequest({
    $core.String? societyId,
    $core.String? username,
  }) {
    final result = OfferHandoverRequest._();
    if (societyId != null) result.societyId = societyId;
    if (username != null) result.username = username;
    return result;
  }

  OfferHandoverRequest._();

  factory OfferHandoverRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OfferHandoverRequest()..mergeFromBuffer(data, registry);
  factory OfferHandoverRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OfferHandoverRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OfferHandoverRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: OfferHandoverRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..aOS(2, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OfferHandoverRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OfferHandoverRequest copyWith(void Function(OfferHandoverRequest) updates) =>
      super.copyWith((message) => updates(message as OfferHandoverRequest))
          as OfferHandoverRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OfferHandoverRequest() / OfferHandoverRequest.new instead')
  static OfferHandoverRequest create() => OfferHandoverRequest._();
  static $pb.GeneratedMessage $_createMessage() => OfferHandoverRequest._();
  @$core.override
  OfferHandoverRequest createEmptyInstance() => OfferHandoverRequest._();
  @$core.pragma('dart2js:noInline')
  static OfferHandoverRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OfferHandoverRequest>(
          OfferHandoverRequest.$_createMessage);
  static OfferHandoverRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get username => $_getSZ(1);
  @$pb.TagNumber(2)
  set username($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUsername() => $_has(1);
  @$pb.TagNumber(2)
  void clearUsername() => $_clearField(2);
}

class OfferHandoverResponse extends $pb.GeneratedMessage {
  factory OfferHandoverResponse({
    $core.String? inviteId,
  }) {
    final result = OfferHandoverResponse._();
    if (inviteId != null) result.inviteId = inviteId;
    return result;
  }

  OfferHandoverResponse._();

  factory OfferHandoverResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OfferHandoverResponse()..mergeFromBuffer(data, registry);
  factory OfferHandoverResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OfferHandoverResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OfferHandoverResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: OfferHandoverResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'inviteId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OfferHandoverResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OfferHandoverResponse copyWith(
          void Function(OfferHandoverResponse) updates) =>
      super.copyWith((message) => updates(message as OfferHandoverResponse))
          as OfferHandoverResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OfferHandoverResponse() / OfferHandoverResponse.new instead')
  static OfferHandoverResponse create() => OfferHandoverResponse._();
  static $pb.GeneratedMessage $_createMessage() => OfferHandoverResponse._();
  @$core.override
  OfferHandoverResponse createEmptyInstance() => OfferHandoverResponse._();
  @$core.pragma('dart2js:noInline')
  static OfferHandoverResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OfferHandoverResponse>(
          OfferHandoverResponse.$_createMessage);
  static OfferHandoverResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get inviteId => $_getSZ(0);
  @$pb.TagNumber(1)
  set inviteId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasInviteId() => $_has(0);
  @$pb.TagNumber(1)
  void clearInviteId() => $_clearField(1);
}

class AnswerSocietyInviteRequest extends $pb.GeneratedMessage {
  factory AnswerSocietyInviteRequest({
    $core.String? inviteId,
    $core.bool? accept,
  }) {
    final result = AnswerSocietyInviteRequest._();
    if (inviteId != null) result.inviteId = inviteId;
    if (accept != null) result.accept = accept;
    return result;
  }

  AnswerSocietyInviteRequest._();

  factory AnswerSocietyInviteRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerSocietyInviteRequest()..mergeFromBuffer(data, registry);
  factory AnswerSocietyInviteRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerSocietyInviteRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AnswerSocietyInviteRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: AnswerSocietyInviteRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'inviteId')
    ..aOB(2, _omitFieldNames ? '' : 'accept')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerSocietyInviteRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerSocietyInviteRequest copyWith(
          void Function(AnswerSocietyInviteRequest) updates) =>
      super.copyWith(
              (message) => updates(message as AnswerSocietyInviteRequest))
          as AnswerSocietyInviteRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AnswerSocietyInviteRequest() / AnswerSocietyInviteRequest.new instead')
  static AnswerSocietyInviteRequest create() => AnswerSocietyInviteRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      AnswerSocietyInviteRequest._();
  @$core.override
  AnswerSocietyInviteRequest createEmptyInstance() =>
      AnswerSocietyInviteRequest._();
  @$core.pragma('dart2js:noInline')
  static AnswerSocietyInviteRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AnswerSocietyInviteRequest>(
          AnswerSocietyInviteRequest.$_createMessage);
  static AnswerSocietyInviteRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get inviteId => $_getSZ(0);
  @$pb.TagNumber(1)
  set inviteId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasInviteId() => $_has(0);
  @$pb.TagNumber(1)
  void clearInviteId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get accept => $_getBF(1);
  @$pb.TagNumber(2)
  set accept($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAccept() => $_has(1);
  @$pb.TagNumber(2)
  void clearAccept() => $_clearField(2);
}

class AnswerSocietyInviteResponse extends $pb.GeneratedMessage {
  factory AnswerSocietyInviteResponse() => AnswerSocietyInviteResponse._();

  AnswerSocietyInviteResponse._();

  factory AnswerSocietyInviteResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerSocietyInviteResponse()..mergeFromBuffer(data, registry);
  factory AnswerSocietyInviteResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerSocietyInviteResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AnswerSocietyInviteResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: AnswerSocietyInviteResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerSocietyInviteResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerSocietyInviteResponse copyWith(
          void Function(AnswerSocietyInviteResponse) updates) =>
      super.copyWith(
              (message) => updates(message as AnswerSocietyInviteResponse))
          as AnswerSocietyInviteResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AnswerSocietyInviteResponse() / AnswerSocietyInviteResponse.new instead')
  static AnswerSocietyInviteResponse create() =>
      AnswerSocietyInviteResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      AnswerSocietyInviteResponse._();
  @$core.override
  AnswerSocietyInviteResponse createEmptyInstance() =>
      AnswerSocietyInviteResponse._();
  @$core.pragma('dart2js:noInline')
  static AnswerSocietyInviteResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AnswerSocietyInviteResponse>(
          AnswerSocietyInviteResponse.$_createMessage);
  static AnswerSocietyInviteResponse? _defaultInstance;
}

class MySocietyInvitesRequest extends $pb.GeneratedMessage {
  factory MySocietyInvitesRequest() => MySocietyInvitesRequest._();

  MySocietyInvitesRequest._();

  factory MySocietyInvitesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySocietyInvitesRequest()..mergeFromBuffer(data, registry);
  factory MySocietyInvitesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySocietyInvitesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MySocietyInvitesRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: MySocietyInvitesRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySocietyInvitesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySocietyInvitesRequest copyWith(
          void Function(MySocietyInvitesRequest) updates) =>
      super.copyWith((message) => updates(message as MySocietyInvitesRequest))
          as MySocietyInvitesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MySocietyInvitesRequest() / MySocietyInvitesRequest.new instead')
  static MySocietyInvitesRequest create() => MySocietyInvitesRequest._();
  static $pb.GeneratedMessage $_createMessage() => MySocietyInvitesRequest._();
  @$core.override
  MySocietyInvitesRequest createEmptyInstance() => MySocietyInvitesRequest._();
  @$core.pragma('dart2js:noInline')
  static MySocietyInvitesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MySocietyInvitesRequest>(
          MySocietyInvitesRequest.$_createMessage);
  static MySocietyInvitesRequest? _defaultInstance;
}

class MySocietyInvitesResponse extends $pb.GeneratedMessage {
  factory MySocietyInvitesResponse({
    $core.String? json,
  }) {
    final result = MySocietyInvitesResponse._();
    if (json != null) result.json = json;
    return result;
  }

  MySocietyInvitesResponse._();

  factory MySocietyInvitesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySocietyInvitesResponse()..mergeFromBuffer(data, registry);
  factory MySocietyInvitesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySocietyInvitesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MySocietyInvitesResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: MySocietyInvitesResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySocietyInvitesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySocietyInvitesResponse copyWith(
          void Function(MySocietyInvitesResponse) updates) =>
      super.copyWith((message) => updates(message as MySocietyInvitesResponse))
          as MySocietyInvitesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MySocietyInvitesResponse() / MySocietyInvitesResponse.new instead')
  static MySocietyInvitesResponse create() => MySocietyInvitesResponse._();
  static $pb.GeneratedMessage $_createMessage() => MySocietyInvitesResponse._();
  @$core.override
  MySocietyInvitesResponse createEmptyInstance() =>
      MySocietyInvitesResponse._();
  @$core.pragma('dart2js:noInline')
  static MySocietyInvitesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MySocietyInvitesResponse>(
          MySocietyInvitesResponse.$_createMessage);
  static MySocietyInvitesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class RemoveOfficerRequest extends $pb.GeneratedMessage {
  factory RemoveOfficerRequest({
    $core.String? societyId,
    $core.String? userId,
  }) {
    final result = RemoveOfficerRequest._();
    if (societyId != null) result.societyId = societyId;
    if (userId != null) result.userId = userId;
    return result;
  }

  RemoveOfficerRequest._();

  factory RemoveOfficerRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveOfficerRequest()..mergeFromBuffer(data, registry);
  factory RemoveOfficerRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveOfficerRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveOfficerRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: RemoveOfficerRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..aOS(2, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveOfficerRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveOfficerRequest copyWith(void Function(RemoveOfficerRequest) updates) =>
      super.copyWith((message) => updates(message as RemoveOfficerRequest))
          as RemoveOfficerRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveOfficerRequest() / RemoveOfficerRequest.new instead')
  static RemoveOfficerRequest create() => RemoveOfficerRequest._();
  static $pb.GeneratedMessage $_createMessage() => RemoveOfficerRequest._();
  @$core.override
  RemoveOfficerRequest createEmptyInstance() => RemoveOfficerRequest._();
  @$core.pragma('dart2js:noInline')
  static RemoveOfficerRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveOfficerRequest>(
          RemoveOfficerRequest.$_createMessage);
  static RemoveOfficerRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get userId => $_getSZ(1);
  @$pb.TagNumber(2)
  set userId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUserId() => $_has(1);
  @$pb.TagNumber(2)
  void clearUserId() => $_clearField(2);
}

class RemoveOfficerResponse extends $pb.GeneratedMessage {
  factory RemoveOfficerResponse() => RemoveOfficerResponse._();

  RemoveOfficerResponse._();

  factory RemoveOfficerResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveOfficerResponse()..mergeFromBuffer(data, registry);
  factory RemoveOfficerResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveOfficerResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveOfficerResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: RemoveOfficerResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveOfficerResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveOfficerResponse copyWith(
          void Function(RemoveOfficerResponse) updates) =>
      super.copyWith((message) => updates(message as RemoveOfficerResponse))
          as RemoveOfficerResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveOfficerResponse() / RemoveOfficerResponse.new instead')
  static RemoveOfficerResponse create() => RemoveOfficerResponse._();
  static $pb.GeneratedMessage $_createMessage() => RemoveOfficerResponse._();
  @$core.override
  RemoveOfficerResponse createEmptyInstance() => RemoveOfficerResponse._();
  @$core.pragma('dart2js:noInline')
  static RemoveOfficerResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveOfficerResponse>(
          RemoveOfficerResponse.$_createMessage);
  static RemoveOfficerResponse? _defaultInstance;
}

class ConfirmTermRequest extends $pb.GeneratedMessage {
  factory ConfirmTermRequest({
    $core.String? termId,
  }) {
    final result = ConfirmTermRequest._();
    if (termId != null) result.termId = termId;
    return result;
  }

  ConfirmTermRequest._();

  factory ConfirmTermRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmTermRequest()..mergeFromBuffer(data, registry);
  factory ConfirmTermRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmTermRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmTermRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ConfirmTermRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'termId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmTermRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmTermRequest copyWith(void Function(ConfirmTermRequest) updates) =>
      super.copyWith((message) => updates(message as ConfirmTermRequest))
          as ConfirmTermRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ConfirmTermRequest() / ConfirmTermRequest.new instead')
  static ConfirmTermRequest create() => ConfirmTermRequest._();
  static $pb.GeneratedMessage $_createMessage() => ConfirmTermRequest._();
  @$core.override
  ConfirmTermRequest createEmptyInstance() => ConfirmTermRequest._();
  @$core.pragma('dart2js:noInline')
  static ConfirmTermRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmTermRequest>(
          ConfirmTermRequest.$_createMessage);
  static ConfirmTermRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get termId => $_getSZ(0);
  @$pb.TagNumber(1)
  set termId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTermId() => $_has(0);
  @$pb.TagNumber(1)
  void clearTermId() => $_clearField(1);
}

class ConfirmTermResponse extends $pb.GeneratedMessage {
  factory ConfirmTermResponse() => ConfirmTermResponse._();

  ConfirmTermResponse._();

  factory ConfirmTermResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmTermResponse()..mergeFromBuffer(data, registry);
  factory ConfirmTermResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmTermResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmTermResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ConfirmTermResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmTermResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmTermResponse copyWith(void Function(ConfirmTermResponse) updates) =>
      super.copyWith((message) => updates(message as ConfirmTermResponse))
          as ConfirmTermResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ConfirmTermResponse() / ConfirmTermResponse.new instead')
  static ConfirmTermResponse create() => ConfirmTermResponse._();
  static $pb.GeneratedMessage $_createMessage() => ConfirmTermResponse._();
  @$core.override
  ConfirmTermResponse createEmptyInstance() => ConfirmTermResponse._();
  @$core.pragma('dart2js:noInline')
  static ConfirmTermResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmTermResponse>(
          ConfirmTermResponse.$_createMessage);
  static ConfirmTermResponse? _defaultInstance;
}

class MyOfficerSocietiesRequest extends $pb.GeneratedMessage {
  factory MyOfficerSocietiesRequest() => MyOfficerSocietiesRequest._();

  MyOfficerSocietiesRequest._();

  factory MyOfficerSocietiesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyOfficerSocietiesRequest()..mergeFromBuffer(data, registry);
  factory MyOfficerSocietiesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyOfficerSocietiesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyOfficerSocietiesRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: MyOfficerSocietiesRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyOfficerSocietiesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyOfficerSocietiesRequest copyWith(
          void Function(MyOfficerSocietiesRequest) updates) =>
      super.copyWith((message) => updates(message as MyOfficerSocietiesRequest))
          as MyOfficerSocietiesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyOfficerSocietiesRequest() / MyOfficerSocietiesRequest.new instead')
  static MyOfficerSocietiesRequest create() => MyOfficerSocietiesRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      MyOfficerSocietiesRequest._();
  @$core.override
  MyOfficerSocietiesRequest createEmptyInstance() =>
      MyOfficerSocietiesRequest._();
  @$core.pragma('dart2js:noInline')
  static MyOfficerSocietiesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyOfficerSocietiesRequest>(
          MyOfficerSocietiesRequest.$_createMessage);
  static MyOfficerSocietiesRequest? _defaultInstance;
}

class MyOfficerSocietiesResponse extends $pb.GeneratedMessage {
  factory MyOfficerSocietiesResponse({
    $core.String? json,
  }) {
    final result = MyOfficerSocietiesResponse._();
    if (json != null) result.json = json;
    return result;
  }

  MyOfficerSocietiesResponse._();

  factory MyOfficerSocietiesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyOfficerSocietiesResponse()..mergeFromBuffer(data, registry);
  factory MyOfficerSocietiesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyOfficerSocietiesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyOfficerSocietiesResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: MyOfficerSocietiesResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyOfficerSocietiesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyOfficerSocietiesResponse copyWith(
          void Function(MyOfficerSocietiesResponse) updates) =>
      super.copyWith(
              (message) => updates(message as MyOfficerSocietiesResponse))
          as MyOfficerSocietiesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyOfficerSocietiesResponse() / MyOfficerSocietiesResponse.new instead')
  static MyOfficerSocietiesResponse create() => MyOfficerSocietiesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      MyOfficerSocietiesResponse._();
  @$core.override
  MyOfficerSocietiesResponse createEmptyInstance() =>
      MyOfficerSocietiesResponse._();
  @$core.pragma('dart2js:noInline')
  static MyOfficerSocietiesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyOfficerSocietiesResponse>(
          MyOfficerSocietiesResponse.$_createMessage);
  static MyOfficerSocietiesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class InductionRole extends $pb.GeneratedMessage {
  factory InductionRole({
    $core.String? title,
    $core.int? seats,
    $core.Iterable<$core.String>? skillIds,
  }) {
    final result = InductionRole._();
    if (title != null) result.title = title;
    if (seats != null) result.seats = seats;
    if (skillIds != null) result.skillIds.addAll(skillIds);
    return result;
  }

  InductionRole._();

  factory InductionRole.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InductionRole()..mergeFromBuffer(data, registry);
  factory InductionRole.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InductionRole()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'InductionRole',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: InductionRole.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'title')
    ..aI(2, _omitFieldNames ? '' : 'seats')
    ..pPS(3, _omitFieldNames ? '' : 'skillIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InductionRole clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InductionRole copyWith(void Function(InductionRole) updates) =>
      super.copyWith((message) => updates(message as InductionRole))
          as InductionRole;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use InductionRole() / InductionRole.new instead')
  static InductionRole create() => InductionRole._();
  static $pb.GeneratedMessage $_createMessage() => InductionRole._();
  @$core.override
  InductionRole createEmptyInstance() => InductionRole._();
  @$core.pragma('dart2js:noInline')
  static InductionRole getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<InductionRole>(
          InductionRole.$_createMessage);
  static InductionRole? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get title => $_getSZ(0);
  @$pb.TagNumber(1)
  set title($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTitle() => $_has(0);
  @$pb.TagNumber(1)
  void clearTitle() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get seats => $_getIZ(1);
  @$pb.TagNumber(2)
  set seats($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSeats() => $_has(1);
  @$pb.TagNumber(2)
  void clearSeats() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get skillIds => $_getList(2);
}

class SaveInductionRoundRequest extends $pb.GeneratedMessage {
  factory SaveInductionRoundRequest({
    $core.String? societyId,
    $core.String? roundId,
    $core.String? title,
    $core.String? description,
    $core.String? deadline,
    $core.Iterable<InductionRole>? roles,
    $core.Iterable<$core.String>? questions,
  }) {
    final result = SaveInductionRoundRequest._();
    if (societyId != null) result.societyId = societyId;
    if (roundId != null) result.roundId = roundId;
    if (title != null) result.title = title;
    if (description != null) result.description = description;
    if (deadline != null) result.deadline = deadline;
    if (roles != null) result.roles.addAll(roles);
    if (questions != null) result.questions.addAll(questions);
    return result;
  }

  SaveInductionRoundRequest._();

  factory SaveInductionRoundRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveInductionRoundRequest()..mergeFromBuffer(data, registry);
  factory SaveInductionRoundRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveInductionRoundRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveInductionRoundRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SaveInductionRoundRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..aOS(2, _omitFieldNames ? '' : 'roundId')
    ..aOS(3, _omitFieldNames ? '' : 'title')
    ..aOS(4, _omitFieldNames ? '' : 'description')
    ..aOS(5, _omitFieldNames ? '' : 'deadline')
    ..pPM<InductionRole>(6, _omitFieldNames ? '' : 'roles',
        subBuilder: InductionRole.$_createMessage)
    ..pPS(7, _omitFieldNames ? '' : 'questions')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveInductionRoundRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveInductionRoundRequest copyWith(
          void Function(SaveInductionRoundRequest) updates) =>
      super.copyWith((message) => updates(message as SaveInductionRoundRequest))
          as SaveInductionRoundRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveInductionRoundRequest() / SaveInductionRoundRequest.new instead')
  static SaveInductionRoundRequest create() => SaveInductionRoundRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SaveInductionRoundRequest._();
  @$core.override
  SaveInductionRoundRequest createEmptyInstance() =>
      SaveInductionRoundRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveInductionRoundRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveInductionRoundRequest>(
          SaveInductionRoundRequest.$_createMessage);
  static SaveInductionRoundRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);

  /// Empty for a new round; a draft's id to change it.
  @$pb.TagNumber(2)
  $core.String get roundId => $_getSZ(1);
  @$pb.TagNumber(2)
  set roundId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRoundId() => $_has(1);
  @$pb.TagNumber(2)
  void clearRoundId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get title => $_getSZ(2);
  @$pb.TagNumber(3)
  set title($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTitle() => $_has(2);
  @$pb.TagNumber(3)
  void clearTitle() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get description => $_getSZ(3);
  @$pb.TagNumber(4)
  set description($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDescription() => $_has(3);
  @$pb.TagNumber(4)
  void clearDescription() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get deadline => $_getSZ(4);
  @$pb.TagNumber(5)
  set deadline($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDeadline() => $_has(4);
  @$pb.TagNumber(5)
  void clearDeadline() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<InductionRole> get roles => $_getList(5);

  @$pb.TagNumber(7)
  $pb.PbList<$core.String> get questions => $_getList(6);
}

class SaveInductionRoundResponse extends $pb.GeneratedMessage {
  factory SaveInductionRoundResponse({
    $core.String? roundId,
  }) {
    final result = SaveInductionRoundResponse._();
    if (roundId != null) result.roundId = roundId;
    return result;
  }

  SaveInductionRoundResponse._();

  factory SaveInductionRoundResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveInductionRoundResponse()..mergeFromBuffer(data, registry);
  factory SaveInductionRoundResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveInductionRoundResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveInductionRoundResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SaveInductionRoundResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'roundId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveInductionRoundResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveInductionRoundResponse copyWith(
          void Function(SaveInductionRoundResponse) updates) =>
      super.copyWith(
              (message) => updates(message as SaveInductionRoundResponse))
          as SaveInductionRoundResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveInductionRoundResponse() / SaveInductionRoundResponse.new instead')
  static SaveInductionRoundResponse create() => SaveInductionRoundResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SaveInductionRoundResponse._();
  @$core.override
  SaveInductionRoundResponse createEmptyInstance() =>
      SaveInductionRoundResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveInductionRoundResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveInductionRoundResponse>(
          SaveInductionRoundResponse.$_createMessage);
  static SaveInductionRoundResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get roundId => $_getSZ(0);
  @$pb.TagNumber(1)
  set roundId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRoundId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRoundId() => $_clearField(1);
}

class PublishInductionRoundRequest extends $pb.GeneratedMessage {
  factory PublishInductionRoundRequest({
    $core.String? roundId,
  }) {
    final result = PublishInductionRoundRequest._();
    if (roundId != null) result.roundId = roundId;
    return result;
  }

  PublishInductionRoundRequest._();

  factory PublishInductionRoundRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublishInductionRoundRequest()..mergeFromBuffer(data, registry);
  factory PublishInductionRoundRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublishInductionRoundRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PublishInductionRoundRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: PublishInductionRoundRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'roundId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublishInductionRoundRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublishInductionRoundRequest copyWith(
          void Function(PublishInductionRoundRequest) updates) =>
      super.copyWith(
              (message) => updates(message as PublishInductionRoundRequest))
          as PublishInductionRoundRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PublishInductionRoundRequest() / PublishInductionRoundRequest.new instead')
  static PublishInductionRoundRequest create() =>
      PublishInductionRoundRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      PublishInductionRoundRequest._();
  @$core.override
  PublishInductionRoundRequest createEmptyInstance() =>
      PublishInductionRoundRequest._();
  @$core.pragma('dart2js:noInline')
  static PublishInductionRoundRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PublishInductionRoundRequest>(
          PublishInductionRoundRequest.$_createMessage);
  static PublishInductionRoundRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get roundId => $_getSZ(0);
  @$pb.TagNumber(1)
  set roundId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRoundId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRoundId() => $_clearField(1);
}

class PublishInductionRoundResponse extends $pb.GeneratedMessage {
  factory PublishInductionRoundResponse() => PublishInductionRoundResponse._();

  PublishInductionRoundResponse._();

  factory PublishInductionRoundResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublishInductionRoundResponse()..mergeFromBuffer(data, registry);
  factory PublishInductionRoundResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublishInductionRoundResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PublishInductionRoundResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: PublishInductionRoundResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublishInductionRoundResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublishInductionRoundResponse copyWith(
          void Function(PublishInductionRoundResponse) updates) =>
      super.copyWith(
              (message) => updates(message as PublishInductionRoundResponse))
          as PublishInductionRoundResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PublishInductionRoundResponse() / PublishInductionRoundResponse.new instead')
  static PublishInductionRoundResponse create() =>
      PublishInductionRoundResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      PublishInductionRoundResponse._();
  @$core.override
  PublishInductionRoundResponse createEmptyInstance() =>
      PublishInductionRoundResponse._();
  @$core.pragma('dart2js:noInline')
  static PublishInductionRoundResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PublishInductionRoundResponse>(
          PublishInductionRoundResponse.$_createMessage);
  static PublishInductionRoundResponse? _defaultInstance;
}

class InductionRoundPageRequest extends $pb.GeneratedMessage {
  factory InductionRoundPageRequest({
    $core.String? roundId,
  }) {
    final result = InductionRoundPageRequest._();
    if (roundId != null) result.roundId = roundId;
    return result;
  }

  InductionRoundPageRequest._();

  factory InductionRoundPageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InductionRoundPageRequest()..mergeFromBuffer(data, registry);
  factory InductionRoundPageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InductionRoundPageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'InductionRoundPageRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: InductionRoundPageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'roundId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InductionRoundPageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InductionRoundPageRequest copyWith(
          void Function(InductionRoundPageRequest) updates) =>
      super.copyWith((message) => updates(message as InductionRoundPageRequest))
          as InductionRoundPageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use InductionRoundPageRequest() / InductionRoundPageRequest.new instead')
  static InductionRoundPageRequest create() => InductionRoundPageRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      InductionRoundPageRequest._();
  @$core.override
  InductionRoundPageRequest createEmptyInstance() =>
      InductionRoundPageRequest._();
  @$core.pragma('dart2js:noInline')
  static InductionRoundPageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<InductionRoundPageRequest>(
          InductionRoundPageRequest.$_createMessage);
  static InductionRoundPageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get roundId => $_getSZ(0);
  @$pb.TagNumber(1)
  set roundId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRoundId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRoundId() => $_clearField(1);
}

class InductionRoundPageResponse extends $pb.GeneratedMessage {
  factory InductionRoundPageResponse({
    $core.String? json,
  }) {
    final result = InductionRoundPageResponse._();
    if (json != null) result.json = json;
    return result;
  }

  InductionRoundPageResponse._();

  factory InductionRoundPageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InductionRoundPageResponse()..mergeFromBuffer(data, registry);
  factory InductionRoundPageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InductionRoundPageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'InductionRoundPageResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: InductionRoundPageResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InductionRoundPageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InductionRoundPageResponse copyWith(
          void Function(InductionRoundPageResponse) updates) =>
      super.copyWith(
              (message) => updates(message as InductionRoundPageResponse))
          as InductionRoundPageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use InductionRoundPageResponse() / InductionRoundPageResponse.new instead')
  static InductionRoundPageResponse create() => InductionRoundPageResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      InductionRoundPageResponse._();
  @$core.override
  InductionRoundPageResponse createEmptyInstance() =>
      InductionRoundPageResponse._();
  @$core.pragma('dart2js:noInline')
  static InductionRoundPageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<InductionRoundPageResponse>(
          InductionRoundPageResponse.$_createMessage);
  static InductionRoundPageResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class ApplyInductionRequest extends $pb.GeneratedMessage {
  factory ApplyInductionRequest({
    $core.String? roundId,
    $core.String? roleId,
    $core.Iterable<$core.String>? answers,
  }) {
    final result = ApplyInductionRequest._();
    if (roundId != null) result.roundId = roundId;
    if (roleId != null) result.roleId = roleId;
    if (answers != null) result.answers.addAll(answers);
    return result;
  }

  ApplyInductionRequest._();

  factory ApplyInductionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApplyInductionRequest()..mergeFromBuffer(data, registry);
  factory ApplyInductionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApplyInductionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ApplyInductionRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ApplyInductionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'roundId')
    ..aOS(2, _omitFieldNames ? '' : 'roleId')
    ..pPS(3, _omitFieldNames ? '' : 'answers')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApplyInductionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApplyInductionRequest copyWith(
          void Function(ApplyInductionRequest) updates) =>
      super.copyWith((message) => updates(message as ApplyInductionRequest))
          as ApplyInductionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ApplyInductionRequest() / ApplyInductionRequest.new instead')
  static ApplyInductionRequest create() => ApplyInductionRequest._();
  static $pb.GeneratedMessage $_createMessage() => ApplyInductionRequest._();
  @$core.override
  ApplyInductionRequest createEmptyInstance() => ApplyInductionRequest._();
  @$core.pragma('dart2js:noInline')
  static ApplyInductionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ApplyInductionRequest>(
          ApplyInductionRequest.$_createMessage);
  static ApplyInductionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get roundId => $_getSZ(0);
  @$pb.TagNumber(1)
  set roundId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRoundId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRoundId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get roleId => $_getSZ(1);
  @$pb.TagNumber(2)
  set roleId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRoleId() => $_has(1);
  @$pb.TagNumber(2)
  void clearRoleId() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get answers => $_getList(2);
}

class ApplyInductionResponse extends $pb.GeneratedMessage {
  factory ApplyInductionResponse({
    $core.String? applicationId,
  }) {
    final result = ApplyInductionResponse._();
    if (applicationId != null) result.applicationId = applicationId;
    return result;
  }

  ApplyInductionResponse._();

  factory ApplyInductionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApplyInductionResponse()..mergeFromBuffer(data, registry);
  factory ApplyInductionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApplyInductionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ApplyInductionResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ApplyInductionResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'applicationId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApplyInductionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApplyInductionResponse copyWith(
          void Function(ApplyInductionResponse) updates) =>
      super.copyWith((message) => updates(message as ApplyInductionResponse))
          as ApplyInductionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ApplyInductionResponse() / ApplyInductionResponse.new instead')
  static ApplyInductionResponse create() => ApplyInductionResponse._();
  static $pb.GeneratedMessage $_createMessage() => ApplyInductionResponse._();
  @$core.override
  ApplyInductionResponse createEmptyInstance() => ApplyInductionResponse._();
  @$core.pragma('dart2js:noInline')
  static ApplyInductionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ApplyInductionResponse>(
          ApplyInductionResponse.$_createMessage);
  static ApplyInductionResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get applicationId => $_getSZ(0);
  @$pb.TagNumber(1)
  set applicationId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasApplicationId() => $_has(0);
  @$pb.TagNumber(1)
  void clearApplicationId() => $_clearField(1);
}

class DecideInductionApplicationRequest extends $pb.GeneratedMessage {
  factory DecideInductionApplicationRequest({
    $core.String? applicationId,
    $core.String? action,
    $core.String? note,
  }) {
    final result = DecideInductionApplicationRequest._();
    if (applicationId != null) result.applicationId = applicationId;
    if (action != null) result.action = action;
    if (note != null) result.note = note;
    return result;
  }

  DecideInductionApplicationRequest._();

  factory DecideInductionApplicationRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideInductionApplicationRequest()..mergeFromBuffer(data, registry);
  factory DecideInductionApplicationRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideInductionApplicationRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DecideInductionApplicationRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: DecideInductionApplicationRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'applicationId')
    ..aOS(2, _omitFieldNames ? '' : 'action')
    ..aOS(3, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideInductionApplicationRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideInductionApplicationRequest copyWith(
          void Function(DecideInductionApplicationRequest) updates) =>
      super.copyWith((message) =>
              updates(message as DecideInductionApplicationRequest))
          as DecideInductionApplicationRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DecideInductionApplicationRequest() / DecideInductionApplicationRequest.new instead')
  static DecideInductionApplicationRequest create() =>
      DecideInductionApplicationRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      DecideInductionApplicationRequest._();
  @$core.override
  DecideInductionApplicationRequest createEmptyInstance() =>
      DecideInductionApplicationRequest._();
  @$core.pragma('dart2js:noInline')
  static DecideInductionApplicationRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DecideInductionApplicationRequest>(
          DecideInductionApplicationRequest.$_createMessage);
  static DecideInductionApplicationRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get applicationId => $_getSZ(0);
  @$pb.TagNumber(1)
  set applicationId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasApplicationId() => $_has(0);
  @$pb.TagNumber(1)
  void clearApplicationId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get action => $_getSZ(1);
  @$pb.TagNumber(2)
  set action($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAction() => $_has(1);
  @$pb.TagNumber(2)
  void clearAction() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get note => $_getSZ(2);
  @$pb.TagNumber(3)
  set note($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNote() => $_has(2);
  @$pb.TagNumber(3)
  void clearNote() => $_clearField(3);
}

class DecideInductionApplicationResponse extends $pb.GeneratedMessage {
  factory DecideInductionApplicationResponse() =>
      DecideInductionApplicationResponse._();

  DecideInductionApplicationResponse._();

  factory DecideInductionApplicationResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideInductionApplicationResponse()..mergeFromBuffer(data, registry);
  factory DecideInductionApplicationResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideInductionApplicationResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DecideInductionApplicationResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: DecideInductionApplicationResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideInductionApplicationResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideInductionApplicationResponse copyWith(
          void Function(DecideInductionApplicationResponse) updates) =>
      super.copyWith((message) =>
              updates(message as DecideInductionApplicationResponse))
          as DecideInductionApplicationResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DecideInductionApplicationResponse() / DecideInductionApplicationResponse.new instead')
  static DecideInductionApplicationResponse create() =>
      DecideInductionApplicationResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      DecideInductionApplicationResponse._();
  @$core.override
  DecideInductionApplicationResponse createEmptyInstance() =>
      DecideInductionApplicationResponse._();
  @$core.pragma('dart2js:noInline')
  static DecideInductionApplicationResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DecideInductionApplicationResponse>(
          DecideInductionApplicationResponse.$_createMessage);
  static DecideInductionApplicationResponse? _defaultInstance;
}

class OpsSocietiesRequest extends $pb.GeneratedMessage {
  factory OpsSocietiesRequest({
    $core.String? status,
  }) {
    final result = OpsSocietiesRequest._();
    if (status != null) result.status = status;
    return result;
  }

  OpsSocietiesRequest._();

  factory OpsSocietiesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSocietiesRequest()..mergeFromBuffer(data, registry);
  factory OpsSocietiesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSocietiesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsSocietiesRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: OpsSocietiesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSocietiesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSocietiesRequest copyWith(void Function(OpsSocietiesRequest) updates) =>
      super.copyWith((message) => updates(message as OpsSocietiesRequest))
          as OpsSocietiesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use OpsSocietiesRequest() / OpsSocietiesRequest.new instead')
  static OpsSocietiesRequest create() => OpsSocietiesRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsSocietiesRequest._();
  @$core.override
  OpsSocietiesRequest createEmptyInstance() => OpsSocietiesRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsSocietiesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsSocietiesRequest>(
          OpsSocietiesRequest.$_createMessage);
  static OpsSocietiesRequest? _defaultInstance;

  /// open | more_info | decided | all.
  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

class OpsSocietiesResponse extends $pb.GeneratedMessage {
  factory OpsSocietiesResponse({
    $core.String? json,
  }) {
    final result = OpsSocietiesResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsSocietiesResponse._();

  factory OpsSocietiesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSocietiesResponse()..mergeFromBuffer(data, registry);
  factory OpsSocietiesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSocietiesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsSocietiesResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: OpsSocietiesResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSocietiesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSocietiesResponse copyWith(void Function(OpsSocietiesResponse) updates) =>
      super.copyWith((message) => updates(message as OpsSocietiesResponse))
          as OpsSocietiesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsSocietiesResponse() / OpsSocietiesResponse.new instead')
  static OpsSocietiesResponse create() => OpsSocietiesResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsSocietiesResponse._();
  @$core.override
  OpsSocietiesResponse createEmptyInstance() => OpsSocietiesResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsSocietiesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsSocietiesResponse>(
          OpsSocietiesResponse.$_createMessage);
  static OpsSocietiesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsSocietyCaseRequest extends $pb.GeneratedMessage {
  factory OpsSocietyCaseRequest({
    $core.String? societyId,
  }) {
    final result = OpsSocietyCaseRequest._();
    if (societyId != null) result.societyId = societyId;
    return result;
  }

  OpsSocietyCaseRequest._();

  factory OpsSocietyCaseRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSocietyCaseRequest()..mergeFromBuffer(data, registry);
  factory OpsSocietyCaseRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSocietyCaseRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsSocietyCaseRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: OpsSocietyCaseRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSocietyCaseRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSocietyCaseRequest copyWith(
          void Function(OpsSocietyCaseRequest) updates) =>
      super.copyWith((message) => updates(message as OpsSocietyCaseRequest))
          as OpsSocietyCaseRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsSocietyCaseRequest() / OpsSocietyCaseRequest.new instead')
  static OpsSocietyCaseRequest create() => OpsSocietyCaseRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsSocietyCaseRequest._();
  @$core.override
  OpsSocietyCaseRequest createEmptyInstance() => OpsSocietyCaseRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsSocietyCaseRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsSocietyCaseRequest>(
          OpsSocietyCaseRequest.$_createMessage);
  static OpsSocietyCaseRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);
}

class OpsSocietyCaseResponse extends $pb.GeneratedMessage {
  factory OpsSocietyCaseResponse({
    $core.String? json,
  }) {
    final result = OpsSocietyCaseResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsSocietyCaseResponse._();

  factory OpsSocietyCaseResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSocietyCaseResponse()..mergeFromBuffer(data, registry);
  factory OpsSocietyCaseResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSocietyCaseResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsSocietyCaseResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: OpsSocietyCaseResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSocietyCaseResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSocietyCaseResponse copyWith(
          void Function(OpsSocietyCaseResponse) updates) =>
      super.copyWith((message) => updates(message as OpsSocietyCaseResponse))
          as OpsSocietyCaseResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsSocietyCaseResponse() / OpsSocietyCaseResponse.new instead')
  static OpsSocietyCaseResponse create() => OpsSocietyCaseResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsSocietyCaseResponse._();
  @$core.override
  OpsSocietyCaseResponse createEmptyInstance() => OpsSocietyCaseResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsSocietyCaseResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsSocietyCaseResponse>(
          OpsSocietyCaseResponse.$_createMessage);
  static OpsSocietyCaseResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class ClaimSocietyRequest extends $pb.GeneratedMessage {
  factory ClaimSocietyRequest({
    $core.String? societyId,
    $core.bool? claim,
  }) {
    final result = ClaimSocietyRequest._();
    if (societyId != null) result.societyId = societyId;
    if (claim != null) result.claim = claim;
    return result;
  }

  ClaimSocietyRequest._();

  factory ClaimSocietyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimSocietyRequest()..mergeFromBuffer(data, registry);
  factory ClaimSocietyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimSocietyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClaimSocietyRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ClaimSocietyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..aOB(2, _omitFieldNames ? '' : 'claim')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimSocietyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimSocietyRequest copyWith(void Function(ClaimSocietyRequest) updates) =>
      super.copyWith((message) => updates(message as ClaimSocietyRequest))
          as ClaimSocietyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ClaimSocietyRequest() / ClaimSocietyRequest.new instead')
  static ClaimSocietyRequest create() => ClaimSocietyRequest._();
  static $pb.GeneratedMessage $_createMessage() => ClaimSocietyRequest._();
  @$core.override
  ClaimSocietyRequest createEmptyInstance() => ClaimSocietyRequest._();
  @$core.pragma('dart2js:noInline')
  static ClaimSocietyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClaimSocietyRequest>(
          ClaimSocietyRequest.$_createMessage);
  static ClaimSocietyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get claim => $_getBF(1);
  @$pb.TagNumber(2)
  set claim($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasClaim() => $_has(1);
  @$pb.TagNumber(2)
  void clearClaim() => $_clearField(2);
}

class ClaimSocietyResponse extends $pb.GeneratedMessage {
  factory ClaimSocietyResponse() => ClaimSocietyResponse._();

  ClaimSocietyResponse._();

  factory ClaimSocietyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimSocietyResponse()..mergeFromBuffer(data, registry);
  factory ClaimSocietyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimSocietyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClaimSocietyResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ClaimSocietyResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimSocietyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimSocietyResponse copyWith(void Function(ClaimSocietyResponse) updates) =>
      super.copyWith((message) => updates(message as ClaimSocietyResponse))
          as ClaimSocietyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ClaimSocietyResponse() / ClaimSocietyResponse.new instead')
  static ClaimSocietyResponse create() => ClaimSocietyResponse._();
  static $pb.GeneratedMessage $_createMessage() => ClaimSocietyResponse._();
  @$core.override
  ClaimSocietyResponse createEmptyInstance() => ClaimSocietyResponse._();
  @$core.pragma('dart2js:noInline')
  static ClaimSocietyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClaimSocietyResponse>(
          ClaimSocietyResponse.$_createMessage);
  static ClaimSocietyResponse? _defaultInstance;
}

class DecideSocietyRequest extends $pb.GeneratedMessage {
  factory DecideSocietyRequest({
    $core.String? societyId,
    $core.String? action,
    $core.String? reason,
  }) {
    final result = DecideSocietyRequest._();
    if (societyId != null) result.societyId = societyId;
    if (action != null) result.action = action;
    if (reason != null) result.reason = reason;
    return result;
  }

  DecideSocietyRequest._();

  factory DecideSocietyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideSocietyRequest()..mergeFromBuffer(data, registry);
  factory DecideSocietyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideSocietyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DecideSocietyRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: DecideSocietyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..aOS(2, _omitFieldNames ? '' : 'action')
    ..aOS(3, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideSocietyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideSocietyRequest copyWith(void Function(DecideSocietyRequest) updates) =>
      super.copyWith((message) => updates(message as DecideSocietyRequest))
          as DecideSocietyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DecideSocietyRequest() / DecideSocietyRequest.new instead')
  static DecideSocietyRequest create() => DecideSocietyRequest._();
  static $pb.GeneratedMessage $_createMessage() => DecideSocietyRequest._();
  @$core.override
  DecideSocietyRequest createEmptyInstance() => DecideSocietyRequest._();
  @$core.pragma('dart2js:noInline')
  static DecideSocietyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DecideSocietyRequest>(
          DecideSocietyRequest.$_createMessage);
  static DecideSocietyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get action => $_getSZ(1);
  @$pb.TagNumber(2)
  set action($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAction() => $_has(1);
  @$pb.TagNumber(2)
  void clearAction() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get reason => $_getSZ(2);
  @$pb.TagNumber(3)
  set reason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearReason() => $_clearField(3);
}

class DecideSocietyResponse extends $pb.GeneratedMessage {
  factory DecideSocietyResponse() => DecideSocietyResponse._();

  DecideSocietyResponse._();

  factory DecideSocietyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideSocietyResponse()..mergeFromBuffer(data, registry);
  factory DecideSocietyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideSocietyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DecideSocietyResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: DecideSocietyResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideSocietyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideSocietyResponse copyWith(
          void Function(DecideSocietyResponse) updates) =>
      super.copyWith((message) => updates(message as DecideSocietyResponse))
          as DecideSocietyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DecideSocietyResponse() / DecideSocietyResponse.new instead')
  static DecideSocietyResponse create() => DecideSocietyResponse._();
  static $pb.GeneratedMessage $_createMessage() => DecideSocietyResponse._();
  @$core.override
  DecideSocietyResponse createEmptyInstance() => DecideSocietyResponse._();
  @$core.pragma('dart2js:noInline')
  static DecideSocietyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DecideSocietyResponse>(
          DecideSocietyResponse.$_createMessage);
  static DecideSocietyResponse? _defaultInstance;
}

class EventSession extends $pb.GeneratedMessage {
  factory EventSession({
    $core.String? title,
    $core.String? startsAt,
    $core.String? endsAt,
  }) {
    final result = EventSession._();
    if (title != null) result.title = title;
    if (startsAt != null) result.startsAt = startsAt;
    if (endsAt != null) result.endsAt = endsAt;
    return result;
  }

  EventSession._();

  factory EventSession.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventSession()..mergeFromBuffer(data, registry);
  factory EventSession.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventSession()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventSession',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: EventSession.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'title')
    ..aOS(2, _omitFieldNames ? '' : 'startsAt')
    ..aOS(3, _omitFieldNames ? '' : 'endsAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventSession clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventSession copyWith(void Function(EventSession) updates) =>
      super.copyWith((message) => updates(message as EventSession))
          as EventSession;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EventSession() / EventSession.new instead')
  static EventSession create() => EventSession._();
  static $pb.GeneratedMessage $_createMessage() => EventSession._();
  @$core.override
  EventSession createEmptyInstance() => EventSession._();
  @$core.pragma('dart2js:noInline')
  static EventSession getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EventSession>(
          EventSession.$_createMessage);
  static EventSession? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get title => $_getSZ(0);
  @$pb.TagNumber(1)
  set title($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTitle() => $_has(0);
  @$pb.TagNumber(1)
  void clearTitle() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get startsAt => $_getSZ(1);
  @$pb.TagNumber(2)
  set startsAt($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStartsAt() => $_has(1);
  @$pb.TagNumber(2)
  void clearStartsAt() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get endsAt => $_getSZ(2);
  @$pb.TagNumber(3)
  set endsAt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEndsAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearEndsAt() => $_clearField(3);
}

class TicketTypeInput extends $pb.GeneratedMessage {
  factory TicketTypeInput({
    $core.String? name,
    $core.int? capacity,
    $core.int? pricePkr,
  }) {
    final result = TicketTypeInput._();
    if (name != null) result.name = name;
    if (capacity != null) result.capacity = capacity;
    if (pricePkr != null) result.pricePkr = pricePkr;
    return result;
  }

  TicketTypeInput._();

  factory TicketTypeInput.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TicketTypeInput()..mergeFromBuffer(data, registry);
  factory TicketTypeInput.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TicketTypeInput()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TicketTypeInput',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: TicketTypeInput.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aI(2, _omitFieldNames ? '' : 'capacity')
    ..aI(3, _omitFieldNames ? '' : 'pricePkr')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TicketTypeInput clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TicketTypeInput copyWith(void Function(TicketTypeInput) updates) =>
      super.copyWith((message) => updates(message as TicketTypeInput))
          as TicketTypeInput;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TicketTypeInput() / TicketTypeInput.new instead')
  static TicketTypeInput create() => TicketTypeInput._();
  static $pb.GeneratedMessage $_createMessage() => TicketTypeInput._();
  @$core.override
  TicketTypeInput createEmptyInstance() => TicketTypeInput._();
  @$core.pragma('dart2js:noInline')
  static TicketTypeInput getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TicketTypeInput>(
          TicketTypeInput.$_createMessage);
  static TicketTypeInput? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get capacity => $_getIZ(1);
  @$pb.TagNumber(2)
  set capacity($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCapacity() => $_has(1);
  @$pb.TagNumber(2)
  void clearCapacity() => $_clearField(2);

  /// PKR; 0 for a free ticket.
  @$pb.TagNumber(3)
  $core.int get pricePkr => $_getIZ(2);
  @$pb.TagNumber(3)
  set pricePkr($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPricePkr() => $_has(2);
  @$pb.TagNumber(3)
  void clearPricePkr() => $_clearField(3);
}

class EventQuestion extends $pb.GeneratedMessage {
  factory EventQuestion({
    $core.String? label,
    $core.String? kind,
    $core.Iterable<$core.String>? options,
    $core.bool? required,
  }) {
    final result = EventQuestion._();
    if (label != null) result.label = label;
    if (kind != null) result.kind = kind;
    if (options != null) result.options.addAll(options);
    if (required != null) result.required = required;
    return result;
  }

  EventQuestion._();

  factory EventQuestion.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventQuestion()..mergeFromBuffer(data, registry);
  factory EventQuestion.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventQuestion()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventQuestion',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: EventQuestion.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'label')
    ..aOS(2, _omitFieldNames ? '' : 'kind')
    ..pPS(3, _omitFieldNames ? '' : 'options')
    ..aOB(4, _omitFieldNames ? '' : 'required')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventQuestion clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventQuestion copyWith(void Function(EventQuestion) updates) =>
      super.copyWith((message) => updates(message as EventQuestion))
          as EventQuestion;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EventQuestion() / EventQuestion.new instead')
  static EventQuestion create() => EventQuestion._();
  static $pb.GeneratedMessage $_createMessage() => EventQuestion._();
  @$core.override
  EventQuestion createEmptyInstance() => EventQuestion._();
  @$core.pragma('dart2js:noInline')
  static EventQuestion getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EventQuestion>(
          EventQuestion.$_createMessage);
  static EventQuestion? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get label => $_getSZ(0);
  @$pb.TagNumber(1)
  set label($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLabel() => $_has(0);
  @$pb.TagNumber(1)
  void clearLabel() => $_clearField(1);

  /// short | long | single | multi.
  @$pb.TagNumber(2)
  $core.String get kind => $_getSZ(1);
  @$pb.TagNumber(2)
  set kind($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasKind() => $_has(1);
  @$pb.TagNumber(2)
  void clearKind() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get options => $_getList(2);

  @$pb.TagNumber(4)
  $core.bool get required => $_getBF(3);
  @$pb.TagNumber(4)
  set required($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRequired() => $_has(3);
  @$pb.TagNumber(4)
  void clearRequired() => $_clearField(4);
}

class Eligibility extends $pb.GeneratedMessage {
  factory Eligibility({
    $core.String? scope,
    $core.Iterable<$core.String>? departments,
    $core.Iterable<$core.int>? batches,
    $core.Iterable<$core.String>? universities,
  }) {
    final result = Eligibility._();
    if (scope != null) result.scope = scope;
    if (departments != null) result.departments.addAll(departments);
    if (batches != null) result.batches.addAll(batches);
    if (universities != null) result.universities.addAll(universities);
    return result;
  }

  Eligibility._();

  factory Eligibility.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Eligibility()..mergeFromBuffer(data, registry);
  factory Eligibility.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Eligibility()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Eligibility',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: Eligibility.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'scope')
    ..pPS(2, _omitFieldNames ? '' : 'departments')
    ..p<$core.int>(3, _omitFieldNames ? '' : 'batches', $pb.PbFieldType.K3)
    ..pPS(4, _omitFieldNames ? '' : 'universities')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Eligibility clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Eligibility copyWith(void Function(Eligibility) updates) =>
      super.copyWith((message) => updates(message as Eligibility))
          as Eligibility;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Eligibility() / Eligibility.new instead')
  static Eligibility create() => Eligibility._();
  static $pb.GeneratedMessage $_createMessage() => Eligibility._();
  @$core.override
  Eligibility createEmptyInstance() => Eligibility._();
  @$core.pragma('dart2js:noInline')
  static Eligibility getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Eligibility>(
          Eligibility.$_createMessage);
  static Eligibility? _defaultInstance;

  /// university | all | groups | universities | public (December 2026 rework, part 3).
  @$pb.TagNumber(1)
  $core.String get scope => $_getSZ(0);
  @$pb.TagNumber(1)
  set scope($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasScope() => $_has(0);
  @$pb.TagNumber(1)
  void clearScope() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get departments => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$core.int> get batches => $_getList(2);

  /// The chosen universities' ids, for scope universities (1 to 20).
  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get universities => $_getList(3);
}

class SaveSocietyEventRequest extends $pb.GeneratedMessage {
  factory SaveSocietyEventRequest({
    $core.String? societyId,
    $core.String? eventId,
    $core.String? type,
    $core.String? title,
    $core.String? description,
    $core.String? coverPath,
    $core.String? location,
    $core.String? link,
    $core.Iterable<EventSession>? sessions,
    $core.Iterable<TicketTypeInput>? ticketTypes,
    Eligibility? eligibility,
    $core.int? teamMin,
    $core.int? teamMax,
    $core.String? approvalMode,
    $core.String? registrationOpensAt,
    $core.String? registrationClosesAt,
    $core.Iterable<EventQuestion>? questions,
    $core.Iterable<$core.String>? recordKinds,
    $core.int? completedMin,
    $core.bool? volunteerHours,
    $core.String? refundPolicy,
    $core.int? refundDays,
    $core.Iterable<$core.String>? cohosts,
    $core.bool? asMe,
    $core.Iterable<$core.String>? cohostUsernames,
    $core.String? orgId,
    $core.String? feeBearer,
  }) {
    final result = SaveSocietyEventRequest._();
    if (societyId != null) result.societyId = societyId;
    if (eventId != null) result.eventId = eventId;
    if (type != null) result.type = type;
    if (title != null) result.title = title;
    if (description != null) result.description = description;
    if (coverPath != null) result.coverPath = coverPath;
    if (location != null) result.location = location;
    if (link != null) result.link = link;
    if (sessions != null) result.sessions.addAll(sessions);
    if (ticketTypes != null) result.ticketTypes.addAll(ticketTypes);
    if (eligibility != null) result.eligibility = eligibility;
    if (teamMin != null) result.teamMin = teamMin;
    if (teamMax != null) result.teamMax = teamMax;
    if (approvalMode != null) result.approvalMode = approvalMode;
    if (registrationOpensAt != null)
      result.registrationOpensAt = registrationOpensAt;
    if (registrationClosesAt != null)
      result.registrationClosesAt = registrationClosesAt;
    if (questions != null) result.questions.addAll(questions);
    if (recordKinds != null) result.recordKinds.addAll(recordKinds);
    if (completedMin != null) result.completedMin = completedMin;
    if (volunteerHours != null) result.volunteerHours = volunteerHours;
    if (refundPolicy != null) result.refundPolicy = refundPolicy;
    if (refundDays != null) result.refundDays = refundDays;
    if (cohosts != null) result.cohosts.addAll(cohosts);
    if (asMe != null) result.asMe = asMe;
    if (cohostUsernames != null) result.cohostUsernames.addAll(cohostUsernames);
    if (orgId != null) result.orgId = orgId;
    if (feeBearer != null) result.feeBearer = feeBearer;
    return result;
  }

  SaveSocietyEventRequest._();

  factory SaveSocietyEventRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveSocietyEventRequest()..mergeFromBuffer(data, registry);
  factory SaveSocietyEventRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveSocietyEventRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveSocietyEventRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SaveSocietyEventRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..aOS(2, _omitFieldNames ? '' : 'eventId')
    ..aOS(3, _omitFieldNames ? '' : 'type')
    ..aOS(4, _omitFieldNames ? '' : 'title')
    ..aOS(5, _omitFieldNames ? '' : 'description')
    ..aOS(6, _omitFieldNames ? '' : 'coverPath')
    ..aOS(7, _omitFieldNames ? '' : 'location')
    ..aOS(8, _omitFieldNames ? '' : 'link')
    ..pPM<EventSession>(9, _omitFieldNames ? '' : 'sessions',
        subBuilder: EventSession.$_createMessage)
    ..pPM<TicketTypeInput>(10, _omitFieldNames ? '' : 'ticketTypes',
        subBuilder: TicketTypeInput.$_createMessage)
    ..aOM<Eligibility>(11, _omitFieldNames ? '' : 'eligibility',
        subBuilder: Eligibility.$_createMessage)
    ..aI(12, _omitFieldNames ? '' : 'teamMin')
    ..aI(13, _omitFieldNames ? '' : 'teamMax')
    ..aOS(14, _omitFieldNames ? '' : 'approvalMode')
    ..aOS(15, _omitFieldNames ? '' : 'registrationOpensAt')
    ..aOS(16, _omitFieldNames ? '' : 'registrationClosesAt')
    ..pPM<EventQuestion>(17, _omitFieldNames ? '' : 'questions',
        subBuilder: EventQuestion.$_createMessage)
    ..pPS(18, _omitFieldNames ? '' : 'recordKinds')
    ..aI(19, _omitFieldNames ? '' : 'completedMin')
    ..aOB(20, _omitFieldNames ? '' : 'volunteerHours')
    ..aOS(21, _omitFieldNames ? '' : 'refundPolicy')
    ..aI(22, _omitFieldNames ? '' : 'refundDays')
    ..pPS(23, _omitFieldNames ? '' : 'cohosts')
    ..aOB(24, _omitFieldNames ? '' : 'asMe')
    ..pPS(25, _omitFieldNames ? '' : 'cohostUsernames')
    ..aOS(26, _omitFieldNames ? '' : 'orgId')
    ..aOS(27, _omitFieldNames ? '' : 'feeBearer')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveSocietyEventRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveSocietyEventRequest copyWith(
          void Function(SaveSocietyEventRequest) updates) =>
      super.copyWith((message) => updates(message as SaveSocietyEventRequest))
          as SaveSocietyEventRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveSocietyEventRequest() / SaveSocietyEventRequest.new instead')
  static SaveSocietyEventRequest create() => SaveSocietyEventRequest._();
  static $pb.GeneratedMessage $_createMessage() => SaveSocietyEventRequest._();
  @$core.override
  SaveSocietyEventRequest createEmptyInstance() => SaveSocietyEventRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveSocietyEventRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveSocietyEventRequest>(
          SaveSocietyEventRequest.$_createMessage);
  static SaveSocietyEventRequest? _defaultInstance;

  /// The host society; empty when as_me is set.
  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);

  /// Empty for a new draft.
  @$pb.TagNumber(2)
  $core.String get eventId => $_getSZ(1);
  @$pb.TagNumber(2)
  set eventId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEventId() => $_has(1);
  @$pb.TagNumber(2)
  void clearEventId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get type => $_getSZ(2);
  @$pb.TagNumber(3)
  set type($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasType() => $_has(2);
  @$pb.TagNumber(3)
  void clearType() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get title => $_getSZ(3);
  @$pb.TagNumber(4)
  set title($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTitle() => $_has(3);
  @$pb.TagNumber(4)
  void clearTitle() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get description => $_getSZ(4);
  @$pb.TagNumber(5)
  set description($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDescription() => $_has(4);
  @$pb.TagNumber(5)
  void clearDescription() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get coverPath => $_getSZ(5);
  @$pb.TagNumber(6)
  set coverPath($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCoverPath() => $_has(5);
  @$pb.TagNumber(6)
  void clearCoverPath() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get location => $_getSZ(6);
  @$pb.TagNumber(7)
  set location($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasLocation() => $_has(6);
  @$pb.TagNumber(7)
  void clearLocation() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get link => $_getSZ(7);
  @$pb.TagNumber(8)
  set link($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasLink() => $_has(7);
  @$pb.TagNumber(8)
  void clearLink() => $_clearField(8);

  @$pb.TagNumber(9)
  $pb.PbList<EventSession> get sessions => $_getList(8);

  @$pb.TagNumber(10)
  $pb.PbList<TicketTypeInput> get ticketTypes => $_getList(9);

  @$pb.TagNumber(11)
  Eligibility get eligibility => $_getN(10);
  @$pb.TagNumber(11)
  set eligibility(Eligibility value) => $_setField(11, value);
  @$pb.TagNumber(11)
  $core.bool hasEligibility() => $_has(10);
  @$pb.TagNumber(11)
  void clearEligibility() => $_clearField(11);
  @$pb.TagNumber(11)
  Eligibility ensureEligibility() => $_ensure(10);

  /// 0 for no teams.
  @$pb.TagNumber(12)
  $core.int get teamMin => $_getIZ(11);
  @$pb.TagNumber(12)
  set teamMin($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasTeamMin() => $_has(11);
  @$pb.TagNumber(12)
  void clearTeamMin() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.int get teamMax => $_getIZ(12);
  @$pb.TagNumber(13)
  set teamMax($core.int value) => $_setSignedInt32(12, value);
  @$pb.TagNumber(13)
  $core.bool hasTeamMax() => $_has(12);
  @$pb.TagNumber(13)
  void clearTeamMax() => $_clearField(13);

  /// automatic | manual.
  @$pb.TagNumber(14)
  $core.String get approvalMode => $_getSZ(13);
  @$pb.TagNumber(14)
  set approvalMode($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasApprovalMode() => $_has(13);
  @$pb.TagNumber(14)
  void clearApprovalMode() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get registrationOpensAt => $_getSZ(14);
  @$pb.TagNumber(15)
  set registrationOpensAt($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasRegistrationOpensAt() => $_has(14);
  @$pb.TagNumber(15)
  void clearRegistrationOpensAt() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.String get registrationClosesAt => $_getSZ(15);
  @$pb.TagNumber(16)
  set registrationClosesAt($core.String value) => $_setString(15, value);
  @$pb.TagNumber(16)
  $core.bool hasRegistrationClosesAt() => $_has(15);
  @$pb.TagNumber(16)
  void clearRegistrationClosesAt() => $_clearField(16);

  @$pb.TagNumber(17)
  $pb.PbList<EventQuestion> get questions => $_getList(16);

  @$pb.TagNumber(18)
  $pb.PbList<$core.String> get recordKinds => $_getList(17);

  @$pb.TagNumber(19)
  $core.int get completedMin => $_getIZ(18);
  @$pb.TagNumber(19)
  set completedMin($core.int value) => $_setSignedInt32(18, value);
  @$pb.TagNumber(19)
  $core.bool hasCompletedMin() => $_has(18);
  @$pb.TagNumber(19)
  void clearCompletedMin() => $_clearField(19);

  @$pb.TagNumber(20)
  $core.bool get volunteerHours => $_getBF(19);
  @$pb.TagNumber(20)
  set volunteerHours($core.bool value) => $_setBool(19, value);
  @$pb.TagNumber(20)
  $core.bool hasVolunteerHours() => $_has(19);
  @$pb.TagNumber(20)
  void clearVolunteerHours() => $_clearField(20);

  /// none | until.
  @$pb.TagNumber(21)
  $core.String get refundPolicy => $_getSZ(20);
  @$pb.TagNumber(21)
  set refundPolicy($core.String value) => $_setString(20, value);
  @$pb.TagNumber(21)
  $core.bool hasRefundPolicy() => $_has(20);
  @$pb.TagNumber(21)
  void clearRefundPolicy() => $_clearField(21);

  @$pb.TagNumber(22)
  $core.int get refundDays => $_getIZ(21);
  @$pb.TagNumber(22)
  set refundDays($core.int value) => $_setSignedInt32(21, value);
  @$pb.TagNumber(22)
  $core.bool hasRefundDays() => $_has(21);
  @$pb.TagNumber(22)
  void clearRefundDays() => $_clearField(22);

  /// Co-hosts by slug: verified societies, who accept.
  @$pb.TagNumber(23)
  $pb.PbList<$core.String> get cohosts => $_getList(22);

  /// The caller hosts the event as themself, a student (December 2026 rework, part 3).
  @$pb.TagNumber(24)
  $core.bool get asMe => $_getBF(23);
  @$pb.TagNumber(24)
  set asMe($core.bool value) => $_setBool(23, value);
  @$pb.TagNumber(24)
  $core.bool hasAsMe() => $_has(23);
  @$pb.TagNumber(24)
  void clearAsMe() => $_clearField(24);

  /// Co-hosts by username: students, who accept.
  @$pb.TagNumber(25)
  $pb.PbList<$core.String> get cohostUsernames => $_getList(24);

  /// The host organisation (December 2026 rework, part 3.4); mutually exclusive with society_id and as_me.
  @$pb.TagNumber(26)
  $core.String get orgId => $_getSZ(25);
  @$pb.TagNumber(26)
  set orgId($core.String value) => $_setString(25, value);
  @$pb.TagNumber(26)
  $core.bool hasOrgId() => $_has(25);
  @$pb.TagNumber(26)
  void clearOrgId() => $_clearField(26);

  /// Who bears Skilient's ticket fee on paid events: buyer | host (December 2026 rework, part 3b).
  @$pb.TagNumber(27)
  $core.String get feeBearer => $_getSZ(26);
  @$pb.TagNumber(27)
  set feeBearer($core.String value) => $_setString(26, value);
  @$pb.TagNumber(27)
  $core.bool hasFeeBearer() => $_has(26);
  @$pb.TagNumber(27)
  void clearFeeBearer() => $_clearField(27);
}

class SaveSocietyEventResponse extends $pb.GeneratedMessage {
  factory SaveSocietyEventResponse({
    $core.String? eventId,
  }) {
    final result = SaveSocietyEventResponse._();
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  SaveSocietyEventResponse._();

  factory SaveSocietyEventResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveSocietyEventResponse()..mergeFromBuffer(data, registry);
  factory SaveSocietyEventResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveSocietyEventResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveSocietyEventResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SaveSocietyEventResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveSocietyEventResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveSocietyEventResponse copyWith(
          void Function(SaveSocietyEventResponse) updates) =>
      super.copyWith((message) => updates(message as SaveSocietyEventResponse))
          as SaveSocietyEventResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveSocietyEventResponse() / SaveSocietyEventResponse.new instead')
  static SaveSocietyEventResponse create() => SaveSocietyEventResponse._();
  static $pb.GeneratedMessage $_createMessage() => SaveSocietyEventResponse._();
  @$core.override
  SaveSocietyEventResponse createEmptyInstance() =>
      SaveSocietyEventResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveSocietyEventResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveSocietyEventResponse>(
          SaveSocietyEventResponse.$_createMessage);
  static SaveSocietyEventResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);
}

class PublishEventRequest extends $pb.GeneratedMessage {
  factory PublishEventRequest({
    $core.String? eventId,
  }) {
    final result = PublishEventRequest._();
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  PublishEventRequest._();

  factory PublishEventRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublishEventRequest()..mergeFromBuffer(data, registry);
  factory PublishEventRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublishEventRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PublishEventRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: PublishEventRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublishEventRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublishEventRequest copyWith(void Function(PublishEventRequest) updates) =>
      super.copyWith((message) => updates(message as PublishEventRequest))
          as PublishEventRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use PublishEventRequest() / PublishEventRequest.new instead')
  static PublishEventRequest create() => PublishEventRequest._();
  static $pb.GeneratedMessage $_createMessage() => PublishEventRequest._();
  @$core.override
  PublishEventRequest createEmptyInstance() => PublishEventRequest._();
  @$core.pragma('dart2js:noInline')
  static PublishEventRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PublishEventRequest>(
          PublishEventRequest.$_createMessage);
  static PublishEventRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);
}

class PublishEventResponse extends $pb.GeneratedMessage {
  factory PublishEventResponse({
    $core.String? postId,
  }) {
    final result = PublishEventResponse._();
    if (postId != null) result.postId = postId;
    return result;
  }

  PublishEventResponse._();

  factory PublishEventResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublishEventResponse()..mergeFromBuffer(data, registry);
  factory PublishEventResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublishEventResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PublishEventResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: PublishEventResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublishEventResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublishEventResponse copyWith(void Function(PublishEventResponse) updates) =>
      super.copyWith((message) => updates(message as PublishEventResponse))
          as PublishEventResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PublishEventResponse() / PublishEventResponse.new instead')
  static PublishEventResponse create() => PublishEventResponse._();
  static $pb.GeneratedMessage $_createMessage() => PublishEventResponse._();
  @$core.override
  PublishEventResponse createEmptyInstance() => PublishEventResponse._();
  @$core.pragma('dart2js:noInline')
  static PublishEventResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PublishEventResponse>(
          PublishEventResponse.$_createMessage);
  static PublishEventResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);
}

class CancelSocietyEventRequest extends $pb.GeneratedMessage {
  factory CancelSocietyEventRequest({
    $core.String? eventId,
    $core.String? reason,
  }) {
    final result = CancelSocietyEventRequest._();
    if (eventId != null) result.eventId = eventId;
    if (reason != null) result.reason = reason;
    return result;
  }

  CancelSocietyEventRequest._();

  factory CancelSocietyEventRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelSocietyEventRequest()..mergeFromBuffer(data, registry);
  factory CancelSocietyEventRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelSocietyEventRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelSocietyEventRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: CancelSocietyEventRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelSocietyEventRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelSocietyEventRequest copyWith(
          void Function(CancelSocietyEventRequest) updates) =>
      super.copyWith((message) => updates(message as CancelSocietyEventRequest))
          as CancelSocietyEventRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CancelSocietyEventRequest() / CancelSocietyEventRequest.new instead')
  static CancelSocietyEventRequest create() => CancelSocietyEventRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CancelSocietyEventRequest._();
  @$core.override
  CancelSocietyEventRequest createEmptyInstance() =>
      CancelSocietyEventRequest._();
  @$core.pragma('dart2js:noInline')
  static CancelSocietyEventRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelSocietyEventRequest>(
          CancelSocietyEventRequest.$_createMessage);
  static CancelSocietyEventRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get reason => $_getSZ(1);
  @$pb.TagNumber(2)
  set reason($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReason() => $_has(1);
  @$pb.TagNumber(2)
  void clearReason() => $_clearField(2);
}

class CancelSocietyEventResponse extends $pb.GeneratedMessage {
  factory CancelSocietyEventResponse() => CancelSocietyEventResponse._();

  CancelSocietyEventResponse._();

  factory CancelSocietyEventResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelSocietyEventResponse()..mergeFromBuffer(data, registry);
  factory CancelSocietyEventResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelSocietyEventResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelSocietyEventResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: CancelSocietyEventResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelSocietyEventResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelSocietyEventResponse copyWith(
          void Function(CancelSocietyEventResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CancelSocietyEventResponse))
          as CancelSocietyEventResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CancelSocietyEventResponse() / CancelSocietyEventResponse.new instead')
  static CancelSocietyEventResponse create() => CancelSocietyEventResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CancelSocietyEventResponse._();
  @$core.override
  CancelSocietyEventResponse createEmptyInstance() =>
      CancelSocietyEventResponse._();
  @$core.pragma('dart2js:noInline')
  static CancelSocietyEventResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelSocietyEventResponse>(
          CancelSocietyEventResponse.$_createMessage);
  static CancelSocietyEventResponse? _defaultInstance;
}

class EventEditPayloadRequest extends $pb.GeneratedMessage {
  factory EventEditPayloadRequest({
    $core.String? eventId,
  }) {
    final result = EventEditPayloadRequest._();
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  EventEditPayloadRequest._();

  factory EventEditPayloadRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventEditPayloadRequest()..mergeFromBuffer(data, registry);
  factory EventEditPayloadRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventEditPayloadRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventEditPayloadRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: EventEditPayloadRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventEditPayloadRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventEditPayloadRequest copyWith(
          void Function(EventEditPayloadRequest) updates) =>
      super.copyWith((message) => updates(message as EventEditPayloadRequest))
          as EventEditPayloadRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use EventEditPayloadRequest() / EventEditPayloadRequest.new instead')
  static EventEditPayloadRequest create() => EventEditPayloadRequest._();
  static $pb.GeneratedMessage $_createMessage() => EventEditPayloadRequest._();
  @$core.override
  EventEditPayloadRequest createEmptyInstance() => EventEditPayloadRequest._();
  @$core.pragma('dart2js:noInline')
  static EventEditPayloadRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EventEditPayloadRequest>(
          EventEditPayloadRequest.$_createMessage);
  static EventEditPayloadRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);
}

class EventEditPayloadResponse extends $pb.GeneratedMessage {
  factory EventEditPayloadResponse({
    $core.String? json,
  }) {
    final result = EventEditPayloadResponse._();
    if (json != null) result.json = json;
    return result;
  }

  EventEditPayloadResponse._();

  factory EventEditPayloadResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventEditPayloadResponse()..mergeFromBuffer(data, registry);
  factory EventEditPayloadResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventEditPayloadResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventEditPayloadResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: EventEditPayloadResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventEditPayloadResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventEditPayloadResponse copyWith(
          void Function(EventEditPayloadResponse) updates) =>
      super.copyWith((message) => updates(message as EventEditPayloadResponse))
          as EventEditPayloadResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use EventEditPayloadResponse() / EventEditPayloadResponse.new instead')
  static EventEditPayloadResponse create() => EventEditPayloadResponse._();
  static $pb.GeneratedMessage $_createMessage() => EventEditPayloadResponse._();
  @$core.override
  EventEditPayloadResponse createEmptyInstance() =>
      EventEditPayloadResponse._();
  @$core.pragma('dart2js:noInline')
  static EventEditPayloadResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EventEditPayloadResponse>(
          EventEditPayloadResponse.$_createMessage);
  static EventEditPayloadResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class AnswerCohostRequest extends $pb.GeneratedMessage {
  factory AnswerCohostRequest({
    $core.String? eventId,
    $core.String? societyId,
    $core.bool? accept,
  }) {
    final result = AnswerCohostRequest._();
    if (eventId != null) result.eventId = eventId;
    if (societyId != null) result.societyId = societyId;
    if (accept != null) result.accept = accept;
    return result;
  }

  AnswerCohostRequest._();

  factory AnswerCohostRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerCohostRequest()..mergeFromBuffer(data, registry);
  factory AnswerCohostRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerCohostRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AnswerCohostRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: AnswerCohostRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'societyId')
    ..aOB(3, _omitFieldNames ? '' : 'accept')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerCohostRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerCohostRequest copyWith(void Function(AnswerCohostRequest) updates) =>
      super.copyWith((message) => updates(message as AnswerCohostRequest))
          as AnswerCohostRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use AnswerCohostRequest() / AnswerCohostRequest.new instead')
  static AnswerCohostRequest create() => AnswerCohostRequest._();
  static $pb.GeneratedMessage $_createMessage() => AnswerCohostRequest._();
  @$core.override
  AnswerCohostRequest createEmptyInstance() => AnswerCohostRequest._();
  @$core.pragma('dart2js:noInline')
  static AnswerCohostRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AnswerCohostRequest>(
          AnswerCohostRequest.$_createMessage);
  static AnswerCohostRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  /// The co-host society the caller answers for; empty when the caller was invited as themself.
  @$pb.TagNumber(2)
  $core.String get societyId => $_getSZ(1);
  @$pb.TagNumber(2)
  set societyId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSocietyId() => $_has(1);
  @$pb.TagNumber(2)
  void clearSocietyId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get accept => $_getBF(2);
  @$pb.TagNumber(3)
  set accept($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAccept() => $_has(2);
  @$pb.TagNumber(3)
  void clearAccept() => $_clearField(3);
}

class AnswerCohostResponse extends $pb.GeneratedMessage {
  factory AnswerCohostResponse() => AnswerCohostResponse._();

  AnswerCohostResponse._();

  factory AnswerCohostResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerCohostResponse()..mergeFromBuffer(data, registry);
  factory AnswerCohostResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerCohostResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AnswerCohostResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: AnswerCohostResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerCohostResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerCohostResponse copyWith(void Function(AnswerCohostResponse) updates) =>
      super.copyWith((message) => updates(message as AnswerCohostResponse))
          as AnswerCohostResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AnswerCohostResponse() / AnswerCohostResponse.new instead')
  static AnswerCohostResponse create() => AnswerCohostResponse._();
  static $pb.GeneratedMessage $_createMessage() => AnswerCohostResponse._();
  @$core.override
  AnswerCohostResponse createEmptyInstance() => AnswerCohostResponse._();
  @$core.pragma('dart2js:noInline')
  static AnswerCohostResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AnswerCohostResponse>(
          AnswerCohostResponse.$_createMessage);
  static AnswerCohostResponse? _defaultInstance;
}

class SocietyEventsRequest extends $pb.GeneratedMessage {
  factory SocietyEventsRequest({
    $core.String? when,
    $core.String? type,
  }) {
    final result = SocietyEventsRequest._();
    if (when != null) result.when = when;
    if (type != null) result.type = type;
    return result;
  }

  SocietyEventsRequest._();

  factory SocietyEventsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyEventsRequest()..mergeFromBuffer(data, registry);
  factory SocietyEventsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyEventsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyEventsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SocietyEventsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'when')
    ..aOS(2, _omitFieldNames ? '' : 'type')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyEventsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyEventsRequest copyWith(void Function(SocietyEventsRequest) updates) =>
      super.copyWith((message) => updates(message as SocietyEventsRequest))
          as SocietyEventsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SocietyEventsRequest() / SocietyEventsRequest.new instead')
  static SocietyEventsRequest create() => SocietyEventsRequest._();
  static $pb.GeneratedMessage $_createMessage() => SocietyEventsRequest._();
  @$core.override
  SocietyEventsRequest createEmptyInstance() => SocietyEventsRequest._();
  @$core.pragma('dart2js:noInline')
  static SocietyEventsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyEventsRequest>(
          SocietyEventsRequest.$_createMessage);
  static SocietyEventsRequest? _defaultInstance;

  /// upcoming | past | mine.
  @$pb.TagNumber(1)
  $core.String get when => $_getSZ(0);
  @$pb.TagNumber(1)
  set when($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWhen() => $_has(0);
  @$pb.TagNumber(1)
  void clearWhen() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get type => $_getSZ(1);
  @$pb.TagNumber(2)
  set type($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasType() => $_has(1);
  @$pb.TagNumber(2)
  void clearType() => $_clearField(2);
}

class SocietyEventsResponse extends $pb.GeneratedMessage {
  factory SocietyEventsResponse({
    $core.String? json,
  }) {
    final result = SocietyEventsResponse._();
    if (json != null) result.json = json;
    return result;
  }

  SocietyEventsResponse._();

  factory SocietyEventsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyEventsResponse()..mergeFromBuffer(data, registry);
  factory SocietyEventsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyEventsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyEventsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SocietyEventsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyEventsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyEventsResponse copyWith(
          void Function(SocietyEventsResponse) updates) =>
      super.copyWith((message) => updates(message as SocietyEventsResponse))
          as SocietyEventsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SocietyEventsResponse() / SocietyEventsResponse.new instead')
  static SocietyEventsResponse create() => SocietyEventsResponse._();
  static $pb.GeneratedMessage $_createMessage() => SocietyEventsResponse._();
  @$core.override
  SocietyEventsResponse createEmptyInstance() => SocietyEventsResponse._();
  @$core.pragma('dart2js:noInline')
  static SocietyEventsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyEventsResponse>(
          SocietyEventsResponse.$_createMessage);
  static SocietyEventsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class EventPageRequest extends $pb.GeneratedMessage {
  factory EventPageRequest({
    $core.String? eventId,
  }) {
    final result = EventPageRequest._();
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  EventPageRequest._();

  factory EventPageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventPageRequest()..mergeFromBuffer(data, registry);
  factory EventPageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventPageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventPageRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: EventPageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventPageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventPageRequest copyWith(void Function(EventPageRequest) updates) =>
      super.copyWith((message) => updates(message as EventPageRequest))
          as EventPageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EventPageRequest() / EventPageRequest.new instead')
  static EventPageRequest create() => EventPageRequest._();
  static $pb.GeneratedMessage $_createMessage() => EventPageRequest._();
  @$core.override
  EventPageRequest createEmptyInstance() => EventPageRequest._();
  @$core.pragma('dart2js:noInline')
  static EventPageRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EventPageRequest>(
          EventPageRequest.$_createMessage);
  static EventPageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);
}

class EventPageResponse extends $pb.GeneratedMessage {
  factory EventPageResponse({
    $core.String? json,
  }) {
    final result = EventPageResponse._();
    if (json != null) result.json = json;
    return result;
  }

  EventPageResponse._();

  factory EventPageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventPageResponse()..mergeFromBuffer(data, registry);
  factory EventPageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventPageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventPageResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: EventPageResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventPageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventPageResponse copyWith(void Function(EventPageResponse) updates) =>
      super.copyWith((message) => updates(message as EventPageResponse))
          as EventPageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EventPageResponse() / EventPageResponse.new instead')
  static EventPageResponse create() => EventPageResponse._();
  static $pb.GeneratedMessage $_createMessage() => EventPageResponse._();
  @$core.override
  EventPageResponse createEmptyInstance() => EventPageResponse._();
  @$core.pragma('dart2js:noInline')
  static EventPageResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EventPageResponse>(
          EventPageResponse.$_createMessage);
  static EventPageResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class SocietyEventListRequest extends $pb.GeneratedMessage {
  factory SocietyEventListRequest({
    $core.String? societyId,
  }) {
    final result = SocietyEventListRequest._();
    if (societyId != null) result.societyId = societyId;
    return result;
  }

  SocietyEventListRequest._();

  factory SocietyEventListRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyEventListRequest()..mergeFromBuffer(data, registry);
  factory SocietyEventListRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyEventListRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyEventListRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SocietyEventListRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyEventListRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyEventListRequest copyWith(
          void Function(SocietyEventListRequest) updates) =>
      super.copyWith((message) => updates(message as SocietyEventListRequest))
          as SocietyEventListRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SocietyEventListRequest() / SocietyEventListRequest.new instead')
  static SocietyEventListRequest create() => SocietyEventListRequest._();
  static $pb.GeneratedMessage $_createMessage() => SocietyEventListRequest._();
  @$core.override
  SocietyEventListRequest createEmptyInstance() => SocietyEventListRequest._();
  @$core.pragma('dart2js:noInline')
  static SocietyEventListRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyEventListRequest>(
          SocietyEventListRequest.$_createMessage);
  static SocietyEventListRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);
}

class SocietyEventListResponse extends $pb.GeneratedMessage {
  factory SocietyEventListResponse({
    $core.String? json,
  }) {
    final result = SocietyEventListResponse._();
    if (json != null) result.json = json;
    return result;
  }

  SocietyEventListResponse._();

  factory SocietyEventListResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyEventListResponse()..mergeFromBuffer(data, registry);
  factory SocietyEventListResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyEventListResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyEventListResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SocietyEventListResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyEventListResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyEventListResponse copyWith(
          void Function(SocietyEventListResponse) updates) =>
      super.copyWith((message) => updates(message as SocietyEventListResponse))
          as SocietyEventListResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SocietyEventListResponse() / SocietyEventListResponse.new instead')
  static SocietyEventListResponse create() => SocietyEventListResponse._();
  static $pb.GeneratedMessage $_createMessage() => SocietyEventListResponse._();
  @$core.override
  SocietyEventListResponse createEmptyInstance() =>
      SocietyEventListResponse._();
  @$core.pragma('dart2js:noInline')
  static SocietyEventListResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyEventListResponse>(
          SocietyEventListResponse.$_createMessage);
  static SocietyEventListResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OrgEventsRequest extends $pb.GeneratedMessage {
  factory OrgEventsRequest({
    $core.String? orgId,
  }) {
    final result = OrgEventsRequest._();
    if (orgId != null) result.orgId = orgId;
    return result;
  }

  OrgEventsRequest._();

  factory OrgEventsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OrgEventsRequest()..mergeFromBuffer(data, registry);
  factory OrgEventsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OrgEventsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OrgEventsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: OrgEventsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'orgId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrgEventsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrgEventsRequest copyWith(void Function(OrgEventsRequest) updates) =>
      super.copyWith((message) => updates(message as OrgEventsRequest))
          as OrgEventsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OrgEventsRequest() / OrgEventsRequest.new instead')
  static OrgEventsRequest create() => OrgEventsRequest._();
  static $pb.GeneratedMessage $_createMessage() => OrgEventsRequest._();
  @$core.override
  OrgEventsRequest createEmptyInstance() => OrgEventsRequest._();
  @$core.pragma('dart2js:noInline')
  static OrgEventsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OrgEventsRequest>(
          OrgEventsRequest.$_createMessage);
  static OrgEventsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get orgId => $_getSZ(0);
  @$pb.TagNumber(1)
  set orgId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOrgId() => $_has(0);
  @$pb.TagNumber(1)
  void clearOrgId() => $_clearField(1);
}

class OrgEventsResponse extends $pb.GeneratedMessage {
  factory OrgEventsResponse({
    $core.String? json,
  }) {
    final result = OrgEventsResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OrgEventsResponse._();

  factory OrgEventsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OrgEventsResponse()..mergeFromBuffer(data, registry);
  factory OrgEventsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OrgEventsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OrgEventsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: OrgEventsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrgEventsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrgEventsResponse copyWith(void Function(OrgEventsResponse) updates) =>
      super.copyWith((message) => updates(message as OrgEventsResponse))
          as OrgEventsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OrgEventsResponse() / OrgEventsResponse.new instead')
  static OrgEventsResponse create() => OrgEventsResponse._();
  static $pb.GeneratedMessage $_createMessage() => OrgEventsResponse._();
  @$core.override
  OrgEventsResponse createEmptyInstance() => OrgEventsResponse._();
  @$core.pragma('dart2js:noInline')
  static OrgEventsResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OrgEventsResponse>(
          OrgEventsResponse.$_createMessage);
  static OrgEventsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class RegisterEventRequest extends $pb.GeneratedMessage {
  factory RegisterEventRequest({
    $core.String? eventId,
    $core.String? ticketTypeId,
    $core.String? answersJson,
    $core.String? teamCreate,
    $core.String? teamCode,
  }) {
    final result = RegisterEventRequest._();
    if (eventId != null) result.eventId = eventId;
    if (ticketTypeId != null) result.ticketTypeId = ticketTypeId;
    if (answersJson != null) result.answersJson = answersJson;
    if (teamCreate != null) result.teamCreate = teamCreate;
    if (teamCode != null) result.teamCode = teamCode;
    return result;
  }

  RegisterEventRequest._();

  factory RegisterEventRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RegisterEventRequest()..mergeFromBuffer(data, registry);
  factory RegisterEventRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RegisterEventRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RegisterEventRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: RegisterEventRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'ticketTypeId')
    ..aOS(3, _omitFieldNames ? '' : 'answersJson')
    ..aOS(4, _omitFieldNames ? '' : 'teamCreate')
    ..aOS(5, _omitFieldNames ? '' : 'teamCode')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterEventRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterEventRequest copyWith(void Function(RegisterEventRequest) updates) =>
      super.copyWith((message) => updates(message as RegisterEventRequest))
          as RegisterEventRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RegisterEventRequest() / RegisterEventRequest.new instead')
  static RegisterEventRequest create() => RegisterEventRequest._();
  static $pb.GeneratedMessage $_createMessage() => RegisterEventRequest._();
  @$core.override
  RegisterEventRequest createEmptyInstance() => RegisterEventRequest._();
  @$core.pragma('dart2js:noInline')
  static RegisterEventRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RegisterEventRequest>(
          RegisterEventRequest.$_createMessage);
  static RegisterEventRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get ticketTypeId => $_getSZ(1);
  @$pb.TagNumber(2)
  set ticketTypeId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTicketTypeId() => $_has(1);
  @$pb.TagNumber(2)
  void clearTicketTypeId() => $_clearField(2);

  /// The form's answers as a JSON array (a string, or an array of choices, per question).
  @$pb.TagNumber(3)
  $core.String get answersJson => $_getSZ(2);
  @$pb.TagNumber(3)
  set answersJson($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAnswersJson() => $_has(2);
  @$pb.TagNumber(3)
  void clearAnswersJson() => $_clearField(3);

  /// Create a team (you're its captain) or join one by its code.
  @$pb.TagNumber(4)
  $core.String get teamCreate => $_getSZ(3);
  @$pb.TagNumber(4)
  set teamCreate($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTeamCreate() => $_has(3);
  @$pb.TagNumber(4)
  void clearTeamCreate() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get teamCode => $_getSZ(4);
  @$pb.TagNumber(5)
  set teamCode($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTeamCode() => $_has(4);
  @$pb.TagNumber(5)
  void clearTeamCode() => $_clearField(5);
}

class RegisterEventResponse extends $pb.GeneratedMessage {
  factory RegisterEventResponse({
    $core.String? status,
    $core.int? waitlistPosition,
    $core.String? registrationId,
  }) {
    final result = RegisterEventResponse._();
    if (status != null) result.status = status;
    if (waitlistPosition != null) result.waitlistPosition = waitlistPosition;
    if (registrationId != null) result.registrationId = registrationId;
    return result;
  }

  RegisterEventResponse._();

  factory RegisterEventResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RegisterEventResponse()..mergeFromBuffer(data, registry);
  factory RegisterEventResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RegisterEventResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RegisterEventResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: RegisterEventResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..aI(2, _omitFieldNames ? '' : 'waitlistPosition')
    ..aOS(3, _omitFieldNames ? '' : 'registrationId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterEventResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterEventResponse copyWith(
          void Function(RegisterEventResponse) updates) =>
      super.copyWith((message) => updates(message as RegisterEventResponse))
          as RegisterEventResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RegisterEventResponse() / RegisterEventResponse.new instead')
  static RegisterEventResponse create() => RegisterEventResponse._();
  static $pb.GeneratedMessage $_createMessage() => RegisterEventResponse._();
  @$core.override
  RegisterEventResponse createEmptyInstance() => RegisterEventResponse._();
  @$core.pragma('dart2js:noInline')
  static RegisterEventResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RegisterEventResponse>(
          RegisterEventResponse.$_createMessage);
  static RegisterEventResponse? _defaultInstance;

  /// confirmed | held | pending | waitlisted.
  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get waitlistPosition => $_getIZ(1);
  @$pb.TagNumber(2)
  set waitlistPosition($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasWaitlistPosition() => $_has(1);
  @$pb.TagNumber(2)
  void clearWaitlistPosition() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get registrationId => $_getSZ(2);
  @$pb.TagNumber(3)
  set registrationId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRegistrationId() => $_has(2);
  @$pb.TagNumber(3)
  void clearRegistrationId() => $_clearField(3);
}

class CancelRegistrationRequest extends $pb.GeneratedMessage {
  factory CancelRegistrationRequest({
    $core.String? eventId,
  }) {
    final result = CancelRegistrationRequest._();
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  CancelRegistrationRequest._();

  factory CancelRegistrationRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelRegistrationRequest()..mergeFromBuffer(data, registry);
  factory CancelRegistrationRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelRegistrationRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelRegistrationRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: CancelRegistrationRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelRegistrationRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelRegistrationRequest copyWith(
          void Function(CancelRegistrationRequest) updates) =>
      super.copyWith((message) => updates(message as CancelRegistrationRequest))
          as CancelRegistrationRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CancelRegistrationRequest() / CancelRegistrationRequest.new instead')
  static CancelRegistrationRequest create() => CancelRegistrationRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CancelRegistrationRequest._();
  @$core.override
  CancelRegistrationRequest createEmptyInstance() =>
      CancelRegistrationRequest._();
  @$core.pragma('dart2js:noInline')
  static CancelRegistrationRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelRegistrationRequest>(
          CancelRegistrationRequest.$_createMessage);
  static CancelRegistrationRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);
}

class CancelRegistrationResponse extends $pb.GeneratedMessage {
  factory CancelRegistrationResponse() => CancelRegistrationResponse._();

  CancelRegistrationResponse._();

  factory CancelRegistrationResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelRegistrationResponse()..mergeFromBuffer(data, registry);
  factory CancelRegistrationResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelRegistrationResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelRegistrationResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: CancelRegistrationResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelRegistrationResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelRegistrationResponse copyWith(
          void Function(CancelRegistrationResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CancelRegistrationResponse))
          as CancelRegistrationResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CancelRegistrationResponse() / CancelRegistrationResponse.new instead')
  static CancelRegistrationResponse create() => CancelRegistrationResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CancelRegistrationResponse._();
  @$core.override
  CancelRegistrationResponse createEmptyInstance() =>
      CancelRegistrationResponse._();
  @$core.pragma('dart2js:noInline')
  static CancelRegistrationResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelRegistrationResponse>(
          CancelRegistrationResponse.$_createMessage);
  static CancelRegistrationResponse? _defaultInstance;
}

class DecideRegistrationRequest extends $pb.GeneratedMessage {
  factory DecideRegistrationRequest({
    $core.String? eventId,
    $core.String? userId,
    $core.bool? accept,
    $core.String? registrationId,
  }) {
    final result = DecideRegistrationRequest._();
    if (eventId != null) result.eventId = eventId;
    if (userId != null) result.userId = userId;
    if (accept != null) result.accept = accept;
    if (registrationId != null) result.registrationId = registrationId;
    return result;
  }

  DecideRegistrationRequest._();

  factory DecideRegistrationRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideRegistrationRequest()..mergeFromBuffer(data, registry);
  factory DecideRegistrationRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideRegistrationRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DecideRegistrationRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: DecideRegistrationRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'userId')
    ..aOB(3, _omitFieldNames ? '' : 'accept')
    ..aOS(4, _omitFieldNames ? '' : 'registrationId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideRegistrationRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideRegistrationRequest copyWith(
          void Function(DecideRegistrationRequest) updates) =>
      super.copyWith((message) => updates(message as DecideRegistrationRequest))
          as DecideRegistrationRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DecideRegistrationRequest() / DecideRegistrationRequest.new instead')
  static DecideRegistrationRequest create() => DecideRegistrationRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      DecideRegistrationRequest._();
  @$core.override
  DecideRegistrationRequest createEmptyInstance() =>
      DecideRegistrationRequest._();
  @$core.pragma('dart2js:noInline')
  static DecideRegistrationRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DecideRegistrationRequest>(
          DecideRegistrationRequest.$_createMessage);
  static DecideRegistrationRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get userId => $_getSZ(1);
  @$pb.TagNumber(2)
  set userId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUserId() => $_has(1);
  @$pb.TagNumber(2)
  void clearUserId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get accept => $_getBF(2);
  @$pb.TagNumber(3)
  set accept($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAccept() => $_has(2);
  @$pb.TagNumber(3)
  void clearAccept() => $_clearField(3);

  /// A guest's registration instead of a user (December 2026 rework, part 3.2).
  @$pb.TagNumber(4)
  $core.String get registrationId => $_getSZ(3);
  @$pb.TagNumber(4)
  set registrationId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRegistrationId() => $_has(3);
  @$pb.TagNumber(4)
  void clearRegistrationId() => $_clearField(4);
}

class DecideRegistrationResponse extends $pb.GeneratedMessage {
  factory DecideRegistrationResponse({
    $core.String? status,
  }) {
    final result = DecideRegistrationResponse._();
    if (status != null) result.status = status;
    return result;
  }

  DecideRegistrationResponse._();

  factory DecideRegistrationResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideRegistrationResponse()..mergeFromBuffer(data, registry);
  factory DecideRegistrationResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideRegistrationResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DecideRegistrationResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: DecideRegistrationResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideRegistrationResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideRegistrationResponse copyWith(
          void Function(DecideRegistrationResponse) updates) =>
      super.copyWith(
              (message) => updates(message as DecideRegistrationResponse))
          as DecideRegistrationResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DecideRegistrationResponse() / DecideRegistrationResponse.new instead')
  static DecideRegistrationResponse create() => DecideRegistrationResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      DecideRegistrationResponse._();
  @$core.override
  DecideRegistrationResponse createEmptyInstance() =>
      DecideRegistrationResponse._();
  @$core.pragma('dart2js:noInline')
  static DecideRegistrationResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DecideRegistrationResponse>(
          DecideRegistrationResponse.$_createMessage);
  static DecideRegistrationResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

class MyTicketsRequest extends $pb.GeneratedMessage {
  factory MyTicketsRequest() => MyTicketsRequest._();

  MyTicketsRequest._();

  factory MyTicketsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyTicketsRequest()..mergeFromBuffer(data, registry);
  factory MyTicketsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyTicketsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyTicketsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: MyTicketsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyTicketsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyTicketsRequest copyWith(void Function(MyTicketsRequest) updates) =>
      super.copyWith((message) => updates(message as MyTicketsRequest))
          as MyTicketsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyTicketsRequest() / MyTicketsRequest.new instead')
  static MyTicketsRequest create() => MyTicketsRequest._();
  static $pb.GeneratedMessage $_createMessage() => MyTicketsRequest._();
  @$core.override
  MyTicketsRequest createEmptyInstance() => MyTicketsRequest._();
  @$core.pragma('dart2js:noInline')
  static MyTicketsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyTicketsRequest>(
          MyTicketsRequest.$_createMessage);
  static MyTicketsRequest? _defaultInstance;
}

class MyTicketsResponse extends $pb.GeneratedMessage {
  factory MyTicketsResponse({
    $core.String? json,
  }) {
    final result = MyTicketsResponse._();
    if (json != null) result.json = json;
    return result;
  }

  MyTicketsResponse._();

  factory MyTicketsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyTicketsResponse()..mergeFromBuffer(data, registry);
  factory MyTicketsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyTicketsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyTicketsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: MyTicketsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyTicketsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyTicketsResponse copyWith(void Function(MyTicketsResponse) updates) =>
      super.copyWith((message) => updates(message as MyTicketsResponse))
          as MyTicketsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyTicketsResponse() / MyTicketsResponse.new instead')
  static MyTicketsResponse create() => MyTicketsResponse._();
  static $pb.GeneratedMessage $_createMessage() => MyTicketsResponse._();
  @$core.override
  MyTicketsResponse createEmptyInstance() => MyTicketsResponse._();
  @$core.pragma('dart2js:noInline')
  static MyTicketsResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyTicketsResponse>(
          MyTicketsResponse.$_createMessage);
  static MyTicketsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class EventTicketRequest extends $pb.GeneratedMessage {
  factory EventTicketRequest({
    $core.String? eventId,
  }) {
    final result = EventTicketRequest._();
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  EventTicketRequest._();

  factory EventTicketRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventTicketRequest()..mergeFromBuffer(data, registry);
  factory EventTicketRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventTicketRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventTicketRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: EventTicketRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventTicketRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventTicketRequest copyWith(void Function(EventTicketRequest) updates) =>
      super.copyWith((message) => updates(message as EventTicketRequest))
          as EventTicketRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EventTicketRequest() / EventTicketRequest.new instead')
  static EventTicketRequest create() => EventTicketRequest._();
  static $pb.GeneratedMessage $_createMessage() => EventTicketRequest._();
  @$core.override
  EventTicketRequest createEmptyInstance() => EventTicketRequest._();
  @$core.pragma('dart2js:noInline')
  static EventTicketRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EventTicketRequest>(
          EventTicketRequest.$_createMessage);
  static EventTicketRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);
}

class EventTicketResponse extends $pb.GeneratedMessage {
  factory EventTicketResponse({
    $core.String? json,
  }) {
    final result = EventTicketResponse._();
    if (json != null) result.json = json;
    return result;
  }

  EventTicketResponse._();

  factory EventTicketResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventTicketResponse()..mergeFromBuffer(data, registry);
  factory EventTicketResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventTicketResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventTicketResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: EventTicketResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventTicketResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventTicketResponse copyWith(void Function(EventTicketResponse) updates) =>
      super.copyWith((message) => updates(message as EventTicketResponse))
          as EventTicketResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use EventTicketResponse() / EventTicketResponse.new instead')
  static EventTicketResponse create() => EventTicketResponse._();
  static $pb.GeneratedMessage $_createMessage() => EventTicketResponse._();
  @$core.override
  EventTicketResponse createEmptyInstance() => EventTicketResponse._();
  @$core.pragma('dart2js:noInline')
  static EventTicketResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EventTicketResponse>(
          EventTicketResponse.$_createMessage);
  static EventTicketResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class PublicEventRequest extends $pb.GeneratedMessage {
  factory PublicEventRequest({
    $core.String? eventId,
  }) {
    final result = PublicEventRequest._();
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  PublicEventRequest._();

  factory PublicEventRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublicEventRequest()..mergeFromBuffer(data, registry);
  factory PublicEventRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublicEventRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PublicEventRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: PublicEventRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicEventRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicEventRequest copyWith(void Function(PublicEventRequest) updates) =>
      super.copyWith((message) => updates(message as PublicEventRequest))
          as PublicEventRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PublicEventRequest() / PublicEventRequest.new instead')
  static PublicEventRequest create() => PublicEventRequest._();
  static $pb.GeneratedMessage $_createMessage() => PublicEventRequest._();
  @$core.override
  PublicEventRequest createEmptyInstance() => PublicEventRequest._();
  @$core.pragma('dart2js:noInline')
  static PublicEventRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PublicEventRequest>(
          PublicEventRequest.$_createMessage);
  static PublicEventRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);
}

class PublicEventResponse extends $pb.GeneratedMessage {
  factory PublicEventResponse({
    $core.String? json,
  }) {
    final result = PublicEventResponse._();
    if (json != null) result.json = json;
    return result;
  }

  PublicEventResponse._();

  factory PublicEventResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublicEventResponse()..mergeFromBuffer(data, registry);
  factory PublicEventResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublicEventResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PublicEventResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: PublicEventResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicEventResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicEventResponse copyWith(void Function(PublicEventResponse) updates) =>
      super.copyWith((message) => updates(message as PublicEventResponse))
          as PublicEventResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use PublicEventResponse() / PublicEventResponse.new instead')
  static PublicEventResponse create() => PublicEventResponse._();
  static $pb.GeneratedMessage $_createMessage() => PublicEventResponse._();
  @$core.override
  PublicEventResponse createEmptyInstance() => PublicEventResponse._();
  @$core.pragma('dart2js:noInline')
  static PublicEventResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PublicEventResponse>(
          PublicEventResponse.$_createMessage);
  static PublicEventResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class StartGuestRegistrationRequest extends $pb.GeneratedMessage {
  factory StartGuestRegistrationRequest({
    $core.String? eventId,
    $core.String? name,
    $core.String? email,
    $core.String? ticketTypeId,
    $core.String? answersJson,
    $core.String? captchaToken,
    $core.String? ipHash,
  }) {
    final result = StartGuestRegistrationRequest._();
    if (eventId != null) result.eventId = eventId;
    if (name != null) result.name = name;
    if (email != null) result.email = email;
    if (ticketTypeId != null) result.ticketTypeId = ticketTypeId;
    if (answersJson != null) result.answersJson = answersJson;
    if (captchaToken != null) result.captchaToken = captchaToken;
    if (ipHash != null) result.ipHash = ipHash;
    return result;
  }

  StartGuestRegistrationRequest._();

  factory StartGuestRegistrationRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartGuestRegistrationRequest()..mergeFromBuffer(data, registry);
  factory StartGuestRegistrationRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartGuestRegistrationRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartGuestRegistrationRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: StartGuestRegistrationRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'email')
    ..aOS(4, _omitFieldNames ? '' : 'ticketTypeId')
    ..aOS(5, _omitFieldNames ? '' : 'answersJson')
    ..aOS(6, _omitFieldNames ? '' : 'captchaToken')
    ..aOS(7, _omitFieldNames ? '' : 'ipHash')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartGuestRegistrationRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartGuestRegistrationRequest copyWith(
          void Function(StartGuestRegistrationRequest) updates) =>
      super.copyWith(
              (message) => updates(message as StartGuestRegistrationRequest))
          as StartGuestRegistrationRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StartGuestRegistrationRequest() / StartGuestRegistrationRequest.new instead')
  static StartGuestRegistrationRequest create() =>
      StartGuestRegistrationRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      StartGuestRegistrationRequest._();
  @$core.override
  StartGuestRegistrationRequest createEmptyInstance() =>
      StartGuestRegistrationRequest._();
  @$core.pragma('dart2js:noInline')
  static StartGuestRegistrationRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartGuestRegistrationRequest>(
          StartGuestRegistrationRequest.$_createMessage);
  static StartGuestRegistrationRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get email => $_getSZ(2);
  @$pb.TagNumber(3)
  set email($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEmail() => $_has(2);
  @$pb.TagNumber(3)
  void clearEmail() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get ticketTypeId => $_getSZ(3);
  @$pb.TagNumber(4)
  set ticketTypeId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTicketTypeId() => $_has(3);
  @$pb.TagNumber(4)
  void clearTicketTypeId() => $_clearField(4);

  /// The form's answers as a JSON array, as RegisterEvent takes them.
  @$pb.TagNumber(5)
  $core.String get answersJson => $_getSZ(4);
  @$pb.TagNumber(5)
  set answersJson($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAnswersJson() => $_has(4);
  @$pb.TagNumber(5)
  void clearAnswersJson() => $_clearField(5);

  /// The Turnstile token from the form.
  @$pb.TagNumber(6)
  $core.String get captchaToken => $_getSZ(5);
  @$pb.TagNumber(6)
  set captchaToken($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCaptchaToken() => $_has(5);
  @$pb.TagNumber(6)
  void clearCaptchaToken() => $_clearField(6);

  /// The visitor's network, hashed by web (64 hex), for the per-network limit; "" when unknown.
  @$pb.TagNumber(7)
  $core.String get ipHash => $_getSZ(6);
  @$pb.TagNumber(7)
  set ipHash($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasIpHash() => $_has(6);
  @$pb.TagNumber(7)
  void clearIpHash() => $_clearField(7);
}

class StartGuestRegistrationResponse extends $pb.GeneratedMessage {
  factory StartGuestRegistrationResponse({
    $core.String? pendingId,
    $core.int? minutes,
  }) {
    final result = StartGuestRegistrationResponse._();
    if (pendingId != null) result.pendingId = pendingId;
    if (minutes != null) result.minutes = minutes;
    return result;
  }

  StartGuestRegistrationResponse._();

  factory StartGuestRegistrationResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartGuestRegistrationResponse()..mergeFromBuffer(data, registry);
  factory StartGuestRegistrationResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartGuestRegistrationResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartGuestRegistrationResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: StartGuestRegistrationResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'pendingId')
    ..aI(2, _omitFieldNames ? '' : 'minutes')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartGuestRegistrationResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartGuestRegistrationResponse copyWith(
          void Function(StartGuestRegistrationResponse) updates) =>
      super.copyWith(
              (message) => updates(message as StartGuestRegistrationResponse))
          as StartGuestRegistrationResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StartGuestRegistrationResponse() / StartGuestRegistrationResponse.new instead')
  static StartGuestRegistrationResponse create() =>
      StartGuestRegistrationResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      StartGuestRegistrationResponse._();
  @$core.override
  StartGuestRegistrationResponse createEmptyInstance() =>
      StartGuestRegistrationResponse._();
  @$core.pragma('dart2js:noInline')
  static StartGuestRegistrationResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartGuestRegistrationResponse>(
          StartGuestRegistrationResponse.$_createMessage);
  static StartGuestRegistrationResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get pendingId => $_getSZ(0);
  @$pb.TagNumber(1)
  set pendingId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPendingId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPendingId() => $_clearField(1);

  /// How long the code lasts.
  @$pb.TagNumber(2)
  $core.int get minutes => $_getIZ(1);
  @$pb.TagNumber(2)
  set minutes($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMinutes() => $_has(1);
  @$pb.TagNumber(2)
  void clearMinutes() => $_clearField(2);
}

class ConfirmGuestRegistrationRequest extends $pb.GeneratedMessage {
  factory ConfirmGuestRegistrationRequest({
    $core.String? pendingId,
    $core.String? code,
  }) {
    final result = ConfirmGuestRegistrationRequest._();
    if (pendingId != null) result.pendingId = pendingId;
    if (code != null) result.code = code;
    return result;
  }

  ConfirmGuestRegistrationRequest._();

  factory ConfirmGuestRegistrationRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmGuestRegistrationRequest()..mergeFromBuffer(data, registry);
  factory ConfirmGuestRegistrationRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmGuestRegistrationRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmGuestRegistrationRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ConfirmGuestRegistrationRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'pendingId')
    ..aOS(2, _omitFieldNames ? '' : 'code')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmGuestRegistrationRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmGuestRegistrationRequest copyWith(
          void Function(ConfirmGuestRegistrationRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ConfirmGuestRegistrationRequest))
          as ConfirmGuestRegistrationRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmGuestRegistrationRequest() / ConfirmGuestRegistrationRequest.new instead')
  static ConfirmGuestRegistrationRequest create() =>
      ConfirmGuestRegistrationRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfirmGuestRegistrationRequest._();
  @$core.override
  ConfirmGuestRegistrationRequest createEmptyInstance() =>
      ConfirmGuestRegistrationRequest._();
  @$core.pragma('dart2js:noInline')
  static ConfirmGuestRegistrationRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmGuestRegistrationRequest>(
          ConfirmGuestRegistrationRequest.$_createMessage);
  static ConfirmGuestRegistrationRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get pendingId => $_getSZ(0);
  @$pb.TagNumber(1)
  set pendingId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPendingId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPendingId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get code => $_getSZ(1);
  @$pb.TagNumber(2)
  set code($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearCode() => $_clearField(2);
}

class ConfirmGuestRegistrationResponse extends $pb.GeneratedMessage {
  factory ConfirmGuestRegistrationResponse({
    $core.String? status,
    $core.int? waitlistPosition,
    $core.String? eventId,
    $core.String? token,
  }) {
    final result = ConfirmGuestRegistrationResponse._();
    if (status != null) result.status = status;
    if (waitlistPosition != null) result.waitlistPosition = waitlistPosition;
    if (eventId != null) result.eventId = eventId;
    if (token != null) result.token = token;
    return result;
  }

  ConfirmGuestRegistrationResponse._();

  factory ConfirmGuestRegistrationResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmGuestRegistrationResponse()..mergeFromBuffer(data, registry);
  factory ConfirmGuestRegistrationResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmGuestRegistrationResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmGuestRegistrationResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ConfirmGuestRegistrationResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..aI(2, _omitFieldNames ? '' : 'waitlistPosition')
    ..aOS(3, _omitFieldNames ? '' : 'eventId')
    ..aOS(4, _omitFieldNames ? '' : 'token')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmGuestRegistrationResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmGuestRegistrationResponse copyWith(
          void Function(ConfirmGuestRegistrationResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ConfirmGuestRegistrationResponse))
          as ConfirmGuestRegistrationResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmGuestRegistrationResponse() / ConfirmGuestRegistrationResponse.new instead')
  static ConfirmGuestRegistrationResponse create() =>
      ConfirmGuestRegistrationResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfirmGuestRegistrationResponse._();
  @$core.override
  ConfirmGuestRegistrationResponse createEmptyInstance() =>
      ConfirmGuestRegistrationResponse._();
  @$core.pragma('dart2js:noInline')
  static ConfirmGuestRegistrationResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmGuestRegistrationResponse>(
          ConfirmGuestRegistrationResponse.$_createMessage);
  static ConfirmGuestRegistrationResponse? _defaultInstance;

  /// confirmed | pending | waitlisted.
  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get waitlistPosition => $_getIZ(1);
  @$pb.TagNumber(2)
  set waitlistPosition($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasWaitlistPosition() => $_has(1);
  @$pb.TagNumber(2)
  void clearWaitlistPosition() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get eventId => $_getSZ(2);
  @$pb.TagNumber(3)
  set eventId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEventId() => $_has(2);
  @$pb.TagNumber(3)
  void clearEventId() => $_clearField(3);

  /// Opens the guest's ticket page: /events/{event_id}/guest?t={token}.
  @$pb.TagNumber(4)
  $core.String get token => $_getSZ(3);
  @$pb.TagNumber(4)
  set token($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasToken() => $_has(3);
  @$pb.TagNumber(4)
  void clearToken() => $_clearField(4);
}

class GuestTicketRequest extends $pb.GeneratedMessage {
  factory GuestTicketRequest({
    $core.String? token,
  }) {
    final result = GuestTicketRequest._();
    if (token != null) result.token = token;
    return result;
  }

  GuestTicketRequest._();

  factory GuestTicketRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GuestTicketRequest()..mergeFromBuffer(data, registry);
  factory GuestTicketRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GuestTicketRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GuestTicketRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: GuestTicketRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'token')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GuestTicketRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GuestTicketRequest copyWith(void Function(GuestTicketRequest) updates) =>
      super.copyWith((message) => updates(message as GuestTicketRequest))
          as GuestTicketRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GuestTicketRequest() / GuestTicketRequest.new instead')
  static GuestTicketRequest create() => GuestTicketRequest._();
  static $pb.GeneratedMessage $_createMessage() => GuestTicketRequest._();
  @$core.override
  GuestTicketRequest createEmptyInstance() => GuestTicketRequest._();
  @$core.pragma('dart2js:noInline')
  static GuestTicketRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GuestTicketRequest>(
          GuestTicketRequest.$_createMessage);
  static GuestTicketRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get token => $_getSZ(0);
  @$pb.TagNumber(1)
  set token($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearToken() => $_clearField(1);
}

class GuestTicketResponse extends $pb.GeneratedMessage {
  factory GuestTicketResponse({
    $core.String? json,
  }) {
    final result = GuestTicketResponse._();
    if (json != null) result.json = json;
    return result;
  }

  GuestTicketResponse._();

  factory GuestTicketResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GuestTicketResponse()..mergeFromBuffer(data, registry);
  factory GuestTicketResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GuestTicketResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GuestTicketResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: GuestTicketResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GuestTicketResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GuestTicketResponse copyWith(void Function(GuestTicketResponse) updates) =>
      super.copyWith((message) => updates(message as GuestTicketResponse))
          as GuestTicketResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use GuestTicketResponse() / GuestTicketResponse.new instead')
  static GuestTicketResponse create() => GuestTicketResponse._();
  static $pb.GeneratedMessage $_createMessage() => GuestTicketResponse._();
  @$core.override
  GuestTicketResponse createEmptyInstance() => GuestTicketResponse._();
  @$core.pragma('dart2js:noInline')
  static GuestTicketResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GuestTicketResponse>(
          GuestTicketResponse.$_createMessage);
  static GuestTicketResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class UpdateGuestRegistrationRequest extends $pb.GeneratedMessage {
  factory UpdateGuestRegistrationRequest({
    $core.String? token,
    $core.String? action,
  }) {
    final result = UpdateGuestRegistrationRequest._();
    if (token != null) result.token = token;
    if (action != null) result.action = action;
    return result;
  }

  UpdateGuestRegistrationRequest._();

  factory UpdateGuestRegistrationRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateGuestRegistrationRequest()..mergeFromBuffer(data, registry);
  factory UpdateGuestRegistrationRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateGuestRegistrationRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateGuestRegistrationRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: UpdateGuestRegistrationRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'token')
    ..aOS(2, _omitFieldNames ? '' : 'action')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateGuestRegistrationRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateGuestRegistrationRequest copyWith(
          void Function(UpdateGuestRegistrationRequest) updates) =>
      super.copyWith(
              (message) => updates(message as UpdateGuestRegistrationRequest))
          as UpdateGuestRegistrationRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateGuestRegistrationRequest() / UpdateGuestRegistrationRequest.new instead')
  static UpdateGuestRegistrationRequest create() =>
      UpdateGuestRegistrationRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateGuestRegistrationRequest._();
  @$core.override
  UpdateGuestRegistrationRequest createEmptyInstance() =>
      UpdateGuestRegistrationRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateGuestRegistrationRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateGuestRegistrationRequest>(
          UpdateGuestRegistrationRequest.$_createMessage);
  static UpdateGuestRegistrationRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get token => $_getSZ(0);
  @$pb.TagNumber(1)
  set token($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearToken() => $_clearField(1);

  /// cancel | emails_off | emails_on
  @$pb.TagNumber(2)
  $core.String get action => $_getSZ(1);
  @$pb.TagNumber(2)
  set action($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAction() => $_has(1);
  @$pb.TagNumber(2)
  void clearAction() => $_clearField(2);
}

class UpdateGuestRegistrationResponse extends $pb.GeneratedMessage {
  factory UpdateGuestRegistrationResponse({
    $core.String? status,
  }) {
    final result = UpdateGuestRegistrationResponse._();
    if (status != null) result.status = status;
    return result;
  }

  UpdateGuestRegistrationResponse._();

  factory UpdateGuestRegistrationResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateGuestRegistrationResponse()..mergeFromBuffer(data, registry);
  factory UpdateGuestRegistrationResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateGuestRegistrationResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateGuestRegistrationResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: UpdateGuestRegistrationResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateGuestRegistrationResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateGuestRegistrationResponse copyWith(
          void Function(UpdateGuestRegistrationResponse) updates) =>
      super.copyWith(
              (message) => updates(message as UpdateGuestRegistrationResponse))
          as UpdateGuestRegistrationResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateGuestRegistrationResponse() / UpdateGuestRegistrationResponse.new instead')
  static UpdateGuestRegistrationResponse create() =>
      UpdateGuestRegistrationResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateGuestRegistrationResponse._();
  @$core.override
  UpdateGuestRegistrationResponse createEmptyInstance() =>
      UpdateGuestRegistrationResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateGuestRegistrationResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateGuestRegistrationResponse>(
          UpdateGuestRegistrationResponse.$_createMessage);
  static UpdateGuestRegistrationResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

class EventManageRequest extends $pb.GeneratedMessage {
  factory EventManageRequest({
    $core.String? eventId,
  }) {
    final result = EventManageRequest._();
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  EventManageRequest._();

  factory EventManageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventManageRequest()..mergeFromBuffer(data, registry);
  factory EventManageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventManageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventManageRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: EventManageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventManageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventManageRequest copyWith(void Function(EventManageRequest) updates) =>
      super.copyWith((message) => updates(message as EventManageRequest))
          as EventManageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EventManageRequest() / EventManageRequest.new instead')
  static EventManageRequest create() => EventManageRequest._();
  static $pb.GeneratedMessage $_createMessage() => EventManageRequest._();
  @$core.override
  EventManageRequest createEmptyInstance() => EventManageRequest._();
  @$core.pragma('dart2js:noInline')
  static EventManageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EventManageRequest>(
          EventManageRequest.$_createMessage);
  static EventManageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);
}

class EventManageResponse extends $pb.GeneratedMessage {
  factory EventManageResponse({
    $core.String? json,
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? tiers,
  }) {
    final result = EventManageResponse._();
    if (json != null) result.json = json;
    if (tiers != null) result.tiers.addEntries(tiers);
    return result;
  }

  EventManageResponse._();

  factory EventManageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventManageResponse()..mergeFromBuffer(data, registry);
  factory EventManageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventManageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventManageResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: EventManageResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..m<$core.String, $core.String>(2, _omitFieldNames ? '' : 'tiers',
        entryClassName: 'EventManageResponse.TiersEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('skilient.community.v1'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventManageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventManageResponse copyWith(void Function(EventManageResponse) updates) =>
      super.copyWith((message) => updates(message as EventManageResponse))
          as EventManageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use EventManageResponse() / EventManageResponse.new instead')
  static EventManageResponse create() => EventManageResponse._();
  static $pb.GeneratedMessage $_createMessage() => EventManageResponse._();
  @$core.override
  EventManageResponse createEmptyInstance() => EventManageResponse._();
  @$core.pragma('dart2js:noInline')
  static EventManageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EventManageResponse>(
          EventManageResponse.$_createMessage);
  static EventManageResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbMap<$core.String, $core.String> get tiers => $_getMap(1);
}

class AddEventStaffRequest extends $pb.GeneratedMessage {
  factory AddEventStaffRequest({
    $core.String? eventId,
    $core.String? username,
  }) {
    final result = AddEventStaffRequest._();
    if (eventId != null) result.eventId = eventId;
    if (username != null) result.username = username;
    return result;
  }

  AddEventStaffRequest._();

  factory AddEventStaffRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddEventStaffRequest()..mergeFromBuffer(data, registry);
  factory AddEventStaffRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddEventStaffRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddEventStaffRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: AddEventStaffRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddEventStaffRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddEventStaffRequest copyWith(void Function(AddEventStaffRequest) updates) =>
      super.copyWith((message) => updates(message as AddEventStaffRequest))
          as AddEventStaffRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AddEventStaffRequest() / AddEventStaffRequest.new instead')
  static AddEventStaffRequest create() => AddEventStaffRequest._();
  static $pb.GeneratedMessage $_createMessage() => AddEventStaffRequest._();
  @$core.override
  AddEventStaffRequest createEmptyInstance() => AddEventStaffRequest._();
  @$core.pragma('dart2js:noInline')
  static AddEventStaffRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddEventStaffRequest>(
          AddEventStaffRequest.$_createMessage);
  static AddEventStaffRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get username => $_getSZ(1);
  @$pb.TagNumber(2)
  set username($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUsername() => $_has(1);
  @$pb.TagNumber(2)
  void clearUsername() => $_clearField(2);
}

class AddEventStaffResponse extends $pb.GeneratedMessage {
  factory AddEventStaffResponse() => AddEventStaffResponse._();

  AddEventStaffResponse._();

  factory AddEventStaffResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddEventStaffResponse()..mergeFromBuffer(data, registry);
  factory AddEventStaffResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddEventStaffResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddEventStaffResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: AddEventStaffResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddEventStaffResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddEventStaffResponse copyWith(
          void Function(AddEventStaffResponse) updates) =>
      super.copyWith((message) => updates(message as AddEventStaffResponse))
          as AddEventStaffResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AddEventStaffResponse() / AddEventStaffResponse.new instead')
  static AddEventStaffResponse create() => AddEventStaffResponse._();
  static $pb.GeneratedMessage $_createMessage() => AddEventStaffResponse._();
  @$core.override
  AddEventStaffResponse createEmptyInstance() => AddEventStaffResponse._();
  @$core.pragma('dart2js:noInline')
  static AddEventStaffResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddEventStaffResponse>(
          AddEventStaffResponse.$_createMessage);
  static AddEventStaffResponse? _defaultInstance;
}

class RemoveEventStaffRequest extends $pb.GeneratedMessage {
  factory RemoveEventStaffRequest({
    $core.String? eventId,
    $core.String? userId,
  }) {
    final result = RemoveEventStaffRequest._();
    if (eventId != null) result.eventId = eventId;
    if (userId != null) result.userId = userId;
    return result;
  }

  RemoveEventStaffRequest._();

  factory RemoveEventStaffRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveEventStaffRequest()..mergeFromBuffer(data, registry);
  factory RemoveEventStaffRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveEventStaffRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveEventStaffRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: RemoveEventStaffRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveEventStaffRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveEventStaffRequest copyWith(
          void Function(RemoveEventStaffRequest) updates) =>
      super.copyWith((message) => updates(message as RemoveEventStaffRequest))
          as RemoveEventStaffRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveEventStaffRequest() / RemoveEventStaffRequest.new instead')
  static RemoveEventStaffRequest create() => RemoveEventStaffRequest._();
  static $pb.GeneratedMessage $_createMessage() => RemoveEventStaffRequest._();
  @$core.override
  RemoveEventStaffRequest createEmptyInstance() => RemoveEventStaffRequest._();
  @$core.pragma('dart2js:noInline')
  static RemoveEventStaffRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveEventStaffRequest>(
          RemoveEventStaffRequest.$_createMessage);
  static RemoveEventStaffRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get userId => $_getSZ(1);
  @$pb.TagNumber(2)
  set userId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUserId() => $_has(1);
  @$pb.TagNumber(2)
  void clearUserId() => $_clearField(2);
}

class RemoveEventStaffResponse extends $pb.GeneratedMessage {
  factory RemoveEventStaffResponse() => RemoveEventStaffResponse._();

  RemoveEventStaffResponse._();

  factory RemoveEventStaffResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveEventStaffResponse()..mergeFromBuffer(data, registry);
  factory RemoveEventStaffResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveEventStaffResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveEventStaffResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: RemoveEventStaffResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveEventStaffResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveEventStaffResponse copyWith(
          void Function(RemoveEventStaffResponse) updates) =>
      super.copyWith((message) => updates(message as RemoveEventStaffResponse))
          as RemoveEventStaffResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveEventStaffResponse() / RemoveEventStaffResponse.new instead')
  static RemoveEventStaffResponse create() => RemoveEventStaffResponse._();
  static $pb.GeneratedMessage $_createMessage() => RemoveEventStaffResponse._();
  @$core.override
  RemoveEventStaffResponse createEmptyInstance() =>
      RemoveEventStaffResponse._();
  @$core.pragma('dart2js:noInline')
  static RemoveEventStaffResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveEventStaffResponse>(
          RemoveEventStaffResponse.$_createMessage);
  static RemoveEventStaffResponse? _defaultInstance;
}

class MessageRegistrantsRequest extends $pb.GeneratedMessage {
  factory MessageRegistrantsRequest({
    $core.String? eventId,
    $core.String? body,
  }) {
    final result = MessageRegistrantsRequest._();
    if (eventId != null) result.eventId = eventId;
    if (body != null) result.body = body;
    return result;
  }

  MessageRegistrantsRequest._();

  factory MessageRegistrantsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MessageRegistrantsRequest()..mergeFromBuffer(data, registry);
  factory MessageRegistrantsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MessageRegistrantsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MessageRegistrantsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: MessageRegistrantsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'body')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MessageRegistrantsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MessageRegistrantsRequest copyWith(
          void Function(MessageRegistrantsRequest) updates) =>
      super.copyWith((message) => updates(message as MessageRegistrantsRequest))
          as MessageRegistrantsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MessageRegistrantsRequest() / MessageRegistrantsRequest.new instead')
  static MessageRegistrantsRequest create() => MessageRegistrantsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      MessageRegistrantsRequest._();
  @$core.override
  MessageRegistrantsRequest createEmptyInstance() =>
      MessageRegistrantsRequest._();
  @$core.pragma('dart2js:noInline')
  static MessageRegistrantsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MessageRegistrantsRequest>(
          MessageRegistrantsRequest.$_createMessage);
  static MessageRegistrantsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get body => $_getSZ(1);
  @$pb.TagNumber(2)
  set body($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBody() => $_has(1);
  @$pb.TagNumber(2)
  void clearBody() => $_clearField(2);
}

class MessageRegistrantsResponse extends $pb.GeneratedMessage {
  factory MessageRegistrantsResponse({
    $core.int? sent,
  }) {
    final result = MessageRegistrantsResponse._();
    if (sent != null) result.sent = sent;
    return result;
  }

  MessageRegistrantsResponse._();

  factory MessageRegistrantsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MessageRegistrantsResponse()..mergeFromBuffer(data, registry);
  factory MessageRegistrantsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MessageRegistrantsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MessageRegistrantsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: MessageRegistrantsResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'sent')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MessageRegistrantsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MessageRegistrantsResponse copyWith(
          void Function(MessageRegistrantsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as MessageRegistrantsResponse))
          as MessageRegistrantsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MessageRegistrantsResponse() / MessageRegistrantsResponse.new instead')
  static MessageRegistrantsResponse create() => MessageRegistrantsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      MessageRegistrantsResponse._();
  @$core.override
  MessageRegistrantsResponse createEmptyInstance() =>
      MessageRegistrantsResponse._();
  @$core.pragma('dart2js:noInline')
  static MessageRegistrantsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MessageRegistrantsResponse>(
          MessageRegistrantsResponse.$_createMessage);
  static MessageRegistrantsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get sent => $_getIZ(0);
  @$pb.TagNumber(1)
  set sent($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSent() => $_has(0);
  @$pb.TagNumber(1)
  void clearSent() => $_clearField(1);
}

class SubmitEventFeedbackRequest extends $pb.GeneratedMessage {
  factory SubmitEventFeedbackRequest({
    $core.String? eventId,
    $core.int? rating,
    $core.String? comment,
  }) {
    final result = SubmitEventFeedbackRequest._();
    if (eventId != null) result.eventId = eventId;
    if (rating != null) result.rating = rating;
    if (comment != null) result.comment = comment;
    return result;
  }

  SubmitEventFeedbackRequest._();

  factory SubmitEventFeedbackRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitEventFeedbackRequest()..mergeFromBuffer(data, registry);
  factory SubmitEventFeedbackRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitEventFeedbackRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubmitEventFeedbackRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SubmitEventFeedbackRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aI(2, _omitFieldNames ? '' : 'rating')
    ..aOS(3, _omitFieldNames ? '' : 'comment')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitEventFeedbackRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitEventFeedbackRequest copyWith(
          void Function(SubmitEventFeedbackRequest) updates) =>
      super.copyWith(
              (message) => updates(message as SubmitEventFeedbackRequest))
          as SubmitEventFeedbackRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SubmitEventFeedbackRequest() / SubmitEventFeedbackRequest.new instead')
  static SubmitEventFeedbackRequest create() => SubmitEventFeedbackRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SubmitEventFeedbackRequest._();
  @$core.override
  SubmitEventFeedbackRequest createEmptyInstance() =>
      SubmitEventFeedbackRequest._();
  @$core.pragma('dart2js:noInline')
  static SubmitEventFeedbackRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubmitEventFeedbackRequest>(
          SubmitEventFeedbackRequest.$_createMessage);
  static SubmitEventFeedbackRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get rating => $_getIZ(1);
  @$pb.TagNumber(2)
  set rating($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRating() => $_has(1);
  @$pb.TagNumber(2)
  void clearRating() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get comment => $_getSZ(2);
  @$pb.TagNumber(3)
  set comment($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasComment() => $_has(2);
  @$pb.TagNumber(3)
  void clearComment() => $_clearField(3);
}

class SubmitEventFeedbackResponse extends $pb.GeneratedMessage {
  factory SubmitEventFeedbackResponse() => SubmitEventFeedbackResponse._();

  SubmitEventFeedbackResponse._();

  factory SubmitEventFeedbackResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitEventFeedbackResponse()..mergeFromBuffer(data, registry);
  factory SubmitEventFeedbackResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitEventFeedbackResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubmitEventFeedbackResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SubmitEventFeedbackResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitEventFeedbackResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitEventFeedbackResponse copyWith(
          void Function(SubmitEventFeedbackResponse) updates) =>
      super.copyWith(
              (message) => updates(message as SubmitEventFeedbackResponse))
          as SubmitEventFeedbackResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SubmitEventFeedbackResponse() / SubmitEventFeedbackResponse.new instead')
  static SubmitEventFeedbackResponse create() =>
      SubmitEventFeedbackResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SubmitEventFeedbackResponse._();
  @$core.override
  SubmitEventFeedbackResponse createEmptyInstance() =>
      SubmitEventFeedbackResponse._();
  @$core.pragma('dart2js:noInline')
  static SubmitEventFeedbackResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubmitEventFeedbackResponse>(
          SubmitEventFeedbackResponse.$_createMessage);
  static SubmitEventFeedbackResponse? _defaultInstance;
}

class CheckInScanRequest extends $pb.GeneratedMessage {
  factory CheckInScanRequest({
    $core.String? eventId,
    $core.String? sessionId,
    $core.String? payload,
  }) {
    final result = CheckInScanRequest._();
    if (eventId != null) result.eventId = eventId;
    if (sessionId != null) result.sessionId = sessionId;
    if (payload != null) result.payload = payload;
    return result;
  }

  CheckInScanRequest._();

  factory CheckInScanRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckInScanRequest()..mergeFromBuffer(data, registry);
  factory CheckInScanRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckInScanRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckInScanRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: CheckInScanRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'sessionId')
    ..aOS(3, _omitFieldNames ? '' : 'payload')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckInScanRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckInScanRequest copyWith(void Function(CheckInScanRequest) updates) =>
      super.copyWith((message) => updates(message as CheckInScanRequest))
          as CheckInScanRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CheckInScanRequest() / CheckInScanRequest.new instead')
  static CheckInScanRequest create() => CheckInScanRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckInScanRequest._();
  @$core.override
  CheckInScanRequest createEmptyInstance() => CheckInScanRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckInScanRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckInScanRequest>(
          CheckInScanRequest.$_createMessage);
  static CheckInScanRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  /// Empty: the session nearest now.
  @$pb.TagNumber(2)
  $core.String get sessionId => $_getSZ(1);
  @$pb.TagNumber(2)
  set sessionId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSessionId() => $_has(1);
  @$pb.TagNumber(2)
  void clearSessionId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get payload => $_getSZ(2);
  @$pb.TagNumber(3)
  set payload($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPayload() => $_has(2);
  @$pb.TagNumber(3)
  void clearPayload() => $_clearField(3);
}

class CheckInScanResponse extends $pb.GeneratedMessage {
  factory CheckInScanResponse({
    $core.String? json,
  }) {
    final result = CheckInScanResponse._();
    if (json != null) result.json = json;
    return result;
  }

  CheckInScanResponse._();

  factory CheckInScanResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckInScanResponse()..mergeFromBuffer(data, registry);
  factory CheckInScanResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckInScanResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckInScanResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: CheckInScanResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckInScanResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckInScanResponse copyWith(void Function(CheckInScanResponse) updates) =>
      super.copyWith((message) => updates(message as CheckInScanResponse))
          as CheckInScanResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CheckInScanResponse() / CheckInScanResponse.new instead')
  static CheckInScanResponse create() => CheckInScanResponse._();
  static $pb.GeneratedMessage $_createMessage() => CheckInScanResponse._();
  @$core.override
  CheckInScanResponse createEmptyInstance() => CheckInScanResponse._();
  @$core.pragma('dart2js:noInline')
  static CheckInScanResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckInScanResponse>(
          CheckInScanResponse.$_createMessage);
  static CheckInScanResponse? _defaultInstance;

  /// {result: green | amber | red, name, at, first_at, message}.
  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class CheckInSearchRequest extends $pb.GeneratedMessage {
  factory CheckInSearchRequest({
    $core.String? eventId,
    $core.String? query,
  }) {
    final result = CheckInSearchRequest._();
    if (eventId != null) result.eventId = eventId;
    if (query != null) result.query = query;
    return result;
  }

  CheckInSearchRequest._();

  factory CheckInSearchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckInSearchRequest()..mergeFromBuffer(data, registry);
  factory CheckInSearchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckInSearchRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckInSearchRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: CheckInSearchRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'query')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckInSearchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckInSearchRequest copyWith(void Function(CheckInSearchRequest) updates) =>
      super.copyWith((message) => updates(message as CheckInSearchRequest))
          as CheckInSearchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckInSearchRequest() / CheckInSearchRequest.new instead')
  static CheckInSearchRequest create() => CheckInSearchRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckInSearchRequest._();
  @$core.override
  CheckInSearchRequest createEmptyInstance() => CheckInSearchRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckInSearchRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckInSearchRequest>(
          CheckInSearchRequest.$_createMessage);
  static CheckInSearchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get query => $_getSZ(1);
  @$pb.TagNumber(2)
  set query($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQuery() => $_has(1);
  @$pb.TagNumber(2)
  void clearQuery() => $_clearField(2);
}

class CheckInSearchResponse extends $pb.GeneratedMessage {
  factory CheckInSearchResponse({
    $core.String? json,
  }) {
    final result = CheckInSearchResponse._();
    if (json != null) result.json = json;
    return result;
  }

  CheckInSearchResponse._();

  factory CheckInSearchResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckInSearchResponse()..mergeFromBuffer(data, registry);
  factory CheckInSearchResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckInSearchResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckInSearchResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: CheckInSearchResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckInSearchResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckInSearchResponse copyWith(
          void Function(CheckInSearchResponse) updates) =>
      super.copyWith((message) => updates(message as CheckInSearchResponse))
          as CheckInSearchResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckInSearchResponse() / CheckInSearchResponse.new instead')
  static CheckInSearchResponse create() => CheckInSearchResponse._();
  static $pb.GeneratedMessage $_createMessage() => CheckInSearchResponse._();
  @$core.override
  CheckInSearchResponse createEmptyInstance() => CheckInSearchResponse._();
  @$core.pragma('dart2js:noInline')
  static CheckInSearchResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckInSearchResponse>(
          CheckInSearchResponse.$_createMessage);
  static CheckInSearchResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class CheckInPersonRequest extends $pb.GeneratedMessage {
  factory CheckInPersonRequest({
    $core.String? eventId,
    $core.String? sessionId,
    $core.String? userId,
  }) {
    final result = CheckInPersonRequest._();
    if (eventId != null) result.eventId = eventId;
    if (sessionId != null) result.sessionId = sessionId;
    if (userId != null) result.userId = userId;
    return result;
  }

  CheckInPersonRequest._();

  factory CheckInPersonRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckInPersonRequest()..mergeFromBuffer(data, registry);
  factory CheckInPersonRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckInPersonRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckInPersonRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: CheckInPersonRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'sessionId')
    ..aOS(3, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckInPersonRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckInPersonRequest copyWith(void Function(CheckInPersonRequest) updates) =>
      super.copyWith((message) => updates(message as CheckInPersonRequest))
          as CheckInPersonRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckInPersonRequest() / CheckInPersonRequest.new instead')
  static CheckInPersonRequest create() => CheckInPersonRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckInPersonRequest._();
  @$core.override
  CheckInPersonRequest createEmptyInstance() => CheckInPersonRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckInPersonRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckInPersonRequest>(
          CheckInPersonRequest.$_createMessage);
  static CheckInPersonRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get sessionId => $_getSZ(1);
  @$pb.TagNumber(2)
  set sessionId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSessionId() => $_has(1);
  @$pb.TagNumber(2)
  void clearSessionId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get userId => $_getSZ(2);
  @$pb.TagNumber(3)
  set userId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUserId() => $_has(2);
  @$pb.TagNumber(3)
  void clearUserId() => $_clearField(3);
}

class CheckInPersonResponse extends $pb.GeneratedMessage {
  factory CheckInPersonResponse({
    $core.String? json,
  }) {
    final result = CheckInPersonResponse._();
    if (json != null) result.json = json;
    return result;
  }

  CheckInPersonResponse._();

  factory CheckInPersonResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckInPersonResponse()..mergeFromBuffer(data, registry);
  factory CheckInPersonResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckInPersonResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckInPersonResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: CheckInPersonResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckInPersonResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckInPersonResponse copyWith(
          void Function(CheckInPersonResponse) updates) =>
      super.copyWith((message) => updates(message as CheckInPersonResponse))
          as CheckInPersonResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckInPersonResponse() / CheckInPersonResponse.new instead')
  static CheckInPersonResponse create() => CheckInPersonResponse._();
  static $pb.GeneratedMessage $_createMessage() => CheckInPersonResponse._();
  @$core.override
  CheckInPersonResponse createEmptyInstance() => CheckInPersonResponse._();
  @$core.pragma('dart2js:noInline')
  static CheckInPersonResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckInPersonResponse>(
          CheckInPersonResponse.$_createMessage);
  static CheckInPersonResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class CheckInEmailRequest extends $pb.GeneratedMessage {
  factory CheckInEmailRequest({
    $core.String? eventId,
    $core.String? sessionId,
    $core.String? email,
  }) {
    final result = CheckInEmailRequest._();
    if (eventId != null) result.eventId = eventId;
    if (sessionId != null) result.sessionId = sessionId;
    if (email != null) result.email = email;
    return result;
  }

  CheckInEmailRequest._();

  factory CheckInEmailRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckInEmailRequest()..mergeFromBuffer(data, registry);
  factory CheckInEmailRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckInEmailRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckInEmailRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: CheckInEmailRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'sessionId')
    ..aOS(3, _omitFieldNames ? '' : 'email')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckInEmailRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckInEmailRequest copyWith(void Function(CheckInEmailRequest) updates) =>
      super.copyWith((message) => updates(message as CheckInEmailRequest))
          as CheckInEmailRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CheckInEmailRequest() / CheckInEmailRequest.new instead')
  static CheckInEmailRequest create() => CheckInEmailRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckInEmailRequest._();
  @$core.override
  CheckInEmailRequest createEmptyInstance() => CheckInEmailRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckInEmailRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckInEmailRequest>(
          CheckInEmailRequest.$_createMessage);
  static CheckInEmailRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get sessionId => $_getSZ(1);
  @$pb.TagNumber(2)
  set sessionId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSessionId() => $_has(1);
  @$pb.TagNumber(2)
  void clearSessionId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get email => $_getSZ(2);
  @$pb.TagNumber(3)
  set email($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEmail() => $_has(2);
  @$pb.TagNumber(3)
  void clearEmail() => $_clearField(3);
}

class CheckInEmailResponse extends $pb.GeneratedMessage {
  factory CheckInEmailResponse({
    $core.String? json,
  }) {
    final result = CheckInEmailResponse._();
    if (json != null) result.json = json;
    return result;
  }

  CheckInEmailResponse._();

  factory CheckInEmailResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckInEmailResponse()..mergeFromBuffer(data, registry);
  factory CheckInEmailResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckInEmailResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckInEmailResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: CheckInEmailResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckInEmailResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckInEmailResponse copyWith(void Function(CheckInEmailResponse) updates) =>
      super.copyWith((message) => updates(message as CheckInEmailResponse))
          as CheckInEmailResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckInEmailResponse() / CheckInEmailResponse.new instead')
  static CheckInEmailResponse create() => CheckInEmailResponse._();
  static $pb.GeneratedMessage $_createMessage() => CheckInEmailResponse._();
  @$core.override
  CheckInEmailResponse createEmptyInstance() => CheckInEmailResponse._();
  @$core.pragma('dart2js:noInline')
  static CheckInEmailResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckInEmailResponse>(
          CheckInEmailResponse.$_createMessage);
  static CheckInEmailResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class EventHeadcountRequest extends $pb.GeneratedMessage {
  factory EventHeadcountRequest({
    $core.String? eventId,
    $core.String? sessionId,
  }) {
    final result = EventHeadcountRequest._();
    if (eventId != null) result.eventId = eventId;
    if (sessionId != null) result.sessionId = sessionId;
    return result;
  }

  EventHeadcountRequest._();

  factory EventHeadcountRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventHeadcountRequest()..mergeFromBuffer(data, registry);
  factory EventHeadcountRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventHeadcountRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventHeadcountRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: EventHeadcountRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'sessionId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventHeadcountRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventHeadcountRequest copyWith(
          void Function(EventHeadcountRequest) updates) =>
      super.copyWith((message) => updates(message as EventHeadcountRequest))
          as EventHeadcountRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use EventHeadcountRequest() / EventHeadcountRequest.new instead')
  static EventHeadcountRequest create() => EventHeadcountRequest._();
  static $pb.GeneratedMessage $_createMessage() => EventHeadcountRequest._();
  @$core.override
  EventHeadcountRequest createEmptyInstance() => EventHeadcountRequest._();
  @$core.pragma('dart2js:noInline')
  static EventHeadcountRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EventHeadcountRequest>(
          EventHeadcountRequest.$_createMessage);
  static EventHeadcountRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get sessionId => $_getSZ(1);
  @$pb.TagNumber(2)
  set sessionId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSessionId() => $_has(1);
  @$pb.TagNumber(2)
  void clearSessionId() => $_clearField(2);
}

class EventHeadcountResponse extends $pb.GeneratedMessage {
  factory EventHeadcountResponse({
    $core.String? json,
  }) {
    final result = EventHeadcountResponse._();
    if (json != null) result.json = json;
    return result;
  }

  EventHeadcountResponse._();

  factory EventHeadcountResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventHeadcountResponse()..mergeFromBuffer(data, registry);
  factory EventHeadcountResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventHeadcountResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventHeadcountResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: EventHeadcountResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventHeadcountResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventHeadcountResponse copyWith(
          void Function(EventHeadcountResponse) updates) =>
      super.copyWith((message) => updates(message as EventHeadcountResponse))
          as EventHeadcountResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use EventHeadcountResponse() / EventHeadcountResponse.new instead')
  static EventHeadcountResponse create() => EventHeadcountResponse._();
  static $pb.GeneratedMessage $_createMessage() => EventHeadcountResponse._();
  @$core.override
  EventHeadcountResponse createEmptyInstance() => EventHeadcountResponse._();
  @$core.pragma('dart2js:noInline')
  static EventHeadcountResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EventHeadcountResponse>(
          EventHeadcountResponse.$_createMessage);
  static EventHeadcountResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class SocietyEventCodeRequest extends $pb.GeneratedMessage {
  factory SocietyEventCodeRequest({
    $core.String? eventId,
  }) {
    final result = SocietyEventCodeRequest._();
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  SocietyEventCodeRequest._();

  factory SocietyEventCodeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyEventCodeRequest()..mergeFromBuffer(data, registry);
  factory SocietyEventCodeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyEventCodeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyEventCodeRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SocietyEventCodeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyEventCodeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyEventCodeRequest copyWith(
          void Function(SocietyEventCodeRequest) updates) =>
      super.copyWith((message) => updates(message as SocietyEventCodeRequest))
          as SocietyEventCodeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SocietyEventCodeRequest() / SocietyEventCodeRequest.new instead')
  static SocietyEventCodeRequest create() => SocietyEventCodeRequest._();
  static $pb.GeneratedMessage $_createMessage() => SocietyEventCodeRequest._();
  @$core.override
  SocietyEventCodeRequest createEmptyInstance() => SocietyEventCodeRequest._();
  @$core.pragma('dart2js:noInline')
  static SocietyEventCodeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyEventCodeRequest>(
          SocietyEventCodeRequest.$_createMessage);
  static SocietyEventCodeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);
}

class SocietyEventCodeResponse extends $pb.GeneratedMessage {
  factory SocietyEventCodeResponse({
    $core.String? token,
    $core.String? changesAt,
  }) {
    final result = SocietyEventCodeResponse._();
    if (token != null) result.token = token;
    if (changesAt != null) result.changesAt = changesAt;
    return result;
  }

  SocietyEventCodeResponse._();

  factory SocietyEventCodeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyEventCodeResponse()..mergeFromBuffer(data, registry);
  factory SocietyEventCodeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyEventCodeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyEventCodeResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SocietyEventCodeResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'token')
    ..aOS(2, _omitFieldNames ? '' : 'changesAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyEventCodeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyEventCodeResponse copyWith(
          void Function(SocietyEventCodeResponse) updates) =>
      super.copyWith((message) => updates(message as SocietyEventCodeResponse))
          as SocietyEventCodeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SocietyEventCodeResponse() / SocietyEventCodeResponse.new instead')
  static SocietyEventCodeResponse create() => SocietyEventCodeResponse._();
  static $pb.GeneratedMessage $_createMessage() => SocietyEventCodeResponse._();
  @$core.override
  SocietyEventCodeResponse createEmptyInstance() =>
      SocietyEventCodeResponse._();
  @$core.pragma('dart2js:noInline')
  static SocietyEventCodeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyEventCodeResponse>(
          SocietyEventCodeResponse.$_createMessage);
  static SocietyEventCodeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get token => $_getSZ(0);
  @$pb.TagNumber(1)
  set token($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearToken() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get changesAt => $_getSZ(1);
  @$pb.TagNumber(2)
  set changesAt($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasChangesAt() => $_has(1);
  @$pb.TagNumber(2)
  void clearChangesAt() => $_clearField(2);
}

class SelfCheckInRequest extends $pb.GeneratedMessage {
  factory SelfCheckInRequest({
    $core.String? eventId,
    $core.String? token,
  }) {
    final result = SelfCheckInRequest._();
    if (eventId != null) result.eventId = eventId;
    if (token != null) result.token = token;
    return result;
  }

  SelfCheckInRequest._();

  factory SelfCheckInRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SelfCheckInRequest()..mergeFromBuffer(data, registry);
  factory SelfCheckInRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SelfCheckInRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SelfCheckInRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SelfCheckInRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'token')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SelfCheckInRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SelfCheckInRequest copyWith(void Function(SelfCheckInRequest) updates) =>
      super.copyWith((message) => updates(message as SelfCheckInRequest))
          as SelfCheckInRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SelfCheckInRequest() / SelfCheckInRequest.new instead')
  static SelfCheckInRequest create() => SelfCheckInRequest._();
  static $pb.GeneratedMessage $_createMessage() => SelfCheckInRequest._();
  @$core.override
  SelfCheckInRequest createEmptyInstance() => SelfCheckInRequest._();
  @$core.pragma('dart2js:noInline')
  static SelfCheckInRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SelfCheckInRequest>(
          SelfCheckInRequest.$_createMessage);
  static SelfCheckInRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get token => $_getSZ(1);
  @$pb.TagNumber(2)
  set token($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearToken() => $_clearField(2);
}

class SelfCheckInResponse extends $pb.GeneratedMessage {
  factory SelfCheckInResponse({
    $core.String? json,
  }) {
    final result = SelfCheckInResponse._();
    if (json != null) result.json = json;
    return result;
  }

  SelfCheckInResponse._();

  factory SelfCheckInResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SelfCheckInResponse()..mergeFromBuffer(data, registry);
  factory SelfCheckInResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SelfCheckInResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SelfCheckInResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SelfCheckInResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SelfCheckInResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SelfCheckInResponse copyWith(void Function(SelfCheckInResponse) updates) =>
      super.copyWith((message) => updates(message as SelfCheckInResponse))
          as SelfCheckInResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SelfCheckInResponse() / SelfCheckInResponse.new instead')
  static SelfCheckInResponse create() => SelfCheckInResponse._();
  static $pb.GeneratedMessage $_createMessage() => SelfCheckInResponse._();
  @$core.override
  SelfCheckInResponse createEmptyInstance() => SelfCheckInResponse._();
  @$core.pragma('dart2js:noInline')
  static SelfCheckInResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SelfCheckInResponse>(
          SelfCheckInResponse.$_createMessage);
  static SelfCheckInResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class CloseoutPageRequest extends $pb.GeneratedMessage {
  factory CloseoutPageRequest({
    $core.String? eventId,
  }) {
    final result = CloseoutPageRequest._();
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  CloseoutPageRequest._();

  factory CloseoutPageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CloseoutPageRequest()..mergeFromBuffer(data, registry);
  factory CloseoutPageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CloseoutPageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CloseoutPageRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: CloseoutPageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseoutPageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseoutPageRequest copyWith(void Function(CloseoutPageRequest) updates) =>
      super.copyWith((message) => updates(message as CloseoutPageRequest))
          as CloseoutPageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CloseoutPageRequest() / CloseoutPageRequest.new instead')
  static CloseoutPageRequest create() => CloseoutPageRequest._();
  static $pb.GeneratedMessage $_createMessage() => CloseoutPageRequest._();
  @$core.override
  CloseoutPageRequest createEmptyInstance() => CloseoutPageRequest._();
  @$core.pragma('dart2js:noInline')
  static CloseoutPageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CloseoutPageRequest>(
          CloseoutPageRequest.$_createMessage);
  static CloseoutPageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);
}

class CloseoutPageResponse extends $pb.GeneratedMessage {
  factory CloseoutPageResponse({
    $core.String? json,
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? tiers,
  }) {
    final result = CloseoutPageResponse._();
    if (json != null) result.json = json;
    if (tiers != null) result.tiers.addEntries(tiers);
    return result;
  }

  CloseoutPageResponse._();

  factory CloseoutPageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CloseoutPageResponse()..mergeFromBuffer(data, registry);
  factory CloseoutPageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CloseoutPageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CloseoutPageResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: CloseoutPageResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..m<$core.String, $core.String>(2, _omitFieldNames ? '' : 'tiers',
        entryClassName: 'CloseoutPageResponse.TiersEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('skilient.community.v1'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseoutPageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseoutPageResponse copyWith(void Function(CloseoutPageResponse) updates) =>
      super.copyWith((message) => updates(message as CloseoutPageResponse))
          as CloseoutPageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CloseoutPageResponse() / CloseoutPageResponse.new instead')
  static CloseoutPageResponse create() => CloseoutPageResponse._();
  static $pb.GeneratedMessage $_createMessage() => CloseoutPageResponse._();
  @$core.override
  CloseoutPageResponse createEmptyInstance() => CloseoutPageResponse._();
  @$core.pragma('dart2js:noInline')
  static CloseoutPageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CloseoutPageResponse>(
          CloseoutPageResponse.$_createMessage);
  static CloseoutPageResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbMap<$core.String, $core.String> get tiers => $_getMap(1);
}

class FixAttendanceRequest extends $pb.GeneratedMessage {
  factory FixAttendanceRequest({
    $core.String? eventId,
    $core.String? sessionId,
    $core.String? userId,
    $core.bool? present,
    $core.String? reason,
  }) {
    final result = FixAttendanceRequest._();
    if (eventId != null) result.eventId = eventId;
    if (sessionId != null) result.sessionId = sessionId;
    if (userId != null) result.userId = userId;
    if (present != null) result.present = present;
    if (reason != null) result.reason = reason;
    return result;
  }

  FixAttendanceRequest._();

  factory FixAttendanceRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FixAttendanceRequest()..mergeFromBuffer(data, registry);
  factory FixAttendanceRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FixAttendanceRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FixAttendanceRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: FixAttendanceRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'sessionId')
    ..aOS(3, _omitFieldNames ? '' : 'userId')
    ..aOB(4, _omitFieldNames ? '' : 'present')
    ..aOS(5, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FixAttendanceRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FixAttendanceRequest copyWith(void Function(FixAttendanceRequest) updates) =>
      super.copyWith((message) => updates(message as FixAttendanceRequest))
          as FixAttendanceRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FixAttendanceRequest() / FixAttendanceRequest.new instead')
  static FixAttendanceRequest create() => FixAttendanceRequest._();
  static $pb.GeneratedMessage $_createMessage() => FixAttendanceRequest._();
  @$core.override
  FixAttendanceRequest createEmptyInstance() => FixAttendanceRequest._();
  @$core.pragma('dart2js:noInline')
  static FixAttendanceRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FixAttendanceRequest>(
          FixAttendanceRequest.$_createMessage);
  static FixAttendanceRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get sessionId => $_getSZ(1);
  @$pb.TagNumber(2)
  set sessionId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSessionId() => $_has(1);
  @$pb.TagNumber(2)
  void clearSessionId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get userId => $_getSZ(2);
  @$pb.TagNumber(3)
  set userId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUserId() => $_has(2);
  @$pb.TagNumber(3)
  void clearUserId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get present => $_getBF(3);
  @$pb.TagNumber(4)
  set present($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPresent() => $_has(3);
  @$pb.TagNumber(4)
  void clearPresent() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get reason => $_getSZ(4);
  @$pb.TagNumber(5)
  set reason($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasReason() => $_has(4);
  @$pb.TagNumber(5)
  void clearReason() => $_clearField(5);
}

class FixAttendanceResponse extends $pb.GeneratedMessage {
  factory FixAttendanceResponse() => FixAttendanceResponse._();

  FixAttendanceResponse._();

  factory FixAttendanceResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FixAttendanceResponse()..mergeFromBuffer(data, registry);
  factory FixAttendanceResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FixAttendanceResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FixAttendanceResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: FixAttendanceResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FixAttendanceResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FixAttendanceResponse copyWith(
          void Function(FixAttendanceResponse) updates) =>
      super.copyWith((message) => updates(message as FixAttendanceResponse))
          as FixAttendanceResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FixAttendanceResponse() / FixAttendanceResponse.new instead')
  static FixAttendanceResponse create() => FixAttendanceResponse._();
  static $pb.GeneratedMessage $_createMessage() => FixAttendanceResponse._();
  @$core.override
  FixAttendanceResponse createEmptyInstance() => FixAttendanceResponse._();
  @$core.pragma('dart2js:noInline')
  static FixAttendanceResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FixAttendanceResponse>(
          FixAttendanceResponse.$_createMessage);
  static FixAttendanceResponse? _defaultInstance;
}

class SetEventResultRequest extends $pb.GeneratedMessage {
  factory SetEventResultRequest({
    $core.String? eventId,
    $core.String? userId,
    $core.String? teamId,
    $core.int? place,
    $core.String? label,
  }) {
    final result = SetEventResultRequest._();
    if (eventId != null) result.eventId = eventId;
    if (userId != null) result.userId = userId;
    if (teamId != null) result.teamId = teamId;
    if (place != null) result.place = place;
    if (label != null) result.label = label;
    return result;
  }

  SetEventResultRequest._();

  factory SetEventResultRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetEventResultRequest()..mergeFromBuffer(data, registry);
  factory SetEventResultRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetEventResultRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetEventResultRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SetEventResultRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'userId')
    ..aOS(3, _omitFieldNames ? '' : 'teamId')
    ..aI(4, _omitFieldNames ? '' : 'place')
    ..aOS(5, _omitFieldNames ? '' : 'label')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetEventResultRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetEventResultRequest copyWith(
          void Function(SetEventResultRequest) updates) =>
      super.copyWith((message) => updates(message as SetEventResultRequest))
          as SetEventResultRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetEventResultRequest() / SetEventResultRequest.new instead')
  static SetEventResultRequest create() => SetEventResultRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetEventResultRequest._();
  @$core.override
  SetEventResultRequest createEmptyInstance() => SetEventResultRequest._();
  @$core.pragma('dart2js:noInline')
  static SetEventResultRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetEventResultRequest>(
          SetEventResultRequest.$_createMessage);
  static SetEventResultRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  /// A person or a team.
  @$pb.TagNumber(2)
  $core.String get userId => $_getSZ(1);
  @$pb.TagNumber(2)
  set userId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUserId() => $_has(1);
  @$pb.TagNumber(2)
  void clearUserId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get teamId => $_getSZ(2);
  @$pb.TagNumber(3)
  set teamId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTeamId() => $_has(2);
  @$pb.TagNumber(3)
  void clearTeamId() => $_clearField(3);

  /// 0 clears the result.
  @$pb.TagNumber(4)
  $core.int get place => $_getIZ(3);
  @$pb.TagNumber(4)
  set place($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPlace() => $_has(3);
  @$pb.TagNumber(4)
  void clearPlace() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get label => $_getSZ(4);
  @$pb.TagNumber(5)
  set label($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasLabel() => $_has(4);
  @$pb.TagNumber(5)
  void clearLabel() => $_clearField(5);
}

class SetEventResultResponse extends $pb.GeneratedMessage {
  factory SetEventResultResponse() => SetEventResultResponse._();

  SetEventResultResponse._();

  factory SetEventResultResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetEventResultResponse()..mergeFromBuffer(data, registry);
  factory SetEventResultResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetEventResultResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetEventResultResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SetEventResultResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetEventResultResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetEventResultResponse copyWith(
          void Function(SetEventResultResponse) updates) =>
      super.copyWith((message) => updates(message as SetEventResultResponse))
          as SetEventResultResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetEventResultResponse() / SetEventResultResponse.new instead')
  static SetEventResultResponse create() => SetEventResultResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetEventResultResponse._();
  @$core.override
  SetEventResultResponse createEmptyInstance() => SetEventResultResponse._();
  @$core.pragma('dart2js:noInline')
  static SetEventResultResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetEventResultResponse>(
          SetEventResultResponse.$_createMessage);
  static SetEventResultResponse? _defaultInstance;
}

class LogVolunteerHoursRequest extends $pb.GeneratedMessage {
  factory LogVolunteerHoursRequest({
    $core.String? eventId,
    $core.String? userId,
    $core.double? hours,
  }) {
    final result = LogVolunteerHoursRequest._();
    if (eventId != null) result.eventId = eventId;
    if (userId != null) result.userId = userId;
    if (hours != null) result.hours = hours;
    return result;
  }

  LogVolunteerHoursRequest._();

  factory LogVolunteerHoursRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogVolunteerHoursRequest()..mergeFromBuffer(data, registry);
  factory LogVolunteerHoursRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogVolunteerHoursRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LogVolunteerHoursRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: LogVolunteerHoursRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'userId')
    ..aD(3, _omitFieldNames ? '' : 'hours')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogVolunteerHoursRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogVolunteerHoursRequest copyWith(
          void Function(LogVolunteerHoursRequest) updates) =>
      super.copyWith((message) => updates(message as LogVolunteerHoursRequest))
          as LogVolunteerHoursRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LogVolunteerHoursRequest() / LogVolunteerHoursRequest.new instead')
  static LogVolunteerHoursRequest create() => LogVolunteerHoursRequest._();
  static $pb.GeneratedMessage $_createMessage() => LogVolunteerHoursRequest._();
  @$core.override
  LogVolunteerHoursRequest createEmptyInstance() =>
      LogVolunteerHoursRequest._();
  @$core.pragma('dart2js:noInline')
  static LogVolunteerHoursRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LogVolunteerHoursRequest>(
          LogVolunteerHoursRequest.$_createMessage);
  static LogVolunteerHoursRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get userId => $_getSZ(1);
  @$pb.TagNumber(2)
  set userId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUserId() => $_has(1);
  @$pb.TagNumber(2)
  void clearUserId() => $_clearField(2);

  /// 0 clears the hours.
  @$pb.TagNumber(3)
  $core.double get hours => $_getN(2);
  @$pb.TagNumber(3)
  set hours($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHours() => $_has(2);
  @$pb.TagNumber(3)
  void clearHours() => $_clearField(3);
}

class LogVolunteerHoursResponse extends $pb.GeneratedMessage {
  factory LogVolunteerHoursResponse() => LogVolunteerHoursResponse._();

  LogVolunteerHoursResponse._();

  factory LogVolunteerHoursResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogVolunteerHoursResponse()..mergeFromBuffer(data, registry);
  factory LogVolunteerHoursResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogVolunteerHoursResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LogVolunteerHoursResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: LogVolunteerHoursResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogVolunteerHoursResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogVolunteerHoursResponse copyWith(
          void Function(LogVolunteerHoursResponse) updates) =>
      super.copyWith((message) => updates(message as LogVolunteerHoursResponse))
          as LogVolunteerHoursResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LogVolunteerHoursResponse() / LogVolunteerHoursResponse.new instead')
  static LogVolunteerHoursResponse create() => LogVolunteerHoursResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      LogVolunteerHoursResponse._();
  @$core.override
  LogVolunteerHoursResponse createEmptyInstance() =>
      LogVolunteerHoursResponse._();
  @$core.pragma('dart2js:noInline')
  static LogVolunteerHoursResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LogVolunteerHoursResponse>(
          LogVolunteerHoursResponse.$_createMessage);
  static LogVolunteerHoursResponse? _defaultInstance;
}

class IssueEventEntriesRequest extends $pb.GeneratedMessage {
  factory IssueEventEntriesRequest({
    $core.String? eventId,
  }) {
    final result = IssueEventEntriesRequest._();
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  IssueEventEntriesRequest._();

  factory IssueEventEntriesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IssueEventEntriesRequest()..mergeFromBuffer(data, registry);
  factory IssueEventEntriesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IssueEventEntriesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'IssueEventEntriesRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: IssueEventEntriesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IssueEventEntriesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IssueEventEntriesRequest copyWith(
          void Function(IssueEventEntriesRequest) updates) =>
      super.copyWith((message) => updates(message as IssueEventEntriesRequest))
          as IssueEventEntriesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use IssueEventEntriesRequest() / IssueEventEntriesRequest.new instead')
  static IssueEventEntriesRequest create() => IssueEventEntriesRequest._();
  static $pb.GeneratedMessage $_createMessage() => IssueEventEntriesRequest._();
  @$core.override
  IssueEventEntriesRequest createEmptyInstance() =>
      IssueEventEntriesRequest._();
  @$core.pragma('dart2js:noInline')
  static IssueEventEntriesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<IssueEventEntriesRequest>(
          IssueEventEntriesRequest.$_createMessage);
  static IssueEventEntriesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);
}

class IssueEventEntriesResponse extends $pb.GeneratedMessage {
  factory IssueEventEntriesResponse({
    $core.String? json,
  }) {
    final result = IssueEventEntriesResponse._();
    if (json != null) result.json = json;
    return result;
  }

  IssueEventEntriesResponse._();

  factory IssueEventEntriesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IssueEventEntriesResponse()..mergeFromBuffer(data, registry);
  factory IssueEventEntriesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IssueEventEntriesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'IssueEventEntriesResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: IssueEventEntriesResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IssueEventEntriesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IssueEventEntriesResponse copyWith(
          void Function(IssueEventEntriesResponse) updates) =>
      super.copyWith((message) => updates(message as IssueEventEntriesResponse))
          as IssueEventEntriesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use IssueEventEntriesResponse() / IssueEventEntriesResponse.new instead')
  static IssueEventEntriesResponse create() => IssueEventEntriesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      IssueEventEntriesResponse._();
  @$core.override
  IssueEventEntriesResponse createEmptyInstance() =>
      IssueEventEntriesResponse._();
  @$core.pragma('dart2js:noInline')
  static IssueEventEntriesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<IssueEventEntriesResponse>(
          IssueEventEntriesResponse.$_createMessage);
  static IssueEventEntriesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class EventAttendeesRowsRequest extends $pb.GeneratedMessage {
  factory EventAttendeesRowsRequest({
    $core.String? eventId,
  }) {
    final result = EventAttendeesRowsRequest._();
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  EventAttendeesRowsRequest._();

  factory EventAttendeesRowsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventAttendeesRowsRequest()..mergeFromBuffer(data, registry);
  factory EventAttendeesRowsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventAttendeesRowsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventAttendeesRowsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: EventAttendeesRowsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventAttendeesRowsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventAttendeesRowsRequest copyWith(
          void Function(EventAttendeesRowsRequest) updates) =>
      super.copyWith((message) => updates(message as EventAttendeesRowsRequest))
          as EventAttendeesRowsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use EventAttendeesRowsRequest() / EventAttendeesRowsRequest.new instead')
  static EventAttendeesRowsRequest create() => EventAttendeesRowsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      EventAttendeesRowsRequest._();
  @$core.override
  EventAttendeesRowsRequest createEmptyInstance() =>
      EventAttendeesRowsRequest._();
  @$core.pragma('dart2js:noInline')
  static EventAttendeesRowsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EventAttendeesRowsRequest>(
          EventAttendeesRowsRequest.$_createMessage);
  static EventAttendeesRowsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);
}

class EventAttendeesRowsResponse extends $pb.GeneratedMessage {
  factory EventAttendeesRowsResponse({
    $core.String? json,
  }) {
    final result = EventAttendeesRowsResponse._();
    if (json != null) result.json = json;
    return result;
  }

  EventAttendeesRowsResponse._();

  factory EventAttendeesRowsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventAttendeesRowsResponse()..mergeFromBuffer(data, registry);
  factory EventAttendeesRowsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventAttendeesRowsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventAttendeesRowsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: EventAttendeesRowsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventAttendeesRowsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventAttendeesRowsResponse copyWith(
          void Function(EventAttendeesRowsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as EventAttendeesRowsResponse))
          as EventAttendeesRowsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use EventAttendeesRowsResponse() / EventAttendeesRowsResponse.new instead')
  static EventAttendeesRowsResponse create() => EventAttendeesRowsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      EventAttendeesRowsResponse._();
  @$core.override
  EventAttendeesRowsResponse createEmptyInstance() =>
      EventAttendeesRowsResponse._();
  @$core.pragma('dart2js:noInline')
  static EventAttendeesRowsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EventAttendeesRowsResponse>(
          EventAttendeesRowsResponse.$_createMessage);
  static EventAttendeesRowsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class ProposePaymentMethodRequest extends $pb.GeneratedMessage {
  factory ProposePaymentMethodRequest({
    $core.String? societyId,
    $core.String? action,
    $core.String? replacesId,
    $core.String? kind,
    $core.String? bankName,
    $core.String? accountTitle,
    $core.String? accountNumber,
  }) {
    final result = ProposePaymentMethodRequest._();
    if (societyId != null) result.societyId = societyId;
    if (action != null) result.action = action;
    if (replacesId != null) result.replacesId = replacesId;
    if (kind != null) result.kind = kind;
    if (bankName != null) result.bankName = bankName;
    if (accountTitle != null) result.accountTitle = accountTitle;
    if (accountNumber != null) result.accountNumber = accountNumber;
    return result;
  }

  ProposePaymentMethodRequest._();

  factory ProposePaymentMethodRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProposePaymentMethodRequest()..mergeFromBuffer(data, registry);
  factory ProposePaymentMethodRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProposePaymentMethodRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProposePaymentMethodRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ProposePaymentMethodRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..aOS(2, _omitFieldNames ? '' : 'action')
    ..aOS(3, _omitFieldNames ? '' : 'replacesId')
    ..aOS(4, _omitFieldNames ? '' : 'kind')
    ..aOS(5, _omitFieldNames ? '' : 'bankName')
    ..aOS(6, _omitFieldNames ? '' : 'accountTitle')
    ..aOS(7, _omitFieldNames ? '' : 'accountNumber')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProposePaymentMethodRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProposePaymentMethodRequest copyWith(
          void Function(ProposePaymentMethodRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ProposePaymentMethodRequest))
          as ProposePaymentMethodRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ProposePaymentMethodRequest() / ProposePaymentMethodRequest.new instead')
  static ProposePaymentMethodRequest create() =>
      ProposePaymentMethodRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ProposePaymentMethodRequest._();
  @$core.override
  ProposePaymentMethodRequest createEmptyInstance() =>
      ProposePaymentMethodRequest._();
  @$core.pragma('dart2js:noInline')
  static ProposePaymentMethodRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProposePaymentMethodRequest>(
          ProposePaymentMethodRequest.$_createMessage);
  static ProposePaymentMethodRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);

  /// add | replace | remove.
  @$pb.TagNumber(2)
  $core.String get action => $_getSZ(1);
  @$pb.TagNumber(2)
  set action($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAction() => $_has(1);
  @$pb.TagNumber(2)
  void clearAction() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get replacesId => $_getSZ(2);
  @$pb.TagNumber(3)
  set replacesId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReplacesId() => $_has(2);
  @$pb.TagNumber(3)
  void clearReplacesId() => $_clearField(3);

  /// bank | jazzcash | easypaisa.
  @$pb.TagNumber(4)
  $core.String get kind => $_getSZ(3);
  @$pb.TagNumber(4)
  set kind($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasKind() => $_has(3);
  @$pb.TagNumber(4)
  void clearKind() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get bankName => $_getSZ(4);
  @$pb.TagNumber(5)
  set bankName($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBankName() => $_has(4);
  @$pb.TagNumber(5)
  void clearBankName() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get accountTitle => $_getSZ(5);
  @$pb.TagNumber(6)
  set accountTitle($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAccountTitle() => $_has(5);
  @$pb.TagNumber(6)
  void clearAccountTitle() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get accountNumber => $_getSZ(6);
  @$pb.TagNumber(7)
  set accountNumber($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasAccountNumber() => $_has(6);
  @$pb.TagNumber(7)
  void clearAccountNumber() => $_clearField(7);
}

class ProposePaymentMethodResponse extends $pb.GeneratedMessage {
  factory ProposePaymentMethodResponse({
    $core.String? methodId,
  }) {
    final result = ProposePaymentMethodResponse._();
    if (methodId != null) result.methodId = methodId;
    return result;
  }

  ProposePaymentMethodResponse._();

  factory ProposePaymentMethodResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProposePaymentMethodResponse()..mergeFromBuffer(data, registry);
  factory ProposePaymentMethodResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProposePaymentMethodResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProposePaymentMethodResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ProposePaymentMethodResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'methodId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProposePaymentMethodResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProposePaymentMethodResponse copyWith(
          void Function(ProposePaymentMethodResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ProposePaymentMethodResponse))
          as ProposePaymentMethodResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ProposePaymentMethodResponse() / ProposePaymentMethodResponse.new instead')
  static ProposePaymentMethodResponse create() =>
      ProposePaymentMethodResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ProposePaymentMethodResponse._();
  @$core.override
  ProposePaymentMethodResponse createEmptyInstance() =>
      ProposePaymentMethodResponse._();
  @$core.pragma('dart2js:noInline')
  static ProposePaymentMethodResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProposePaymentMethodResponse>(
          ProposePaymentMethodResponse.$_createMessage);
  static ProposePaymentMethodResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get methodId => $_getSZ(0);
  @$pb.TagNumber(1)
  set methodId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMethodId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMethodId() => $_clearField(1);
}

class ConfirmPaymentMethodRequest extends $pb.GeneratedMessage {
  factory ConfirmPaymentMethodRequest({
    $core.String? methodId,
    $core.bool? accept,
  }) {
    final result = ConfirmPaymentMethodRequest._();
    if (methodId != null) result.methodId = methodId;
    if (accept != null) result.accept = accept;
    return result;
  }

  ConfirmPaymentMethodRequest._();

  factory ConfirmPaymentMethodRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmPaymentMethodRequest()..mergeFromBuffer(data, registry);
  factory ConfirmPaymentMethodRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmPaymentMethodRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmPaymentMethodRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ConfirmPaymentMethodRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'methodId')
    ..aOB(2, _omitFieldNames ? '' : 'accept')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmPaymentMethodRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmPaymentMethodRequest copyWith(
          void Function(ConfirmPaymentMethodRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ConfirmPaymentMethodRequest))
          as ConfirmPaymentMethodRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmPaymentMethodRequest() / ConfirmPaymentMethodRequest.new instead')
  static ConfirmPaymentMethodRequest create() =>
      ConfirmPaymentMethodRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfirmPaymentMethodRequest._();
  @$core.override
  ConfirmPaymentMethodRequest createEmptyInstance() =>
      ConfirmPaymentMethodRequest._();
  @$core.pragma('dart2js:noInline')
  static ConfirmPaymentMethodRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmPaymentMethodRequest>(
          ConfirmPaymentMethodRequest.$_createMessage);
  static ConfirmPaymentMethodRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get methodId => $_getSZ(0);
  @$pb.TagNumber(1)
  set methodId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMethodId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMethodId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get accept => $_getBF(1);
  @$pb.TagNumber(2)
  set accept($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAccept() => $_has(1);
  @$pb.TagNumber(2)
  void clearAccept() => $_clearField(2);
}

class ConfirmPaymentMethodResponse extends $pb.GeneratedMessage {
  factory ConfirmPaymentMethodResponse() => ConfirmPaymentMethodResponse._();

  ConfirmPaymentMethodResponse._();

  factory ConfirmPaymentMethodResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmPaymentMethodResponse()..mergeFromBuffer(data, registry);
  factory ConfirmPaymentMethodResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmPaymentMethodResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmPaymentMethodResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ConfirmPaymentMethodResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmPaymentMethodResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmPaymentMethodResponse copyWith(
          void Function(ConfirmPaymentMethodResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ConfirmPaymentMethodResponse))
          as ConfirmPaymentMethodResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmPaymentMethodResponse() / ConfirmPaymentMethodResponse.new instead')
  static ConfirmPaymentMethodResponse create() =>
      ConfirmPaymentMethodResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfirmPaymentMethodResponse._();
  @$core.override
  ConfirmPaymentMethodResponse createEmptyInstance() =>
      ConfirmPaymentMethodResponse._();
  @$core.pragma('dart2js:noInline')
  static ConfirmPaymentMethodResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmPaymentMethodResponse>(
          ConfirmPaymentMethodResponse.$_createMessage);
  static ConfirmPaymentMethodResponse? _defaultInstance;
}

class PaymentDetailsPageRequest extends $pb.GeneratedMessage {
  factory PaymentDetailsPageRequest({
    $core.String? societyId,
  }) {
    final result = PaymentDetailsPageRequest._();
    if (societyId != null) result.societyId = societyId;
    return result;
  }

  PaymentDetailsPageRequest._();

  factory PaymentDetailsPageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PaymentDetailsPageRequest()..mergeFromBuffer(data, registry);
  factory PaymentDetailsPageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PaymentDetailsPageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PaymentDetailsPageRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: PaymentDetailsPageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PaymentDetailsPageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PaymentDetailsPageRequest copyWith(
          void Function(PaymentDetailsPageRequest) updates) =>
      super.copyWith((message) => updates(message as PaymentDetailsPageRequest))
          as PaymentDetailsPageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PaymentDetailsPageRequest() / PaymentDetailsPageRequest.new instead')
  static PaymentDetailsPageRequest create() => PaymentDetailsPageRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      PaymentDetailsPageRequest._();
  @$core.override
  PaymentDetailsPageRequest createEmptyInstance() =>
      PaymentDetailsPageRequest._();
  @$core.pragma('dart2js:noInline')
  static PaymentDetailsPageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PaymentDetailsPageRequest>(
          PaymentDetailsPageRequest.$_createMessage);
  static PaymentDetailsPageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);
}

class PaymentDetailsPageResponse extends $pb.GeneratedMessage {
  factory PaymentDetailsPageResponse({
    $core.String? json,
  }) {
    final result = PaymentDetailsPageResponse._();
    if (json != null) result.json = json;
    return result;
  }

  PaymentDetailsPageResponse._();

  factory PaymentDetailsPageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PaymentDetailsPageResponse()..mergeFromBuffer(data, registry);
  factory PaymentDetailsPageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PaymentDetailsPageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PaymentDetailsPageResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: PaymentDetailsPageResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PaymentDetailsPageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PaymentDetailsPageResponse copyWith(
          void Function(PaymentDetailsPageResponse) updates) =>
      super.copyWith(
              (message) => updates(message as PaymentDetailsPageResponse))
          as PaymentDetailsPageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PaymentDetailsPageResponse() / PaymentDetailsPageResponse.new instead')
  static PaymentDetailsPageResponse create() => PaymentDetailsPageResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      PaymentDetailsPageResponse._();
  @$core.override
  PaymentDetailsPageResponse createEmptyInstance() =>
      PaymentDetailsPageResponse._();
  @$core.pragma('dart2js:noInline')
  static PaymentDetailsPageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PaymentDetailsPageResponse>(
          PaymentDetailsPageResponse.$_createMessage);
  static PaymentDetailsPageResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class TicketPaymentRequest extends $pb.GeneratedMessage {
  factory TicketPaymentRequest({
    $core.String? eventId,
  }) {
    final result = TicketPaymentRequest._();
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  TicketPaymentRequest._();

  factory TicketPaymentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TicketPaymentRequest()..mergeFromBuffer(data, registry);
  factory TicketPaymentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TicketPaymentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TicketPaymentRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: TicketPaymentRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TicketPaymentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TicketPaymentRequest copyWith(void Function(TicketPaymentRequest) updates) =>
      super.copyWith((message) => updates(message as TicketPaymentRequest))
          as TicketPaymentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use TicketPaymentRequest() / TicketPaymentRequest.new instead')
  static TicketPaymentRequest create() => TicketPaymentRequest._();
  static $pb.GeneratedMessage $_createMessage() => TicketPaymentRequest._();
  @$core.override
  TicketPaymentRequest createEmptyInstance() => TicketPaymentRequest._();
  @$core.pragma('dart2js:noInline')
  static TicketPaymentRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TicketPaymentRequest>(
          TicketPaymentRequest.$_createMessage);
  static TicketPaymentRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);
}

class TicketPaymentResponse extends $pb.GeneratedMessage {
  factory TicketPaymentResponse({
    $core.String? json,
  }) {
    final result = TicketPaymentResponse._();
    if (json != null) result.json = json;
    return result;
  }

  TicketPaymentResponse._();

  factory TicketPaymentResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TicketPaymentResponse()..mergeFromBuffer(data, registry);
  factory TicketPaymentResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TicketPaymentResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TicketPaymentResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: TicketPaymentResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TicketPaymentResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TicketPaymentResponse copyWith(
          void Function(TicketPaymentResponse) updates) =>
      super.copyWith((message) => updates(message as TicketPaymentResponse))
          as TicketPaymentResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use TicketPaymentResponse() / TicketPaymentResponse.new instead')
  static TicketPaymentResponse create() => TicketPaymentResponse._();
  static $pb.GeneratedMessage $_createMessage() => TicketPaymentResponse._();
  @$core.override
  TicketPaymentResponse createEmptyInstance() => TicketPaymentResponse._();
  @$core.pragma('dart2js:noInline')
  static TicketPaymentResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TicketPaymentResponse>(
          TicketPaymentResponse.$_createMessage);
  static TicketPaymentResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class SubmitReceiptRequest extends $pb.GeneratedMessage {
  factory SubmitReceiptRequest({
    $core.String? registrationId,
    $core.String? path,
    $core.String? hash,
    $core.String? phash,
    $core.String? transactionId,
  }) {
    final result = SubmitReceiptRequest._();
    if (registrationId != null) result.registrationId = registrationId;
    if (path != null) result.path = path;
    if (hash != null) result.hash = hash;
    if (phash != null) result.phash = phash;
    if (transactionId != null) result.transactionId = transactionId;
    return result;
  }

  SubmitReceiptRequest._();

  factory SubmitReceiptRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitReceiptRequest()..mergeFromBuffer(data, registry);
  factory SubmitReceiptRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitReceiptRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubmitReceiptRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SubmitReceiptRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'registrationId')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOS(3, _omitFieldNames ? '' : 'hash')
    ..aOS(4, _omitFieldNames ? '' : 'phash')
    ..aOS(5, _omitFieldNames ? '' : 'transactionId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitReceiptRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitReceiptRequest copyWith(void Function(SubmitReceiptRequest) updates) =>
      super.copyWith((message) => updates(message as SubmitReceiptRequest))
          as SubmitReceiptRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SubmitReceiptRequest() / SubmitReceiptRequest.new instead')
  static SubmitReceiptRequest create() => SubmitReceiptRequest._();
  static $pb.GeneratedMessage $_createMessage() => SubmitReceiptRequest._();
  @$core.override
  SubmitReceiptRequest createEmptyInstance() => SubmitReceiptRequest._();
  @$core.pragma('dart2js:noInline')
  static SubmitReceiptRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubmitReceiptRequest>(
          SubmitReceiptRequest.$_createMessage);
  static SubmitReceiptRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get registrationId => $_getSZ(0);
  @$pb.TagNumber(1)
  set registrationId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRegistrationId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRegistrationId() => $_clearField(1);

  /// event-receipts/{event}/{registration}/{uuid}.webp|pdf, checked and stored by web and media.
  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  /// sha256 of the stored file and its 64-bit perceptual hash (hex).
  @$pb.TagNumber(3)
  $core.String get hash => $_getSZ(2);
  @$pb.TagNumber(3)
  set hash($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHash() => $_has(2);
  @$pb.TagNumber(3)
  void clearHash() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get phash => $_getSZ(3);
  @$pb.TagNumber(4)
  set phash($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPhash() => $_has(3);
  @$pb.TagNumber(4)
  void clearPhash() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get transactionId => $_getSZ(4);
  @$pb.TagNumber(5)
  set transactionId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTransactionId() => $_has(4);
  @$pb.TagNumber(5)
  void clearTransactionId() => $_clearField(5);
}

class SubmitReceiptResponse extends $pb.GeneratedMessage {
  factory SubmitReceiptResponse() => SubmitReceiptResponse._();

  SubmitReceiptResponse._();

  factory SubmitReceiptResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitReceiptResponse()..mergeFromBuffer(data, registry);
  factory SubmitReceiptResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitReceiptResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubmitReceiptResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SubmitReceiptResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitReceiptResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitReceiptResponse copyWith(
          void Function(SubmitReceiptResponse) updates) =>
      super.copyWith((message) => updates(message as SubmitReceiptResponse))
          as SubmitReceiptResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SubmitReceiptResponse() / SubmitReceiptResponse.new instead')
  static SubmitReceiptResponse create() => SubmitReceiptResponse._();
  static $pb.GeneratedMessage $_createMessage() => SubmitReceiptResponse._();
  @$core.override
  SubmitReceiptResponse createEmptyInstance() => SubmitReceiptResponse._();
  @$core.pragma('dart2js:noInline')
  static SubmitReceiptResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubmitReceiptResponse>(
          SubmitReceiptResponse.$_createMessage);
  static SubmitReceiptResponse? _defaultInstance;
}

class PaymentsReviewRequest extends $pb.GeneratedMessage {
  factory PaymentsReviewRequest({
    $core.String? eventId,
  }) {
    final result = PaymentsReviewRequest._();
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  PaymentsReviewRequest._();

  factory PaymentsReviewRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PaymentsReviewRequest()..mergeFromBuffer(data, registry);
  factory PaymentsReviewRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PaymentsReviewRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PaymentsReviewRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: PaymentsReviewRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PaymentsReviewRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PaymentsReviewRequest copyWith(
          void Function(PaymentsReviewRequest) updates) =>
      super.copyWith((message) => updates(message as PaymentsReviewRequest))
          as PaymentsReviewRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PaymentsReviewRequest() / PaymentsReviewRequest.new instead')
  static PaymentsReviewRequest create() => PaymentsReviewRequest._();
  static $pb.GeneratedMessage $_createMessage() => PaymentsReviewRequest._();
  @$core.override
  PaymentsReviewRequest createEmptyInstance() => PaymentsReviewRequest._();
  @$core.pragma('dart2js:noInline')
  static PaymentsReviewRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PaymentsReviewRequest>(
          PaymentsReviewRequest.$_createMessage);
  static PaymentsReviewRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);
}

class PaymentsReviewResponse extends $pb.GeneratedMessage {
  factory PaymentsReviewResponse({
    $core.String? json,
  }) {
    final result = PaymentsReviewResponse._();
    if (json != null) result.json = json;
    return result;
  }

  PaymentsReviewResponse._();

  factory PaymentsReviewResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PaymentsReviewResponse()..mergeFromBuffer(data, registry);
  factory PaymentsReviewResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PaymentsReviewResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PaymentsReviewResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: PaymentsReviewResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PaymentsReviewResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PaymentsReviewResponse copyWith(
          void Function(PaymentsReviewResponse) updates) =>
      super.copyWith((message) => updates(message as PaymentsReviewResponse))
          as PaymentsReviewResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PaymentsReviewResponse() / PaymentsReviewResponse.new instead')
  static PaymentsReviewResponse create() => PaymentsReviewResponse._();
  static $pb.GeneratedMessage $_createMessage() => PaymentsReviewResponse._();
  @$core.override
  PaymentsReviewResponse createEmptyInstance() => PaymentsReviewResponse._();
  @$core.pragma('dart2js:noInline')
  static PaymentsReviewResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PaymentsReviewResponse>(
          PaymentsReviewResponse.$_createMessage);
  static PaymentsReviewResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class ReviewPaymentRequest extends $pb.GeneratedMessage {
  factory ReviewPaymentRequest({
    $core.String? paymentId,
    $core.bool? approve,
    $core.String? reason,
  }) {
    final result = ReviewPaymentRequest._();
    if (paymentId != null) result.paymentId = paymentId;
    if (approve != null) result.approve = approve;
    if (reason != null) result.reason = reason;
    return result;
  }

  ReviewPaymentRequest._();

  factory ReviewPaymentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReviewPaymentRequest()..mergeFromBuffer(data, registry);
  factory ReviewPaymentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReviewPaymentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReviewPaymentRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ReviewPaymentRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'paymentId')
    ..aOB(2, _omitFieldNames ? '' : 'approve')
    ..aOS(3, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReviewPaymentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReviewPaymentRequest copyWith(void Function(ReviewPaymentRequest) updates) =>
      super.copyWith((message) => updates(message as ReviewPaymentRequest))
          as ReviewPaymentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReviewPaymentRequest() / ReviewPaymentRequest.new instead')
  static ReviewPaymentRequest create() => ReviewPaymentRequest._();
  static $pb.GeneratedMessage $_createMessage() => ReviewPaymentRequest._();
  @$core.override
  ReviewPaymentRequest createEmptyInstance() => ReviewPaymentRequest._();
  @$core.pragma('dart2js:noInline')
  static ReviewPaymentRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReviewPaymentRequest>(
          ReviewPaymentRequest.$_createMessage);
  static ReviewPaymentRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get paymentId => $_getSZ(0);
  @$pb.TagNumber(1)
  set paymentId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPaymentId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPaymentId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get approve => $_getBF(1);
  @$pb.TagNumber(2)
  set approve($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasApprove() => $_has(1);
  @$pb.TagNumber(2)
  void clearApprove() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get reason => $_getSZ(2);
  @$pb.TagNumber(3)
  set reason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearReason() => $_clearField(3);
}

class ReviewPaymentResponse extends $pb.GeneratedMessage {
  factory ReviewPaymentResponse() => ReviewPaymentResponse._();

  ReviewPaymentResponse._();

  factory ReviewPaymentResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReviewPaymentResponse()..mergeFromBuffer(data, registry);
  factory ReviewPaymentResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReviewPaymentResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReviewPaymentResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ReviewPaymentResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReviewPaymentResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReviewPaymentResponse copyWith(
          void Function(ReviewPaymentResponse) updates) =>
      super.copyWith((message) => updates(message as ReviewPaymentResponse))
          as ReviewPaymentResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReviewPaymentResponse() / ReviewPaymentResponse.new instead')
  static ReviewPaymentResponse create() => ReviewPaymentResponse._();
  static $pb.GeneratedMessage $_createMessage() => ReviewPaymentResponse._();
  @$core.override
  ReviewPaymentResponse createEmptyInstance() => ReviewPaymentResponse._();
  @$core.pragma('dart2js:noInline')
  static ReviewPaymentResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReviewPaymentResponse>(
          ReviewPaymentResponse.$_createMessage);
  static ReviewPaymentResponse? _defaultInstance;
}

class RaisePaymentIssueRequest extends $pb.GeneratedMessage {
  factory RaisePaymentIssueRequest({
    $core.String? registrationId,
  }) {
    final result = RaisePaymentIssueRequest._();
    if (registrationId != null) result.registrationId = registrationId;
    return result;
  }

  RaisePaymentIssueRequest._();

  factory RaisePaymentIssueRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RaisePaymentIssueRequest()..mergeFromBuffer(data, registry);
  factory RaisePaymentIssueRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RaisePaymentIssueRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RaisePaymentIssueRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: RaisePaymentIssueRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'registrationId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RaisePaymentIssueRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RaisePaymentIssueRequest copyWith(
          void Function(RaisePaymentIssueRequest) updates) =>
      super.copyWith((message) => updates(message as RaisePaymentIssueRequest))
          as RaisePaymentIssueRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RaisePaymentIssueRequest() / RaisePaymentIssueRequest.new instead')
  static RaisePaymentIssueRequest create() => RaisePaymentIssueRequest._();
  static $pb.GeneratedMessage $_createMessage() => RaisePaymentIssueRequest._();
  @$core.override
  RaisePaymentIssueRequest createEmptyInstance() =>
      RaisePaymentIssueRequest._();
  @$core.pragma('dart2js:noInline')
  static RaisePaymentIssueRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RaisePaymentIssueRequest>(
          RaisePaymentIssueRequest.$_createMessage);
  static RaisePaymentIssueRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get registrationId => $_getSZ(0);
  @$pb.TagNumber(1)
  set registrationId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRegistrationId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRegistrationId() => $_clearField(1);
}

class RaisePaymentIssueResponse extends $pb.GeneratedMessage {
  factory RaisePaymentIssueResponse() => RaisePaymentIssueResponse._();

  RaisePaymentIssueResponse._();

  factory RaisePaymentIssueResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RaisePaymentIssueResponse()..mergeFromBuffer(data, registry);
  factory RaisePaymentIssueResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RaisePaymentIssueResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RaisePaymentIssueResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: RaisePaymentIssueResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RaisePaymentIssueResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RaisePaymentIssueResponse copyWith(
          void Function(RaisePaymentIssueResponse) updates) =>
      super.copyWith((message) => updates(message as RaisePaymentIssueResponse))
          as RaisePaymentIssueResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RaisePaymentIssueResponse() / RaisePaymentIssueResponse.new instead')
  static RaisePaymentIssueResponse create() => RaisePaymentIssueResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RaisePaymentIssueResponse._();
  @$core.override
  RaisePaymentIssueResponse createEmptyInstance() =>
      RaisePaymentIssueResponse._();
  @$core.pragma('dart2js:noInline')
  static RaisePaymentIssueResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RaisePaymentIssueResponse>(
          RaisePaymentIssueResponse.$_createMessage);
  static RaisePaymentIssueResponse? _defaultInstance;
}

class MarkRefundSentRequest extends $pb.GeneratedMessage {
  factory MarkRefundSentRequest({
    $core.String? paymentId,
    $core.String? note,
  }) {
    final result = MarkRefundSentRequest._();
    if (paymentId != null) result.paymentId = paymentId;
    if (note != null) result.note = note;
    return result;
  }

  MarkRefundSentRequest._();

  factory MarkRefundSentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkRefundSentRequest()..mergeFromBuffer(data, registry);
  factory MarkRefundSentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkRefundSentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkRefundSentRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: MarkRefundSentRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'paymentId')
    ..aOS(2, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkRefundSentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkRefundSentRequest copyWith(
          void Function(MarkRefundSentRequest) updates) =>
      super.copyWith((message) => updates(message as MarkRefundSentRequest))
          as MarkRefundSentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MarkRefundSentRequest() / MarkRefundSentRequest.new instead')
  static MarkRefundSentRequest create() => MarkRefundSentRequest._();
  static $pb.GeneratedMessage $_createMessage() => MarkRefundSentRequest._();
  @$core.override
  MarkRefundSentRequest createEmptyInstance() => MarkRefundSentRequest._();
  @$core.pragma('dart2js:noInline')
  static MarkRefundSentRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MarkRefundSentRequest>(
          MarkRefundSentRequest.$_createMessage);
  static MarkRefundSentRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get paymentId => $_getSZ(0);
  @$pb.TagNumber(1)
  set paymentId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPaymentId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPaymentId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get note => $_getSZ(1);
  @$pb.TagNumber(2)
  set note($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNote() => $_has(1);
  @$pb.TagNumber(2)
  void clearNote() => $_clearField(2);
}

class MarkRefundSentResponse extends $pb.GeneratedMessage {
  factory MarkRefundSentResponse() => MarkRefundSentResponse._();

  MarkRefundSentResponse._();

  factory MarkRefundSentResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkRefundSentResponse()..mergeFromBuffer(data, registry);
  factory MarkRefundSentResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkRefundSentResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkRefundSentResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: MarkRefundSentResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkRefundSentResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkRefundSentResponse copyWith(
          void Function(MarkRefundSentResponse) updates) =>
      super.copyWith((message) => updates(message as MarkRefundSentResponse))
          as MarkRefundSentResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MarkRefundSentResponse() / MarkRefundSentResponse.new instead')
  static MarkRefundSentResponse create() => MarkRefundSentResponse._();
  static $pb.GeneratedMessage $_createMessage() => MarkRefundSentResponse._();
  @$core.override
  MarkRefundSentResponse createEmptyInstance() => MarkRefundSentResponse._();
  @$core.pragma('dart2js:noInline')
  static MarkRefundSentResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MarkRefundSentResponse>(
          MarkRefundSentResponse.$_createMessage);
  static MarkRefundSentResponse? _defaultInstance;
}

class ConfirmRefundRequest extends $pb.GeneratedMessage {
  factory ConfirmRefundRequest({
    $core.String? paymentId,
    $core.bool? received,
  }) {
    final result = ConfirmRefundRequest._();
    if (paymentId != null) result.paymentId = paymentId;
    if (received != null) result.received = received;
    return result;
  }

  ConfirmRefundRequest._();

  factory ConfirmRefundRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmRefundRequest()..mergeFromBuffer(data, registry);
  factory ConfirmRefundRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmRefundRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmRefundRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ConfirmRefundRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'paymentId')
    ..aOB(2, _omitFieldNames ? '' : 'received')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmRefundRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmRefundRequest copyWith(void Function(ConfirmRefundRequest) updates) =>
      super.copyWith((message) => updates(message as ConfirmRefundRequest))
          as ConfirmRefundRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmRefundRequest() / ConfirmRefundRequest.new instead')
  static ConfirmRefundRequest create() => ConfirmRefundRequest._();
  static $pb.GeneratedMessage $_createMessage() => ConfirmRefundRequest._();
  @$core.override
  ConfirmRefundRequest createEmptyInstance() => ConfirmRefundRequest._();
  @$core.pragma('dart2js:noInline')
  static ConfirmRefundRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmRefundRequest>(
          ConfirmRefundRequest.$_createMessage);
  static ConfirmRefundRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get paymentId => $_getSZ(0);
  @$pb.TagNumber(1)
  set paymentId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPaymentId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPaymentId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get received => $_getBF(1);
  @$pb.TagNumber(2)
  set received($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReceived() => $_has(1);
  @$pb.TagNumber(2)
  void clearReceived() => $_clearField(2);
}

class ConfirmRefundResponse extends $pb.GeneratedMessage {
  factory ConfirmRefundResponse() => ConfirmRefundResponse._();

  ConfirmRefundResponse._();

  factory ConfirmRefundResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmRefundResponse()..mergeFromBuffer(data, registry);
  factory ConfirmRefundResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmRefundResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmRefundResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ConfirmRefundResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmRefundResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmRefundResponse copyWith(
          void Function(ConfirmRefundResponse) updates) =>
      super.copyWith((message) => updates(message as ConfirmRefundResponse))
          as ConfirmRefundResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmRefundResponse() / ConfirmRefundResponse.new instead')
  static ConfirmRefundResponse create() => ConfirmRefundResponse._();
  static $pb.GeneratedMessage $_createMessage() => ConfirmRefundResponse._();
  @$core.override
  ConfirmRefundResponse createEmptyInstance() => ConfirmRefundResponse._();
  @$core.pragma('dart2js:noInline')
  static ConfirmRefundResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmRefundResponse>(
          ConfirmRefundResponse.$_createMessage);
  static ConfirmRefundResponse? _defaultInstance;
}

class SocietyCardsRequest extends $pb.GeneratedMessage {
  factory SocietyCardsRequest({
    $core.Iterable<$core.String>? societyIds,
  }) {
    final result = SocietyCardsRequest._();
    if (societyIds != null) result.societyIds.addAll(societyIds);
    return result;
  }

  SocietyCardsRequest._();

  factory SocietyCardsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyCardsRequest()..mergeFromBuffer(data, registry);
  factory SocietyCardsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyCardsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyCardsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SocietyCardsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'societyIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyCardsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyCardsRequest copyWith(void Function(SocietyCardsRequest) updates) =>
      super.copyWith((message) => updates(message as SocietyCardsRequest))
          as SocietyCardsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SocietyCardsRequest() / SocietyCardsRequest.new instead')
  static SocietyCardsRequest create() => SocietyCardsRequest._();
  static $pb.GeneratedMessage $_createMessage() => SocietyCardsRequest._();
  @$core.override
  SocietyCardsRequest createEmptyInstance() => SocietyCardsRequest._();
  @$core.pragma('dart2js:noInline')
  static SocietyCardsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyCardsRequest>(
          SocietyCardsRequest.$_createMessage);
  static SocietyCardsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get societyIds => $_getList(0);
}

class SocietyCardsResponse_Card extends $pb.GeneratedMessage {
  factory SocietyCardsResponse_Card({
    $core.String? id,
    $core.String? name,
    $core.String? slug,
    $core.String? logoPath,
    $core.String? status,
    $core.String? universityId,
  }) {
    final result = SocietyCardsResponse_Card._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (slug != null) result.slug = slug;
    if (logoPath != null) result.logoPath = logoPath;
    if (status != null) result.status = status;
    if (universityId != null) result.universityId = universityId;
    return result;
  }

  SocietyCardsResponse_Card._();

  factory SocietyCardsResponse_Card.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyCardsResponse_Card()..mergeFromBuffer(data, registry);
  factory SocietyCardsResponse_Card.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyCardsResponse_Card()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyCardsResponse.Card',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SocietyCardsResponse_Card.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'slug')
    ..aOS(4, _omitFieldNames ? '' : 'logoPath')
    ..aOS(5, _omitFieldNames ? '' : 'status')
    ..aOS(6, _omitFieldNames ? '' : 'universityId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyCardsResponse_Card clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyCardsResponse_Card copyWith(
          void Function(SocietyCardsResponse_Card) updates) =>
      super.copyWith((message) => updates(message as SocietyCardsResponse_Card))
          as SocietyCardsResponse_Card;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SocietyCardsResponse_Card() / SocietyCardsResponse_Card.new instead')
  static SocietyCardsResponse_Card create() => SocietyCardsResponse_Card._();
  static $pb.GeneratedMessage $_createMessage() =>
      SocietyCardsResponse_Card._();
  @$core.override
  SocietyCardsResponse_Card createEmptyInstance() =>
      SocietyCardsResponse_Card._();
  @$core.pragma('dart2js:noInline')
  static SocietyCardsResponse_Card getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyCardsResponse_Card>(
          SocietyCardsResponse_Card.$_createMessage);
  static SocietyCardsResponse_Card? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get slug => $_getSZ(2);
  @$pb.TagNumber(3)
  set slug($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSlug() => $_has(2);
  @$pb.TagNumber(3)
  void clearSlug() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get logoPath => $_getSZ(3);
  @$pb.TagNumber(4)
  set logoPath($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLogoPath() => $_has(3);
  @$pb.TagNumber(4)
  void clearLogoPath() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get status => $_getSZ(4);
  @$pb.TagNumber(5)
  set status($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasStatus() => $_has(4);
  @$pb.TagNumber(5)
  void clearStatus() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get universityId => $_getSZ(5);
  @$pb.TagNumber(6)
  set universityId($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasUniversityId() => $_has(5);
  @$pb.TagNumber(6)
  void clearUniversityId() => $_clearField(6);
}

class SocietyCardsResponse extends $pb.GeneratedMessage {
  factory SocietyCardsResponse({
    $core.Iterable<SocietyCardsResponse_Card>? cards,
  }) {
    final result = SocietyCardsResponse._();
    if (cards != null) result.cards.addAll(cards);
    return result;
  }

  SocietyCardsResponse._();

  factory SocietyCardsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyCardsResponse()..mergeFromBuffer(data, registry);
  factory SocietyCardsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyCardsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyCardsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: SocietyCardsResponse.$_createMessage)
    ..pPM<SocietyCardsResponse_Card>(1, _omitFieldNames ? '' : 'cards',
        subBuilder: SocietyCardsResponse_Card.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyCardsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyCardsResponse copyWith(void Function(SocietyCardsResponse) updates) =>
      super.copyWith((message) => updates(message as SocietyCardsResponse))
          as SocietyCardsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SocietyCardsResponse() / SocietyCardsResponse.new instead')
  static SocietyCardsResponse create() => SocietyCardsResponse._();
  static $pb.GeneratedMessage $_createMessage() => SocietyCardsResponse._();
  @$core.override
  SocietyCardsResponse createEmptyInstance() => SocietyCardsResponse._();
  @$core.pragma('dart2js:noInline')
  static SocietyCardsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyCardsResponse>(
          SocietyCardsResponse.$_createMessage);
  static SocietyCardsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SocietyCardsResponse_Card> get cards => $_getList(0);
}

class CanListenEventRequest extends $pb.GeneratedMessage {
  factory CanListenEventRequest({
    $core.String? userId,
    $core.String? eventId,
  }) {
    final result = CanListenEventRequest._();
    if (userId != null) result.userId = userId;
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  CanListenEventRequest._();

  factory CanListenEventRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CanListenEventRequest()..mergeFromBuffer(data, registry);
  factory CanListenEventRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CanListenEventRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CanListenEventRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: CanListenEventRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CanListenEventRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CanListenEventRequest copyWith(
          void Function(CanListenEventRequest) updates) =>
      super.copyWith((message) => updates(message as CanListenEventRequest))
          as CanListenEventRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CanListenEventRequest() / CanListenEventRequest.new instead')
  static CanListenEventRequest create() => CanListenEventRequest._();
  static $pb.GeneratedMessage $_createMessage() => CanListenEventRequest._();
  @$core.override
  CanListenEventRequest createEmptyInstance() => CanListenEventRequest._();
  @$core.pragma('dart2js:noInline')
  static CanListenEventRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CanListenEventRequest>(
          CanListenEventRequest.$_createMessage);
  static CanListenEventRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get eventId => $_getSZ(1);
  @$pb.TagNumber(2)
  set eventId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEventId() => $_has(1);
  @$pb.TagNumber(2)
  void clearEventId() => $_clearField(2);
}

class CanListenEventResponse extends $pb.GeneratedMessage {
  factory CanListenEventResponse({
    $core.bool? allowed,
  }) {
    final result = CanListenEventResponse._();
    if (allowed != null) result.allowed = allowed;
    return result;
  }

  CanListenEventResponse._();

  factory CanListenEventResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CanListenEventResponse()..mergeFromBuffer(data, registry);
  factory CanListenEventResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CanListenEventResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CanListenEventResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: CanListenEventResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'allowed')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CanListenEventResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CanListenEventResponse copyWith(
          void Function(CanListenEventResponse) updates) =>
      super.copyWith((message) => updates(message as CanListenEventResponse))
          as CanListenEventResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CanListenEventResponse() / CanListenEventResponse.new instead')
  static CanListenEventResponse create() => CanListenEventResponse._();
  static $pb.GeneratedMessage $_createMessage() => CanListenEventResponse._();
  @$core.override
  CanListenEventResponse createEmptyInstance() => CanListenEventResponse._();
  @$core.pragma('dart2js:noInline')
  static CanListenEventResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CanListenEventResponse>(
          CanListenEventResponse.$_createMessage);
  static CanListenEventResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get allowed => $_getBF(0);
  @$pb.TagNumber(1)
  set allowed($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAllowed() => $_has(0);
  @$pb.TagNumber(1)
  void clearAllowed() => $_clearField(1);
}

class RecordFactsRequest extends $pb.GeneratedMessage {
  factory RecordFactsRequest({
    $core.Iterable<$core.String>? eventIds,
    $core.Iterable<$core.String>? termIds,
    $core.Iterable<$core.String>? attendeeIds,
    $core.Iterable<$core.String>? societyIds,
  }) {
    final result = RecordFactsRequest._();
    if (eventIds != null) result.eventIds.addAll(eventIds);
    if (termIds != null) result.termIds.addAll(termIds);
    if (attendeeIds != null) result.attendeeIds.addAll(attendeeIds);
    if (societyIds != null) result.societyIds.addAll(societyIds);
    return result;
  }

  RecordFactsRequest._();

  factory RecordFactsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordFactsRequest()..mergeFromBuffer(data, registry);
  factory RecordFactsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordFactsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordFactsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: RecordFactsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'eventIds')
    ..pPS(2, _omitFieldNames ? '' : 'termIds')
    ..pPS(3, _omitFieldNames ? '' : 'attendeeIds')
    ..pPS(4, _omitFieldNames ? '' : 'societyIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordFactsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordFactsRequest copyWith(void Function(RecordFactsRequest) updates) =>
      super.copyWith((message) => updates(message as RecordFactsRequest))
          as RecordFactsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RecordFactsRequest() / RecordFactsRequest.new instead')
  static RecordFactsRequest create() => RecordFactsRequest._();
  static $pb.GeneratedMessage $_createMessage() => RecordFactsRequest._();
  @$core.override
  RecordFactsRequest createEmptyInstance() => RecordFactsRequest._();
  @$core.pragma('dart2js:noInline')
  static RecordFactsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordFactsRequest>(
          RecordFactsRequest.$_createMessage);
  static RecordFactsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get eventIds => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get termIds => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get attendeeIds => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get societyIds => $_getList(3);
}

class RecordFactsResponse_Event extends $pb.GeneratedMessage {
  factory RecordFactsResponse_Event({
    $core.String? id,
    $core.String? title,
    $core.String? societyId,
  }) {
    final result = RecordFactsResponse_Event._();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (societyId != null) result.societyId = societyId;
    return result;
  }

  RecordFactsResponse_Event._();

  factory RecordFactsResponse_Event.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordFactsResponse_Event()..mergeFromBuffer(data, registry);
  factory RecordFactsResponse_Event.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordFactsResponse_Event()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordFactsResponse.Event',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: RecordFactsResponse_Event.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'societyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordFactsResponse_Event clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordFactsResponse_Event copyWith(
          void Function(RecordFactsResponse_Event) updates) =>
      super.copyWith((message) => updates(message as RecordFactsResponse_Event))
          as RecordFactsResponse_Event;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordFactsResponse_Event() / RecordFactsResponse_Event.new instead')
  static RecordFactsResponse_Event create() => RecordFactsResponse_Event._();
  static $pb.GeneratedMessage $_createMessage() =>
      RecordFactsResponse_Event._();
  @$core.override
  RecordFactsResponse_Event createEmptyInstance() =>
      RecordFactsResponse_Event._();
  @$core.pragma('dart2js:noInline')
  static RecordFactsResponse_Event getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordFactsResponse_Event>(
          RecordFactsResponse_Event.$_createMessage);
  static RecordFactsResponse_Event? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get societyId => $_getSZ(2);
  @$pb.TagNumber(3)
  set societyId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSocietyId() => $_has(2);
  @$pb.TagNumber(3)
  void clearSocietyId() => $_clearField(3);
}

class RecordFactsResponse_Term extends $pb.GeneratedMessage {
  factory RecordFactsResponse_Term({
    $core.String? id,
    $core.String? title,
    $core.String? societyId,
  }) {
    final result = RecordFactsResponse_Term._();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (societyId != null) result.societyId = societyId;
    return result;
  }

  RecordFactsResponse_Term._();

  factory RecordFactsResponse_Term.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordFactsResponse_Term()..mergeFromBuffer(data, registry);
  factory RecordFactsResponse_Term.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordFactsResponse_Term()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordFactsResponse.Term',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: RecordFactsResponse_Term.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'societyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordFactsResponse_Term clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordFactsResponse_Term copyWith(
          void Function(RecordFactsResponse_Term) updates) =>
      super.copyWith((message) => updates(message as RecordFactsResponse_Term))
          as RecordFactsResponse_Term;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordFactsResponse_Term() / RecordFactsResponse_Term.new instead')
  static RecordFactsResponse_Term create() => RecordFactsResponse_Term._();
  static $pb.GeneratedMessage $_createMessage() => RecordFactsResponse_Term._();
  @$core.override
  RecordFactsResponse_Term createEmptyInstance() =>
      RecordFactsResponse_Term._();
  @$core.pragma('dart2js:noInline')
  static RecordFactsResponse_Term getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordFactsResponse_Term>(
          RecordFactsResponse_Term.$_createMessage);
  static RecordFactsResponse_Term? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get societyId => $_getSZ(2);
  @$pb.TagNumber(3)
  set societyId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSocietyId() => $_has(2);
  @$pb.TagNumber(3)
  void clearSocietyId() => $_clearField(3);
}

class RecordFactsResponse_Label extends $pb.GeneratedMessage {
  factory RecordFactsResponse_Label({
    $core.String? eventId,
    $core.String? userId,
    $core.String? label,
  }) {
    final result = RecordFactsResponse_Label._();
    if (eventId != null) result.eventId = eventId;
    if (userId != null) result.userId = userId;
    if (label != null) result.label = label;
    return result;
  }

  RecordFactsResponse_Label._();

  factory RecordFactsResponse_Label.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordFactsResponse_Label()..mergeFromBuffer(data, registry);
  factory RecordFactsResponse_Label.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordFactsResponse_Label()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordFactsResponse.Label',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: RecordFactsResponse_Label.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'userId')
    ..aOS(3, _omitFieldNames ? '' : 'label')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordFactsResponse_Label clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordFactsResponse_Label copyWith(
          void Function(RecordFactsResponse_Label) updates) =>
      super.copyWith((message) => updates(message as RecordFactsResponse_Label))
          as RecordFactsResponse_Label;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordFactsResponse_Label() / RecordFactsResponse_Label.new instead')
  static RecordFactsResponse_Label create() => RecordFactsResponse_Label._();
  static $pb.GeneratedMessage $_createMessage() =>
      RecordFactsResponse_Label._();
  @$core.override
  RecordFactsResponse_Label createEmptyInstance() =>
      RecordFactsResponse_Label._();
  @$core.pragma('dart2js:noInline')
  static RecordFactsResponse_Label getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordFactsResponse_Label>(
          RecordFactsResponse_Label.$_createMessage);
  static RecordFactsResponse_Label? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get userId => $_getSZ(1);
  @$pb.TagNumber(2)
  set userId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUserId() => $_has(1);
  @$pb.TagNumber(2)
  void clearUserId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get label => $_getSZ(2);
  @$pb.TagNumber(3)
  set label($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLabel() => $_has(2);
  @$pb.TagNumber(3)
  void clearLabel() => $_clearField(3);
}

class RecordFactsResponse_WalkIn extends $pb.GeneratedMessage {
  factory RecordFactsResponse_WalkIn({
    $core.String? attendeeId,
    $core.String? email,
  }) {
    final result = RecordFactsResponse_WalkIn._();
    if (attendeeId != null) result.attendeeId = attendeeId;
    if (email != null) result.email = email;
    return result;
  }

  RecordFactsResponse_WalkIn._();

  factory RecordFactsResponse_WalkIn.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordFactsResponse_WalkIn()..mergeFromBuffer(data, registry);
  factory RecordFactsResponse_WalkIn.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordFactsResponse_WalkIn()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordFactsResponse.WalkIn',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: RecordFactsResponse_WalkIn.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'attendeeId')
    ..aOS(2, _omitFieldNames ? '' : 'email')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordFactsResponse_WalkIn clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordFactsResponse_WalkIn copyWith(
          void Function(RecordFactsResponse_WalkIn) updates) =>
      super.copyWith(
              (message) => updates(message as RecordFactsResponse_WalkIn))
          as RecordFactsResponse_WalkIn;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordFactsResponse_WalkIn() / RecordFactsResponse_WalkIn.new instead')
  static RecordFactsResponse_WalkIn create() => RecordFactsResponse_WalkIn._();
  static $pb.GeneratedMessage $_createMessage() =>
      RecordFactsResponse_WalkIn._();
  @$core.override
  RecordFactsResponse_WalkIn createEmptyInstance() =>
      RecordFactsResponse_WalkIn._();
  @$core.pragma('dart2js:noInline')
  static RecordFactsResponse_WalkIn getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordFactsResponse_WalkIn>(
          RecordFactsResponse_WalkIn.$_createMessage);
  static RecordFactsResponse_WalkIn? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get attendeeId => $_getSZ(0);
  @$pb.TagNumber(1)
  set attendeeId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAttendeeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAttendeeId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get email => $_getSZ(1);
  @$pb.TagNumber(2)
  set email($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmail() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmail() => $_clearField(2);
}

class RecordFactsResponse_Society extends $pb.GeneratedMessage {
  factory RecordFactsResponse_Society({
    $core.String? id,
    $core.String? name,
    $core.String? slug,
    $core.String? logoPath,
    $core.String? status,
  }) {
    final result = RecordFactsResponse_Society._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (slug != null) result.slug = slug;
    if (logoPath != null) result.logoPath = logoPath;
    if (status != null) result.status = status;
    return result;
  }

  RecordFactsResponse_Society._();

  factory RecordFactsResponse_Society.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordFactsResponse_Society()..mergeFromBuffer(data, registry);
  factory RecordFactsResponse_Society.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordFactsResponse_Society()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordFactsResponse.Society',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: RecordFactsResponse_Society.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'slug')
    ..aOS(4, _omitFieldNames ? '' : 'logoPath')
    ..aOS(5, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordFactsResponse_Society clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordFactsResponse_Society copyWith(
          void Function(RecordFactsResponse_Society) updates) =>
      super.copyWith(
              (message) => updates(message as RecordFactsResponse_Society))
          as RecordFactsResponse_Society;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordFactsResponse_Society() / RecordFactsResponse_Society.new instead')
  static RecordFactsResponse_Society create() =>
      RecordFactsResponse_Society._();
  static $pb.GeneratedMessage $_createMessage() =>
      RecordFactsResponse_Society._();
  @$core.override
  RecordFactsResponse_Society createEmptyInstance() =>
      RecordFactsResponse_Society._();
  @$core.pragma('dart2js:noInline')
  static RecordFactsResponse_Society getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordFactsResponse_Society>(
          RecordFactsResponse_Society.$_createMessage);
  static RecordFactsResponse_Society? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get slug => $_getSZ(2);
  @$pb.TagNumber(3)
  set slug($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSlug() => $_has(2);
  @$pb.TagNumber(3)
  void clearSlug() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get logoPath => $_getSZ(3);
  @$pb.TagNumber(4)
  set logoPath($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLogoPath() => $_has(3);
  @$pb.TagNumber(4)
  void clearLogoPath() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get status => $_getSZ(4);
  @$pb.TagNumber(5)
  set status($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasStatus() => $_has(4);
  @$pb.TagNumber(5)
  void clearStatus() => $_clearField(5);
}

class RecordFactsResponse extends $pb.GeneratedMessage {
  factory RecordFactsResponse({
    $core.Iterable<RecordFactsResponse_Event>? events,
    $core.Iterable<RecordFactsResponse_Term>? terms,
    $core.Iterable<RecordFactsResponse_Label>? labels,
    $core.Iterable<RecordFactsResponse_WalkIn>? walkIns,
    $core.Iterable<RecordFactsResponse_Society>? societies,
  }) {
    final result = RecordFactsResponse._();
    if (events != null) result.events.addAll(events);
    if (terms != null) result.terms.addAll(terms);
    if (labels != null) result.labels.addAll(labels);
    if (walkIns != null) result.walkIns.addAll(walkIns);
    if (societies != null) result.societies.addAll(societies);
    return result;
  }

  RecordFactsResponse._();

  factory RecordFactsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordFactsResponse()..mergeFromBuffer(data, registry);
  factory RecordFactsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordFactsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordFactsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: RecordFactsResponse.$_createMessage)
    ..pPM<RecordFactsResponse_Event>(1, _omitFieldNames ? '' : 'events',
        subBuilder: RecordFactsResponse_Event.$_createMessage)
    ..pPM<RecordFactsResponse_Term>(2, _omitFieldNames ? '' : 'terms',
        subBuilder: RecordFactsResponse_Term.$_createMessage)
    ..pPM<RecordFactsResponse_Label>(3, _omitFieldNames ? '' : 'labels',
        subBuilder: RecordFactsResponse_Label.$_createMessage)
    ..pPM<RecordFactsResponse_WalkIn>(4, _omitFieldNames ? '' : 'walkIns',
        subBuilder: RecordFactsResponse_WalkIn.$_createMessage)
    ..pPM<RecordFactsResponse_Society>(5, _omitFieldNames ? '' : 'societies',
        subBuilder: RecordFactsResponse_Society.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordFactsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordFactsResponse copyWith(void Function(RecordFactsResponse) updates) =>
      super.copyWith((message) => updates(message as RecordFactsResponse))
          as RecordFactsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use RecordFactsResponse() / RecordFactsResponse.new instead')
  static RecordFactsResponse create() => RecordFactsResponse._();
  static $pb.GeneratedMessage $_createMessage() => RecordFactsResponse._();
  @$core.override
  RecordFactsResponse createEmptyInstance() => RecordFactsResponse._();
  @$core.pragma('dart2js:noInline')
  static RecordFactsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordFactsResponse>(
          RecordFactsResponse.$_createMessage);
  static RecordFactsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<RecordFactsResponse_Event> get events => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<RecordFactsResponse_Term> get terms => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<RecordFactsResponse_Label> get labels => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<RecordFactsResponse_WalkIn> get walkIns => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<RecordFactsResponse_Society> get societies => $_getList(4);
}

class GuestContactsRequest extends $pb.GeneratedMessage {
  factory GuestContactsRequest({
    $core.Iterable<$core.String>? registrationIds,
  }) {
    final result = GuestContactsRequest._();
    if (registrationIds != null) result.registrationIds.addAll(registrationIds);
    return result;
  }

  GuestContactsRequest._();

  factory GuestContactsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GuestContactsRequest()..mergeFromBuffer(data, registry);
  factory GuestContactsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GuestContactsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GuestContactsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: GuestContactsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'registrationIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GuestContactsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GuestContactsRequest copyWith(void Function(GuestContactsRequest) updates) =>
      super.copyWith((message) => updates(message as GuestContactsRequest))
          as GuestContactsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GuestContactsRequest() / GuestContactsRequest.new instead')
  static GuestContactsRequest create() => GuestContactsRequest._();
  static $pb.GeneratedMessage $_createMessage() => GuestContactsRequest._();
  @$core.override
  GuestContactsRequest createEmptyInstance() => GuestContactsRequest._();
  @$core.pragma('dart2js:noInline')
  static GuestContactsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GuestContactsRequest>(
          GuestContactsRequest.$_createMessage);
  static GuestContactsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get registrationIds => $_getList(0);
}

class GuestContactsResponse_Guest extends $pb.GeneratedMessage {
  factory GuestContactsResponse_Guest({
    $core.String? registrationId,
    $core.String? eventId,
    $core.String? email,
    $core.String? name,
    $core.String? eventTitle,
    $core.String? startsAt,
    $core.String? endsAt,
    $core.String? location,
    $core.String? link,
    $core.String? host,
    $core.String? status,
    $core.int? waitlistPosition,
    $core.String? token,
    $core.bool? emailsOff,
    $core.bool? eventCancelled,
  }) {
    final result = GuestContactsResponse_Guest._();
    if (registrationId != null) result.registrationId = registrationId;
    if (eventId != null) result.eventId = eventId;
    if (email != null) result.email = email;
    if (name != null) result.name = name;
    if (eventTitle != null) result.eventTitle = eventTitle;
    if (startsAt != null) result.startsAt = startsAt;
    if (endsAt != null) result.endsAt = endsAt;
    if (location != null) result.location = location;
    if (link != null) result.link = link;
    if (host != null) result.host = host;
    if (status != null) result.status = status;
    if (waitlistPosition != null) result.waitlistPosition = waitlistPosition;
    if (token != null) result.token = token;
    if (emailsOff != null) result.emailsOff = emailsOff;
    if (eventCancelled != null) result.eventCancelled = eventCancelled;
    return result;
  }

  GuestContactsResponse_Guest._();

  factory GuestContactsResponse_Guest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GuestContactsResponse_Guest()..mergeFromBuffer(data, registry);
  factory GuestContactsResponse_Guest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GuestContactsResponse_Guest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GuestContactsResponse.Guest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: GuestContactsResponse_Guest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'registrationId')
    ..aOS(2, _omitFieldNames ? '' : 'eventId')
    ..aOS(3, _omitFieldNames ? '' : 'email')
    ..aOS(4, _omitFieldNames ? '' : 'name')
    ..aOS(5, _omitFieldNames ? '' : 'eventTitle')
    ..aOS(6, _omitFieldNames ? '' : 'startsAt')
    ..aOS(7, _omitFieldNames ? '' : 'endsAt')
    ..aOS(8, _omitFieldNames ? '' : 'location')
    ..aOS(9, _omitFieldNames ? '' : 'link')
    ..aOS(10, _omitFieldNames ? '' : 'host')
    ..aOS(11, _omitFieldNames ? '' : 'status')
    ..aI(12, _omitFieldNames ? '' : 'waitlistPosition')
    ..aOS(13, _omitFieldNames ? '' : 'token')
    ..aOB(14, _omitFieldNames ? '' : 'emailsOff')
    ..aOB(15, _omitFieldNames ? '' : 'eventCancelled')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GuestContactsResponse_Guest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GuestContactsResponse_Guest copyWith(
          void Function(GuestContactsResponse_Guest) updates) =>
      super.copyWith(
              (message) => updates(message as GuestContactsResponse_Guest))
          as GuestContactsResponse_Guest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GuestContactsResponse_Guest() / GuestContactsResponse_Guest.new instead')
  static GuestContactsResponse_Guest create() =>
      GuestContactsResponse_Guest._();
  static $pb.GeneratedMessage $_createMessage() =>
      GuestContactsResponse_Guest._();
  @$core.override
  GuestContactsResponse_Guest createEmptyInstance() =>
      GuestContactsResponse_Guest._();
  @$core.pragma('dart2js:noInline')
  static GuestContactsResponse_Guest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GuestContactsResponse_Guest>(
          GuestContactsResponse_Guest.$_createMessage);
  static GuestContactsResponse_Guest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get registrationId => $_getSZ(0);
  @$pb.TagNumber(1)
  set registrationId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRegistrationId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRegistrationId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get eventId => $_getSZ(1);
  @$pb.TagNumber(2)
  set eventId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEventId() => $_has(1);
  @$pb.TagNumber(2)
  void clearEventId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get email => $_getSZ(2);
  @$pb.TagNumber(3)
  set email($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEmail() => $_has(2);
  @$pb.TagNumber(3)
  void clearEmail() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get name => $_getSZ(3);
  @$pb.TagNumber(4)
  set name($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasName() => $_has(3);
  @$pb.TagNumber(4)
  void clearName() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get eventTitle => $_getSZ(4);
  @$pb.TagNumber(5)
  set eventTitle($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasEventTitle() => $_has(4);
  @$pb.TagNumber(5)
  void clearEventTitle() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get startsAt => $_getSZ(5);
  @$pb.TagNumber(6)
  set startsAt($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasStartsAt() => $_has(5);
  @$pb.TagNumber(6)
  void clearStartsAt() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get endsAt => $_getSZ(6);
  @$pb.TagNumber(7)
  set endsAt($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasEndsAt() => $_has(6);
  @$pb.TagNumber(7)
  void clearEndsAt() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get location => $_getSZ(7);
  @$pb.TagNumber(8)
  set location($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasLocation() => $_has(7);
  @$pb.TagNumber(8)
  void clearLocation() => $_clearField(8);

  /// The online link, only once confirmed.
  @$pb.TagNumber(9)
  $core.String get link => $_getSZ(8);
  @$pb.TagNumber(9)
  set link($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasLink() => $_has(8);
  @$pb.TagNumber(9)
  void clearLink() => $_clearField(9);

  /// The host's name: the society, the student or the organisation.
  @$pb.TagNumber(10)
  $core.String get host => $_getSZ(9);
  @$pb.TagNumber(10)
  set host($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasHost() => $_has(9);
  @$pb.TagNumber(10)
  void clearHost() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get status => $_getSZ(10);
  @$pb.TagNumber(11)
  set status($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasStatus() => $_has(10);
  @$pb.TagNumber(11)
  void clearStatus() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get waitlistPosition => $_getIZ(11);
  @$pb.TagNumber(12)
  set waitlistPosition($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasWaitlistPosition() => $_has(11);
  @$pb.TagNumber(12)
  void clearWaitlistPosition() => $_clearField(12);

  /// The ticket page's token.
  @$pb.TagNumber(13)
  $core.String get token => $_getSZ(12);
  @$pb.TagNumber(13)
  set token($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasToken() => $_has(12);
  @$pb.TagNumber(13)
  void clearToken() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.bool get emailsOff => $_getBF(13);
  @$pb.TagNumber(14)
  set emailsOff($core.bool value) => $_setBool(13, value);
  @$pb.TagNumber(14)
  $core.bool hasEmailsOff() => $_has(13);
  @$pb.TagNumber(14)
  void clearEmailsOff() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.bool get eventCancelled => $_getBF(14);
  @$pb.TagNumber(15)
  set eventCancelled($core.bool value) => $_setBool(14, value);
  @$pb.TagNumber(15)
  $core.bool hasEventCancelled() => $_has(14);
  @$pb.TagNumber(15)
  void clearEventCancelled() => $_clearField(15);
}

class GuestContactsResponse extends $pb.GeneratedMessage {
  factory GuestContactsResponse({
    $core.Iterable<GuestContactsResponse_Guest>? guests,
  }) {
    final result = GuestContactsResponse._();
    if (guests != null) result.guests.addAll(guests);
    return result;
  }

  GuestContactsResponse._();

  factory GuestContactsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GuestContactsResponse()..mergeFromBuffer(data, registry);
  factory GuestContactsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GuestContactsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GuestContactsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: GuestContactsResponse.$_createMessage)
    ..pPM<GuestContactsResponse_Guest>(1, _omitFieldNames ? '' : 'guests',
        subBuilder: GuestContactsResponse_Guest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GuestContactsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GuestContactsResponse copyWith(
          void Function(GuestContactsResponse) updates) =>
      super.copyWith((message) => updates(message as GuestContactsResponse))
          as GuestContactsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GuestContactsResponse() / GuestContactsResponse.new instead')
  static GuestContactsResponse create() => GuestContactsResponse._();
  static $pb.GeneratedMessage $_createMessage() => GuestContactsResponse._();
  @$core.override
  GuestContactsResponse createEmptyInstance() => GuestContactsResponse._();
  @$core.pragma('dart2js:noInline')
  static GuestContactsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GuestContactsResponse>(
          GuestContactsResponse.$_createMessage);
  static GuestContactsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<GuestContactsResponse_Guest> get guests => $_getList(0);
}

class NoticeFactsRequest extends $pb.GeneratedMessage {
  factory NoticeFactsRequest({
    $core.Iterable<$core.String>? societyIds,
    $core.Iterable<$core.String>? eventIds,
    $core.Iterable<$core.String>? roundIds,
    $core.Iterable<$core.String>? applicationIds,
    $core.Iterable<$core.String>? paymentIds,
    $core.Iterable<$core.String>? messageIds,
    $core.Iterable<$core.String>? inviteIds,
    $core.Iterable<$core.String>? registrationIds,
    $core.Iterable<$core.String>? officerSocietyIds,
    $core.Iterable<$core.String>? audienceSocietyIds,
    $core.Iterable<$core.String>? registrantEventIds,
    $core.Iterable<$core.String>? termIds,
  }) {
    final result = NoticeFactsRequest._();
    if (societyIds != null) result.societyIds.addAll(societyIds);
    if (eventIds != null) result.eventIds.addAll(eventIds);
    if (roundIds != null) result.roundIds.addAll(roundIds);
    if (applicationIds != null) result.applicationIds.addAll(applicationIds);
    if (paymentIds != null) result.paymentIds.addAll(paymentIds);
    if (messageIds != null) result.messageIds.addAll(messageIds);
    if (inviteIds != null) result.inviteIds.addAll(inviteIds);
    if (registrationIds != null) result.registrationIds.addAll(registrationIds);
    if (officerSocietyIds != null)
      result.officerSocietyIds.addAll(officerSocietyIds);
    if (audienceSocietyIds != null)
      result.audienceSocietyIds.addAll(audienceSocietyIds);
    if (registrantEventIds != null)
      result.registrantEventIds.addAll(registrantEventIds);
    if (termIds != null) result.termIds.addAll(termIds);
    return result;
  }

  NoticeFactsRequest._();

  factory NoticeFactsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsRequest()..mergeFromBuffer(data, registry);
  factory NoticeFactsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: NoticeFactsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'societyIds')
    ..pPS(2, _omitFieldNames ? '' : 'eventIds')
    ..pPS(3, _omitFieldNames ? '' : 'roundIds')
    ..pPS(4, _omitFieldNames ? '' : 'applicationIds')
    ..pPS(5, _omitFieldNames ? '' : 'paymentIds')
    ..pPS(6, _omitFieldNames ? '' : 'messageIds')
    ..pPS(7, _omitFieldNames ? '' : 'inviteIds')
    ..pPS(8, _omitFieldNames ? '' : 'registrationIds')
    ..pPS(9, _omitFieldNames ? '' : 'officerSocietyIds')
    ..pPS(10, _omitFieldNames ? '' : 'audienceSocietyIds')
    ..pPS(11, _omitFieldNames ? '' : 'registrantEventIds')
    ..pPS(12, _omitFieldNames ? '' : 'termIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsRequest copyWith(void Function(NoticeFactsRequest) updates) =>
      super.copyWith((message) => updates(message as NoticeFactsRequest))
          as NoticeFactsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use NoticeFactsRequest() / NoticeFactsRequest.new instead')
  static NoticeFactsRequest create() => NoticeFactsRequest._();
  static $pb.GeneratedMessage $_createMessage() => NoticeFactsRequest._();
  @$core.override
  NoticeFactsRequest createEmptyInstance() => NoticeFactsRequest._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsRequest>(
          NoticeFactsRequest.$_createMessage);
  static NoticeFactsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get societyIds => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get eventIds => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get roundIds => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get applicationIds => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get paymentIds => $_getList(4);

  @$pb.TagNumber(6)
  $pb.PbList<$core.String> get messageIds => $_getList(5);

  @$pb.TagNumber(7)
  $pb.PbList<$core.String> get inviteIds => $_getList(6);

  @$pb.TagNumber(8)
  $pb.PbList<$core.String> get registrationIds => $_getList(7);

  /// Societies whose officers (president and officers) to list.
  @$pb.TagNumber(9)
  $pb.PbList<$core.String> get officerSocietyIds => $_getList(8);

  /// Societies whose followers and members to list (society posts, events and inductions published).
  @$pb.TagNumber(10)
  $pb.PbList<$core.String> get audienceSocietyIds => $_getList(9);

  /// Events whose active registrants (confirmed, held, pending, waitlisted) to list.
  @$pb.TagNumber(11)
  $pb.PbList<$core.String> get registrantEventIds => $_getList(10);

  /// Officers' terms (their titles).
  @$pb.TagNumber(12)
  $pb.PbList<$core.String> get termIds => $_getList(11);
}

class NoticeFactsResponse_Society extends $pb.GeneratedMessage {
  factory NoticeFactsResponse_Society({
    $core.String? id,
    $core.String? name,
    $core.String? slug,
    $core.String? statusReason,
  }) {
    final result = NoticeFactsResponse_Society._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (slug != null) result.slug = slug;
    if (statusReason != null) result.statusReason = statusReason;
    return result;
  }

  NoticeFactsResponse_Society._();

  factory NoticeFactsResponse_Society.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Society()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse_Society.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Society()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse.Society',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: NoticeFactsResponse_Society.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'slug')
    ..aOS(4, _omitFieldNames ? '' : 'statusReason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Society clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Society copyWith(
          void Function(NoticeFactsResponse_Society) updates) =>
      super.copyWith(
              (message) => updates(message as NoticeFactsResponse_Society))
          as NoticeFactsResponse_Society;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NoticeFactsResponse_Society() / NoticeFactsResponse_Society.new instead')
  static NoticeFactsResponse_Society create() =>
      NoticeFactsResponse_Society._();
  static $pb.GeneratedMessage $_createMessage() =>
      NoticeFactsResponse_Society._();
  @$core.override
  NoticeFactsResponse_Society createEmptyInstance() =>
      NoticeFactsResponse_Society._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse_Society getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse_Society>(
          NoticeFactsResponse_Society.$_createMessage);
  static NoticeFactsResponse_Society? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get slug => $_getSZ(2);
  @$pb.TagNumber(3)
  set slug($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSlug() => $_has(2);
  @$pb.TagNumber(3)
  void clearSlug() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get statusReason => $_getSZ(3);
  @$pb.TagNumber(4)
  set statusReason($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasStatusReason() => $_has(3);
  @$pb.TagNumber(4)
  void clearStatusReason() => $_clearField(4);
}

class NoticeFactsResponse_Event extends $pb.GeneratedMessage {
  factory NoticeFactsResponse_Event({
    $core.String? id,
    $core.String? title,
    $core.String? startsAt,
    $core.String? cancelReason,
    $core.String? societyId,
  }) {
    final result = NoticeFactsResponse_Event._();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (startsAt != null) result.startsAt = startsAt;
    if (cancelReason != null) result.cancelReason = cancelReason;
    if (societyId != null) result.societyId = societyId;
    return result;
  }

  NoticeFactsResponse_Event._();

  factory NoticeFactsResponse_Event.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Event()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse_Event.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Event()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse.Event',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: NoticeFactsResponse_Event.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'startsAt')
    ..aOS(4, _omitFieldNames ? '' : 'cancelReason')
    ..aOS(5, _omitFieldNames ? '' : 'societyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Event clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Event copyWith(
          void Function(NoticeFactsResponse_Event) updates) =>
      super.copyWith((message) => updates(message as NoticeFactsResponse_Event))
          as NoticeFactsResponse_Event;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NoticeFactsResponse_Event() / NoticeFactsResponse_Event.new instead')
  static NoticeFactsResponse_Event create() => NoticeFactsResponse_Event._();
  static $pb.GeneratedMessage $_createMessage() =>
      NoticeFactsResponse_Event._();
  @$core.override
  NoticeFactsResponse_Event createEmptyInstance() =>
      NoticeFactsResponse_Event._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse_Event getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse_Event>(
          NoticeFactsResponse_Event.$_createMessage);
  static NoticeFactsResponse_Event? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get startsAt => $_getSZ(2);
  @$pb.TagNumber(3)
  set startsAt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStartsAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearStartsAt() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get cancelReason => $_getSZ(3);
  @$pb.TagNumber(4)
  set cancelReason($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCancelReason() => $_has(3);
  @$pb.TagNumber(4)
  void clearCancelReason() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get societyId => $_getSZ(4);
  @$pb.TagNumber(5)
  set societyId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSocietyId() => $_has(4);
  @$pb.TagNumber(5)
  void clearSocietyId() => $_clearField(5);
}

class NoticeFactsResponse_Round extends $pb.GeneratedMessage {
  factory NoticeFactsResponse_Round({
    $core.String? id,
    $core.String? title,
    $core.String? deadline,
  }) {
    final result = NoticeFactsResponse_Round._();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (deadline != null) result.deadline = deadline;
    return result;
  }

  NoticeFactsResponse_Round._();

  factory NoticeFactsResponse_Round.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Round()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse_Round.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Round()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse.Round',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: NoticeFactsResponse_Round.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'deadline')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Round clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Round copyWith(
          void Function(NoticeFactsResponse_Round) updates) =>
      super.copyWith((message) => updates(message as NoticeFactsResponse_Round))
          as NoticeFactsResponse_Round;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NoticeFactsResponse_Round() / NoticeFactsResponse_Round.new instead')
  static NoticeFactsResponse_Round create() => NoticeFactsResponse_Round._();
  static $pb.GeneratedMessage $_createMessage() =>
      NoticeFactsResponse_Round._();
  @$core.override
  NoticeFactsResponse_Round createEmptyInstance() =>
      NoticeFactsResponse_Round._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse_Round getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse_Round>(
          NoticeFactsResponse_Round.$_createMessage);
  static NoticeFactsResponse_Round? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get deadline => $_getSZ(2);
  @$pb.TagNumber(3)
  set deadline($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDeadline() => $_has(2);
  @$pb.TagNumber(3)
  void clearDeadline() => $_clearField(3);
}

class NoticeFactsResponse_Application extends $pb.GeneratedMessage {
  factory NoticeFactsResponse_Application({
    $core.String? id,
    $core.String? team,
    $core.String? note,
  }) {
    final result = NoticeFactsResponse_Application._();
    if (id != null) result.id = id;
    if (team != null) result.team = team;
    if (note != null) result.note = note;
    return result;
  }

  NoticeFactsResponse_Application._();

  factory NoticeFactsResponse_Application.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Application()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse_Application.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Application()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse.Application',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: NoticeFactsResponse_Application.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'team')
    ..aOS(3, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Application clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Application copyWith(
          void Function(NoticeFactsResponse_Application) updates) =>
      super.copyWith(
              (message) => updates(message as NoticeFactsResponse_Application))
          as NoticeFactsResponse_Application;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NoticeFactsResponse_Application() / NoticeFactsResponse_Application.new instead')
  static NoticeFactsResponse_Application create() =>
      NoticeFactsResponse_Application._();
  static $pb.GeneratedMessage $_createMessage() =>
      NoticeFactsResponse_Application._();
  @$core.override
  NoticeFactsResponse_Application createEmptyInstance() =>
      NoticeFactsResponse_Application._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse_Application getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse_Application>(
          NoticeFactsResponse_Application.$_createMessage);
  static NoticeFactsResponse_Application? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get team => $_getSZ(1);
  @$pb.TagNumber(2)
  set team($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTeam() => $_has(1);
  @$pb.TagNumber(2)
  void clearTeam() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get note => $_getSZ(2);
  @$pb.TagNumber(3)
  set note($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNote() => $_has(2);
  @$pb.TagNumber(3)
  void clearNote() => $_clearField(3);
}

class NoticeFactsResponse_Payment extends $pb.GeneratedMessage {
  factory NoticeFactsResponse_Payment({
    $core.String? id,
    $core.String? referenceCode,
    $core.String? rejectReason,
  }) {
    final result = NoticeFactsResponse_Payment._();
    if (id != null) result.id = id;
    if (referenceCode != null) result.referenceCode = referenceCode;
    if (rejectReason != null) result.rejectReason = rejectReason;
    return result;
  }

  NoticeFactsResponse_Payment._();

  factory NoticeFactsResponse_Payment.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Payment()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse_Payment.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Payment()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse.Payment',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: NoticeFactsResponse_Payment.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'referenceCode')
    ..aOS(3, _omitFieldNames ? '' : 'rejectReason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Payment clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Payment copyWith(
          void Function(NoticeFactsResponse_Payment) updates) =>
      super.copyWith(
              (message) => updates(message as NoticeFactsResponse_Payment))
          as NoticeFactsResponse_Payment;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NoticeFactsResponse_Payment() / NoticeFactsResponse_Payment.new instead')
  static NoticeFactsResponse_Payment create() =>
      NoticeFactsResponse_Payment._();
  static $pb.GeneratedMessage $_createMessage() =>
      NoticeFactsResponse_Payment._();
  @$core.override
  NoticeFactsResponse_Payment createEmptyInstance() =>
      NoticeFactsResponse_Payment._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse_Payment getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse_Payment>(
          NoticeFactsResponse_Payment.$_createMessage);
  static NoticeFactsResponse_Payment? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get referenceCode => $_getSZ(1);
  @$pb.TagNumber(2)
  set referenceCode($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReferenceCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearReferenceCode() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get rejectReason => $_getSZ(2);
  @$pb.TagNumber(3)
  set rejectReason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRejectReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearRejectReason() => $_clearField(3);
}

class NoticeFactsResponse_Text extends $pb.GeneratedMessage {
  factory NoticeFactsResponse_Text({
    $core.String? id,
    $core.String? text,
  }) {
    final result = NoticeFactsResponse_Text._();
    if (id != null) result.id = id;
    if (text != null) result.text = text;
    return result;
  }

  NoticeFactsResponse_Text._();

  factory NoticeFactsResponse_Text.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Text()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse_Text.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Text()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse.Text',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: NoticeFactsResponse_Text.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'text')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Text clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Text copyWith(
          void Function(NoticeFactsResponse_Text) updates) =>
      super.copyWith((message) => updates(message as NoticeFactsResponse_Text))
          as NoticeFactsResponse_Text;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NoticeFactsResponse_Text() / NoticeFactsResponse_Text.new instead')
  static NoticeFactsResponse_Text create() => NoticeFactsResponse_Text._();
  static $pb.GeneratedMessage $_createMessage() => NoticeFactsResponse_Text._();
  @$core.override
  NoticeFactsResponse_Text createEmptyInstance() =>
      NoticeFactsResponse_Text._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse_Text getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse_Text>(
          NoticeFactsResponse_Text.$_createMessage);
  static NoticeFactsResponse_Text? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get text => $_getSZ(1);
  @$pb.TagNumber(2)
  set text($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasText() => $_has(1);
  @$pb.TagNumber(2)
  void clearText() => $_clearField(2);
}

class NoticeFactsResponse_Registration extends $pb.GeneratedMessage {
  factory NoticeFactsResponse_Registration({
    $core.String? id,
    $core.bool? paid,
    $core.int? waitlistPosition,
  }) {
    final result = NoticeFactsResponse_Registration._();
    if (id != null) result.id = id;
    if (paid != null) result.paid = paid;
    if (waitlistPosition != null) result.waitlistPosition = waitlistPosition;
    return result;
  }

  NoticeFactsResponse_Registration._();

  factory NoticeFactsResponse_Registration.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Registration()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse_Registration.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Registration()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse.Registration',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: NoticeFactsResponse_Registration.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOB(2, _omitFieldNames ? '' : 'paid')
    ..aI(3, _omitFieldNames ? '' : 'waitlistPosition')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Registration clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Registration copyWith(
          void Function(NoticeFactsResponse_Registration) updates) =>
      super.copyWith(
              (message) => updates(message as NoticeFactsResponse_Registration))
          as NoticeFactsResponse_Registration;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NoticeFactsResponse_Registration() / NoticeFactsResponse_Registration.new instead')
  static NoticeFactsResponse_Registration create() =>
      NoticeFactsResponse_Registration._();
  static $pb.GeneratedMessage $_createMessage() =>
      NoticeFactsResponse_Registration._();
  @$core.override
  NoticeFactsResponse_Registration createEmptyInstance() =>
      NoticeFactsResponse_Registration._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse_Registration getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse_Registration>(
          NoticeFactsResponse_Registration.$_createMessage);
  static NoticeFactsResponse_Registration? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get paid => $_getBF(1);
  @$pb.TagNumber(2)
  set paid($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPaid() => $_has(1);
  @$pb.TagNumber(2)
  void clearPaid() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get waitlistPosition => $_getIZ(2);
  @$pb.TagNumber(3)
  set waitlistPosition($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasWaitlistPosition() => $_has(2);
  @$pb.TagNumber(3)
  void clearWaitlistPosition() => $_clearField(3);
}

class NoticeFactsResponse_People extends $pb.GeneratedMessage {
  factory NoticeFactsResponse_People({
    $core.String? societyId,
    $core.Iterable<$core.String>? userIds,
  }) {
    final result = NoticeFactsResponse_People._();
    if (societyId != null) result.societyId = societyId;
    if (userIds != null) result.userIds.addAll(userIds);
    return result;
  }

  NoticeFactsResponse_People._();

  factory NoticeFactsResponse_People.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_People()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse_People.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_People()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse.People',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: NoticeFactsResponse_People.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..pPS(2, _omitFieldNames ? '' : 'userIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_People clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_People copyWith(
          void Function(NoticeFactsResponse_People) updates) =>
      super.copyWith(
              (message) => updates(message as NoticeFactsResponse_People))
          as NoticeFactsResponse_People;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NoticeFactsResponse_People() / NoticeFactsResponse_People.new instead')
  static NoticeFactsResponse_People create() => NoticeFactsResponse_People._();
  static $pb.GeneratedMessage $_createMessage() =>
      NoticeFactsResponse_People._();
  @$core.override
  NoticeFactsResponse_People createEmptyInstance() =>
      NoticeFactsResponse_People._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse_People getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse_People>(
          NoticeFactsResponse_People.$_createMessage);
  static NoticeFactsResponse_People? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get userIds => $_getList(1);
}

class NoticeFactsResponse_Registrants extends $pb.GeneratedMessage {
  factory NoticeFactsResponse_Registrants({
    $core.String? eventId,
    $core.Iterable<$core.String>? userIds,
    $core.Iterable<$core.String>? paidUserIds,
    $core.Iterable<$core.String>? guestRegistrationIds,
  }) {
    final result = NoticeFactsResponse_Registrants._();
    if (eventId != null) result.eventId = eventId;
    if (userIds != null) result.userIds.addAll(userIds);
    if (paidUserIds != null) result.paidUserIds.addAll(paidUserIds);
    if (guestRegistrationIds != null)
      result.guestRegistrationIds.addAll(guestRegistrationIds);
    return result;
  }

  NoticeFactsResponse_Registrants._();

  factory NoticeFactsResponse_Registrants.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Registrants()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse_Registrants.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Registrants()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse.Registrants',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: NoticeFactsResponse_Registrants.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..pPS(2, _omitFieldNames ? '' : 'userIds')
    ..pPS(3, _omitFieldNames ? '' : 'paidUserIds')
    ..pPS(4, _omitFieldNames ? '' : 'guestRegistrationIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Registrants clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Registrants copyWith(
          void Function(NoticeFactsResponse_Registrants) updates) =>
      super.copyWith(
              (message) => updates(message as NoticeFactsResponse_Registrants))
          as NoticeFactsResponse_Registrants;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NoticeFactsResponse_Registrants() / NoticeFactsResponse_Registrants.new instead')
  static NoticeFactsResponse_Registrants create() =>
      NoticeFactsResponse_Registrants._();
  static $pb.GeneratedMessage $_createMessage() =>
      NoticeFactsResponse_Registrants._();
  @$core.override
  NoticeFactsResponse_Registrants createEmptyInstance() =>
      NoticeFactsResponse_Registrants._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse_Registrants getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse_Registrants>(
          NoticeFactsResponse_Registrants.$_createMessage);
  static NoticeFactsResponse_Registrants? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get userIds => $_getList(1);

  /// Those holding a priced ticket.
  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get paidUserIds => $_getList(2);

  /// Guests' registrations (December 2026 rework, part 3.2): notify emails them through GuestContacts.
  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get guestRegistrationIds => $_getList(3);
}

class NoticeFactsResponse extends $pb.GeneratedMessage {
  factory NoticeFactsResponse({
    $core.Iterable<NoticeFactsResponse_Society>? societies,
    $core.Iterable<NoticeFactsResponse_Event>? events,
    $core.Iterable<NoticeFactsResponse_Round>? rounds,
    $core.Iterable<NoticeFactsResponse_Application>? applications,
    $core.Iterable<NoticeFactsResponse_Payment>? payments,
    $core.Iterable<NoticeFactsResponse_Text>? messages,
    $core.Iterable<NoticeFactsResponse_Text>? invites,
    $core.Iterable<NoticeFactsResponse_Registration>? registrations,
    $core.Iterable<NoticeFactsResponse_People>? officers,
    $core.Iterable<NoticeFactsResponse_People>? audiences,
    $core.Iterable<NoticeFactsResponse_Registrants>? registrants,
    $core.Iterable<NoticeFactsResponse_Text>? terms,
  }) {
    final result = NoticeFactsResponse._();
    if (societies != null) result.societies.addAll(societies);
    if (events != null) result.events.addAll(events);
    if (rounds != null) result.rounds.addAll(rounds);
    if (applications != null) result.applications.addAll(applications);
    if (payments != null) result.payments.addAll(payments);
    if (messages != null) result.messages.addAll(messages);
    if (invites != null) result.invites.addAll(invites);
    if (registrations != null) result.registrations.addAll(registrations);
    if (officers != null) result.officers.addAll(officers);
    if (audiences != null) result.audiences.addAll(audiences);
    if (registrants != null) result.registrants.addAll(registrants);
    if (terms != null) result.terms.addAll(terms);
    return result;
  }

  NoticeFactsResponse._();

  factory NoticeFactsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: NoticeFactsResponse.$_createMessage)
    ..pPM<NoticeFactsResponse_Society>(1, _omitFieldNames ? '' : 'societies',
        subBuilder: NoticeFactsResponse_Society.$_createMessage)
    ..pPM<NoticeFactsResponse_Event>(2, _omitFieldNames ? '' : 'events',
        subBuilder: NoticeFactsResponse_Event.$_createMessage)
    ..pPM<NoticeFactsResponse_Round>(3, _omitFieldNames ? '' : 'rounds',
        subBuilder: NoticeFactsResponse_Round.$_createMessage)
    ..pPM<NoticeFactsResponse_Application>(
        4, _omitFieldNames ? '' : 'applications',
        subBuilder: NoticeFactsResponse_Application.$_createMessage)
    ..pPM<NoticeFactsResponse_Payment>(5, _omitFieldNames ? '' : 'payments',
        subBuilder: NoticeFactsResponse_Payment.$_createMessage)
    ..pPM<NoticeFactsResponse_Text>(6, _omitFieldNames ? '' : 'messages',
        subBuilder: NoticeFactsResponse_Text.$_createMessage)
    ..pPM<NoticeFactsResponse_Text>(7, _omitFieldNames ? '' : 'invites',
        subBuilder: NoticeFactsResponse_Text.$_createMessage)
    ..pPM<NoticeFactsResponse_Registration>(
        8, _omitFieldNames ? '' : 'registrations',
        subBuilder: NoticeFactsResponse_Registration.$_createMessage)
    ..pPM<NoticeFactsResponse_People>(9, _omitFieldNames ? '' : 'officers',
        subBuilder: NoticeFactsResponse_People.$_createMessage)
    ..pPM<NoticeFactsResponse_People>(10, _omitFieldNames ? '' : 'audiences',
        subBuilder: NoticeFactsResponse_People.$_createMessage)
    ..pPM<NoticeFactsResponse_Registrants>(
        11, _omitFieldNames ? '' : 'registrants',
        subBuilder: NoticeFactsResponse_Registrants.$_createMessage)
    ..pPM<NoticeFactsResponse_Text>(12, _omitFieldNames ? '' : 'terms',
        subBuilder: NoticeFactsResponse_Text.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse copyWith(void Function(NoticeFactsResponse) updates) =>
      super.copyWith((message) => updates(message as NoticeFactsResponse))
          as NoticeFactsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use NoticeFactsResponse() / NoticeFactsResponse.new instead')
  static NoticeFactsResponse create() => NoticeFactsResponse._();
  static $pb.GeneratedMessage $_createMessage() => NoticeFactsResponse._();
  @$core.override
  NoticeFactsResponse createEmptyInstance() => NoticeFactsResponse._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse>(
          NoticeFactsResponse.$_createMessage);
  static NoticeFactsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<NoticeFactsResponse_Society> get societies => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<NoticeFactsResponse_Event> get events => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<NoticeFactsResponse_Round> get rounds => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<NoticeFactsResponse_Application> get applications => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<NoticeFactsResponse_Payment> get payments => $_getList(4);

  @$pb.TagNumber(6)
  $pb.PbList<NoticeFactsResponse_Text> get messages => $_getList(5);

  @$pb.TagNumber(7)
  $pb.PbList<NoticeFactsResponse_Text> get invites => $_getList(6);

  @$pb.TagNumber(8)
  $pb.PbList<NoticeFactsResponse_Registration> get registrations =>
      $_getList(7);

  @$pb.TagNumber(9)
  $pb.PbList<NoticeFactsResponse_People> get officers => $_getList(8);

  @$pb.TagNumber(10)
  $pb.PbList<NoticeFactsResponse_People> get audiences => $_getList(9);

  @$pb.TagNumber(11)
  $pb.PbList<NoticeFactsResponse_Registrants> get registrants => $_getList(10);

  @$pb.TagNumber(12)
  $pb.PbList<NoticeFactsResponse_Text> get terms => $_getList(11);
}

class ReportTargetsRequest_Target extends $pb.GeneratedMessage {
  factory ReportTargetsRequest_Target({
    $core.String? type,
    $core.String? id,
  }) {
    final result = ReportTargetsRequest_Target._();
    if (type != null) result.type = type;
    if (id != null) result.id = id;
    return result;
  }

  ReportTargetsRequest_Target._();

  factory ReportTargetsRequest_Target.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportTargetsRequest_Target()..mergeFromBuffer(data, registry);
  factory ReportTargetsRequest_Target.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportTargetsRequest_Target()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReportTargetsRequest.Target',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ReportTargetsRequest_Target.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'type')
    ..aOS(2, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportTargetsRequest_Target clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportTargetsRequest_Target copyWith(
          void Function(ReportTargetsRequest_Target) updates) =>
      super.copyWith(
              (message) => updates(message as ReportTargetsRequest_Target))
          as ReportTargetsRequest_Target;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReportTargetsRequest_Target() / ReportTargetsRequest_Target.new instead')
  static ReportTargetsRequest_Target create() =>
      ReportTargetsRequest_Target._();
  static $pb.GeneratedMessage $_createMessage() =>
      ReportTargetsRequest_Target._();
  @$core.override
  ReportTargetsRequest_Target createEmptyInstance() =>
      ReportTargetsRequest_Target._();
  @$core.pragma('dart2js:noInline')
  static ReportTargetsRequest_Target getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReportTargetsRequest_Target>(
          ReportTargetsRequest_Target.$_createMessage);
  static ReportTargetsRequest_Target? _defaultInstance;

  /// society | event | event_registration
  @$pb.TagNumber(1)
  $core.String get type => $_getSZ(0);
  @$pb.TagNumber(1)
  set type($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get id => $_getSZ(1);
  @$pb.TagNumber(2)
  set id($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasId() => $_has(1);
  @$pb.TagNumber(2)
  void clearId() => $_clearField(2);
}

class ReportTargetsRequest extends $pb.GeneratedMessage {
  factory ReportTargetsRequest({
    $core.String? viewerId,
    $core.Iterable<ReportTargetsRequest_Target>? targets,
  }) {
    final result = ReportTargetsRequest._();
    if (viewerId != null) result.viewerId = viewerId;
    if (targets != null) result.targets.addAll(targets);
    return result;
  }

  ReportTargetsRequest._();

  factory ReportTargetsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportTargetsRequest()..mergeFromBuffer(data, registry);
  factory ReportTargetsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportTargetsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReportTargetsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ReportTargetsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'viewerId')
    ..pPM<ReportTargetsRequest_Target>(2, _omitFieldNames ? '' : 'targets',
        subBuilder: ReportTargetsRequest_Target.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportTargetsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportTargetsRequest copyWith(void Function(ReportTargetsRequest) updates) =>
      super.copyWith((message) => updates(message as ReportTargetsRequest))
          as ReportTargetsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReportTargetsRequest() / ReportTargetsRequest.new instead')
  static ReportTargetsRequest create() => ReportTargetsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ReportTargetsRequest._();
  @$core.override
  ReportTargetsRequest createEmptyInstance() => ReportTargetsRequest._();
  @$core.pragma('dart2js:noInline')
  static ReportTargetsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReportTargetsRequest>(
          ReportTargetsRequest.$_createMessage);
  static ReportTargetsRequest? _defaultInstance;

  /// The reporter: whether each target is reportable is decided for this user.
  @$pb.TagNumber(1)
  $core.String get viewerId => $_getSZ(0);
  @$pb.TagNumber(1)
  set viewerId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasViewerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearViewerId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<ReportTargetsRequest_Target> get targets => $_getList(1);
}

class ReportTargetsResponse_Fact extends $pb.GeneratedMessage {
  factory ReportTargetsResponse_Fact({
    $core.String? type,
    $core.String? id,
    $core.bool? reportable,
    $core.String? ownerId,
    $core.String? snapshotJson,
    $core.String? authorId,
  }) {
    final result = ReportTargetsResponse_Fact._();
    if (type != null) result.type = type;
    if (id != null) result.id = id;
    if (reportable != null) result.reportable = reportable;
    if (ownerId != null) result.ownerId = ownerId;
    if (snapshotJson != null) result.snapshotJson = snapshotJson;
    if (authorId != null) result.authorId = authorId;
    return result;
  }

  ReportTargetsResponse_Fact._();

  factory ReportTargetsResponse_Fact.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportTargetsResponse_Fact()..mergeFromBuffer(data, registry);
  factory ReportTargetsResponse_Fact.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportTargetsResponse_Fact()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReportTargetsResponse.Fact',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ReportTargetsResponse_Fact.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'type')
    ..aOS(2, _omitFieldNames ? '' : 'id')
    ..aOB(3, _omitFieldNames ? '' : 'reportable')
    ..aOS(4, _omitFieldNames ? '' : 'ownerId')
    ..aOS(5, _omitFieldNames ? '' : 'snapshotJson')
    ..aOS(6, _omitFieldNames ? '' : 'authorId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportTargetsResponse_Fact clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportTargetsResponse_Fact copyWith(
          void Function(ReportTargetsResponse_Fact) updates) =>
      super.copyWith(
              (message) => updates(message as ReportTargetsResponse_Fact))
          as ReportTargetsResponse_Fact;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReportTargetsResponse_Fact() / ReportTargetsResponse_Fact.new instead')
  static ReportTargetsResponse_Fact create() => ReportTargetsResponse_Fact._();
  static $pb.GeneratedMessage $_createMessage() =>
      ReportTargetsResponse_Fact._();
  @$core.override
  ReportTargetsResponse_Fact createEmptyInstance() =>
      ReportTargetsResponse_Fact._();
  @$core.pragma('dart2js:noInline')
  static ReportTargetsResponse_Fact getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReportTargetsResponse_Fact>(
          ReportTargetsResponse_Fact.$_createMessage);
  static ReportTargetsResponse_Fact? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get type => $_getSZ(0);
  @$pb.TagNumber(1)
  set type($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get id => $_getSZ(1);
  @$pb.TagNumber(2)
  set id($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasId() => $_has(1);
  @$pb.TagNumber(2)
  void clearId() => $_clearField(2);

  /// The viewer may report it (it exists and they can see it).
  @$pb.TagNumber(3)
  $core.bool get reportable => $_getBF(2);
  @$pb.TagNumber(3)
  set reportable($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReportable() => $_has(2);
  @$pb.TagNumber(3)
  void clearReportable() => $_clearField(3);

  /// Whose it is (the case's owner); empty when nobody's.
  @$pb.TagNumber(4)
  $core.String get ownerId => $_getSZ(3);
  @$pb.TagNumber(4)
  set ownerId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasOwnerId() => $_has(3);
  @$pb.TagNumber(4)
  void clearOwnerId() => $_clearField(4);

  /// The snapshot as the stack's report_snapshot built it, without names (trust adds the author's from people):
  /// the user whose name goes in "author" (and "student" for a registration) is `author_id`.
  @$pb.TagNumber(5)
  $core.String get snapshotJson => $_getSZ(4);
  @$pb.TagNumber(5)
  set snapshotJson($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSnapshotJson() => $_has(4);
  @$pb.TagNumber(5)
  void clearSnapshotJson() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get authorId => $_getSZ(5);
  @$pb.TagNumber(6)
  set authorId($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAuthorId() => $_has(5);
  @$pb.TagNumber(6)
  void clearAuthorId() => $_clearField(6);
}

class ReportTargetsResponse extends $pb.GeneratedMessage {
  factory ReportTargetsResponse({
    $core.Iterable<ReportTargetsResponse_Fact>? facts,
  }) {
    final result = ReportTargetsResponse._();
    if (facts != null) result.facts.addAll(facts);
    return result;
  }

  ReportTargetsResponse._();

  factory ReportTargetsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportTargetsResponse()..mergeFromBuffer(data, registry);
  factory ReportTargetsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportTargetsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReportTargetsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: ReportTargetsResponse.$_createMessage)
    ..pPM<ReportTargetsResponse_Fact>(1, _omitFieldNames ? '' : 'facts',
        subBuilder: ReportTargetsResponse_Fact.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportTargetsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportTargetsResponse copyWith(
          void Function(ReportTargetsResponse) updates) =>
      super.copyWith((message) => updates(message as ReportTargetsResponse))
          as ReportTargetsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReportTargetsResponse() / ReportTargetsResponse.new instead')
  static ReportTargetsResponse create() => ReportTargetsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ReportTargetsResponse._();
  @$core.override
  ReportTargetsResponse createEmptyInstance() => ReportTargetsResponse._();
  @$core.pragma('dart2js:noInline')
  static ReportTargetsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReportTargetsResponse>(
          ReportTargetsResponse.$_createMessage);
  static ReportTargetsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ReportTargetsResponse_Fact> get facts => $_getList(0);
}

class StartPaidTicketCheckoutRequest extends $pb.GeneratedMessage {
  factory StartPaidTicketCheckoutRequest({
    $core.String? registrationId,
    $core.String? origin,
  }) {
    final result = StartPaidTicketCheckoutRequest._();
    if (registrationId != null) result.registrationId = registrationId;
    if (origin != null) result.origin = origin;
    return result;
  }

  StartPaidTicketCheckoutRequest._();

  factory StartPaidTicketCheckoutRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartPaidTicketCheckoutRequest()..mergeFromBuffer(data, registry);
  factory StartPaidTicketCheckoutRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartPaidTicketCheckoutRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartPaidTicketCheckoutRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: StartPaidTicketCheckoutRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'registrationId')
    ..aOS(2, _omitFieldNames ? '' : 'origin')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartPaidTicketCheckoutRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartPaidTicketCheckoutRequest copyWith(
          void Function(StartPaidTicketCheckoutRequest) updates) =>
      super.copyWith(
              (message) => updates(message as StartPaidTicketCheckoutRequest))
          as StartPaidTicketCheckoutRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StartPaidTicketCheckoutRequest() / StartPaidTicketCheckoutRequest.new instead')
  static StartPaidTicketCheckoutRequest create() =>
      StartPaidTicketCheckoutRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      StartPaidTicketCheckoutRequest._();
  @$core.override
  StartPaidTicketCheckoutRequest createEmptyInstance() =>
      StartPaidTicketCheckoutRequest._();
  @$core.pragma('dart2js:noInline')
  static StartPaidTicketCheckoutRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartPaidTicketCheckoutRequest>(
          StartPaidTicketCheckoutRequest.$_createMessage);
  static StartPaidTicketCheckoutRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get registrationId => $_getSZ(0);
  @$pb.TagNumber(1)
  set registrationId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRegistrationId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRegistrationId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get origin => $_getSZ(1);
  @$pb.TagNumber(2)
  set origin($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOrigin() => $_has(1);
  @$pb.TagNumber(2)
  void clearOrigin() => $_clearField(2);
}

class StartPaidTicketCheckoutResponse extends $pb.GeneratedMessage {
  factory StartPaidTicketCheckoutResponse({
    $core.String? checkoutId,
    $core.String? redirectUrl,
    $core.int? totalPkr,
    $core.int? skilientFeePkr,
    $core.int? gatewayFeePkr,
    $core.String? expiresAt,
  }) {
    final result = StartPaidTicketCheckoutResponse._();
    if (checkoutId != null) result.checkoutId = checkoutId;
    if (redirectUrl != null) result.redirectUrl = redirectUrl;
    if (totalPkr != null) result.totalPkr = totalPkr;
    if (skilientFeePkr != null) result.skilientFeePkr = skilientFeePkr;
    if (gatewayFeePkr != null) result.gatewayFeePkr = gatewayFeePkr;
    if (expiresAt != null) result.expiresAt = expiresAt;
    return result;
  }

  StartPaidTicketCheckoutResponse._();

  factory StartPaidTicketCheckoutResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartPaidTicketCheckoutResponse()..mergeFromBuffer(data, registry);
  factory StartPaidTicketCheckoutResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartPaidTicketCheckoutResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartPaidTicketCheckoutResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.community.v1'),
      createEmptyInstance: StartPaidTicketCheckoutResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'checkoutId')
    ..aOS(2, _omitFieldNames ? '' : 'redirectUrl')
    ..aI(3, _omitFieldNames ? '' : 'totalPkr')
    ..aI(4, _omitFieldNames ? '' : 'skilientFeePkr')
    ..aI(5, _omitFieldNames ? '' : 'gatewayFeePkr')
    ..aOS(6, _omitFieldNames ? '' : 'expiresAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartPaidTicketCheckoutResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartPaidTicketCheckoutResponse copyWith(
          void Function(StartPaidTicketCheckoutResponse) updates) =>
      super.copyWith(
              (message) => updates(message as StartPaidTicketCheckoutResponse))
          as StartPaidTicketCheckoutResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StartPaidTicketCheckoutResponse() / StartPaidTicketCheckoutResponse.new instead')
  static StartPaidTicketCheckoutResponse create() =>
      StartPaidTicketCheckoutResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      StartPaidTicketCheckoutResponse._();
  @$core.override
  StartPaidTicketCheckoutResponse createEmptyInstance() =>
      StartPaidTicketCheckoutResponse._();
  @$core.pragma('dart2js:noInline')
  static StartPaidTicketCheckoutResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartPaidTicketCheckoutResponse>(
          StartPaidTicketCheckoutResponse.$_createMessage);
  static StartPaidTicketCheckoutResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get checkoutId => $_getSZ(0);
  @$pb.TagNumber(1)
  set checkoutId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCheckoutId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCheckoutId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get redirectUrl => $_getSZ(1);
  @$pb.TagNumber(2)
  set redirectUrl($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRedirectUrl() => $_has(1);
  @$pb.TagNumber(2)
  void clearRedirectUrl() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get totalPkr => $_getIZ(2);
  @$pb.TagNumber(3)
  set totalPkr($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotalPkr() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotalPkr() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get skilientFeePkr => $_getIZ(3);
  @$pb.TagNumber(4)
  set skilientFeePkr($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSkilientFeePkr() => $_has(3);
  @$pb.TagNumber(4)
  void clearSkilientFeePkr() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get gatewayFeePkr => $_getIZ(4);
  @$pb.TagNumber(5)
  set gatewayFeePkr($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasGatewayFeePkr() => $_has(4);
  @$pb.TagNumber(5)
  void clearGatewayFeePkr() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get expiresAt => $_getSZ(5);
  @$pb.TagNumber(6)
  set expiresAt($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasExpiresAt() => $_has(5);
  @$pb.TagNumber(6)
  void clearExpiresAt() => $_clearField(6);
}

/// community: societies (requests, members, officers and terms, invites, join requests, follows, induction
/// rounds), society events (sessions, ticket types and the seat lock, the form, co-hosts, teams, staff,
/// registrations and the waitlist, signed tickets, check-in per session, close-out, feedback, messages) and paid
/// tickets (payment details confirmed by a second officer, receipts, holds, refunds, disputes) (docs/azure/prd.md,
/// service catalogue; docs/azure/community-function-bins.md maps every ported SQL function to a method here).
///
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/community/src/refusals.ts lists
/// each with today's wording for web); wording with a value in it carries the values in x-refusal-values. Times
/// are RFC 3339 strings and dates YYYY-MM-DD; an empty string means none. Page documents are JSON (`*_json`),
/// shaped as the current stack's functions returned them; names, usernames, avatars and university names in them
/// are filled from people's batch reads in the same call. Tiers on member and attendee lists come from ranking's
/// TiersOf (`tiers`: user id → tier). University events and fairs are market's (W11).
class CommunityServiceApi {
  final $pb.RpcClient _client;

  CommunityServiceApi(this._client);

  /// SocietyNameCheck: is a society with this name (by its name key) already listed at the reader's university?
  $async.Future<SocietyNameCheckResponse> societyNameCheck(
          $pb.ClientContext? ctx, SocietyNameCheckRequest request) =>
      _client.invoke<SocietyNameCheckResponse>(ctx, 'CommunityService',
          'SocietyNameCheck', request, SocietyNameCheckResponse());

  /// RequestSociety lists a new society as pending, with its proof (a document in media or an official link).
  $async.Future<RequestSocietyResponse> requestSociety(
          $pb.ClientContext? ctx, RequestSocietyRequest request) =>
      _client.invoke<RequestSocietyResponse>(ctx, 'CommunityService',
          'RequestSociety', request, RequestSocietyResponse());

  /// ResubmitSociety: after "more info", the requester edits and sends it back for review.
  $async.Future<ResubmitSocietyResponse> resubmitSociety(
          $pb.ClientContext? ctx, ResubmitSocietyRequest request) =>
      _client.invoke<ResubmitSocietyResponse>(ctx, 'CommunityService',
          'ResubmitSociety', request, ResubmitSocietyResponse());
  $async.Future<MySocietyRequestsResponse> mySocietyRequests(
          $pb.ClientContext? ctx, MySocietyRequestsRequest request) =>
      _client.invoke<MySocietyRequestsResponse>(ctx, 'CommunityService',
          'MySocietyRequests', request, MySocietyRequestsResponse());
  $async.Future<SetSocietyImagesResponse> setSocietyImages(
          $pb.ClientContext? ctx, SetSocietyImagesRequest request) =>
      _client.invoke<SetSocietyImagesResponse>(ctx, 'CommunityService',
          'SetSocietyImages', request, SetSocietyImagesResponse());
  $async.Future<UpdateSocietyResponse> updateSociety(
          $pb.ClientContext? ctx, UpdateSocietyRequest request) =>
      _client.invoke<UpdateSocietyResponse>(ctx, 'CommunityService',
          'UpdateSociety', request, UpdateSocietyResponse());
  $async.Future<SetMembershipModeResponse> setMembershipMode(
          $pb.ClientContext? ctx, SetMembershipModeRequest request) =>
      _client.invoke<SetMembershipModeResponse>(ctx, 'CommunityService',
          'SetMembershipMode', request, SetMembershipModeResponse());

  /// SocietiesDirectory: verified societies (the reader's university first), and the reader's requests.
  $async.Future<SocietiesDirectoryResponse> societiesDirectory(
          $pb.ClientContext? ctx, SocietiesDirectoryRequest request) =>
      _client.invoke<SocietiesDirectoryResponse>(ctx, 'CommunityService',
          'SocietiesDirectory', request, SocietiesDirectoryResponse());
  $async.Future<SocietyPageResponse> societyPage(
          $pb.ClientContext? ctx, SocietyPageRequest request) =>
      _client.invoke<SocietyPageResponse>(ctx, 'CommunityService',
          'SocietyPage', request, SocietyPageResponse());

  /// SocietyManage is the officers' view: members, join requests, invites, terms.
  $async.Future<SocietyManageResponse> societyManage(
          $pb.ClientContext? ctx, SocietyManageRequest request) =>
      _client.invoke<SocietyManageResponse>(ctx, 'CommunityService',
          'SocietyManage', request, SocietyManageResponse());
  $async.Future<FollowSocietyResponse> followSociety(
          $pb.ClientContext? ctx, FollowSocietyRequest request) =>
      _client.invoke<FollowSocietyResponse>(ctx, 'CommunityService',
          'FollowSociety', request, FollowSocietyResponse());
  $async.Future<JoinSocietyResponse> joinSociety(
          $pb.ClientContext? ctx, JoinSocietyRequest request) =>
      _client.invoke<JoinSocietyResponse>(ctx, 'CommunityService',
          'JoinSociety', request, JoinSocietyResponse());
  $async.Future<DecideJoinRequestResponse> decideJoinRequest(
          $pb.ClientContext? ctx, DecideJoinRequestRequest request) =>
      _client.invoke<DecideJoinRequestResponse>(ctx, 'CommunityService',
          'DecideJoinRequest', request, DecideJoinRequestResponse());
  $async.Future<LeaveSocietyResponse> leaveSociety(
          $pb.ClientContext? ctx, LeaveSocietyRequest request) =>
      _client.invoke<LeaveSocietyResponse>(ctx, 'CommunityService',
          'LeaveSociety', request, LeaveSocietyResponse());
  $async.Future<InviteOfficerResponse> inviteOfficer(
          $pb.ClientContext? ctx, InviteOfficerRequest request) =>
      _client.invoke<InviteOfficerResponse>(ctx, 'CommunityService',
          'InviteOfficer', request, InviteOfficerResponse());
  $async.Future<OfferHandoverResponse> offerHandover(
          $pb.ClientContext? ctx, OfferHandoverRequest request) =>
      _client.invoke<OfferHandoverResponse>(ctx, 'CommunityService',
          'OfferHandover', request, OfferHandoverResponse());
  $async.Future<AnswerSocietyInviteResponse> answerSocietyInvite(
          $pb.ClientContext? ctx, AnswerSocietyInviteRequest request) =>
      _client.invoke<AnswerSocietyInviteResponse>(ctx, 'CommunityService',
          'AnswerSocietyInvite', request, AnswerSocietyInviteResponse());
  $async.Future<MySocietyInvitesResponse> mySocietyInvites(
          $pb.ClientContext? ctx, MySocietyInvitesRequest request) =>
      _client.invoke<MySocietyInvitesResponse>(ctx, 'CommunityService',
          'MySocietyInvites', request, MySocietyInvitesResponse());
  $async.Future<RemoveOfficerResponse> removeOfficer(
          $pb.ClientContext? ctx, RemoveOfficerRequest request) =>
      _client.invoke<RemoveOfficerResponse>(ctx, 'CommunityService',
          'RemoveOfficer', request, RemoveOfficerResponse());

  /// ConfirmTerm: once a term has ended, the president confirms an officer's (another officer the president's).
  $async.Future<ConfirmTermResponse> confirmTerm(
          $pb.ClientContext? ctx, ConfirmTermRequest request) =>
      _client.invoke<ConfirmTermResponse>(ctx, 'CommunityService',
          'ConfirmTerm', request, ConfirmTermResponse());
  $async.Future<MyOfficerSocietiesResponse> myOfficerSocieties(
          $pb.ClientContext? ctx, MyOfficerSocietiesRequest request) =>
      _client.invoke<MyOfficerSocietiesResponse>(ctx, 'CommunityService',
          'MyOfficerSocieties', request, MyOfficerSocietiesResponse());
  $async.Future<SaveInductionRoundResponse> saveInductionRound(
          $pb.ClientContext? ctx, SaveInductionRoundRequest request) =>
      _client.invoke<SaveInductionRoundResponse>(ctx, 'CommunityService',
          'SaveInductionRound', request, SaveInductionRoundResponse());
  $async.Future<PublishInductionRoundResponse> publishInductionRound(
          $pb.ClientContext? ctx, PublishInductionRoundRequest request) =>
      _client.invoke<PublishInductionRoundResponse>(ctx, 'CommunityService',
          'PublishInductionRound', request, PublishInductionRoundResponse());
  $async.Future<InductionRoundPageResponse> inductionRoundPage(
          $pb.ClientContext? ctx, InductionRoundPageRequest request) =>
      _client.invoke<InductionRoundPageResponse>(ctx, 'CommunityService',
          'InductionRoundPage', request, InductionRoundPageResponse());
  $async.Future<ApplyInductionResponse> applyInduction(
          $pb.ClientContext? ctx, ApplyInductionRequest request) =>
      _client.invoke<ApplyInductionResponse>(ctx, 'CommunityService',
          'ApplyInduction', request, ApplyInductionResponse());

  /// DecideInductionApplication: shortlist | accept | decline. Seats are counted under the role's row lock.
  $async.Future<DecideInductionApplicationResponse> decideInductionApplication(
          $pb.ClientContext? ctx, DecideInductionApplicationRequest request) =>
      _client.invoke<DecideInductionApplicationResponse>(
          ctx,
          'CommunityService',
          'DecideInductionApplication',
          request,
          DecideInductionApplicationResponse());
  $async.Future<OpsSocietiesResponse> opsSocieties(
          $pb.ClientContext? ctx, OpsSocietiesRequest request) =>
      _client.invoke<OpsSocietiesResponse>(ctx, 'CommunityService',
          'OpsSocieties', request, OpsSocietiesResponse());
  $async.Future<OpsSocietyCaseResponse> opsSocietyCase(
          $pb.ClientContext? ctx, OpsSocietyCaseRequest request) =>
      _client.invoke<OpsSocietyCaseResponse>(ctx, 'CommunityService',
          'OpsSocietyCase', request, OpsSocietyCaseResponse());
  $async.Future<ClaimSocietyResponse> claimSociety(
          $pb.ClientContext? ctx, ClaimSocietyRequest request) =>
      _client.invoke<ClaimSocietyResponse>(ctx, 'CommunityService',
          'ClaimSociety', request, ClaimSocietyResponse());

  /// DecideSociety: approve | more_info | reject | suspend | reinstate | pause_paid | resume_paid.
  $async.Future<DecideSocietyResponse> decideSociety(
          $pb.ClientContext? ctx, DecideSocietyRequest request) =>
      _client.invoke<DecideSocietyResponse>(ctx, 'CommunityService',
          'DecideSociety', request, DecideSocietyResponse());

  /// SaveSocietyEvent creates a draft or edits one (officers of the host society).
  $async.Future<SaveSocietyEventResponse> saveSocietyEvent(
          $pb.ClientContext? ctx, SaveSocietyEventRequest request) =>
      _client.invoke<SaveSocietyEventResponse>(ctx, 'CommunityService',
          'SaveSocietyEvent', request, SaveSocietyEventResponse());

  /// PublishEvent publishes a draft and makes its event post (content's CreatePost, as the officer).
  $async.Future<PublishEventResponse> publishEvent(
          $pb.ClientContext? ctx, PublishEventRequest request) =>
      _client.invoke<PublishEventResponse>(ctx, 'CommunityService',
          'PublishEvent', request, PublishEventResponse());
  $async.Future<CancelSocietyEventResponse> cancelSocietyEvent(
          $pb.ClientContext? ctx, CancelSocietyEventRequest request) =>
      _client.invoke<CancelSocietyEventResponse>(ctx, 'CommunityService',
          'CancelSocietyEvent', request, CancelSocietyEventResponse());
  $async.Future<EventEditPayloadResponse> eventEditPayload(
          $pb.ClientContext? ctx, EventEditPayloadRequest request) =>
      _client.invoke<EventEditPayloadResponse>(ctx, 'CommunityService',
          'EventEditPayload', request, EventEditPayloadResponse());
  $async.Future<AnswerCohostResponse> answerCohost(
          $pb.ClientContext? ctx, AnswerCohostRequest request) =>
      _client.invoke<AnswerCohostResponse>(ctx, 'CommunityService',
          'AnswerCohost', request, AnswerCohostResponse());

  /// SocietyEvents: upcoming | past | mine, the reader's university first.
  $async.Future<SocietyEventsResponse> societyEvents(
          $pb.ClientContext? ctx, SocietyEventsRequest request) =>
      _client.invoke<SocietyEventsResponse>(ctx, 'CommunityService',
          'SocietyEvents', request, SocietyEventsResponse());

  /// OrgEvents: drafts, upcoming and past events hosted by an outside organisation (December 2026 rework, part 3.4).
  $async.Future<OrgEventsResponse> orgEvents(
          $pb.ClientContext? ctx, OrgEventsRequest request) =>
      _client.invoke<OrgEventsResponse>(
          ctx, 'CommunityService', 'OrgEvents', request, OrgEventsResponse());
  $async.Future<EventPageResponse> eventPage(
          $pb.ClientContext? ctx, EventPageRequest request) =>
      _client.invoke<EventPageResponse>(
          ctx, 'CommunityService', 'EventPage', request, EventPageResponse());
  $async.Future<SocietyEventListResponse> societyEventList(
          $pb.ClientContext? ctx, SocietyEventListRequest request) =>
      _client.invoke<SocietyEventListResponse>(ctx, 'CommunityService',
          'SocietyEventList', request, SocietyEventListResponse());

  /// RegisterEvent takes a seat under the ticket type's row lock (confirmed, held for a paid ticket, pending for
  /// manual approval, or the waitlist), so parallel registrations never oversell.
  $async.Future<RegisterEventResponse> registerEvent(
          $pb.ClientContext? ctx, RegisterEventRequest request) =>
      _client.invoke<RegisterEventResponse>(ctx, 'CommunityService',
          'RegisterEvent', request, RegisterEventResponse());

  /// CancelRegistration frees the seat and promotes the waitlist in order, under the same lock.
  $async.Future<CancelRegistrationResponse> cancelRegistration(
          $pb.ClientContext? ctx, CancelRegistrationRequest request) =>
      _client.invoke<CancelRegistrationResponse>(ctx, 'CommunityService',
          'CancelRegistration', request, CancelRegistrationResponse());
  $async.Future<DecideRegistrationResponse> decideRegistration(
          $pb.ClientContext? ctx, DecideRegistrationRequest request) =>
      _client.invoke<DecideRegistrationResponse>(ctx, 'CommunityService',
          'DecideRegistration', request, DecideRegistrationResponse());
  $async.Future<MyTicketsResponse> myTickets(
          $pb.ClientContext? ctx, MyTicketsRequest request) =>
      _client.invoke<MyTicketsResponse>(
          ctx, 'CommunityService', 'MyTickets', request, MyTicketsResponse());

  /// EventTicket is the reader's ticket, with its signed payload once confirmed (never stored in replies).
  $async.Future<EventTicketResponse> eventTicket(
          $pb.ClientContext? ctx, EventTicketRequest request) =>
      _client.invoke<EventTicketResponse>(ctx, 'CommunityService',
          'EventTicket', request, EventTicketResponse());

  /// ---- Guests: people without an account (December 2026 rework, part 3.2) ----
  /// PublicEvent is what a signed-out visitor sees: the whole page for a public event, a teaser for any other, and
  /// which addresses may register as guests. Not found for drafts and removed events.
  $async.Future<PublicEventResponse> publicEvent(
          $pb.ClientContext? ctx, PublicEventRequest request) =>
      _client.invoke<PublicEventResponse>(ctx, 'CommunityService',
          'PublicEvent', request, PublicEventResponse());

  /// StartGuestRegistration checks the visitor's form, the bot check and the address's rule, and emails a 6-digit
  /// code (15 minutes, 5 tries). Limits per address and per network.
  $async.Future<StartGuestRegistrationResponse> startGuestRegistration(
          $pb.ClientContext? ctx, StartGuestRegistrationRequest request) =>
      _client.invoke<StartGuestRegistrationResponse>(ctx, 'CommunityService',
          'StartGuestRegistration', request, StartGuestRegistrationResponse());

  /// ConfirmGuestRegistration takes the seat under the ticket type's lock once the code matches: confirmed,
  /// pending for approval, or the waitlist. Its token opens the guest's ticket page (never stored in replies).
  $async.Future<ConfirmGuestRegistrationResponse> confirmGuestRegistration(
          $pb.ClientContext? ctx, ConfirmGuestRegistrationRequest request) =>
      _client.invoke<ConfirmGuestRegistrationResponse>(
          ctx,
          'CommunityService',
          'ConfirmGuestRegistration',
          request,
          ConfirmGuestRegistrationResponse());

  /// GuestTicket is the guest's ticket page by its token, with the signed QR once confirmed.
  $async.Future<GuestTicketResponse> guestTicket(
          $pb.ClientContext? ctx, GuestTicketRequest request) =>
      _client.invoke<GuestTicketResponse>(ctx, 'CommunityService',
          'GuestTicket', request, GuestTicketResponse());

  /// UpdateGuestRegistration cancels the guest's registration (freeing the seat) or turns reminders and the host's
  /// messages off or on.
  $async.Future<UpdateGuestRegistrationResponse> updateGuestRegistration(
          $pb.ClientContext? ctx, UpdateGuestRegistrationRequest request) =>
      _client.invoke<UpdateGuestRegistrationResponse>(
          ctx,
          'CommunityService',
          'UpdateGuestRegistration',
          request,
          UpdateGuestRegistrationResponse());
  $async.Future<EventManageResponse> eventManage(
          $pb.ClientContext? ctx, EventManageRequest request) =>
      _client.invoke<EventManageResponse>(ctx, 'CommunityService',
          'EventManage', request, EventManageResponse());
  $async.Future<AddEventStaffResponse> addEventStaff(
          $pb.ClientContext? ctx, AddEventStaffRequest request) =>
      _client.invoke<AddEventStaffResponse>(ctx, 'CommunityService',
          'AddEventStaff', request, AddEventStaffResponse());
  $async.Future<RemoveEventStaffResponse> removeEventStaff(
          $pb.ClientContext? ctx, RemoveEventStaffRequest request) =>
      _client.invoke<RemoveEventStaffResponse>(ctx, 'CommunityService',
          'RemoveEventStaff', request, RemoveEventStaffResponse());
  $async.Future<MessageRegistrantsResponse> messageRegistrants(
          $pb.ClientContext? ctx, MessageRegistrantsRequest request) =>
      _client.invoke<MessageRegistrantsResponse>(ctx, 'CommunityService',
          'MessageRegistrants', request, MessageRegistrantsResponse());
  $async.Future<SubmitEventFeedbackResponse> submitEventFeedback(
          $pb.ClientContext? ctx, SubmitEventFeedbackRequest request) =>
      _client.invoke<SubmitEventFeedbackResponse>(ctx, 'CommunityService',
          'SubmitEventFeedback', request, SubmitEventFeedbackResponse());

  /// CheckInScan checks a signed ticket in once; a second scan answers with the first time (amber).
  $async.Future<CheckInScanResponse> checkInScan(
          $pb.ClientContext? ctx, CheckInScanRequest request) =>
      _client.invoke<CheckInScanResponse>(ctx, 'CommunityService',
          'CheckInScan', request, CheckInScanResponse());
  $async.Future<CheckInSearchResponse> checkInSearch(
          $pb.ClientContext? ctx, CheckInSearchRequest request) =>
      _client.invoke<CheckInSearchResponse>(ctx, 'CommunityService',
          'CheckInSearch', request, CheckInSearchResponse());

  /// CheckInPerson checks in a registered person, or registers an eligible walk-in on a free seat.
  $async.Future<CheckInPersonResponse> checkInPerson(
          $pb.ClientContext? ctx, CheckInPersonRequest request) =>
      _client.invoke<CheckInPersonResponse>(ctx, 'CommunityService',
          'CheckInPerson', request, CheckInPersonResponse());

  /// CheckInEmail adds a walk-in by university email (an account is checked in; anyone else is kept for the claim).
  $async.Future<CheckInEmailResponse> checkInEmail(
          $pb.ClientContext? ctx, CheckInEmailRequest request) =>
      _client.invoke<CheckInEmailResponse>(ctx, 'CommunityService',
          'CheckInEmail', request, CheckInEmailResponse());
  $async.Future<EventHeadcountResponse> eventHeadcount(
          $pb.ClientContext? ctx, EventHeadcountRequest request) =>
      _client.invoke<EventHeadcountResponse>(ctx, 'CommunityService',
          'EventHeadcount', request, EventHeadcountResponse());

  /// SocietyEventCode is the rotating self check-in code (30-second windows).
  $async.Future<SocietyEventCodeResponse> societyEventCode(
          $pb.ClientContext? ctx, SocietyEventCodeRequest request) =>
      _client.invoke<SocietyEventCodeResponse>(ctx, 'CommunityService',
          'SocietyEventCode', request, SocietyEventCodeResponse());
  $async.Future<SelfCheckInResponse> selfCheckIn(
          $pb.ClientContext? ctx, SelfCheckInRequest request) =>
      _client.invoke<SelfCheckInResponse>(ctx, 'CommunityService',
          'SelfCheckIn', request, SelfCheckInResponse());
  $async.Future<CloseoutPageResponse> closeoutPage(
          $pb.ClientContext? ctx, CloseoutPageRequest request) =>
      _client.invoke<CloseoutPageResponse>(ctx, 'CommunityService',
          'CloseoutPage', request, CloseoutPageResponse());
  $async.Future<FixAttendanceResponse> fixAttendance(
          $pb.ClientContext? ctx, FixAttendanceRequest request) =>
      _client.invoke<FixAttendanceResponse>(ctx, 'CommunityService',
          'FixAttendance', request, FixAttendanceResponse());
  $async.Future<SetEventResultResponse> setEventResult(
          $pb.ClientContext? ctx, SetEventResultRequest request) =>
      _client.invoke<SetEventResultResponse>(ctx, 'CommunityService',
          'SetEventResult', request, SetEventResultResponse());
  $async.Future<LogVolunteerHoursResponse> logVolunteerHours(
          $pb.ClientContext? ctx, LogVolunteerHoursRequest request) =>
      _client.invoke<LogVolunteerHoursResponse>(ctx, 'CommunityService',
          'LogVolunteerHours', request, LogVolunteerHoursResponse());

  /// IssueEventEntries stores the close-out and hands it to credentials (event.closed) in one transaction.
  $async.Future<IssueEventEntriesResponse> issueEventEntries(
          $pb.ClientContext? ctx, IssueEventEntriesRequest request) =>
      _client.invoke<IssueEventEntriesResponse>(ctx, 'CommunityService',
          'IssueEventEntries', request, IssueEventEntriesResponse());
  $async.Future<EventAttendeesRowsResponse> eventAttendeesRows(
          $pb.ClientContext? ctx, EventAttendeesRowsRequest request) =>
      _client.invoke<EventAttendeesRowsResponse>(ctx, 'CommunityService',
          'EventAttendeesRows', request, EventAttendeesRowsResponse());
  $async.Future<ProposePaymentMethodResponse> proposePaymentMethod(
          $pb.ClientContext? ctx, ProposePaymentMethodRequest request) =>
      _client.invoke<ProposePaymentMethodResponse>(ctx, 'CommunityService',
          'ProposePaymentMethod', request, ProposePaymentMethodResponse());

  /// ConfirmPaymentMethod: a second officer confirms (or rejects); the proposer can't.
  $async.Future<ConfirmPaymentMethodResponse> confirmPaymentMethod(
          $pb.ClientContext? ctx, ConfirmPaymentMethodRequest request) =>
      _client.invoke<ConfirmPaymentMethodResponse>(ctx, 'CommunityService',
          'ConfirmPaymentMethod', request, ConfirmPaymentMethodResponse());
  $async.Future<PaymentDetailsPageResponse> paymentDetailsPage(
          $pb.ClientContext? ctx, PaymentDetailsPageRequest request) =>
      _client.invoke<PaymentDetailsPageResponse>(ctx, 'CommunityService',
          'PaymentDetailsPage', request, PaymentDetailsPageResponse());
  $async.Future<TicketPaymentResponse> ticketPayment(
          $pb.ClientContext? ctx, TicketPaymentRequest request) =>
      _client.invoke<TicketPaymentResponse>(ctx, 'CommunityService',
          'TicketPayment', request, TicketPaymentResponse());
  $async.Future<SubmitReceiptResponse> submitReceipt(
          $pb.ClientContext? ctx, SubmitReceiptRequest request) =>
      _client.invoke<SubmitReceiptResponse>(ctx, 'CommunityService',
          'SubmitReceipt', request, SubmitReceiptResponse());
  $async.Future<PaymentsReviewResponse> paymentsReview(
          $pb.ClientContext? ctx, PaymentsReviewRequest request) =>
      _client.invoke<PaymentsReviewResponse>(ctx, 'CommunityService',
          'PaymentsReview', request, PaymentsReviewResponse());
  $async.Future<ReviewPaymentResponse> reviewPayment(
          $pb.ClientContext? ctx, ReviewPaymentRequest request) =>
      _client.invoke<ReviewPaymentResponse>(ctx, 'CommunityService',
          'ReviewPayment', request, ReviewPaymentResponse());
  $async.Future<RaisePaymentIssueResponse> raisePaymentIssue(
          $pb.ClientContext? ctx, RaisePaymentIssueRequest request) =>
      _client.invoke<RaisePaymentIssueResponse>(ctx, 'CommunityService',
          'RaisePaymentIssue', request, RaisePaymentIssueResponse());
  $async.Future<MarkRefundSentResponse> markRefundSent(
          $pb.ClientContext? ctx, MarkRefundSentRequest request) =>
      _client.invoke<MarkRefundSentResponse>(ctx, 'CommunityService',
          'MarkRefundSent', request, MarkRefundSentResponse());
  $async.Future<ConfirmRefundResponse> confirmRefund(
          $pb.ClientContext? ctx, ConfirmRefundRequest request) =>
      _client.invoke<ConfirmRefundResponse>(ctx, 'CommunityService',
          'ConfirmRefund', request, ConfirmRefundResponse());

  /// SocietyCards is the society block on post cards (content) and the society labels on suggestions (people):
  /// id, name, slug, logo. At most 200. One database trip.
  $async.Future<SocietyCardsResponse> societyCards(
          $pb.ClientContext? ctx, SocietyCardsRequest request) =>
      _client.invoke<SocietyCardsResponse>(ctx, 'CommunityService',
          'SocietyCards', request, SocietyCardsResponse());

  /// CanListenEvent: may this user listen to event:{id} (the live headcount)? Event officers and staff (realtime).
  $async.Future<CanListenEventResponse> canListenEvent(
          $pb.ClientContext? ctx, CanListenEventRequest request) =>
      _client.invoke<CanListenEventResponse>(ctx, 'CommunityService',
          'CanListenEvent', request, CanListenEventResponse());

  /// RecordFacts is what the Record's entries need that event.closed and society.term_changed don't carry
  /// (credentials): event titles, term titles, result labels, walk-ins' addresses (for the account check and the
  /// claim) and society names and slugs. At most 200 of each.
  $async.Future<RecordFactsResponse> recordFacts(
          $pb.ClientContext? ctx, RecordFactsRequest request) =>
      _client.invoke<RecordFactsResponse>(ctx, 'CommunityService',
          'RecordFacts', request, RecordFactsResponse());

  /// NoticeFacts: what notify's society and event notices snapshot (W9): societies (name, slug, status reason),
  /// events (title, start, cancel reason), rounds (title, deadline), induction applications (team, note), payments
  /// (reference, reason), event messages (body, first 300 characters), invites (title), registrations (paid,
  /// waitlist position) and officers per society. At most 200 of each.
  $async.Future<NoticeFactsResponse> noticeFacts(
          $pb.ClientContext? ctx, NoticeFactsRequest request) =>
      _client.invoke<NoticeFactsResponse>(ctx, 'CommunityService',
          'NoticeFacts', request, NoticeFactsResponse());

  /// GuestContacts is notify's read for guests' emails (December 2026 rework, part 3.2): per registration, the
  /// guest's address and name, the event, the status and the ticket page's token. At most 200. Erased guests are left out.
  $async.Future<GuestContactsResponse> guestContacts(
          $pb.ClientContext? ctx, GuestContactsRequest request) =>
      _client.invoke<GuestContactsResponse>(ctx, 'CommunityService',
          'GuestContacts', request, GuestContactsResponse());

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  $async.Future<ReportTargetsResponse> reportTargets(
          $pb.ClientContext? ctx, ReportTargetsRequest request) =>
      _client.invoke<ReportTargetsResponse>(ctx, 'CommunityService',
          'ReportTargets', request, ReportTargetsResponse());

  /// StartPaidTicketCheckout: holds a paid ticket for 15 minutes and opens a billing checkout session (part 3b).
  $async.Future<StartPaidTicketCheckoutResponse> startPaidTicketCheckout(
          $pb.ClientContext? ctx, StartPaidTicketCheckoutRequest request) =>
      _client.invoke<StartPaidTicketCheckoutResponse>(
          ctx,
          'CommunityService',
          'StartPaidTicketCheckout',
          request,
          StartPaidTicketCheckoutResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
