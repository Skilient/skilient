// This is a generated file - do not edit.
//
// Generated from skilient/credentials/v1/credentials.proto.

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

class MyCvRequest extends $pb.GeneratedMessage {
  factory MyCvRequest() => MyCvRequest._();

  MyCvRequest._();

  factory MyCvRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyCvRequest()..mergeFromBuffer(data, registry);
  factory MyCvRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyCvRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyCvRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: MyCvRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyCvRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyCvRequest copyWith(void Function(MyCvRequest) updates) =>
      super.copyWith((message) => updates(message as MyCvRequest))
          as MyCvRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyCvRequest() / MyCvRequest.new instead')
  static MyCvRequest create() => MyCvRequest._();
  static $pb.GeneratedMessage $_createMessage() => MyCvRequest._();
  @$core.override
  MyCvRequest createEmptyInstance() => MyCvRequest._();
  @$core.pragma('dart2js:noInline')
  static MyCvRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyCvRequest>(
          MyCvRequest.$_createMessage);
  static MyCvRequest? _defaultInstance;
}

class MyCvResponse extends $pb.GeneratedMessage {
  factory MyCvResponse({
    $core.String? json,
  }) {
    final result = MyCvResponse._();
    if (json != null) result.json = json;
    return result;
  }

  MyCvResponse._();

  factory MyCvResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyCvResponse()..mergeFromBuffer(data, registry);
  factory MyCvResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyCvResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyCvResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: MyCvResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyCvResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyCvResponse copyWith(void Function(MyCvResponse) updates) =>
      super.copyWith((message) => updates(message as MyCvResponse))
          as MyCvResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyCvResponse() / MyCvResponse.new instead')
  static MyCvResponse create() => MyCvResponse._();
  static $pb.GeneratedMessage $_createMessage() => MyCvResponse._();
  @$core.override
  MyCvResponse createEmptyInstance() => MyCvResponse._();
  @$core.pragma('dart2js:noInline')
  static MyCvResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyCvResponse>(
          MyCvResponse.$_createMessage);
  static MyCvResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class CvExportRightsRequest extends $pb.GeneratedMessage {
  factory CvExportRightsRequest() => CvExportRightsRequest._();

  CvExportRightsRequest._();

  factory CvExportRightsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CvExportRightsRequest()..mergeFromBuffer(data, registry);
  factory CvExportRightsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CvExportRightsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CvExportRightsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: CvExportRightsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CvExportRightsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CvExportRightsRequest copyWith(
          void Function(CvExportRightsRequest) updates) =>
      super.copyWith((message) => updates(message as CvExportRightsRequest))
          as CvExportRightsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CvExportRightsRequest() / CvExportRightsRequest.new instead')
  static CvExportRightsRequest create() => CvExportRightsRequest._();
  static $pb.GeneratedMessage $_createMessage() => CvExportRightsRequest._();
  @$core.override
  CvExportRightsRequest createEmptyInstance() => CvExportRightsRequest._();
  @$core.pragma('dart2js:noInline')
  static CvExportRightsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CvExportRightsRequest>(
          CvExportRightsRequest.$_createMessage);
  static CvExportRightsRequest? _defaultInstance;
}

class CvExportRightsResponse extends $pb.GeneratedMessage {
  factory CvExportRightsResponse({
    $core.bool? pdfExport,
    $core.bool? templates,
    $core.bool? refreshOnDemand,
  }) {
    final result = CvExportRightsResponse._();
    if (pdfExport != null) result.pdfExport = pdfExport;
    if (templates != null) result.templates = templates;
    if (refreshOnDemand != null) result.refreshOnDemand = refreshOnDemand;
    return result;
  }

  CvExportRightsResponse._();

  factory CvExportRightsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CvExportRightsResponse()..mergeFromBuffer(data, registry);
  factory CvExportRightsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CvExportRightsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CvExportRightsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: CvExportRightsResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'pdfExport')
    ..aOB(2, _omitFieldNames ? '' : 'templates')
    ..aOB(3, _omitFieldNames ? '' : 'refreshOnDemand')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CvExportRightsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CvExportRightsResponse copyWith(
          void Function(CvExportRightsResponse) updates) =>
      super.copyWith((message) => updates(message as CvExportRightsResponse))
          as CvExportRightsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CvExportRightsResponse() / CvExportRightsResponse.new instead')
  static CvExportRightsResponse create() => CvExportRightsResponse._();
  static $pb.GeneratedMessage $_createMessage() => CvExportRightsResponse._();
  @$core.override
  CvExportRightsResponse createEmptyInstance() => CvExportRightsResponse._();
  @$core.pragma('dart2js:noInline')
  static CvExportRightsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CvExportRightsResponse>(
          CvExportRightsResponse.$_createMessage);
  static CvExportRightsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get pdfExport => $_getBF(0);
  @$pb.TagNumber(1)
  set pdfExport($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPdfExport() => $_has(0);
  @$pb.TagNumber(1)
  void clearPdfExport() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get templates => $_getBF(1);
  @$pb.TagNumber(2)
  set templates($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTemplates() => $_has(1);
  @$pb.TagNumber(2)
  void clearTemplates() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get refreshOnDemand => $_getBF(2);
  @$pb.TagNumber(3)
  set refreshOnDemand($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRefreshOnDemand() => $_has(2);
  @$pb.TagNumber(3)
  void clearRefreshOnDemand() => $_clearField(3);
}

class SaveCvSettingsRequest extends $pb.GeneratedMessage {
  factory SaveCvSettingsRequest({
    $core.Iterable<$core.String>? sections,
    $core.bool? showPercentile,
    $core.bool? showEmail,
    $core.String? visibility,
  }) {
    final result = SaveCvSettingsRequest._();
    if (sections != null) result.sections.addAll(sections);
    if (showPercentile != null) result.showPercentile = showPercentile;
    if (showEmail != null) result.showEmail = showEmail;
    if (visibility != null) result.visibility = visibility;
    return result;
  }

  SaveCvSettingsRequest._();

  factory SaveCvSettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveCvSettingsRequest()..mergeFromBuffer(data, registry);
  factory SaveCvSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveCvSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveCvSettingsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: SaveCvSettingsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'sections')
    ..aOB(2, _omitFieldNames ? '' : 'showPercentile')
    ..aOB(3, _omitFieldNames ? '' : 'showEmail')
    ..aOS(4, _omitFieldNames ? '' : 'visibility')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveCvSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveCvSettingsRequest copyWith(
          void Function(SaveCvSettingsRequest) updates) =>
      super.copyWith((message) => updates(message as SaveCvSettingsRequest))
          as SaveCvSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveCvSettingsRequest() / SaveCvSettingsRequest.new instead')
  static SaveCvSettingsRequest create() => SaveCvSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() => SaveCvSettingsRequest._();
  @$core.override
  SaveCvSettingsRequest createEmptyInstance() => SaveCvSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveCvSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveCvSettingsRequest>(
          SaveCvSettingsRequest.$_createMessage);
  static SaveCvSettingsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get sections => $_getList(0);

  /// unset: follow the leaderboard setting.
  @$pb.TagNumber(2)
  $core.bool get showPercentile => $_getBF(1);
  @$pb.TagNumber(2)
  set showPercentile($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasShowPercentile() => $_has(1);
  @$pb.TagNumber(2)
  void clearShowPercentile() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get showEmail => $_getBF(2);
  @$pb.TagNumber(3)
  set showEmail($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasShowEmail() => $_has(2);
  @$pb.TagNumber(3)
  void clearShowEmail() => $_clearField(3);

  /// private | link | recruiters.
  @$pb.TagNumber(4)
  $core.String get visibility => $_getSZ(3);
  @$pb.TagNumber(4)
  set visibility($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVisibility() => $_has(3);
  @$pb.TagNumber(4)
  void clearVisibility() => $_clearField(4);
}

class SaveCvSettingsResponse extends $pb.GeneratedMessage {
  factory SaveCvSettingsResponse() => SaveCvSettingsResponse._();

  SaveCvSettingsResponse._();

  factory SaveCvSettingsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveCvSettingsResponse()..mergeFromBuffer(data, registry);
  factory SaveCvSettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveCvSettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveCvSettingsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: SaveCvSettingsResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveCvSettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveCvSettingsResponse copyWith(
          void Function(SaveCvSettingsResponse) updates) =>
      super.copyWith((message) => updates(message as SaveCvSettingsResponse))
          as SaveCvSettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveCvSettingsResponse() / SaveCvSettingsResponse.new instead')
  static SaveCvSettingsResponse create() => SaveCvSettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() => SaveCvSettingsResponse._();
  @$core.override
  SaveCvSettingsResponse createEmptyInstance() => SaveCvSettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveCvSettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveCvSettingsResponse>(
          SaveCvSettingsResponse.$_createMessage);
  static SaveCvSettingsResponse? _defaultInstance;
}

class IssueCvRequest extends $pb.GeneratedMessage {
  factory IssueCvRequest({
    $core.String? action,
  }) {
    final result = IssueCvRequest._();
    if (action != null) result.action = action;
    return result;
  }

  IssueCvRequest._();

  factory IssueCvRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IssueCvRequest()..mergeFromBuffer(data, registry);
  factory IssueCvRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IssueCvRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'IssueCvRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: IssueCvRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'action')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IssueCvRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IssueCvRequest copyWith(void Function(IssueCvRequest) updates) =>
      super.copyWith((message) => updates(message as IssueCvRequest))
          as IssueCvRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use IssueCvRequest() / IssueCvRequest.new instead')
  static IssueCvRequest create() => IssueCvRequest._();
  static $pb.GeneratedMessage $_createMessage() => IssueCvRequest._();
  @$core.override
  IssueCvRequest createEmptyInstance() => IssueCvRequest._();
  @$core.pragma('dart2js:noInline')
  static IssueCvRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<IssueCvRequest>(
          IssueCvRequest.$_createMessage);
  static IssueCvRequest? _defaultInstance;

  /// ensure | reissue | refresh.
  @$pb.TagNumber(1)
  $core.String get action => $_getSZ(0);
  @$pb.TagNumber(1)
  set action($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAction() => $_has(0);
  @$pb.TagNumber(1)
  void clearAction() => $_clearField(1);
}

class IssueCvResponse extends $pb.GeneratedMessage {
  factory IssueCvResponse({
    $core.String? status,
    $core.String? code,
  }) {
    final result = IssueCvResponse._();
    if (status != null) result.status = status;
    if (code != null) result.code = code;
    return result;
  }

  IssueCvResponse._();

  factory IssueCvResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IssueCvResponse()..mergeFromBuffer(data, registry);
  factory IssueCvResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IssueCvResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'IssueCvResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: IssueCvResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..aOS(2, _omitFieldNames ? '' : 'code')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IssueCvResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IssueCvResponse copyWith(void Function(IssueCvResponse) updates) =>
      super.copyWith((message) => updates(message as IssueCvResponse))
          as IssueCvResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use IssueCvResponse() / IssueCvResponse.new instead')
  static IssueCvResponse create() => IssueCvResponse._();
  static $pb.GeneratedMessage $_createMessage() => IssueCvResponse._();
  @$core.override
  IssueCvResponse createEmptyInstance() => IssueCvResponse._();
  @$core.pragma('dart2js:noInline')
  static IssueCvResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<IssueCvResponse>(
          IssueCvResponse.$_createMessage);
  static IssueCvResponse? _defaultInstance;

  /// issued | exists | unchanged.
  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get code => $_getSZ(1);
  @$pb.TagNumber(2)
  set code($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearCode() => $_clearField(2);
}

class RevokeCvRequest extends $pb.GeneratedMessage {
  factory RevokeCvRequest({
    $core.String? recordId,
  }) {
    final result = RevokeCvRequest._();
    if (recordId != null) result.recordId = recordId;
    return result;
  }

  RevokeCvRequest._();

  factory RevokeCvRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeCvRequest()..mergeFromBuffer(data, registry);
  factory RevokeCvRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeCvRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RevokeCvRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RevokeCvRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'recordId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeCvRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeCvRequest copyWith(void Function(RevokeCvRequest) updates) =>
      super.copyWith((message) => updates(message as RevokeCvRequest))
          as RevokeCvRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RevokeCvRequest() / RevokeCvRequest.new instead')
  static RevokeCvRequest create() => RevokeCvRequest._();
  static $pb.GeneratedMessage $_createMessage() => RevokeCvRequest._();
  @$core.override
  RevokeCvRequest createEmptyInstance() => RevokeCvRequest._();
  @$core.pragma('dart2js:noInline')
  static RevokeCvRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RevokeCvRequest>(
          RevokeCvRequest.$_createMessage);
  static RevokeCvRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get recordId => $_getSZ(0);
  @$pb.TagNumber(1)
  set recordId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRecordId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRecordId() => $_clearField(1);
}

class RevokeCvResponse extends $pb.GeneratedMessage {
  factory RevokeCvResponse() => RevokeCvResponse._();

  RevokeCvResponse._();

  factory RevokeCvResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeCvResponse()..mergeFromBuffer(data, registry);
  factory RevokeCvResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeCvResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RevokeCvResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RevokeCvResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeCvResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeCvResponse copyWith(void Function(RevokeCvResponse) updates) =>
      super.copyWith((message) => updates(message as RevokeCvResponse))
          as RevokeCvResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RevokeCvResponse() / RevokeCvResponse.new instead')
  static RevokeCvResponse create() => RevokeCvResponse._();
  static $pb.GeneratedMessage $_createMessage() => RevokeCvResponse._();
  @$core.override
  RevokeCvResponse createEmptyInstance() => RevokeCvResponse._();
  @$core.pragma('dart2js:noInline')
  static RevokeCvResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RevokeCvResponse>(
          RevokeCvResponse.$_createMessage);
  static RevokeCvResponse? _defaultInstance;
}

class CreateCvShareLinkRequest extends $pb.GeneratedMessage {
  factory CreateCvShareLinkRequest({
    $core.String? label,
    $core.int? days,
  }) {
    final result = CreateCvShareLinkRequest._();
    if (label != null) result.label = label;
    if (days != null) result.days = days;
    return result;
  }

  CreateCvShareLinkRequest._();

  factory CreateCvShareLinkRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateCvShareLinkRequest()..mergeFromBuffer(data, registry);
  factory CreateCvShareLinkRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateCvShareLinkRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateCvShareLinkRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: CreateCvShareLinkRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'label')
    ..aI(2, _omitFieldNames ? '' : 'days')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateCvShareLinkRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateCvShareLinkRequest copyWith(
          void Function(CreateCvShareLinkRequest) updates) =>
      super.copyWith((message) => updates(message as CreateCvShareLinkRequest))
          as CreateCvShareLinkRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateCvShareLinkRequest() / CreateCvShareLinkRequest.new instead')
  static CreateCvShareLinkRequest create() => CreateCvShareLinkRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateCvShareLinkRequest._();
  @$core.override
  CreateCvShareLinkRequest createEmptyInstance() =>
      CreateCvShareLinkRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateCvShareLinkRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateCvShareLinkRequest>(
          CreateCvShareLinkRequest.$_createMessage);
  static CreateCvShareLinkRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get label => $_getSZ(0);
  @$pb.TagNumber(1)
  set label($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLabel() => $_has(0);
  @$pb.TagNumber(1)
  void clearLabel() => $_clearField(1);

  /// 7, 30 or 90; 0 for a link without an expiry.
  @$pb.TagNumber(2)
  $core.int get days => $_getIZ(1);
  @$pb.TagNumber(2)
  set days($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDays() => $_has(1);
  @$pb.TagNumber(2)
  void clearDays() => $_clearField(2);
}

class CreateCvShareLinkResponse extends $pb.GeneratedMessage {
  factory CreateCvShareLinkResponse({
    $core.String? linkId,
    $core.String? token,
  }) {
    final result = CreateCvShareLinkResponse._();
    if (linkId != null) result.linkId = linkId;
    if (token != null) result.token = token;
    return result;
  }

  CreateCvShareLinkResponse._();

  factory CreateCvShareLinkResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateCvShareLinkResponse()..mergeFromBuffer(data, registry);
  factory CreateCvShareLinkResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateCvShareLinkResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateCvShareLinkResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: CreateCvShareLinkResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'linkId')
    ..aOS(2, _omitFieldNames ? '' : 'token')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateCvShareLinkResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateCvShareLinkResponse copyWith(
          void Function(CreateCvShareLinkResponse) updates) =>
      super.copyWith((message) => updates(message as CreateCvShareLinkResponse))
          as CreateCvShareLinkResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateCvShareLinkResponse() / CreateCvShareLinkResponse.new instead')
  static CreateCvShareLinkResponse create() => CreateCvShareLinkResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateCvShareLinkResponse._();
  @$core.override
  CreateCvShareLinkResponse createEmptyInstance() =>
      CreateCvShareLinkResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateCvShareLinkResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateCvShareLinkResponse>(
          CreateCvShareLinkResponse.$_createMessage);
  static CreateCvShareLinkResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get linkId => $_getSZ(0);
  @$pb.TagNumber(1)
  set linkId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLinkId() => $_has(0);
  @$pb.TagNumber(1)
  void clearLinkId() => $_clearField(1);

  /// 32 random bytes, base64url; shown once.
  @$pb.TagNumber(2)
  $core.String get token => $_getSZ(1);
  @$pb.TagNumber(2)
  set token($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearToken() => $_clearField(2);
}

class RevokeCvShareLinkRequest extends $pb.GeneratedMessage {
  factory RevokeCvShareLinkRequest({
    $core.String? linkId,
  }) {
    final result = RevokeCvShareLinkRequest._();
    if (linkId != null) result.linkId = linkId;
    return result;
  }

  RevokeCvShareLinkRequest._();

  factory RevokeCvShareLinkRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeCvShareLinkRequest()..mergeFromBuffer(data, registry);
  factory RevokeCvShareLinkRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeCvShareLinkRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RevokeCvShareLinkRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RevokeCvShareLinkRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'linkId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeCvShareLinkRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeCvShareLinkRequest copyWith(
          void Function(RevokeCvShareLinkRequest) updates) =>
      super.copyWith((message) => updates(message as RevokeCvShareLinkRequest))
          as RevokeCvShareLinkRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RevokeCvShareLinkRequest() / RevokeCvShareLinkRequest.new instead')
  static RevokeCvShareLinkRequest create() => RevokeCvShareLinkRequest._();
  static $pb.GeneratedMessage $_createMessage() => RevokeCvShareLinkRequest._();
  @$core.override
  RevokeCvShareLinkRequest createEmptyInstance() =>
      RevokeCvShareLinkRequest._();
  @$core.pragma('dart2js:noInline')
  static RevokeCvShareLinkRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RevokeCvShareLinkRequest>(
          RevokeCvShareLinkRequest.$_createMessage);
  static RevokeCvShareLinkRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get linkId => $_getSZ(0);
  @$pb.TagNumber(1)
  set linkId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLinkId() => $_has(0);
  @$pb.TagNumber(1)
  void clearLinkId() => $_clearField(1);
}

class RevokeCvShareLinkResponse extends $pb.GeneratedMessage {
  factory RevokeCvShareLinkResponse() => RevokeCvShareLinkResponse._();

  RevokeCvShareLinkResponse._();

  factory RevokeCvShareLinkResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeCvShareLinkResponse()..mergeFromBuffer(data, registry);
  factory RevokeCvShareLinkResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeCvShareLinkResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RevokeCvShareLinkResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RevokeCvShareLinkResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeCvShareLinkResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeCvShareLinkResponse copyWith(
          void Function(RevokeCvShareLinkResponse) updates) =>
      super.copyWith((message) => updates(message as RevokeCvShareLinkResponse))
          as RevokeCvShareLinkResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RevokeCvShareLinkResponse() / RevokeCvShareLinkResponse.new instead')
  static RevokeCvShareLinkResponse create() => RevokeCvShareLinkResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RevokeCvShareLinkResponse._();
  @$core.override
  RevokeCvShareLinkResponse createEmptyInstance() =>
      RevokeCvShareLinkResponse._();
  @$core.pragma('dart2js:noInline')
  static RevokeCvShareLinkResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RevokeCvShareLinkResponse>(
          RevokeCvShareLinkResponse.$_createMessage);
  static RevokeCvShareLinkResponse? _defaultInstance;
}

class OpenSharedCvRequest extends $pb.GeneratedMessage {
  factory OpenSharedCvRequest({
    $core.String? token,
    $core.String? viewerKey,
  }) {
    final result = OpenSharedCvRequest._();
    if (token != null) result.token = token;
    if (viewerKey != null) result.viewerKey = viewerKey;
    return result;
  }

  OpenSharedCvRequest._();

  factory OpenSharedCvRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenSharedCvRequest()..mergeFromBuffer(data, registry);
  factory OpenSharedCvRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenSharedCvRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpenSharedCvRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: OpenSharedCvRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'token')
    ..aOS(2, _omitFieldNames ? '' : 'viewerKey')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenSharedCvRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenSharedCvRequest copyWith(void Function(OpenSharedCvRequest) updates) =>
      super.copyWith((message) => updates(message as OpenSharedCvRequest))
          as OpenSharedCvRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use OpenSharedCvRequest() / OpenSharedCvRequest.new instead')
  static OpenSharedCvRequest create() => OpenSharedCvRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpenSharedCvRequest._();
  @$core.override
  OpenSharedCvRequest createEmptyInstance() => OpenSharedCvRequest._();
  @$core.pragma('dart2js:noInline')
  static OpenSharedCvRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpenSharedCvRequest>(
          OpenSharedCvRequest.$_createMessage);
  static OpenSharedCvRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get token => $_getSZ(0);
  @$pb.TagNumber(1)
  set token($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearToken() => $_clearField(1);

  /// A keyed hash of the viewer's connection for the day (web's), 64 hex; empty to count nothing.
  @$pb.TagNumber(2)
  $core.String get viewerKey => $_getSZ(1);
  @$pb.TagNumber(2)
  set viewerKey($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasViewerKey() => $_has(1);
  @$pb.TagNumber(2)
  void clearViewerKey() => $_clearField(2);
}

class OpenSharedCvResponse extends $pb.GeneratedMessage {
  factory OpenSharedCvResponse({
    $core.String? state,
    $core.String? username,
    $core.String? code,
    $core.String? issuedAt,
    $core.String? expiresAt,
    $core.String? keyId,
    $core.String? snapshotJson,
    $core.String? snapshotHash,
    $core.String? signature,
  }) {
    final result = OpenSharedCvResponse._();
    if (state != null) result.state = state;
    if (username != null) result.username = username;
    if (code != null) result.code = code;
    if (issuedAt != null) result.issuedAt = issuedAt;
    if (expiresAt != null) result.expiresAt = expiresAt;
    if (keyId != null) result.keyId = keyId;
    if (snapshotJson != null) result.snapshotJson = snapshotJson;
    if (snapshotHash != null) result.snapshotHash = snapshotHash;
    if (signature != null) result.signature = signature;
    return result;
  }

  OpenSharedCvResponse._();

  factory OpenSharedCvResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenSharedCvResponse()..mergeFromBuffer(data, registry);
  factory OpenSharedCvResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenSharedCvResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpenSharedCvResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: OpenSharedCvResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'state')
    ..aOS(2, _omitFieldNames ? '' : 'username')
    ..aOS(3, _omitFieldNames ? '' : 'code')
    ..aOS(4, _omitFieldNames ? '' : 'issuedAt')
    ..aOS(5, _omitFieldNames ? '' : 'expiresAt')
    ..aOS(6, _omitFieldNames ? '' : 'keyId')
    ..aOS(7, _omitFieldNames ? '' : 'snapshotJson')
    ..aOS(8, _omitFieldNames ? '' : 'snapshotHash')
    ..aOS(9, _omitFieldNames ? '' : 'signature')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenSharedCvResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenSharedCvResponse copyWith(void Function(OpenSharedCvResponse) updates) =>
      super.copyWith((message) => updates(message as OpenSharedCvResponse))
          as OpenSharedCvResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpenSharedCvResponse() / OpenSharedCvResponse.new instead')
  static OpenSharedCvResponse create() => OpenSharedCvResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpenSharedCvResponse._();
  @$core.override
  OpenSharedCvResponse createEmptyInstance() => OpenSharedCvResponse._();
  @$core.pragma('dart2js:noInline')
  static OpenSharedCvResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpenSharedCvResponse>(
          OpenSharedCvResponse.$_createMessage);
  static OpenSharedCvResponse? _defaultInstance;

  /// ok | unavailable | invalid.
  @$pb.TagNumber(1)
  $core.String get state => $_getSZ(0);
  @$pb.TagNumber(1)
  set state($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasState() => $_has(0);
  @$pb.TagNumber(1)
  void clearState() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get username => $_getSZ(1);
  @$pb.TagNumber(2)
  set username($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUsername() => $_has(1);
  @$pb.TagNumber(2)
  void clearUsername() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get code => $_getSZ(2);
  @$pb.TagNumber(3)
  set code($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCode() => $_has(2);
  @$pb.TagNumber(3)
  void clearCode() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get issuedAt => $_getSZ(3);
  @$pb.TagNumber(4)
  set issuedAt($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIssuedAt() => $_has(3);
  @$pb.TagNumber(4)
  void clearIssuedAt() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get expiresAt => $_getSZ(4);
  @$pb.TagNumber(5)
  set expiresAt($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasExpiresAt() => $_has(4);
  @$pb.TagNumber(5)
  void clearExpiresAt() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get keyId => $_getSZ(5);
  @$pb.TagNumber(6)
  set keyId($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasKeyId() => $_has(5);
  @$pb.TagNumber(6)
  void clearKeyId() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get snapshotJson => $_getSZ(6);
  @$pb.TagNumber(7)
  set snapshotJson($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasSnapshotJson() => $_has(6);
  @$pb.TagNumber(7)
  void clearSnapshotJson() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get snapshotHash => $_getSZ(7);
  @$pb.TagNumber(8)
  set snapshotHash($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasSnapshotHash() => $_has(7);
  @$pb.TagNumber(8)
  void clearSnapshotHash() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get signature => $_getSZ(8);
  @$pb.TagNumber(9)
  set signature($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasSignature() => $_has(8);
  @$pb.TagNumber(9)
  void clearSignature() => $_clearField(9);
}

class VerifyCvRequest extends $pb.GeneratedMessage {
  factory VerifyCvRequest({
    $core.String? code,
    $core.String? pdfHash,
  }) {
    final result = VerifyCvRequest._();
    if (code != null) result.code = code;
    if (pdfHash != null) result.pdfHash = pdfHash;
    return result;
  }

  VerifyCvRequest._();

  factory VerifyCvRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyCvRequest()..mergeFromBuffer(data, registry);
  factory VerifyCvRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyCvRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifyCvRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: VerifyCvRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'pdfHash')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyCvRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyCvRequest copyWith(void Function(VerifyCvRequest) updates) =>
      super.copyWith((message) => updates(message as VerifyCvRequest))
          as VerifyCvRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VerifyCvRequest() / VerifyCvRequest.new instead')
  static VerifyCvRequest create() => VerifyCvRequest._();
  static $pb.GeneratedMessage $_createMessage() => VerifyCvRequest._();
  @$core.override
  VerifyCvRequest createEmptyInstance() => VerifyCvRequest._();
  @$core.pragma('dart2js:noInline')
  static VerifyCvRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VerifyCvRequest>(
          VerifyCvRequest.$_createMessage);
  static VerifyCvRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get pdfHash => $_getSZ(1);
  @$pb.TagNumber(2)
  set pdfHash($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPdfHash() => $_has(1);
  @$pb.TagNumber(2)
  void clearPdfHash() => $_clearField(2);
}

class VerifyCvResponse extends $pb.GeneratedMessage {
  factory VerifyCvResponse({
    $core.bool? found,
    $core.String? code,
    $core.String? issuedAt,
    $core.String? expiresAt,
    $core.String? revokedAt,
    $core.String? supersededAt,
    $core.String? keyId,
    $core.String? publicKey,
    $core.String? snapshotJson,
    $core.String? snapshotHash,
    $core.String? signature,
    $core.bool? pdfChecked,
    $core.bool? pdfMatches,
  }) {
    final result = VerifyCvResponse._();
    if (found != null) result.found = found;
    if (code != null) result.code = code;
    if (issuedAt != null) result.issuedAt = issuedAt;
    if (expiresAt != null) result.expiresAt = expiresAt;
    if (revokedAt != null) result.revokedAt = revokedAt;
    if (supersededAt != null) result.supersededAt = supersededAt;
    if (keyId != null) result.keyId = keyId;
    if (publicKey != null) result.publicKey = publicKey;
    if (snapshotJson != null) result.snapshotJson = snapshotJson;
    if (snapshotHash != null) result.snapshotHash = snapshotHash;
    if (signature != null) result.signature = signature;
    if (pdfChecked != null) result.pdfChecked = pdfChecked;
    if (pdfMatches != null) result.pdfMatches = pdfMatches;
    return result;
  }

  VerifyCvResponse._();

  factory VerifyCvResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyCvResponse()..mergeFromBuffer(data, registry);
  factory VerifyCvResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyCvResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifyCvResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: VerifyCvResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'found')
    ..aOS(2, _omitFieldNames ? '' : 'code')
    ..aOS(3, _omitFieldNames ? '' : 'issuedAt')
    ..aOS(4, _omitFieldNames ? '' : 'expiresAt')
    ..aOS(5, _omitFieldNames ? '' : 'revokedAt')
    ..aOS(6, _omitFieldNames ? '' : 'supersededAt')
    ..aOS(7, _omitFieldNames ? '' : 'keyId')
    ..aOS(8, _omitFieldNames ? '' : 'publicKey')
    ..aOS(9, _omitFieldNames ? '' : 'snapshotJson')
    ..aOS(10, _omitFieldNames ? '' : 'snapshotHash')
    ..aOS(11, _omitFieldNames ? '' : 'signature')
    ..aOB(12, _omitFieldNames ? '' : 'pdfChecked')
    ..aOB(13, _omitFieldNames ? '' : 'pdfMatches')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyCvResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyCvResponse copyWith(void Function(VerifyCvResponse) updates) =>
      super.copyWith((message) => updates(message as VerifyCvResponse))
          as VerifyCvResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VerifyCvResponse() / VerifyCvResponse.new instead')
  static VerifyCvResponse create() => VerifyCvResponse._();
  static $pb.GeneratedMessage $_createMessage() => VerifyCvResponse._();
  @$core.override
  VerifyCvResponse createEmptyInstance() => VerifyCvResponse._();
  @$core.pragma('dart2js:noInline')
  static VerifyCvResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VerifyCvResponse>(
          VerifyCvResponse.$_createMessage);
  static VerifyCvResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get found => $_getBF(0);
  @$pb.TagNumber(1)
  set found($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFound() => $_has(0);
  @$pb.TagNumber(1)
  void clearFound() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get code => $_getSZ(1);
  @$pb.TagNumber(2)
  set code($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearCode() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get issuedAt => $_getSZ(2);
  @$pb.TagNumber(3)
  set issuedAt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasIssuedAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearIssuedAt() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get expiresAt => $_getSZ(3);
  @$pb.TagNumber(4)
  set expiresAt($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasExpiresAt() => $_has(3);
  @$pb.TagNumber(4)
  void clearExpiresAt() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get revokedAt => $_getSZ(4);
  @$pb.TagNumber(5)
  set revokedAt($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasRevokedAt() => $_has(4);
  @$pb.TagNumber(5)
  void clearRevokedAt() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get supersededAt => $_getSZ(5);
  @$pb.TagNumber(6)
  set supersededAt($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSupersededAt() => $_has(5);
  @$pb.TagNumber(6)
  void clearSupersededAt() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get keyId => $_getSZ(6);
  @$pb.TagNumber(7)
  set keyId($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasKeyId() => $_has(6);
  @$pb.TagNumber(7)
  void clearKeyId() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get publicKey => $_getSZ(7);
  @$pb.TagNumber(8)
  set publicKey($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasPublicKey() => $_has(7);
  @$pb.TagNumber(8)
  void clearPublicKey() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get snapshotJson => $_getSZ(8);
  @$pb.TagNumber(9)
  set snapshotJson($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasSnapshotJson() => $_has(8);
  @$pb.TagNumber(9)
  void clearSnapshotJson() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get snapshotHash => $_getSZ(9);
  @$pb.TagNumber(10)
  set snapshotHash($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasSnapshotHash() => $_has(9);
  @$pb.TagNumber(10)
  void clearSnapshotHash() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get signature => $_getSZ(10);
  @$pb.TagNumber(11)
  set signature($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasSignature() => $_has(10);
  @$pb.TagNumber(11)
  void clearSignature() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.bool get pdfChecked => $_getBF(11);
  @$pb.TagNumber(12)
  set pdfChecked($core.bool value) => $_setBool(11, value);
  @$pb.TagNumber(12)
  $core.bool hasPdfChecked() => $_has(11);
  @$pb.TagNumber(12)
  void clearPdfChecked() => $_clearField(12);

  /// Set only when a hash was checked against an unrevoked version.
  @$pb.TagNumber(13)
  $core.bool get pdfMatches => $_getBF(12);
  @$pb.TagNumber(13)
  set pdfMatches($core.bool value) => $_setBool(12, value);
  @$pb.TagNumber(13)
  $core.bool hasPdfMatches() => $_has(12);
  @$pb.TagNumber(13)
  void clearPdfMatches() => $_clearField(13);
}

class RecordCvExportRequest extends $pb.GeneratedMessage {
  factory RecordCvExportRequest({
    $core.String? exportId,
    $core.String? recordId,
    $core.String? template,
    $core.String? paper,
    $core.String? pdfHash,
    $core.int? bytes,
    $core.String? mac,
  }) {
    final result = RecordCvExportRequest._();
    if (exportId != null) result.exportId = exportId;
    if (recordId != null) result.recordId = recordId;
    if (template != null) result.template = template;
    if (paper != null) result.paper = paper;
    if (pdfHash != null) result.pdfHash = pdfHash;
    if (bytes != null) result.bytes = bytes;
    if (mac != null) result.mac = mac;
    return result;
  }

  RecordCvExportRequest._();

  factory RecordCvExportRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordCvExportRequest()..mergeFromBuffer(data, registry);
  factory RecordCvExportRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordCvExportRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordCvExportRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RecordCvExportRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'exportId')
    ..aOS(2, _omitFieldNames ? '' : 'recordId')
    ..aOS(3, _omitFieldNames ? '' : 'template')
    ..aOS(4, _omitFieldNames ? '' : 'paper')
    ..aOS(5, _omitFieldNames ? '' : 'pdfHash')
    ..aI(6, _omitFieldNames ? '' : 'bytes')
    ..aOS(7, _omitFieldNames ? '' : 'mac')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordCvExportRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordCvExportRequest copyWith(
          void Function(RecordCvExportRequest) updates) =>
      super.copyWith((message) => updates(message as RecordCvExportRequest))
          as RecordCvExportRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordCvExportRequest() / RecordCvExportRequest.new instead')
  static RecordCvExportRequest create() => RecordCvExportRequest._();
  static $pb.GeneratedMessage $_createMessage() => RecordCvExportRequest._();
  @$core.override
  RecordCvExportRequest createEmptyInstance() => RecordCvExportRequest._();
  @$core.pragma('dart2js:noInline')
  static RecordCvExportRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordCvExportRequest>(
          RecordCvExportRequest.$_createMessage);
  static RecordCvExportRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get exportId => $_getSZ(0);
  @$pb.TagNumber(1)
  set exportId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasExportId() => $_has(0);
  @$pb.TagNumber(1)
  void clearExportId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get recordId => $_getSZ(1);
  @$pb.TagNumber(2)
  set recordId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRecordId() => $_has(1);
  @$pb.TagNumber(2)
  void clearRecordId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get template => $_getSZ(2);
  @$pb.TagNumber(3)
  set template($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTemplate() => $_has(2);
  @$pb.TagNumber(3)
  void clearTemplate() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get paper => $_getSZ(3);
  @$pb.TagNumber(4)
  set paper($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPaper() => $_has(3);
  @$pb.TagNumber(4)
  void clearPaper() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get pdfHash => $_getSZ(4);
  @$pb.TagNumber(5)
  set pdfHash($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPdfHash() => $_has(4);
  @$pb.TagNumber(5)
  void clearPdfHash() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get bytes => $_getIZ(5);
  @$pb.TagNumber(6)
  set bytes($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasBytes() => $_has(5);
  @$pb.TagNumber(6)
  void clearBytes() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get mac => $_getSZ(6);
  @$pb.TagNumber(7)
  set mac($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasMac() => $_has(6);
  @$pb.TagNumber(7)
  void clearMac() => $_clearField(7);
}

class RecordCvExportResponse extends $pb.GeneratedMessage {
  factory RecordCvExportResponse() => RecordCvExportResponse._();

  RecordCvExportResponse._();

  factory RecordCvExportResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordCvExportResponse()..mergeFromBuffer(data, registry);
  factory RecordCvExportResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordCvExportResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordCvExportResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RecordCvExportResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordCvExportResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordCvExportResponse copyWith(
          void Function(RecordCvExportResponse) updates) =>
      super.copyWith((message) => updates(message as RecordCvExportResponse))
          as RecordCvExportResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordCvExportResponse() / RecordCvExportResponse.new instead')
  static RecordCvExportResponse create() => RecordCvExportResponse._();
  static $pb.GeneratedMessage $_createMessage() => RecordCvExportResponse._();
  @$core.override
  RecordCvExportResponse createEmptyInstance() => RecordCvExportResponse._();
  @$core.pragma('dart2js:noInline')
  static RecordCvExportResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordCvExportResponse>(
          RecordCvExportResponse.$_createMessage);
  static RecordCvExportResponse? _defaultInstance;
}

class PublicKeysRequest extends $pb.GeneratedMessage {
  factory PublicKeysRequest() => PublicKeysRequest._();

  PublicKeysRequest._();

  factory PublicKeysRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublicKeysRequest()..mergeFromBuffer(data, registry);
  factory PublicKeysRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublicKeysRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PublicKeysRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: PublicKeysRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicKeysRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicKeysRequest copyWith(void Function(PublicKeysRequest) updates) =>
      super.copyWith((message) => updates(message as PublicKeysRequest))
          as PublicKeysRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PublicKeysRequest() / PublicKeysRequest.new instead')
  static PublicKeysRequest create() => PublicKeysRequest._();
  static $pb.GeneratedMessage $_createMessage() => PublicKeysRequest._();
  @$core.override
  PublicKeysRequest createEmptyInstance() => PublicKeysRequest._();
  @$core.pragma('dart2js:noInline')
  static PublicKeysRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PublicKeysRequest>(
          PublicKeysRequest.$_createMessage);
  static PublicKeysRequest? _defaultInstance;
}

class PublicKeysResponse extends $pb.GeneratedMessage {
  factory PublicKeysResponse({
    $core.String? document,
  }) {
    final result = PublicKeysResponse._();
    if (document != null) result.document = document;
    return result;
  }

  PublicKeysResponse._();

  factory PublicKeysResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublicKeysResponse()..mergeFromBuffer(data, registry);
  factory PublicKeysResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublicKeysResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PublicKeysResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: PublicKeysResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'document')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicKeysResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicKeysResponse copyWith(void Function(PublicKeysResponse) updates) =>
      super.copyWith((message) => updates(message as PublicKeysResponse))
          as PublicKeysResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PublicKeysResponse() / PublicKeysResponse.new instead')
  static PublicKeysResponse create() => PublicKeysResponse._();
  static $pb.GeneratedMessage $_createMessage() => PublicKeysResponse._();
  @$core.override
  PublicKeysResponse createEmptyInstance() => PublicKeysResponse._();
  @$core.pragma('dart2js:noInline')
  static PublicKeysResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PublicKeysResponse>(
          PublicKeysResponse.$_createMessage);
  static PublicKeysResponse? _defaultInstance;

  /// The JSON document, exactly as served.
  @$pb.TagNumber(1)
  $core.String get document => $_getSZ(0);
  @$pb.TagNumber(1)
  set document($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDocument() => $_has(0);
  @$pb.TagNumber(1)
  void clearDocument() => $_clearField(1);
}

class RequestPdfRequest extends $pb.GeneratedMessage {
  factory RequestPdfRequest({
    $core.String? kind,
    $core.String? recordId,
    $core.String? entryId,
    $core.String? template,
    $core.String? paper,
  }) {
    final result = RequestPdfRequest._();
    if (kind != null) result.kind = kind;
    if (recordId != null) result.recordId = recordId;
    if (entryId != null) result.entryId = entryId;
    if (template != null) result.template = template;
    if (paper != null) result.paper = paper;
    return result;
  }

  RequestPdfRequest._();

  factory RequestPdfRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestPdfRequest()..mergeFromBuffer(data, registry);
  factory RequestPdfRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestPdfRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestPdfRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RequestPdfRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'kind')
    ..aOS(2, _omitFieldNames ? '' : 'recordId')
    ..aOS(3, _omitFieldNames ? '' : 'entryId')
    ..aOS(4, _omitFieldNames ? '' : 'template')
    ..aOS(5, _omitFieldNames ? '' : 'paper')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestPdfRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestPdfRequest copyWith(void Function(RequestPdfRequest) updates) =>
      super.copyWith((message) => updates(message as RequestPdfRequest))
          as RequestPdfRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RequestPdfRequest() / RequestPdfRequest.new instead')
  static RequestPdfRequest create() => RequestPdfRequest._();
  static $pb.GeneratedMessage $_createMessage() => RequestPdfRequest._();
  @$core.override
  RequestPdfRequest createEmptyInstance() => RequestPdfRequest._();
  @$core.pragma('dart2js:noInline')
  static RequestPdfRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RequestPdfRequest>(
          RequestPdfRequest.$_createMessage);
  static RequestPdfRequest? _defaultInstance;

  /// cv | certificate | transcript.
  @$pb.TagNumber(1)
  $core.String get kind => $_getSZ(0);
  @$pb.TagNumber(1)
  set kind($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get recordId => $_getSZ(1);
  @$pb.TagNumber(2)
  set recordId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRecordId() => $_has(1);
  @$pb.TagNumber(2)
  void clearRecordId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get entryId => $_getSZ(2);
  @$pb.TagNumber(3)
  set entryId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEntryId() => $_has(2);
  @$pb.TagNumber(3)
  void clearEntryId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get template => $_getSZ(3);
  @$pb.TagNumber(4)
  set template($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTemplate() => $_has(3);
  @$pb.TagNumber(4)
  void clearTemplate() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get paper => $_getSZ(4);
  @$pb.TagNumber(5)
  set paper($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPaper() => $_has(4);
  @$pb.TagNumber(5)
  void clearPaper() => $_clearField(5);
}

class RequestPdfResponse extends $pb.GeneratedMessage {
  factory RequestPdfResponse({
    $core.String? jobId,
  }) {
    final result = RequestPdfResponse._();
    if (jobId != null) result.jobId = jobId;
    return result;
  }

  RequestPdfResponse._();

  factory RequestPdfResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestPdfResponse()..mergeFromBuffer(data, registry);
  factory RequestPdfResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestPdfResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestPdfResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RequestPdfResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'jobId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestPdfResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestPdfResponse copyWith(void Function(RequestPdfResponse) updates) =>
      super.copyWith((message) => updates(message as RequestPdfResponse))
          as RequestPdfResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RequestPdfResponse() / RequestPdfResponse.new instead')
  static RequestPdfResponse create() => RequestPdfResponse._();
  static $pb.GeneratedMessage $_createMessage() => RequestPdfResponse._();
  @$core.override
  RequestPdfResponse createEmptyInstance() => RequestPdfResponse._();
  @$core.pragma('dart2js:noInline')
  static RequestPdfResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestPdfResponse>(
          RequestPdfResponse.$_createMessage);
  static RequestPdfResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get jobId => $_getSZ(0);
  @$pb.TagNumber(1)
  set jobId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJobId() => $_has(0);
  @$pb.TagNumber(1)
  void clearJobId() => $_clearField(1);
}

class PdfStatusRequest extends $pb.GeneratedMessage {
  factory PdfStatusRequest({
    $core.String? jobId,
  }) {
    final result = PdfStatusRequest._();
    if (jobId != null) result.jobId = jobId;
    return result;
  }

  PdfStatusRequest._();

  factory PdfStatusRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PdfStatusRequest()..mergeFromBuffer(data, registry);
  factory PdfStatusRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PdfStatusRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PdfStatusRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: PdfStatusRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'jobId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PdfStatusRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PdfStatusRequest copyWith(void Function(PdfStatusRequest) updates) =>
      super.copyWith((message) => updates(message as PdfStatusRequest))
          as PdfStatusRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PdfStatusRequest() / PdfStatusRequest.new instead')
  static PdfStatusRequest create() => PdfStatusRequest._();
  static $pb.GeneratedMessage $_createMessage() => PdfStatusRequest._();
  @$core.override
  PdfStatusRequest createEmptyInstance() => PdfStatusRequest._();
  @$core.pragma('dart2js:noInline')
  static PdfStatusRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PdfStatusRequest>(
          PdfStatusRequest.$_createMessage);
  static PdfStatusRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get jobId => $_getSZ(0);
  @$pb.TagNumber(1)
  set jobId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJobId() => $_has(0);
  @$pb.TagNumber(1)
  void clearJobId() => $_clearField(1);
}

class PdfStatusResponse extends $pb.GeneratedMessage {
  factory PdfStatusResponse({
    $core.String? status,
    $core.String? path,
    $core.String? pdfHash,
  }) {
    final result = PdfStatusResponse._();
    if (status != null) result.status = status;
    if (path != null) result.path = path;
    if (pdfHash != null) result.pdfHash = pdfHash;
    return result;
  }

  PdfStatusResponse._();

  factory PdfStatusResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PdfStatusResponse()..mergeFromBuffer(data, registry);
  factory PdfStatusResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PdfStatusResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PdfStatusResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: PdfStatusResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOS(3, _omitFieldNames ? '' : 'pdfHash')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PdfStatusResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PdfStatusResponse copyWith(void Function(PdfStatusResponse) updates) =>
      super.copyWith((message) => updates(message as PdfStatusResponse))
          as PdfStatusResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PdfStatusResponse() / PdfStatusResponse.new instead')
  static PdfStatusResponse create() => PdfStatusResponse._();
  static $pb.GeneratedMessage $_createMessage() => PdfStatusResponse._();
  @$core.override
  PdfStatusResponse createEmptyInstance() => PdfStatusResponse._();
  @$core.pragma('dart2js:noInline')
  static PdfStatusResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PdfStatusResponse>(
          PdfStatusResponse.$_createMessage);
  static PdfStatusResponse? _defaultInstance;

  /// queued | done | failed.
  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get pdfHash => $_getSZ(2);
  @$pb.TagNumber(3)
  set pdfHash($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPdfHash() => $_has(2);
  @$pb.TagNumber(3)
  void clearPdfHash() => $_clearField(3);
}

class OpsCvRecordsRequest extends $pb.GeneratedMessage {
  factory OpsCvRecordsRequest({
    $core.String? query,
  }) {
    final result = OpsCvRecordsRequest._();
    if (query != null) result.query = query;
    return result;
  }

  OpsCvRecordsRequest._();

  factory OpsCvRecordsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCvRecordsRequest()..mergeFromBuffer(data, registry);
  factory OpsCvRecordsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCvRecordsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsCvRecordsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: OpsCvRecordsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'query')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCvRecordsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCvRecordsRequest copyWith(void Function(OpsCvRecordsRequest) updates) =>
      super.copyWith((message) => updates(message as OpsCvRecordsRequest))
          as OpsCvRecordsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use OpsCvRecordsRequest() / OpsCvRecordsRequest.new instead')
  static OpsCvRecordsRequest create() => OpsCvRecordsRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsCvRecordsRequest._();
  @$core.override
  OpsCvRecordsRequest createEmptyInstance() => OpsCvRecordsRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsCvRecordsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsCvRecordsRequest>(
          OpsCvRecordsRequest.$_createMessage);
  static OpsCvRecordsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get query => $_getSZ(0);
  @$pb.TagNumber(1)
  set query($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQuery() => $_has(0);
  @$pb.TagNumber(1)
  void clearQuery() => $_clearField(1);
}

class OpsCvRecordsResponse extends $pb.GeneratedMessage {
  factory OpsCvRecordsResponse({
    $core.String? json,
  }) {
    final result = OpsCvRecordsResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsCvRecordsResponse._();

  factory OpsCvRecordsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCvRecordsResponse()..mergeFromBuffer(data, registry);
  factory OpsCvRecordsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCvRecordsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsCvRecordsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: OpsCvRecordsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCvRecordsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCvRecordsResponse copyWith(void Function(OpsCvRecordsResponse) updates) =>
      super.copyWith((message) => updates(message as OpsCvRecordsResponse))
          as OpsCvRecordsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsCvRecordsResponse() / OpsCvRecordsResponse.new instead')
  static OpsCvRecordsResponse create() => OpsCvRecordsResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsCvRecordsResponse._();
  @$core.override
  OpsCvRecordsResponse createEmptyInstance() => OpsCvRecordsResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsCvRecordsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsCvRecordsResponse>(
          OpsCvRecordsResponse.$_createMessage);
  static OpsCvRecordsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsRevokeCvRequest extends $pb.GeneratedMessage {
  factory OpsRevokeCvRequest({
    $core.String? recordId,
    $core.bool? all,
    $core.String? reason,
  }) {
    final result = OpsRevokeCvRequest._();
    if (recordId != null) result.recordId = recordId;
    if (all != null) result.all = all;
    if (reason != null) result.reason = reason;
    return result;
  }

  OpsRevokeCvRequest._();

  factory OpsRevokeCvRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsRevokeCvRequest()..mergeFromBuffer(data, registry);
  factory OpsRevokeCvRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsRevokeCvRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsRevokeCvRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: OpsRevokeCvRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'recordId')
    ..aOB(2, _omitFieldNames ? '' : 'all')
    ..aOS(3, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsRevokeCvRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsRevokeCvRequest copyWith(void Function(OpsRevokeCvRequest) updates) =>
      super.copyWith((message) => updates(message as OpsRevokeCvRequest))
          as OpsRevokeCvRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsRevokeCvRequest() / OpsRevokeCvRequest.new instead')
  static OpsRevokeCvRequest create() => OpsRevokeCvRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsRevokeCvRequest._();
  @$core.override
  OpsRevokeCvRequest createEmptyInstance() => OpsRevokeCvRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsRevokeCvRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsRevokeCvRequest>(
          OpsRevokeCvRequest.$_createMessage);
  static OpsRevokeCvRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get recordId => $_getSZ(0);
  @$pb.TagNumber(1)
  set recordId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRecordId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRecordId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get all => $_getBF(1);
  @$pb.TagNumber(2)
  set all($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAll() => $_has(1);
  @$pb.TagNumber(2)
  void clearAll() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get reason => $_getSZ(2);
  @$pb.TagNumber(3)
  set reason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearReason() => $_clearField(3);
}

class OpsRevokeCvResponse extends $pb.GeneratedMessage {
  factory OpsRevokeCvResponse({
    $core.int? revoked,
  }) {
    final result = OpsRevokeCvResponse._();
    if (revoked != null) result.revoked = revoked;
    return result;
  }

  OpsRevokeCvResponse._();

  factory OpsRevokeCvResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsRevokeCvResponse()..mergeFromBuffer(data, registry);
  factory OpsRevokeCvResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsRevokeCvResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsRevokeCvResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: OpsRevokeCvResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'revoked')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsRevokeCvResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsRevokeCvResponse copyWith(void Function(OpsRevokeCvResponse) updates) =>
      super.copyWith((message) => updates(message as OpsRevokeCvResponse))
          as OpsRevokeCvResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use OpsRevokeCvResponse() / OpsRevokeCvResponse.new instead')
  static OpsRevokeCvResponse create() => OpsRevokeCvResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsRevokeCvResponse._();
  @$core.override
  OpsRevokeCvResponse createEmptyInstance() => OpsRevokeCvResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsRevokeCvResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsRevokeCvResponse>(
          OpsRevokeCvResponse.$_createMessage);
  static OpsRevokeCvResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get revoked => $_getIZ(0);
  @$pb.TagNumber(1)
  set revoked($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRevoked() => $_has(0);
  @$pb.TagNumber(1)
  void clearRevoked() => $_clearField(1);
}

class MyRecordRequest extends $pb.GeneratedMessage {
  factory MyRecordRequest() => MyRecordRequest._();

  MyRecordRequest._();

  factory MyRecordRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRecordRequest()..mergeFromBuffer(data, registry);
  factory MyRecordRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRecordRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyRecordRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: MyRecordRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRecordRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRecordRequest copyWith(void Function(MyRecordRequest) updates) =>
      super.copyWith((message) => updates(message as MyRecordRequest))
          as MyRecordRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyRecordRequest() / MyRecordRequest.new instead')
  static MyRecordRequest create() => MyRecordRequest._();
  static $pb.GeneratedMessage $_createMessage() => MyRecordRequest._();
  @$core.override
  MyRecordRequest createEmptyInstance() => MyRecordRequest._();
  @$core.pragma('dart2js:noInline')
  static MyRecordRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyRecordRequest>(
          MyRecordRequest.$_createMessage);
  static MyRecordRequest? _defaultInstance;
}

class MyRecordResponse extends $pb.GeneratedMessage {
  factory MyRecordResponse({
    $core.String? json,
  }) {
    final result = MyRecordResponse._();
    if (json != null) result.json = json;
    return result;
  }

  MyRecordResponse._();

  factory MyRecordResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRecordResponse()..mergeFromBuffer(data, registry);
  factory MyRecordResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRecordResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyRecordResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: MyRecordResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRecordResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRecordResponse copyWith(void Function(MyRecordResponse) updates) =>
      super.copyWith((message) => updates(message as MyRecordResponse))
          as MyRecordResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyRecordResponse() / MyRecordResponse.new instead')
  static MyRecordResponse create() => MyRecordResponse._();
  static $pb.GeneratedMessage $_createMessage() => MyRecordResponse._();
  @$core.override
  MyRecordResponse createEmptyInstance() => MyRecordResponse._();
  @$core.pragma('dart2js:noInline')
  static MyRecordResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyRecordResponse>(
          MyRecordResponse.$_createMessage);
  static MyRecordResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class SetRecordDisplayRequest extends $pb.GeneratedMessage {
  factory SetRecordDisplayRequest({
    $core.String? entryId,
    $core.bool? pinned,
    $core.bool? hidden,
  }) {
    final result = SetRecordDisplayRequest._();
    if (entryId != null) result.entryId = entryId;
    if (pinned != null) result.pinned = pinned;
    if (hidden != null) result.hidden = hidden;
    return result;
  }

  SetRecordDisplayRequest._();

  factory SetRecordDisplayRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetRecordDisplayRequest()..mergeFromBuffer(data, registry);
  factory SetRecordDisplayRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetRecordDisplayRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetRecordDisplayRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: SetRecordDisplayRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'entryId')
    ..aOB(2, _omitFieldNames ? '' : 'pinned')
    ..aOB(3, _omitFieldNames ? '' : 'hidden')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetRecordDisplayRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetRecordDisplayRequest copyWith(
          void Function(SetRecordDisplayRequest) updates) =>
      super.copyWith((message) => updates(message as SetRecordDisplayRequest))
          as SetRecordDisplayRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetRecordDisplayRequest() / SetRecordDisplayRequest.new instead')
  static SetRecordDisplayRequest create() => SetRecordDisplayRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetRecordDisplayRequest._();
  @$core.override
  SetRecordDisplayRequest createEmptyInstance() => SetRecordDisplayRequest._();
  @$core.pragma('dart2js:noInline')
  static SetRecordDisplayRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetRecordDisplayRequest>(
          SetRecordDisplayRequest.$_createMessage);
  static SetRecordDisplayRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get entryId => $_getSZ(0);
  @$pb.TagNumber(1)
  set entryId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEntryId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEntryId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get pinned => $_getBF(1);
  @$pb.TagNumber(2)
  set pinned($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPinned() => $_has(1);
  @$pb.TagNumber(2)
  void clearPinned() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get hidden => $_getBF(2);
  @$pb.TagNumber(3)
  set hidden($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHidden() => $_has(2);
  @$pb.TagNumber(3)
  void clearHidden() => $_clearField(3);
}

class SetRecordDisplayResponse extends $pb.GeneratedMessage {
  factory SetRecordDisplayResponse() => SetRecordDisplayResponse._();

  SetRecordDisplayResponse._();

  factory SetRecordDisplayResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetRecordDisplayResponse()..mergeFromBuffer(data, registry);
  factory SetRecordDisplayResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetRecordDisplayResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetRecordDisplayResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: SetRecordDisplayResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetRecordDisplayResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetRecordDisplayResponse copyWith(
          void Function(SetRecordDisplayResponse) updates) =>
      super.copyWith((message) => updates(message as SetRecordDisplayResponse))
          as SetRecordDisplayResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetRecordDisplayResponse() / SetRecordDisplayResponse.new instead')
  static SetRecordDisplayResponse create() => SetRecordDisplayResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetRecordDisplayResponse._();
  @$core.override
  SetRecordDisplayResponse createEmptyInstance() =>
      SetRecordDisplayResponse._();
  @$core.pragma('dart2js:noInline')
  static SetRecordDisplayResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetRecordDisplayResponse>(
          SetRecordDisplayResponse.$_createMessage);
  static SetRecordDisplayResponse? _defaultInstance;
}

class ReportRecordMistakeRequest extends $pb.GeneratedMessage {
  factory ReportRecordMistakeRequest({
    $core.String? entryId,
    $core.String? note,
  }) {
    final result = ReportRecordMistakeRequest._();
    if (entryId != null) result.entryId = entryId;
    if (note != null) result.note = note;
    return result;
  }

  ReportRecordMistakeRequest._();

  factory ReportRecordMistakeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportRecordMistakeRequest()..mergeFromBuffer(data, registry);
  factory ReportRecordMistakeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportRecordMistakeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReportRecordMistakeRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: ReportRecordMistakeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'entryId')
    ..aOS(2, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportRecordMistakeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportRecordMistakeRequest copyWith(
          void Function(ReportRecordMistakeRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ReportRecordMistakeRequest))
          as ReportRecordMistakeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReportRecordMistakeRequest() / ReportRecordMistakeRequest.new instead')
  static ReportRecordMistakeRequest create() => ReportRecordMistakeRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ReportRecordMistakeRequest._();
  @$core.override
  ReportRecordMistakeRequest createEmptyInstance() =>
      ReportRecordMistakeRequest._();
  @$core.pragma('dart2js:noInline')
  static ReportRecordMistakeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReportRecordMistakeRequest>(
          ReportRecordMistakeRequest.$_createMessage);
  static ReportRecordMistakeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get entryId => $_getSZ(0);
  @$pb.TagNumber(1)
  set entryId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEntryId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEntryId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get note => $_getSZ(1);
  @$pb.TagNumber(2)
  set note($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNote() => $_has(1);
  @$pb.TagNumber(2)
  void clearNote() => $_clearField(2);
}

class ReportRecordMistakeResponse extends $pb.GeneratedMessage {
  factory ReportRecordMistakeResponse({
    $core.String? correctionId,
  }) {
    final result = ReportRecordMistakeResponse._();
    if (correctionId != null) result.correctionId = correctionId;
    return result;
  }

  ReportRecordMistakeResponse._();

  factory ReportRecordMistakeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportRecordMistakeResponse()..mergeFromBuffer(data, registry);
  factory ReportRecordMistakeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportRecordMistakeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReportRecordMistakeResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: ReportRecordMistakeResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'correctionId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportRecordMistakeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportRecordMistakeResponse copyWith(
          void Function(ReportRecordMistakeResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ReportRecordMistakeResponse))
          as ReportRecordMistakeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReportRecordMistakeResponse() / ReportRecordMistakeResponse.new instead')
  static ReportRecordMistakeResponse create() =>
      ReportRecordMistakeResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ReportRecordMistakeResponse._();
  @$core.override
  ReportRecordMistakeResponse createEmptyInstance() =>
      ReportRecordMistakeResponse._();
  @$core.pragma('dart2js:noInline')
  static ReportRecordMistakeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReportRecordMistakeResponse>(
          ReportRecordMistakeResponse.$_createMessage);
  static ReportRecordMistakeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get correctionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set correctionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCorrectionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCorrectionId() => $_clearField(1);
}

class CreateRecordShareLinkRequest extends $pb.GeneratedMessage {
  factory CreateRecordShareLinkRequest({
    $core.String? label,
    $core.int? days,
  }) {
    final result = CreateRecordShareLinkRequest._();
    if (label != null) result.label = label;
    if (days != null) result.days = days;
    return result;
  }

  CreateRecordShareLinkRequest._();

  factory CreateRecordShareLinkRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateRecordShareLinkRequest()..mergeFromBuffer(data, registry);
  factory CreateRecordShareLinkRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateRecordShareLinkRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateRecordShareLinkRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: CreateRecordShareLinkRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'label')
    ..aI(2, _omitFieldNames ? '' : 'days')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateRecordShareLinkRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateRecordShareLinkRequest copyWith(
          void Function(CreateRecordShareLinkRequest) updates) =>
      super.copyWith(
              (message) => updates(message as CreateRecordShareLinkRequest))
          as CreateRecordShareLinkRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateRecordShareLinkRequest() / CreateRecordShareLinkRequest.new instead')
  static CreateRecordShareLinkRequest create() =>
      CreateRecordShareLinkRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateRecordShareLinkRequest._();
  @$core.override
  CreateRecordShareLinkRequest createEmptyInstance() =>
      CreateRecordShareLinkRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateRecordShareLinkRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateRecordShareLinkRequest>(
          CreateRecordShareLinkRequest.$_createMessage);
  static CreateRecordShareLinkRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get label => $_getSZ(0);
  @$pb.TagNumber(1)
  set label($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLabel() => $_has(0);
  @$pb.TagNumber(1)
  void clearLabel() => $_clearField(1);

  /// 7, 30 or 90.
  @$pb.TagNumber(2)
  $core.int get days => $_getIZ(1);
  @$pb.TagNumber(2)
  set days($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDays() => $_has(1);
  @$pb.TagNumber(2)
  void clearDays() => $_clearField(2);
}

class CreateRecordShareLinkResponse extends $pb.GeneratedMessage {
  factory CreateRecordShareLinkResponse({
    $core.String? linkId,
    $core.String? token,
  }) {
    final result = CreateRecordShareLinkResponse._();
    if (linkId != null) result.linkId = linkId;
    if (token != null) result.token = token;
    return result;
  }

  CreateRecordShareLinkResponse._();

  factory CreateRecordShareLinkResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateRecordShareLinkResponse()..mergeFromBuffer(data, registry);
  factory CreateRecordShareLinkResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateRecordShareLinkResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateRecordShareLinkResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: CreateRecordShareLinkResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'linkId')
    ..aOS(2, _omitFieldNames ? '' : 'token')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateRecordShareLinkResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateRecordShareLinkResponse copyWith(
          void Function(CreateRecordShareLinkResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CreateRecordShareLinkResponse))
          as CreateRecordShareLinkResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateRecordShareLinkResponse() / CreateRecordShareLinkResponse.new instead')
  static CreateRecordShareLinkResponse create() =>
      CreateRecordShareLinkResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateRecordShareLinkResponse._();
  @$core.override
  CreateRecordShareLinkResponse createEmptyInstance() =>
      CreateRecordShareLinkResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateRecordShareLinkResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateRecordShareLinkResponse>(
          CreateRecordShareLinkResponse.$_createMessage);
  static CreateRecordShareLinkResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get linkId => $_getSZ(0);
  @$pb.TagNumber(1)
  set linkId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLinkId() => $_has(0);
  @$pb.TagNumber(1)
  void clearLinkId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get token => $_getSZ(1);
  @$pb.TagNumber(2)
  set token($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearToken() => $_clearField(2);
}

class RevokeRecordShareLinkRequest extends $pb.GeneratedMessage {
  factory RevokeRecordShareLinkRequest({
    $core.String? linkId,
  }) {
    final result = RevokeRecordShareLinkRequest._();
    if (linkId != null) result.linkId = linkId;
    return result;
  }

  RevokeRecordShareLinkRequest._();

  factory RevokeRecordShareLinkRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeRecordShareLinkRequest()..mergeFromBuffer(data, registry);
  factory RevokeRecordShareLinkRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeRecordShareLinkRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RevokeRecordShareLinkRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RevokeRecordShareLinkRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'linkId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeRecordShareLinkRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeRecordShareLinkRequest copyWith(
          void Function(RevokeRecordShareLinkRequest) updates) =>
      super.copyWith(
              (message) => updates(message as RevokeRecordShareLinkRequest))
          as RevokeRecordShareLinkRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RevokeRecordShareLinkRequest() / RevokeRecordShareLinkRequest.new instead')
  static RevokeRecordShareLinkRequest create() =>
      RevokeRecordShareLinkRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      RevokeRecordShareLinkRequest._();
  @$core.override
  RevokeRecordShareLinkRequest createEmptyInstance() =>
      RevokeRecordShareLinkRequest._();
  @$core.pragma('dart2js:noInline')
  static RevokeRecordShareLinkRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RevokeRecordShareLinkRequest>(
          RevokeRecordShareLinkRequest.$_createMessage);
  static RevokeRecordShareLinkRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get linkId => $_getSZ(0);
  @$pb.TagNumber(1)
  set linkId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLinkId() => $_has(0);
  @$pb.TagNumber(1)
  void clearLinkId() => $_clearField(1);
}

class RevokeRecordShareLinkResponse extends $pb.GeneratedMessage {
  factory RevokeRecordShareLinkResponse() => RevokeRecordShareLinkResponse._();

  RevokeRecordShareLinkResponse._();

  factory RevokeRecordShareLinkResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeRecordShareLinkResponse()..mergeFromBuffer(data, registry);
  factory RevokeRecordShareLinkResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeRecordShareLinkResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RevokeRecordShareLinkResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RevokeRecordShareLinkResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeRecordShareLinkResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeRecordShareLinkResponse copyWith(
          void Function(RevokeRecordShareLinkResponse) updates) =>
      super.copyWith(
              (message) => updates(message as RevokeRecordShareLinkResponse))
          as RevokeRecordShareLinkResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RevokeRecordShareLinkResponse() / RevokeRecordShareLinkResponse.new instead')
  static RevokeRecordShareLinkResponse create() =>
      RevokeRecordShareLinkResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RevokeRecordShareLinkResponse._();
  @$core.override
  RevokeRecordShareLinkResponse createEmptyInstance() =>
      RevokeRecordShareLinkResponse._();
  @$core.pragma('dart2js:noInline')
  static RevokeRecordShareLinkResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RevokeRecordShareLinkResponse>(
          RevokeRecordShareLinkResponse.$_createMessage);
  static RevokeRecordShareLinkResponse? _defaultInstance;
}

class OpenRecordShareRequest extends $pb.GeneratedMessage {
  factory OpenRecordShareRequest({
    $core.String? token,
    $core.String? viewerKey,
  }) {
    final result = OpenRecordShareRequest._();
    if (token != null) result.token = token;
    if (viewerKey != null) result.viewerKey = viewerKey;
    return result;
  }

  OpenRecordShareRequest._();

  factory OpenRecordShareRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenRecordShareRequest()..mergeFromBuffer(data, registry);
  factory OpenRecordShareRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenRecordShareRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpenRecordShareRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: OpenRecordShareRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'token')
    ..aOS(2, _omitFieldNames ? '' : 'viewerKey')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenRecordShareRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenRecordShareRequest copyWith(
          void Function(OpenRecordShareRequest) updates) =>
      super.copyWith((message) => updates(message as OpenRecordShareRequest))
          as OpenRecordShareRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpenRecordShareRequest() / OpenRecordShareRequest.new instead')
  static OpenRecordShareRequest create() => OpenRecordShareRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpenRecordShareRequest._();
  @$core.override
  OpenRecordShareRequest createEmptyInstance() => OpenRecordShareRequest._();
  @$core.pragma('dart2js:noInline')
  static OpenRecordShareRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpenRecordShareRequest>(
          OpenRecordShareRequest.$_createMessage);
  static OpenRecordShareRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get token => $_getSZ(0);
  @$pb.TagNumber(1)
  set token($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearToken() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get viewerKey => $_getSZ(1);
  @$pb.TagNumber(2)
  set viewerKey($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasViewerKey() => $_has(1);
  @$pb.TagNumber(2)
  void clearViewerKey() => $_clearField(2);
}

class OpenRecordShareResponse extends $pb.GeneratedMessage {
  factory OpenRecordShareResponse({
    $core.String? json,
  }) {
    final result = OpenRecordShareResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpenRecordShareResponse._();

  factory OpenRecordShareResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenRecordShareResponse()..mergeFromBuffer(data, registry);
  factory OpenRecordShareResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenRecordShareResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpenRecordShareResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: OpenRecordShareResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenRecordShareResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenRecordShareResponse copyWith(
          void Function(OpenRecordShareResponse) updates) =>
      super.copyWith((message) => updates(message as OpenRecordShareResponse))
          as OpenRecordShareResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpenRecordShareResponse() / OpenRecordShareResponse.new instead')
  static OpenRecordShareResponse create() => OpenRecordShareResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpenRecordShareResponse._();
  @$core.override
  OpenRecordShareResponse createEmptyInstance() => OpenRecordShareResponse._();
  @$core.pragma('dart2js:noInline')
  static OpenRecordShareResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpenRecordShareResponse>(
          OpenRecordShareResponse.$_createMessage);
  static OpenRecordShareResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class RecordHighlightsRequest extends $pb.GeneratedMessage {
  factory RecordHighlightsRequest({
    $core.String? userId,
  }) {
    final result = RecordHighlightsRequest._();
    if (userId != null) result.userId = userId;
    return result;
  }

  RecordHighlightsRequest._();

  factory RecordHighlightsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordHighlightsRequest()..mergeFromBuffer(data, registry);
  factory RecordHighlightsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordHighlightsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordHighlightsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RecordHighlightsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordHighlightsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordHighlightsRequest copyWith(
          void Function(RecordHighlightsRequest) updates) =>
      super.copyWith((message) => updates(message as RecordHighlightsRequest))
          as RecordHighlightsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordHighlightsRequest() / RecordHighlightsRequest.new instead')
  static RecordHighlightsRequest create() => RecordHighlightsRequest._();
  static $pb.GeneratedMessage $_createMessage() => RecordHighlightsRequest._();
  @$core.override
  RecordHighlightsRequest createEmptyInstance() => RecordHighlightsRequest._();
  @$core.pragma('dart2js:noInline')
  static RecordHighlightsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordHighlightsRequest>(
          RecordHighlightsRequest.$_createMessage);
  static RecordHighlightsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class RecordHighlightsResponse extends $pb.GeneratedMessage {
  factory RecordHighlightsResponse({
    $core.String? json,
  }) {
    final result = RecordHighlightsResponse._();
    if (json != null) result.json = json;
    return result;
  }

  RecordHighlightsResponse._();

  factory RecordHighlightsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordHighlightsResponse()..mergeFromBuffer(data, registry);
  factory RecordHighlightsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordHighlightsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordHighlightsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RecordHighlightsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordHighlightsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordHighlightsResponse copyWith(
          void Function(RecordHighlightsResponse) updates) =>
      super.copyWith((message) => updates(message as RecordHighlightsResponse))
          as RecordHighlightsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordHighlightsResponse() / RecordHighlightsResponse.new instead')
  static RecordHighlightsResponse create() => RecordHighlightsResponse._();
  static $pb.GeneratedMessage $_createMessage() => RecordHighlightsResponse._();
  @$core.override
  RecordHighlightsResponse createEmptyInstance() =>
      RecordHighlightsResponse._();
  @$core.pragma('dart2js:noInline')
  static RecordHighlightsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordHighlightsResponse>(
          RecordHighlightsResponse.$_createMessage);
  static RecordHighlightsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class RecordWaitingRequest extends $pb.GeneratedMessage {
  factory RecordWaitingRequest() => RecordWaitingRequest._();

  RecordWaitingRequest._();

  factory RecordWaitingRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordWaitingRequest()..mergeFromBuffer(data, registry);
  factory RecordWaitingRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordWaitingRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordWaitingRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RecordWaitingRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordWaitingRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordWaitingRequest copyWith(void Function(RecordWaitingRequest) updates) =>
      super.copyWith((message) => updates(message as RecordWaitingRequest))
          as RecordWaitingRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordWaitingRequest() / RecordWaitingRequest.new instead')
  static RecordWaitingRequest create() => RecordWaitingRequest._();
  static $pb.GeneratedMessage $_createMessage() => RecordWaitingRequest._();
  @$core.override
  RecordWaitingRequest createEmptyInstance() => RecordWaitingRequest._();
  @$core.pragma('dart2js:noInline')
  static RecordWaitingRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordWaitingRequest>(
          RecordWaitingRequest.$_createMessage);
  static RecordWaitingRequest? _defaultInstance;
}

class RecordWaitingResponse extends $pb.GeneratedMessage {
  factory RecordWaitingResponse({
    $core.int? count,
  }) {
    final result = RecordWaitingResponse._();
    if (count != null) result.count = count;
    return result;
  }

  RecordWaitingResponse._();

  factory RecordWaitingResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordWaitingResponse()..mergeFromBuffer(data, registry);
  factory RecordWaitingResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordWaitingResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordWaitingResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RecordWaitingResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'count')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordWaitingResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordWaitingResponse copyWith(
          void Function(RecordWaitingResponse) updates) =>
      super.copyWith((message) => updates(message as RecordWaitingResponse))
          as RecordWaitingResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordWaitingResponse() / RecordWaitingResponse.new instead')
  static RecordWaitingResponse create() => RecordWaitingResponse._();
  static $pb.GeneratedMessage $_createMessage() => RecordWaitingResponse._();
  @$core.override
  RecordWaitingResponse createEmptyInstance() => RecordWaitingResponse._();
  @$core.pragma('dart2js:noInline')
  static RecordWaitingResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordWaitingResponse>(
          RecordWaitingResponse.$_createMessage);
  static RecordWaitingResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get count => $_getIZ(0);
  @$pb.TagNumber(1)
  set count($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCount() => $_has(0);
  @$pb.TagNumber(1)
  void clearCount() => $_clearField(1);
}

class ClaimRecordEntriesRequest extends $pb.GeneratedMessage {
  factory ClaimRecordEntriesRequest() => ClaimRecordEntriesRequest._();

  ClaimRecordEntriesRequest._();

  factory ClaimRecordEntriesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimRecordEntriesRequest()..mergeFromBuffer(data, registry);
  factory ClaimRecordEntriesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimRecordEntriesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClaimRecordEntriesRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: ClaimRecordEntriesRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimRecordEntriesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimRecordEntriesRequest copyWith(
          void Function(ClaimRecordEntriesRequest) updates) =>
      super.copyWith((message) => updates(message as ClaimRecordEntriesRequest))
          as ClaimRecordEntriesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ClaimRecordEntriesRequest() / ClaimRecordEntriesRequest.new instead')
  static ClaimRecordEntriesRequest create() => ClaimRecordEntriesRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ClaimRecordEntriesRequest._();
  @$core.override
  ClaimRecordEntriesRequest createEmptyInstance() =>
      ClaimRecordEntriesRequest._();
  @$core.pragma('dart2js:noInline')
  static ClaimRecordEntriesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClaimRecordEntriesRequest>(
          ClaimRecordEntriesRequest.$_createMessage);
  static ClaimRecordEntriesRequest? _defaultInstance;
}

class ClaimRecordEntriesResponse extends $pb.GeneratedMessage {
  factory ClaimRecordEntriesResponse({
    $core.int? claimed,
  }) {
    final result = ClaimRecordEntriesResponse._();
    if (claimed != null) result.claimed = claimed;
    return result;
  }

  ClaimRecordEntriesResponse._();

  factory ClaimRecordEntriesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimRecordEntriesResponse()..mergeFromBuffer(data, registry);
  factory ClaimRecordEntriesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimRecordEntriesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClaimRecordEntriesResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: ClaimRecordEntriesResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'claimed')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimRecordEntriesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimRecordEntriesResponse copyWith(
          void Function(ClaimRecordEntriesResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ClaimRecordEntriesResponse))
          as ClaimRecordEntriesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ClaimRecordEntriesResponse() / ClaimRecordEntriesResponse.new instead')
  static ClaimRecordEntriesResponse create() => ClaimRecordEntriesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ClaimRecordEntriesResponse._();
  @$core.override
  ClaimRecordEntriesResponse createEmptyInstance() =>
      ClaimRecordEntriesResponse._();
  @$core.pragma('dart2js:noInline')
  static ClaimRecordEntriesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClaimRecordEntriesResponse>(
          ClaimRecordEntriesResponse.$_createMessage);
  static ClaimRecordEntriesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get claimed => $_getIZ(0);
  @$pb.TagNumber(1)
  set claimed($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasClaimed() => $_has(0);
  @$pb.TagNumber(1)
  void clearClaimed() => $_clearField(1);
}

class SaveCvActivitiesRequest extends $pb.GeneratedMessage {
  factory SaveCvActivitiesRequest({
    $core.Iterable<$core.String>? entryIds,
  }) {
    final result = SaveCvActivitiesRequest._();
    if (entryIds != null) result.entryIds.addAll(entryIds);
    return result;
  }

  SaveCvActivitiesRequest._();

  factory SaveCvActivitiesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveCvActivitiesRequest()..mergeFromBuffer(data, registry);
  factory SaveCvActivitiesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveCvActivitiesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveCvActivitiesRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: SaveCvActivitiesRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'entryIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveCvActivitiesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveCvActivitiesRequest copyWith(
          void Function(SaveCvActivitiesRequest) updates) =>
      super.copyWith((message) => updates(message as SaveCvActivitiesRequest))
          as SaveCvActivitiesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveCvActivitiesRequest() / SaveCvActivitiesRequest.new instead')
  static SaveCvActivitiesRequest create() => SaveCvActivitiesRequest._();
  static $pb.GeneratedMessage $_createMessage() => SaveCvActivitiesRequest._();
  @$core.override
  SaveCvActivitiesRequest createEmptyInstance() => SaveCvActivitiesRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveCvActivitiesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveCvActivitiesRequest>(
          SaveCvActivitiesRequest.$_createMessage);
  static SaveCvActivitiesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get entryIds => $_getList(0);
}

class SaveCvActivitiesResponse extends $pb.GeneratedMessage {
  factory SaveCvActivitiesResponse() => SaveCvActivitiesResponse._();

  SaveCvActivitiesResponse._();

  factory SaveCvActivitiesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveCvActivitiesResponse()..mergeFromBuffer(data, registry);
  factory SaveCvActivitiesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveCvActivitiesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveCvActivitiesResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: SaveCvActivitiesResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveCvActivitiesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveCvActivitiesResponse copyWith(
          void Function(SaveCvActivitiesResponse) updates) =>
      super.copyWith((message) => updates(message as SaveCvActivitiesResponse))
          as SaveCvActivitiesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveCvActivitiesResponse() / SaveCvActivitiesResponse.new instead')
  static SaveCvActivitiesResponse create() => SaveCvActivitiesResponse._();
  static $pb.GeneratedMessage $_createMessage() => SaveCvActivitiesResponse._();
  @$core.override
  SaveCvActivitiesResponse createEmptyInstance() =>
      SaveCvActivitiesResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveCvActivitiesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveCvActivitiesResponse>(
          SaveCvActivitiesResponse.$_createMessage);
  static SaveCvActivitiesResponse? _defaultInstance;
}

class CvActivityOptionsRequest extends $pb.GeneratedMessage {
  factory CvActivityOptionsRequest() => CvActivityOptionsRequest._();

  CvActivityOptionsRequest._();

  factory CvActivityOptionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CvActivityOptionsRequest()..mergeFromBuffer(data, registry);
  factory CvActivityOptionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CvActivityOptionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CvActivityOptionsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: CvActivityOptionsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CvActivityOptionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CvActivityOptionsRequest copyWith(
          void Function(CvActivityOptionsRequest) updates) =>
      super.copyWith((message) => updates(message as CvActivityOptionsRequest))
          as CvActivityOptionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CvActivityOptionsRequest() / CvActivityOptionsRequest.new instead')
  static CvActivityOptionsRequest create() => CvActivityOptionsRequest._();
  static $pb.GeneratedMessage $_createMessage() => CvActivityOptionsRequest._();
  @$core.override
  CvActivityOptionsRequest createEmptyInstance() =>
      CvActivityOptionsRequest._();
  @$core.pragma('dart2js:noInline')
  static CvActivityOptionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CvActivityOptionsRequest>(
          CvActivityOptionsRequest.$_createMessage);
  static CvActivityOptionsRequest? _defaultInstance;
}

class CvActivityOptionsResponse extends $pb.GeneratedMessage {
  factory CvActivityOptionsResponse({
    $core.String? json,
  }) {
    final result = CvActivityOptionsResponse._();
    if (json != null) result.json = json;
    return result;
  }

  CvActivityOptionsResponse._();

  factory CvActivityOptionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CvActivityOptionsResponse()..mergeFromBuffer(data, registry);
  factory CvActivityOptionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CvActivityOptionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CvActivityOptionsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: CvActivityOptionsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CvActivityOptionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CvActivityOptionsResponse copyWith(
          void Function(CvActivityOptionsResponse) updates) =>
      super.copyWith((message) => updates(message as CvActivityOptionsResponse))
          as CvActivityOptionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CvActivityOptionsResponse() / CvActivityOptionsResponse.new instead')
  static CvActivityOptionsResponse create() => CvActivityOptionsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CvActivityOptionsResponse._();
  @$core.override
  CvActivityOptionsResponse createEmptyInstance() =>
      CvActivityOptionsResponse._();
  @$core.pragma('dart2js:noInline')
  static CvActivityOptionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CvActivityOptionsResponse>(
          CvActivityOptionsResponse.$_createMessage);
  static CvActivityOptionsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class MyEntriesRequest extends $pb.GeneratedMessage {
  factory MyEntriesRequest({
    $core.Iterable<$core.String>? entryIds,
    $core.Iterable<$core.String>? sourceIds,
  }) {
    final result = MyEntriesRequest._();
    if (entryIds != null) result.entryIds.addAll(entryIds);
    if (sourceIds != null) result.sourceIds.addAll(sourceIds);
    return result;
  }

  MyEntriesRequest._();

  factory MyEntriesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyEntriesRequest()..mergeFromBuffer(data, registry);
  factory MyEntriesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyEntriesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyEntriesRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: MyEntriesRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'entryIds')
    ..pPS(2, _omitFieldNames ? '' : 'sourceIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyEntriesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyEntriesRequest copyWith(void Function(MyEntriesRequest) updates) =>
      super.copyWith((message) => updates(message as MyEntriesRequest))
          as MyEntriesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyEntriesRequest() / MyEntriesRequest.new instead')
  static MyEntriesRequest create() => MyEntriesRequest._();
  static $pb.GeneratedMessage $_createMessage() => MyEntriesRequest._();
  @$core.override
  MyEntriesRequest createEmptyInstance() => MyEntriesRequest._();
  @$core.pragma('dart2js:noInline')
  static MyEntriesRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyEntriesRequest>(
          MyEntriesRequest.$_createMessage);
  static MyEntriesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get entryIds => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get sourceIds => $_getList(1);
}

class MyEntriesResponse_Entry extends $pb.GeneratedMessage {
  factory MyEntriesResponse_Entry({
    $core.String? id,
    $core.String? kind,
    $core.String? sourceId,
    $core.String? title,
    $core.String? issuerName,
    $core.String? line,
    $core.String? code,
    $core.String? status,
  }) {
    final result = MyEntriesResponse_Entry._();
    if (id != null) result.id = id;
    if (kind != null) result.kind = kind;
    if (sourceId != null) result.sourceId = sourceId;
    if (title != null) result.title = title;
    if (issuerName != null) result.issuerName = issuerName;
    if (line != null) result.line = line;
    if (code != null) result.code = code;
    if (status != null) result.status = status;
    return result;
  }

  MyEntriesResponse_Entry._();

  factory MyEntriesResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyEntriesResponse_Entry()..mergeFromBuffer(data, registry);
  factory MyEntriesResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyEntriesResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyEntriesResponse.Entry',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: MyEntriesResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'kind')
    ..aOS(3, _omitFieldNames ? '' : 'sourceId')
    ..aOS(4, _omitFieldNames ? '' : 'title')
    ..aOS(5, _omitFieldNames ? '' : 'issuerName')
    ..aOS(6, _omitFieldNames ? '' : 'line')
    ..aOS(7, _omitFieldNames ? '' : 'code')
    ..aOS(8, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyEntriesResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyEntriesResponse_Entry copyWith(
          void Function(MyEntriesResponse_Entry) updates) =>
      super.copyWith((message) => updates(message as MyEntriesResponse_Entry))
          as MyEntriesResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyEntriesResponse_Entry() / MyEntriesResponse_Entry.new instead')
  static MyEntriesResponse_Entry create() => MyEntriesResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() => MyEntriesResponse_Entry._();
  @$core.override
  MyEntriesResponse_Entry createEmptyInstance() => MyEntriesResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static MyEntriesResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyEntriesResponse_Entry>(
          MyEntriesResponse_Entry.$_createMessage);
  static MyEntriesResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get kind => $_getSZ(1);
  @$pb.TagNumber(2)
  set kind($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasKind() => $_has(1);
  @$pb.TagNumber(2)
  void clearKind() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get sourceId => $_getSZ(2);
  @$pb.TagNumber(3)
  set sourceId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSourceId() => $_has(2);
  @$pb.TagNumber(3)
  void clearSourceId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get title => $_getSZ(3);
  @$pb.TagNumber(4)
  set title($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTitle() => $_has(3);
  @$pb.TagNumber(4)
  void clearTitle() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get issuerName => $_getSZ(4);
  @$pb.TagNumber(5)
  set issuerName($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIssuerName() => $_has(4);
  @$pb.TagNumber(5)
  void clearIssuerName() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get line => $_getSZ(5);
  @$pb.TagNumber(6)
  set line($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasLine() => $_has(5);
  @$pb.TagNumber(6)
  void clearLine() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get code => $_getSZ(6);
  @$pb.TagNumber(7)
  set code($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCode() => $_has(6);
  @$pb.TagNumber(7)
  void clearCode() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get status => $_getSZ(7);
  @$pb.TagNumber(8)
  set status($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasStatus() => $_has(7);
  @$pb.TagNumber(8)
  void clearStatus() => $_clearField(8);
}

class MyEntriesResponse extends $pb.GeneratedMessage {
  factory MyEntriesResponse({
    $core.Iterable<MyEntriesResponse_Entry>? entries,
  }) {
    final result = MyEntriesResponse._();
    if (entries != null) result.entries.addAll(entries);
    return result;
  }

  MyEntriesResponse._();

  factory MyEntriesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyEntriesResponse()..mergeFromBuffer(data, registry);
  factory MyEntriesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyEntriesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyEntriesResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: MyEntriesResponse.$_createMessage)
    ..pPM<MyEntriesResponse_Entry>(1, _omitFieldNames ? '' : 'entries',
        subBuilder: MyEntriesResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyEntriesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyEntriesResponse copyWith(void Function(MyEntriesResponse) updates) =>
      super.copyWith((message) => updates(message as MyEntriesResponse))
          as MyEntriesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyEntriesResponse() / MyEntriesResponse.new instead')
  static MyEntriesResponse create() => MyEntriesResponse._();
  static $pb.GeneratedMessage $_createMessage() => MyEntriesResponse._();
  @$core.override
  MyEntriesResponse createEmptyInstance() => MyEntriesResponse._();
  @$core.pragma('dart2js:noInline')
  static MyEntriesResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyEntriesResponse>(
          MyEntriesResponse.$_createMessage);
  static MyEntriesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<MyEntriesResponse_Entry> get entries => $_getList(0);
}

class RecordPdfExportRequest extends $pb.GeneratedMessage {
  factory RecordPdfExportRequest({
    $core.String? exportId,
    $core.String? kind,
    $core.String? entryId,
    $core.Iterable<$core.String>? codes,
    $core.String? pdfHash,
    $core.int? bytes,
    $core.String? mac,
  }) {
    final result = RecordPdfExportRequest._();
    if (exportId != null) result.exportId = exportId;
    if (kind != null) result.kind = kind;
    if (entryId != null) result.entryId = entryId;
    if (codes != null) result.codes.addAll(codes);
    if (pdfHash != null) result.pdfHash = pdfHash;
    if (bytes != null) result.bytes = bytes;
    if (mac != null) result.mac = mac;
    return result;
  }

  RecordPdfExportRequest._();

  factory RecordPdfExportRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordPdfExportRequest()..mergeFromBuffer(data, registry);
  factory RecordPdfExportRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordPdfExportRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordPdfExportRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RecordPdfExportRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'exportId')
    ..aOS(2, _omitFieldNames ? '' : 'kind')
    ..aOS(3, _omitFieldNames ? '' : 'entryId')
    ..pPS(4, _omitFieldNames ? '' : 'codes')
    ..aOS(5, _omitFieldNames ? '' : 'pdfHash')
    ..aI(6, _omitFieldNames ? '' : 'bytes')
    ..aOS(7, _omitFieldNames ? '' : 'mac')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordPdfExportRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordPdfExportRequest copyWith(
          void Function(RecordPdfExportRequest) updates) =>
      super.copyWith((message) => updates(message as RecordPdfExportRequest))
          as RecordPdfExportRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordPdfExportRequest() / RecordPdfExportRequest.new instead')
  static RecordPdfExportRequest create() => RecordPdfExportRequest._();
  static $pb.GeneratedMessage $_createMessage() => RecordPdfExportRequest._();
  @$core.override
  RecordPdfExportRequest createEmptyInstance() => RecordPdfExportRequest._();
  @$core.pragma('dart2js:noInline')
  static RecordPdfExportRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordPdfExportRequest>(
          RecordPdfExportRequest.$_createMessage);
  static RecordPdfExportRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get exportId => $_getSZ(0);
  @$pb.TagNumber(1)
  set exportId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasExportId() => $_has(0);
  @$pb.TagNumber(1)
  void clearExportId() => $_clearField(1);

  /// certificate | transcript.
  @$pb.TagNumber(2)
  $core.String get kind => $_getSZ(1);
  @$pb.TagNumber(2)
  set kind($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasKind() => $_has(1);
  @$pb.TagNumber(2)
  void clearKind() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get entryId => $_getSZ(2);
  @$pb.TagNumber(3)
  set entryId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEntryId() => $_has(2);
  @$pb.TagNumber(3)
  void clearEntryId() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get codes => $_getList(3);

  @$pb.TagNumber(5)
  $core.String get pdfHash => $_getSZ(4);
  @$pb.TagNumber(5)
  set pdfHash($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPdfHash() => $_has(4);
  @$pb.TagNumber(5)
  void clearPdfHash() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get bytes => $_getIZ(5);
  @$pb.TagNumber(6)
  set bytes($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasBytes() => $_has(5);
  @$pb.TagNumber(6)
  void clearBytes() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get mac => $_getSZ(6);
  @$pb.TagNumber(7)
  set mac($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasMac() => $_has(6);
  @$pb.TagNumber(7)
  void clearMac() => $_clearField(7);
}

class RecordPdfExportResponse extends $pb.GeneratedMessage {
  factory RecordPdfExportResponse() => RecordPdfExportResponse._();

  RecordPdfExportResponse._();

  factory RecordPdfExportResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordPdfExportResponse()..mergeFromBuffer(data, registry);
  factory RecordPdfExportResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordPdfExportResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordPdfExportResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RecordPdfExportResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordPdfExportResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordPdfExportResponse copyWith(
          void Function(RecordPdfExportResponse) updates) =>
      super.copyWith((message) => updates(message as RecordPdfExportResponse))
          as RecordPdfExportResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordPdfExportResponse() / RecordPdfExportResponse.new instead')
  static RecordPdfExportResponse create() => RecordPdfExportResponse._();
  static $pb.GeneratedMessage $_createMessage() => RecordPdfExportResponse._();
  @$core.override
  RecordPdfExportResponse createEmptyInstance() => RecordPdfExportResponse._();
  @$core.pragma('dart2js:noInline')
  static RecordPdfExportResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordPdfExportResponse>(
          RecordPdfExportResponse.$_createMessage);
  static RecordPdfExportResponse? _defaultInstance;
}

class VerifyRecordEntryRequest extends $pb.GeneratedMessage {
  factory VerifyRecordEntryRequest({
    $core.String? code,
  }) {
    final result = VerifyRecordEntryRequest._();
    if (code != null) result.code = code;
    return result;
  }

  VerifyRecordEntryRequest._();

  factory VerifyRecordEntryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyRecordEntryRequest()..mergeFromBuffer(data, registry);
  factory VerifyRecordEntryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyRecordEntryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifyRecordEntryRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: VerifyRecordEntryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyRecordEntryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyRecordEntryRequest copyWith(
          void Function(VerifyRecordEntryRequest) updates) =>
      super.copyWith((message) => updates(message as VerifyRecordEntryRequest))
          as VerifyRecordEntryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VerifyRecordEntryRequest() / VerifyRecordEntryRequest.new instead')
  static VerifyRecordEntryRequest create() => VerifyRecordEntryRequest._();
  static $pb.GeneratedMessage $_createMessage() => VerifyRecordEntryRequest._();
  @$core.override
  VerifyRecordEntryRequest createEmptyInstance() =>
      VerifyRecordEntryRequest._();
  @$core.pragma('dart2js:noInline')
  static VerifyRecordEntryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VerifyRecordEntryRequest>(
          VerifyRecordEntryRequest.$_createMessage);
  static VerifyRecordEntryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);
}

class VerifyRecordEntryResponse extends $pb.GeneratedMessage {
  factory VerifyRecordEntryResponse({
    $core.String? json,
  }) {
    final result = VerifyRecordEntryResponse._();
    if (json != null) result.json = json;
    return result;
  }

  VerifyRecordEntryResponse._();

  factory VerifyRecordEntryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyRecordEntryResponse()..mergeFromBuffer(data, registry);
  factory VerifyRecordEntryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyRecordEntryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifyRecordEntryResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: VerifyRecordEntryResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyRecordEntryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyRecordEntryResponse copyWith(
          void Function(VerifyRecordEntryResponse) updates) =>
      super.copyWith((message) => updates(message as VerifyRecordEntryResponse))
          as VerifyRecordEntryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VerifyRecordEntryResponse() / VerifyRecordEntryResponse.new instead')
  static VerifyRecordEntryResponse create() => VerifyRecordEntryResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      VerifyRecordEntryResponse._();
  @$core.override
  VerifyRecordEntryResponse createEmptyInstance() =>
      VerifyRecordEntryResponse._();
  @$core.pragma('dart2js:noInline')
  static VerifyRecordEntryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VerifyRecordEntryResponse>(
          VerifyRecordEntryResponse.$_createMessage);
  static VerifyRecordEntryResponse? _defaultInstance;

  /// Empty when no sealed, superseded or revoked entry has the code.
  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class VerifyRecordTranscriptRequest extends $pb.GeneratedMessage {
  factory VerifyRecordTranscriptRequest({
    $core.String? exportId,
  }) {
    final result = VerifyRecordTranscriptRequest._();
    if (exportId != null) result.exportId = exportId;
    return result;
  }

  VerifyRecordTranscriptRequest._();

  factory VerifyRecordTranscriptRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyRecordTranscriptRequest()..mergeFromBuffer(data, registry);
  factory VerifyRecordTranscriptRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyRecordTranscriptRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifyRecordTranscriptRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: VerifyRecordTranscriptRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'exportId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyRecordTranscriptRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyRecordTranscriptRequest copyWith(
          void Function(VerifyRecordTranscriptRequest) updates) =>
      super.copyWith(
              (message) => updates(message as VerifyRecordTranscriptRequest))
          as VerifyRecordTranscriptRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VerifyRecordTranscriptRequest() / VerifyRecordTranscriptRequest.new instead')
  static VerifyRecordTranscriptRequest create() =>
      VerifyRecordTranscriptRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      VerifyRecordTranscriptRequest._();
  @$core.override
  VerifyRecordTranscriptRequest createEmptyInstance() =>
      VerifyRecordTranscriptRequest._();
  @$core.pragma('dart2js:noInline')
  static VerifyRecordTranscriptRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VerifyRecordTranscriptRequest>(
          VerifyRecordTranscriptRequest.$_createMessage);
  static VerifyRecordTranscriptRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get exportId => $_getSZ(0);
  @$pb.TagNumber(1)
  set exportId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasExportId() => $_has(0);
  @$pb.TagNumber(1)
  void clearExportId() => $_clearField(1);
}

class VerifyRecordTranscriptResponse extends $pb.GeneratedMessage {
  factory VerifyRecordTranscriptResponse({
    $core.String? json,
  }) {
    final result = VerifyRecordTranscriptResponse._();
    if (json != null) result.json = json;
    return result;
  }

  VerifyRecordTranscriptResponse._();

  factory VerifyRecordTranscriptResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyRecordTranscriptResponse()..mergeFromBuffer(data, registry);
  factory VerifyRecordTranscriptResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyRecordTranscriptResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifyRecordTranscriptResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: VerifyRecordTranscriptResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyRecordTranscriptResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyRecordTranscriptResponse copyWith(
          void Function(VerifyRecordTranscriptResponse) updates) =>
      super.copyWith(
              (message) => updates(message as VerifyRecordTranscriptResponse))
          as VerifyRecordTranscriptResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VerifyRecordTranscriptResponse() / VerifyRecordTranscriptResponse.new instead')
  static VerifyRecordTranscriptResponse create() =>
      VerifyRecordTranscriptResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      VerifyRecordTranscriptResponse._();
  @$core.override
  VerifyRecordTranscriptResponse createEmptyInstance() =>
      VerifyRecordTranscriptResponse._();
  @$core.pragma('dart2js:noInline')
  static VerifyRecordTranscriptResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VerifyRecordTranscriptResponse>(
          VerifyRecordTranscriptResponse.$_createMessage);
  static VerifyRecordTranscriptResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class SocietyRecordPageRequest extends $pb.GeneratedMessage {
  factory SocietyRecordPageRequest({
    $core.String? societyId,
  }) {
    final result = SocietyRecordPageRequest._();
    if (societyId != null) result.societyId = societyId;
    return result;
  }

  SocietyRecordPageRequest._();

  factory SocietyRecordPageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyRecordPageRequest()..mergeFromBuffer(data, registry);
  factory SocietyRecordPageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyRecordPageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyRecordPageRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: SocietyRecordPageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyRecordPageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyRecordPageRequest copyWith(
          void Function(SocietyRecordPageRequest) updates) =>
      super.copyWith((message) => updates(message as SocietyRecordPageRequest))
          as SocietyRecordPageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SocietyRecordPageRequest() / SocietyRecordPageRequest.new instead')
  static SocietyRecordPageRequest create() => SocietyRecordPageRequest._();
  static $pb.GeneratedMessage $_createMessage() => SocietyRecordPageRequest._();
  @$core.override
  SocietyRecordPageRequest createEmptyInstance() =>
      SocietyRecordPageRequest._();
  @$core.pragma('dart2js:noInline')
  static SocietyRecordPageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyRecordPageRequest>(
          SocietyRecordPageRequest.$_createMessage);
  static SocietyRecordPageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);
}

class SocietyRecordPageResponse extends $pb.GeneratedMessage {
  factory SocietyRecordPageResponse({
    $core.String? json,
  }) {
    final result = SocietyRecordPageResponse._();
    if (json != null) result.json = json;
    return result;
  }

  SocietyRecordPageResponse._();

  factory SocietyRecordPageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyRecordPageResponse()..mergeFromBuffer(data, registry);
  factory SocietyRecordPageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyRecordPageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyRecordPageResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: SocietyRecordPageResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyRecordPageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyRecordPageResponse copyWith(
          void Function(SocietyRecordPageResponse) updates) =>
      super.copyWith((message) => updates(message as SocietyRecordPageResponse))
          as SocietyRecordPageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SocietyRecordPageResponse() / SocietyRecordPageResponse.new instead')
  static SocietyRecordPageResponse create() => SocietyRecordPageResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SocietyRecordPageResponse._();
  @$core.override
  SocietyRecordPageResponse createEmptyInstance() =>
      SocietyRecordPageResponse._();
  @$core.pragma('dart2js:noInline')
  static SocietyRecordPageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyRecordPageResponse>(
          SocietyRecordPageResponse.$_createMessage);
  static SocietyRecordPageResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class ConfirmRecordEntryRequest extends $pb.GeneratedMessage {
  factory ConfirmRecordEntryRequest({
    $core.String? entryId,
  }) {
    final result = ConfirmRecordEntryRequest._();
    if (entryId != null) result.entryId = entryId;
    return result;
  }

  ConfirmRecordEntryRequest._();

  factory ConfirmRecordEntryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmRecordEntryRequest()..mergeFromBuffer(data, registry);
  factory ConfirmRecordEntryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmRecordEntryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmRecordEntryRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: ConfirmRecordEntryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'entryId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmRecordEntryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmRecordEntryRequest copyWith(
          void Function(ConfirmRecordEntryRequest) updates) =>
      super.copyWith((message) => updates(message as ConfirmRecordEntryRequest))
          as ConfirmRecordEntryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmRecordEntryRequest() / ConfirmRecordEntryRequest.new instead')
  static ConfirmRecordEntryRequest create() => ConfirmRecordEntryRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfirmRecordEntryRequest._();
  @$core.override
  ConfirmRecordEntryRequest createEmptyInstance() =>
      ConfirmRecordEntryRequest._();
  @$core.pragma('dart2js:noInline')
  static ConfirmRecordEntryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmRecordEntryRequest>(
          ConfirmRecordEntryRequest.$_createMessage);
  static ConfirmRecordEntryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get entryId => $_getSZ(0);
  @$pb.TagNumber(1)
  set entryId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEntryId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEntryId() => $_clearField(1);
}

class ConfirmRecordEntryResponse extends $pb.GeneratedMessage {
  factory ConfirmRecordEntryResponse() => ConfirmRecordEntryResponse._();

  ConfirmRecordEntryResponse._();

  factory ConfirmRecordEntryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmRecordEntryResponse()..mergeFromBuffer(data, registry);
  factory ConfirmRecordEntryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmRecordEntryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmRecordEntryResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: ConfirmRecordEntryResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmRecordEntryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmRecordEntryResponse copyWith(
          void Function(ConfirmRecordEntryResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ConfirmRecordEntryResponse))
          as ConfirmRecordEntryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmRecordEntryResponse() / ConfirmRecordEntryResponse.new instead')
  static ConfirmRecordEntryResponse create() => ConfirmRecordEntryResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfirmRecordEntryResponse._();
  @$core.override
  ConfirmRecordEntryResponse createEmptyInstance() =>
      ConfirmRecordEntryResponse._();
  @$core.pragma('dart2js:noInline')
  static ConfirmRecordEntryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmRecordEntryResponse>(
          ConfirmRecordEntryResponse.$_createMessage);
  static ConfirmRecordEntryResponse? _defaultInstance;
}

class CorrectRecordEntryRequest extends $pb.GeneratedMessage {
  factory CorrectRecordEntryRequest({
    $core.String? entryId,
    $core.String? title,
    $core.String? line,
    $core.int? place,
    $core.double? hours,
    $core.String? note,
  }) {
    final result = CorrectRecordEntryRequest._();
    if (entryId != null) result.entryId = entryId;
    if (title != null) result.title = title;
    if (line != null) result.line = line;
    if (place != null) result.place = place;
    if (hours != null) result.hours = hours;
    if (note != null) result.note = note;
    return result;
  }

  CorrectRecordEntryRequest._();

  factory CorrectRecordEntryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CorrectRecordEntryRequest()..mergeFromBuffer(data, registry);
  factory CorrectRecordEntryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CorrectRecordEntryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CorrectRecordEntryRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: CorrectRecordEntryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'entryId')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'line')
    ..aI(4, _omitFieldNames ? '' : 'place')
    ..aD(5, _omitFieldNames ? '' : 'hours')
    ..aOS(6, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CorrectRecordEntryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CorrectRecordEntryRequest copyWith(
          void Function(CorrectRecordEntryRequest) updates) =>
      super.copyWith((message) => updates(message as CorrectRecordEntryRequest))
          as CorrectRecordEntryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CorrectRecordEntryRequest() / CorrectRecordEntryRequest.new instead')
  static CorrectRecordEntryRequest create() => CorrectRecordEntryRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CorrectRecordEntryRequest._();
  @$core.override
  CorrectRecordEntryRequest createEmptyInstance() =>
      CorrectRecordEntryRequest._();
  @$core.pragma('dart2js:noInline')
  static CorrectRecordEntryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CorrectRecordEntryRequest>(
          CorrectRecordEntryRequest.$_createMessage);
  static CorrectRecordEntryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get entryId => $_getSZ(0);
  @$pb.TagNumber(1)
  set entryId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEntryId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEntryId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get line => $_getSZ(2);
  @$pb.TagNumber(3)
  set line($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLine() => $_has(2);
  @$pb.TagNumber(3)
  void clearLine() => $_clearField(3);

  /// Unset for unchanged.
  @$pb.TagNumber(4)
  $core.int get place => $_getIZ(3);
  @$pb.TagNumber(4)
  set place($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPlace() => $_has(3);
  @$pb.TagNumber(4)
  void clearPlace() => $_clearField(4);

  /// Unset for unchanged.
  @$pb.TagNumber(5)
  $core.double get hours => $_getN(4);
  @$pb.TagNumber(5)
  set hours($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasHours() => $_has(4);
  @$pb.TagNumber(5)
  void clearHours() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get note => $_getSZ(5);
  @$pb.TagNumber(6)
  set note($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasNote() => $_has(5);
  @$pb.TagNumber(6)
  void clearNote() => $_clearField(6);
}

class CorrectRecordEntryResponse extends $pb.GeneratedMessage {
  factory CorrectRecordEntryResponse({
    $core.String? entryId,
  }) {
    final result = CorrectRecordEntryResponse._();
    if (entryId != null) result.entryId = entryId;
    return result;
  }

  CorrectRecordEntryResponse._();

  factory CorrectRecordEntryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CorrectRecordEntryResponse()..mergeFromBuffer(data, registry);
  factory CorrectRecordEntryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CorrectRecordEntryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CorrectRecordEntryResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: CorrectRecordEntryResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'entryId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CorrectRecordEntryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CorrectRecordEntryResponse copyWith(
          void Function(CorrectRecordEntryResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CorrectRecordEntryResponse))
          as CorrectRecordEntryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CorrectRecordEntryResponse() / CorrectRecordEntryResponse.new instead')
  static CorrectRecordEntryResponse create() => CorrectRecordEntryResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CorrectRecordEntryResponse._();
  @$core.override
  CorrectRecordEntryResponse createEmptyInstance() =>
      CorrectRecordEntryResponse._();
  @$core.pragma('dart2js:noInline')
  static CorrectRecordEntryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CorrectRecordEntryResponse>(
          CorrectRecordEntryResponse.$_createMessage);
  static CorrectRecordEntryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get entryId => $_getSZ(0);
  @$pb.TagNumber(1)
  set entryId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEntryId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEntryId() => $_clearField(1);
}

class DeclineRecordMistakeRequest extends $pb.GeneratedMessage {
  factory DeclineRecordMistakeRequest({
    $core.String? correctionId,
    $core.String? note,
  }) {
    final result = DeclineRecordMistakeRequest._();
    if (correctionId != null) result.correctionId = correctionId;
    if (note != null) result.note = note;
    return result;
  }

  DeclineRecordMistakeRequest._();

  factory DeclineRecordMistakeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeclineRecordMistakeRequest()..mergeFromBuffer(data, registry);
  factory DeclineRecordMistakeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeclineRecordMistakeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeclineRecordMistakeRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: DeclineRecordMistakeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'correctionId')
    ..aOS(2, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeclineRecordMistakeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeclineRecordMistakeRequest copyWith(
          void Function(DeclineRecordMistakeRequest) updates) =>
      super.copyWith(
              (message) => updates(message as DeclineRecordMistakeRequest))
          as DeclineRecordMistakeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeclineRecordMistakeRequest() / DeclineRecordMistakeRequest.new instead')
  static DeclineRecordMistakeRequest create() =>
      DeclineRecordMistakeRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeclineRecordMistakeRequest._();
  @$core.override
  DeclineRecordMistakeRequest createEmptyInstance() =>
      DeclineRecordMistakeRequest._();
  @$core.pragma('dart2js:noInline')
  static DeclineRecordMistakeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeclineRecordMistakeRequest>(
          DeclineRecordMistakeRequest.$_createMessage);
  static DeclineRecordMistakeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get correctionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set correctionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCorrectionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCorrectionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get note => $_getSZ(1);
  @$pb.TagNumber(2)
  set note($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNote() => $_has(1);
  @$pb.TagNumber(2)
  void clearNote() => $_clearField(2);
}

class DeclineRecordMistakeResponse extends $pb.GeneratedMessage {
  factory DeclineRecordMistakeResponse() => DeclineRecordMistakeResponse._();

  DeclineRecordMistakeResponse._();

  factory DeclineRecordMistakeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeclineRecordMistakeResponse()..mergeFromBuffer(data, registry);
  factory DeclineRecordMistakeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeclineRecordMistakeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeclineRecordMistakeResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: DeclineRecordMistakeResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeclineRecordMistakeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeclineRecordMistakeResponse copyWith(
          void Function(DeclineRecordMistakeResponse) updates) =>
      super.copyWith(
              (message) => updates(message as DeclineRecordMistakeResponse))
          as DeclineRecordMistakeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeclineRecordMistakeResponse() / DeclineRecordMistakeResponse.new instead')
  static DeclineRecordMistakeResponse create() =>
      DeclineRecordMistakeResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeclineRecordMistakeResponse._();
  @$core.override
  DeclineRecordMistakeResponse createEmptyInstance() =>
      DeclineRecordMistakeResponse._();
  @$core.pragma('dart2js:noInline')
  static DeclineRecordMistakeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeclineRecordMistakeResponse>(
          DeclineRecordMistakeResponse.$_createMessage);
  static DeclineRecordMistakeResponse? _defaultInstance;
}

class RevokeRecordEntryRequest extends $pb.GeneratedMessage {
  factory RevokeRecordEntryRequest({
    $core.String? entryId,
    $core.String? category,
    $core.String? reason,
  }) {
    final result = RevokeRecordEntryRequest._();
    if (entryId != null) result.entryId = entryId;
    if (category != null) result.category = category;
    if (reason != null) result.reason = reason;
    return result;
  }

  RevokeRecordEntryRequest._();

  factory RevokeRecordEntryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeRecordEntryRequest()..mergeFromBuffer(data, registry);
  factory RevokeRecordEntryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeRecordEntryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RevokeRecordEntryRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RevokeRecordEntryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'entryId')
    ..aOS(2, _omitFieldNames ? '' : 'category')
    ..aOS(3, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeRecordEntryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeRecordEntryRequest copyWith(
          void Function(RevokeRecordEntryRequest) updates) =>
      super.copyWith((message) => updates(message as RevokeRecordEntryRequest))
          as RevokeRecordEntryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RevokeRecordEntryRequest() / RevokeRecordEntryRequest.new instead')
  static RevokeRecordEntryRequest create() => RevokeRecordEntryRequest._();
  static $pb.GeneratedMessage $_createMessage() => RevokeRecordEntryRequest._();
  @$core.override
  RevokeRecordEntryRequest createEmptyInstance() =>
      RevokeRecordEntryRequest._();
  @$core.pragma('dart2js:noInline')
  static RevokeRecordEntryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RevokeRecordEntryRequest>(
          RevokeRecordEntryRequest.$_createMessage);
  static RevokeRecordEntryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get entryId => $_getSZ(0);
  @$pb.TagNumber(1)
  set entryId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEntryId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEntryId() => $_clearField(1);

  /// issued_in_error | not_earned | misconduct | other.
  @$pb.TagNumber(2)
  $core.String get category => $_getSZ(1);
  @$pb.TagNumber(2)
  set category($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCategory() => $_has(1);
  @$pb.TagNumber(2)
  void clearCategory() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get reason => $_getSZ(2);
  @$pb.TagNumber(3)
  set reason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearReason() => $_clearField(3);
}

class RevokeRecordEntryResponse extends $pb.GeneratedMessage {
  factory RevokeRecordEntryResponse() => RevokeRecordEntryResponse._();

  RevokeRecordEntryResponse._();

  factory RevokeRecordEntryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeRecordEntryResponse()..mergeFromBuffer(data, registry);
  factory RevokeRecordEntryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeRecordEntryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RevokeRecordEntryResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RevokeRecordEntryResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeRecordEntryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeRecordEntryResponse copyWith(
          void Function(RevokeRecordEntryResponse) updates) =>
      super.copyWith((message) => updates(message as RevokeRecordEntryResponse))
          as RevokeRecordEntryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RevokeRecordEntryResponse() / RevokeRecordEntryResponse.new instead')
  static RevokeRecordEntryResponse create() => RevokeRecordEntryResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RevokeRecordEntryResponse._();
  @$core.override
  RevokeRecordEntryResponse createEmptyInstance() =>
      RevokeRecordEntryResponse._();
  @$core.pragma('dart2js:noInline')
  static RevokeRecordEntryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RevokeRecordEntryResponse>(
          RevokeRecordEntryResponse.$_createMessage);
  static RevokeRecordEntryResponse? _defaultInstance;
}

class OpsRecordEntryRequest extends $pb.GeneratedMessage {
  factory OpsRecordEntryRequest({
    $core.String? code,
  }) {
    final result = OpsRecordEntryRequest._();
    if (code != null) result.code = code;
    return result;
  }

  OpsRecordEntryRequest._();

  factory OpsRecordEntryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsRecordEntryRequest()..mergeFromBuffer(data, registry);
  factory OpsRecordEntryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsRecordEntryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsRecordEntryRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: OpsRecordEntryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsRecordEntryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsRecordEntryRequest copyWith(
          void Function(OpsRecordEntryRequest) updates) =>
      super.copyWith((message) => updates(message as OpsRecordEntryRequest))
          as OpsRecordEntryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsRecordEntryRequest() / OpsRecordEntryRequest.new instead')
  static OpsRecordEntryRequest create() => OpsRecordEntryRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsRecordEntryRequest._();
  @$core.override
  OpsRecordEntryRequest createEmptyInstance() => OpsRecordEntryRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsRecordEntryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsRecordEntryRequest>(
          OpsRecordEntryRequest.$_createMessage);
  static OpsRecordEntryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);
}

class OpsRecordEntryResponse extends $pb.GeneratedMessage {
  factory OpsRecordEntryResponse({
    $core.String? json,
  }) {
    final result = OpsRecordEntryResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsRecordEntryResponse._();

  factory OpsRecordEntryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsRecordEntryResponse()..mergeFromBuffer(data, registry);
  factory OpsRecordEntryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsRecordEntryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsRecordEntryResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: OpsRecordEntryResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsRecordEntryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsRecordEntryResponse copyWith(
          void Function(OpsRecordEntryResponse) updates) =>
      super.copyWith((message) => updates(message as OpsRecordEntryResponse))
          as OpsRecordEntryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsRecordEntryResponse() / OpsRecordEntryResponse.new instead')
  static OpsRecordEntryResponse create() => OpsRecordEntryResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsRecordEntryResponse._();
  @$core.override
  OpsRecordEntryResponse createEmptyInstance() => OpsRecordEntryResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsRecordEntryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsRecordEntryResponse>(
          OpsRecordEntryResponse.$_createMessage);
  static OpsRecordEntryResponse? _defaultInstance;

  /// Empty when no entry has the code.
  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class NoticeFactsRequest extends $pb.GeneratedMessage {
  factory NoticeFactsRequest({
    $core.Iterable<$core.String>? entryIds,
    $core.Iterable<$core.String>? correctionIds,
    $core.Iterable<$core.String>? recordIds,
  }) {
    final result = NoticeFactsRequest._();
    if (entryIds != null) result.entryIds.addAll(entryIds);
    if (correctionIds != null) result.correctionIds.addAll(correctionIds);
    if (recordIds != null) result.recordIds.addAll(recordIds);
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
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: NoticeFactsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'entryIds')
    ..pPS(2, _omitFieldNames ? '' : 'correctionIds')
    ..pPS(3, _omitFieldNames ? '' : 'recordIds')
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
  $pb.PbList<$core.String> get entryIds => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get correctionIds => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get recordIds => $_getList(2);
}

class NoticeFactsResponse_Entry extends $pb.GeneratedMessage {
  factory NoticeFactsResponse_Entry({
    $core.String? id,
    $core.String? kind,
    $core.String? title,
    $core.String? issuer,
    $core.String? code,
    $core.String? date,
    $core.bool? corrected,
    $core.String? revokeReason,
    $core.String? issuerId,
  }) {
    final result = NoticeFactsResponse_Entry._();
    if (id != null) result.id = id;
    if (kind != null) result.kind = kind;
    if (title != null) result.title = title;
    if (issuer != null) result.issuer = issuer;
    if (code != null) result.code = code;
    if (date != null) result.date = date;
    if (corrected != null) result.corrected = corrected;
    if (revokeReason != null) result.revokeReason = revokeReason;
    if (issuerId != null) result.issuerId = issuerId;
    return result;
  }

  NoticeFactsResponse_Entry._();

  factory NoticeFactsResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Entry()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse.Entry',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: NoticeFactsResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'kind')
    ..aOS(3, _omitFieldNames ? '' : 'title')
    ..aOS(4, _omitFieldNames ? '' : 'issuer')
    ..aOS(5, _omitFieldNames ? '' : 'code')
    ..aOS(6, _omitFieldNames ? '' : 'date')
    ..aOB(7, _omitFieldNames ? '' : 'corrected')
    ..aOS(8, _omitFieldNames ? '' : 'revokeReason')
    ..aOS(9, _omitFieldNames ? '' : 'issuerId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Entry copyWith(
          void Function(NoticeFactsResponse_Entry) updates) =>
      super.copyWith((message) => updates(message as NoticeFactsResponse_Entry))
          as NoticeFactsResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NoticeFactsResponse_Entry() / NoticeFactsResponse_Entry.new instead')
  static NoticeFactsResponse_Entry create() => NoticeFactsResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      NoticeFactsResponse_Entry._();
  @$core.override
  NoticeFactsResponse_Entry createEmptyInstance() =>
      NoticeFactsResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse_Entry>(
          NoticeFactsResponse_Entry.$_createMessage);
  static NoticeFactsResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get kind => $_getSZ(1);
  @$pb.TagNumber(2)
  set kind($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasKind() => $_has(1);
  @$pb.TagNumber(2)
  void clearKind() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get title => $_getSZ(2);
  @$pb.TagNumber(3)
  set title($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTitle() => $_has(2);
  @$pb.TagNumber(3)
  void clearTitle() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get issuer => $_getSZ(3);
  @$pb.TagNumber(4)
  set issuer($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIssuer() => $_has(3);
  @$pb.TagNumber(4)
  void clearIssuer() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get code => $_getSZ(4);
  @$pb.TagNumber(5)
  set code($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCode() => $_has(4);
  @$pb.TagNumber(5)
  void clearCode() => $_clearField(5);

  /// "5 Dec 2026", as the stack formatted it.
  @$pb.TagNumber(6)
  $core.String get date => $_getSZ(5);
  @$pb.TagNumber(6)
  set date($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDate() => $_has(5);
  @$pb.TagNumber(6)
  void clearDate() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get corrected => $_getBF(6);
  @$pb.TagNumber(7)
  set corrected($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCorrected() => $_has(6);
  @$pb.TagNumber(7)
  void clearCorrected() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get revokeReason => $_getSZ(7);
  @$pb.TagNumber(8)
  set revokeReason($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasRevokeReason() => $_has(7);
  @$pb.TagNumber(8)
  void clearRevokeReason() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get issuerId => $_getSZ(8);
  @$pb.TagNumber(9)
  set issuerId($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasIssuerId() => $_has(8);
  @$pb.TagNumber(9)
  void clearIssuerId() => $_clearField(9);
}

class NoticeFactsResponse_Correction extends $pb.GeneratedMessage {
  factory NoticeFactsResponse_Correction({
    $core.String? id,
    $core.String? note,
  }) {
    final result = NoticeFactsResponse_Correction._();
    if (id != null) result.id = id;
    if (note != null) result.note = note;
    return result;
  }

  NoticeFactsResponse_Correction._();

  factory NoticeFactsResponse_Correction.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Correction()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse_Correction.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Correction()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse.Correction',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: NoticeFactsResponse_Correction.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Correction clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Correction copyWith(
          void Function(NoticeFactsResponse_Correction) updates) =>
      super.copyWith(
              (message) => updates(message as NoticeFactsResponse_Correction))
          as NoticeFactsResponse_Correction;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NoticeFactsResponse_Correction() / NoticeFactsResponse_Correction.new instead')
  static NoticeFactsResponse_Correction create() =>
      NoticeFactsResponse_Correction._();
  static $pb.GeneratedMessage $_createMessage() =>
      NoticeFactsResponse_Correction._();
  @$core.override
  NoticeFactsResponse_Correction createEmptyInstance() =>
      NoticeFactsResponse_Correction._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse_Correction getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse_Correction>(
          NoticeFactsResponse_Correction.$_createMessage);
  static NoticeFactsResponse_Correction? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get note => $_getSZ(1);
  @$pb.TagNumber(2)
  set note($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNote() => $_has(1);
  @$pb.TagNumber(2)
  void clearNote() => $_clearField(2);
}

class NoticeFactsResponse_Cv extends $pb.GeneratedMessage {
  factory NoticeFactsResponse_Cv({
    $core.String? id,
    $core.String? code,
    $core.int? version,
  }) {
    final result = NoticeFactsResponse_Cv._();
    if (id != null) result.id = id;
    if (code != null) result.code = code;
    if (version != null) result.version = version;
    return result;
  }

  NoticeFactsResponse_Cv._();

  factory NoticeFactsResponse_Cv.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Cv()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse_Cv.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Cv()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse.Cv',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: NoticeFactsResponse_Cv.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'code')
    ..aI(3, _omitFieldNames ? '' : 'version')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Cv clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Cv copyWith(
          void Function(NoticeFactsResponse_Cv) updates) =>
      super.copyWith((message) => updates(message as NoticeFactsResponse_Cv))
          as NoticeFactsResponse_Cv;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NoticeFactsResponse_Cv() / NoticeFactsResponse_Cv.new instead')
  static NoticeFactsResponse_Cv create() => NoticeFactsResponse_Cv._();
  static $pb.GeneratedMessage $_createMessage() => NoticeFactsResponse_Cv._();
  @$core.override
  NoticeFactsResponse_Cv createEmptyInstance() => NoticeFactsResponse_Cv._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse_Cv getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse_Cv>(
          NoticeFactsResponse_Cv.$_createMessage);
  static NoticeFactsResponse_Cv? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get code => $_getSZ(1);
  @$pb.TagNumber(2)
  set code($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearCode() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get version => $_getIZ(2);
  @$pb.TagNumber(3)
  set version($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasVersion() => $_has(2);
  @$pb.TagNumber(3)
  void clearVersion() => $_clearField(3);
}

class NoticeFactsResponse extends $pb.GeneratedMessage {
  factory NoticeFactsResponse({
    $core.Iterable<NoticeFactsResponse_Entry>? entries,
    $core.Iterable<NoticeFactsResponse_Correction>? corrections,
    $core.Iterable<NoticeFactsResponse_Cv>? records,
  }) {
    final result = NoticeFactsResponse._();
    if (entries != null) result.entries.addAll(entries);
    if (corrections != null) result.corrections.addAll(corrections);
    if (records != null) result.records.addAll(records);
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
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: NoticeFactsResponse.$_createMessage)
    ..pPM<NoticeFactsResponse_Entry>(1, _omitFieldNames ? '' : 'entries',
        subBuilder: NoticeFactsResponse_Entry.$_createMessage)
    ..pPM<NoticeFactsResponse_Correction>(
        2, _omitFieldNames ? '' : 'corrections',
        subBuilder: NoticeFactsResponse_Correction.$_createMessage)
    ..pPM<NoticeFactsResponse_Cv>(3, _omitFieldNames ? '' : 'records',
        subBuilder: NoticeFactsResponse_Cv.$_createMessage)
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
  $pb.PbList<NoticeFactsResponse_Entry> get entries => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<NoticeFactsResponse_Correction> get corrections => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<NoticeFactsResponse_Cv> get records => $_getList(2);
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
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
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

  /// record_entry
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
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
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
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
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
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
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

class AppealSubjectsRequest_Subject extends $pb.GeneratedMessage {
  factory AppealSubjectsRequest_Subject({
    $core.String? type,
    $core.String? id,
  }) {
    final result = AppealSubjectsRequest_Subject._();
    if (type != null) result.type = type;
    if (id != null) result.id = id;
    return result;
  }

  AppealSubjectsRequest_Subject._();

  factory AppealSubjectsRequest_Subject.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppealSubjectsRequest_Subject()..mergeFromBuffer(data, registry);
  factory AppealSubjectsRequest_Subject.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppealSubjectsRequest_Subject()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppealSubjectsRequest.Subject',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: AppealSubjectsRequest_Subject.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'type')
    ..aOS(2, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppealSubjectsRequest_Subject clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppealSubjectsRequest_Subject copyWith(
          void Function(AppealSubjectsRequest_Subject) updates) =>
      super.copyWith(
              (message) => updates(message as AppealSubjectsRequest_Subject))
          as AppealSubjectsRequest_Subject;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AppealSubjectsRequest_Subject() / AppealSubjectsRequest_Subject.new instead')
  static AppealSubjectsRequest_Subject create() =>
      AppealSubjectsRequest_Subject._();
  static $pb.GeneratedMessage $_createMessage() =>
      AppealSubjectsRequest_Subject._();
  @$core.override
  AppealSubjectsRequest_Subject createEmptyInstance() =>
      AppealSubjectsRequest_Subject._();
  @$core.pragma('dart2js:noInline')
  static AppealSubjectsRequest_Subject getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppealSubjectsRequest_Subject>(
          AppealSubjectsRequest_Subject.$_createMessage);
  static AppealSubjectsRequest_Subject? _defaultInstance;

  /// cv_revocation | record_revocation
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

class AppealSubjectsRequest extends $pb.GeneratedMessage {
  factory AppealSubjectsRequest({
    $core.Iterable<AppealSubjectsRequest_Subject>? subjects,
    $core.String? userId,
  }) {
    final result = AppealSubjectsRequest._();
    if (subjects != null) result.subjects.addAll(subjects);
    if (userId != null) result.userId = userId;
    return result;
  }

  AppealSubjectsRequest._();

  factory AppealSubjectsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppealSubjectsRequest()..mergeFromBuffer(data, registry);
  factory AppealSubjectsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppealSubjectsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppealSubjectsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: AppealSubjectsRequest.$_createMessage)
    ..pPM<AppealSubjectsRequest_Subject>(1, _omitFieldNames ? '' : 'subjects',
        subBuilder: AppealSubjectsRequest_Subject.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppealSubjectsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppealSubjectsRequest copyWith(
          void Function(AppealSubjectsRequest) updates) =>
      super.copyWith((message) => updates(message as AppealSubjectsRequest))
          as AppealSubjectsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AppealSubjectsRequest() / AppealSubjectsRequest.new instead')
  static AppealSubjectsRequest create() => AppealSubjectsRequest._();
  static $pb.GeneratedMessage $_createMessage() => AppealSubjectsRequest._();
  @$core.override
  AppealSubjectsRequest createEmptyInstance() => AppealSubjectsRequest._();
  @$core.pragma('dart2js:noInline')
  static AppealSubjectsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppealSubjectsRequest>(
          AppealSubjectsRequest.$_createMessage);
  static AppealSubjectsRequest? _defaultInstance;

  /// Either these decisions, or (when empty) every decision of user_id's that could be appealed.
  @$pb.TagNumber(1)
  $pb.PbList<AppealSubjectsRequest_Subject> get subjects => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get userId => $_getSZ(1);
  @$pb.TagNumber(2)
  set userId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUserId() => $_has(1);
  @$pb.TagNumber(2)
  void clearUserId() => $_clearField(2);
}

class AppealSubjectsResponse_Subject extends $pb.GeneratedMessage {
  factory AppealSubjectsResponse_Subject({
    $core.String? type,
    $core.String? id,
    $core.String? ownerId,
    $core.String? staffId,
    $core.String? decidedAt,
    $core.String? deciderRole,
    $core.String? summaryJson,
  }) {
    final result = AppealSubjectsResponse_Subject._();
    if (type != null) result.type = type;
    if (id != null) result.id = id;
    if (ownerId != null) result.ownerId = ownerId;
    if (staffId != null) result.staffId = staffId;
    if (decidedAt != null) result.decidedAt = decidedAt;
    if (deciderRole != null) result.deciderRole = deciderRole;
    if (summaryJson != null) result.summaryJson = summaryJson;
    return result;
  }

  AppealSubjectsResponse_Subject._();

  factory AppealSubjectsResponse_Subject.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppealSubjectsResponse_Subject()..mergeFromBuffer(data, registry);
  factory AppealSubjectsResponse_Subject.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppealSubjectsResponse_Subject()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppealSubjectsResponse.Subject',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: AppealSubjectsResponse_Subject.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'type')
    ..aOS(2, _omitFieldNames ? '' : 'id')
    ..aOS(3, _omitFieldNames ? '' : 'ownerId')
    ..aOS(4, _omitFieldNames ? '' : 'staffId')
    ..aOS(5, _omitFieldNames ? '' : 'decidedAt')
    ..aOS(6, _omitFieldNames ? '' : 'deciderRole')
    ..aOS(7, _omitFieldNames ? '' : 'summaryJson')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppealSubjectsResponse_Subject clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppealSubjectsResponse_Subject copyWith(
          void Function(AppealSubjectsResponse_Subject) updates) =>
      super.copyWith(
              (message) => updates(message as AppealSubjectsResponse_Subject))
          as AppealSubjectsResponse_Subject;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AppealSubjectsResponse_Subject() / AppealSubjectsResponse_Subject.new instead')
  static AppealSubjectsResponse_Subject create() =>
      AppealSubjectsResponse_Subject._();
  static $pb.GeneratedMessage $_createMessage() =>
      AppealSubjectsResponse_Subject._();
  @$core.override
  AppealSubjectsResponse_Subject createEmptyInstance() =>
      AppealSubjectsResponse_Subject._();
  @$core.pragma('dart2js:noInline')
  static AppealSubjectsResponse_Subject getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppealSubjectsResponse_Subject>(
          AppealSubjectsResponse_Subject.$_createMessage);
  static AppealSubjectsResponse_Subject? _defaultInstance;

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

  @$pb.TagNumber(3)
  $core.String get ownerId => $_getSZ(2);
  @$pb.TagNumber(3)
  set ownerId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOwnerId() => $_has(2);
  @$pb.TagNumber(3)
  void clearOwnerId() => $_clearField(3);

  /// The staff member (or officer) who decided; an appeal is never decided by them.
  @$pb.TagNumber(4)
  $core.String get staffId => $_getSZ(3);
  @$pb.TagNumber(4)
  set staffId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasStaffId() => $_has(3);
  @$pb.TagNumber(4)
  void clearStaffId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get decidedAt => $_getSZ(4);
  @$pb.TagNumber(5)
  set decidedAt($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDecidedAt() => $_has(4);
  @$pb.TagNumber(5)
  void clearDecidedAt() => $_clearField(5);

  /// trust_reviewer
  @$pb.TagNumber(6)
  $core.String get deciderRole => $_getSZ(5);
  @$pb.TagNumber(6)
  set deciderRole($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDeciderRole() => $_has(5);
  @$pb.TagNumber(6)
  void clearDeciderRole() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get summaryJson => $_getSZ(6);
  @$pb.TagNumber(7)
  set summaryJson($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasSummaryJson() => $_has(6);
  @$pb.TagNumber(7)
  void clearSummaryJson() => $_clearField(7);
}

class AppealSubjectsResponse extends $pb.GeneratedMessage {
  factory AppealSubjectsResponse({
    $core.Iterable<AppealSubjectsResponse_Subject>? subjects,
  }) {
    final result = AppealSubjectsResponse._();
    if (subjects != null) result.subjects.addAll(subjects);
    return result;
  }

  AppealSubjectsResponse._();

  factory AppealSubjectsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppealSubjectsResponse()..mergeFromBuffer(data, registry);
  factory AppealSubjectsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppealSubjectsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppealSubjectsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: AppealSubjectsResponse.$_createMessage)
    ..pPM<AppealSubjectsResponse_Subject>(1, _omitFieldNames ? '' : 'subjects',
        subBuilder: AppealSubjectsResponse_Subject.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppealSubjectsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppealSubjectsResponse copyWith(
          void Function(AppealSubjectsResponse) updates) =>
      super.copyWith((message) => updates(message as AppealSubjectsResponse))
          as AppealSubjectsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AppealSubjectsResponse() / AppealSubjectsResponse.new instead')
  static AppealSubjectsResponse create() => AppealSubjectsResponse._();
  static $pb.GeneratedMessage $_createMessage() => AppealSubjectsResponse._();
  @$core.override
  AppealSubjectsResponse createEmptyInstance() => AppealSubjectsResponse._();
  @$core.pragma('dart2js:noInline')
  static AppealSubjectsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppealSubjectsResponse>(
          AppealSubjectsResponse.$_createMessage);
  static AppealSubjectsResponse? _defaultInstance;

  /// Only decisions that may be appealed now (the stack's appeal_subject conditions).
  @$pb.TagNumber(1)
  $pb.PbList<AppealSubjectsResponse_Subject> get subjects => $_getList(0);
}

class RecruiterCvRequest extends $pb.GeneratedMessage {
  factory RecruiterCvRequest({
    $core.String? userId,
    $core.String? code,
  }) {
    final result = RecruiterCvRequest._();
    if (userId != null) result.userId = userId;
    if (code != null) result.code = code;
    return result;
  }

  RecruiterCvRequest._();

  factory RecruiterCvRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecruiterCvRequest()..mergeFromBuffer(data, registry);
  factory RecruiterCvRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecruiterCvRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecruiterCvRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RecruiterCvRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'code')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecruiterCvRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecruiterCvRequest copyWith(void Function(RecruiterCvRequest) updates) =>
      super.copyWith((message) => updates(message as RecruiterCvRequest))
          as RecruiterCvRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RecruiterCvRequest() / RecruiterCvRequest.new instead')
  static RecruiterCvRequest create() => RecruiterCvRequest._();
  static $pb.GeneratedMessage $_createMessage() => RecruiterCvRequest._();
  @$core.override
  RecruiterCvRequest createEmptyInstance() => RecruiterCvRequest._();
  @$core.pragma('dart2js:noInline')
  static RecruiterCvRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecruiterCvRequest>(
          RecruiterCvRequest.$_createMessage);
  static RecruiterCvRequest? _defaultInstance;

  /// One of the two.
  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get code => $_getSZ(1);
  @$pb.TagNumber(2)
  set code($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearCode() => $_clearField(2);
}

class RecruiterCvResponse extends $pb.GeneratedMessage {
  factory RecruiterCvResponse({
    $core.String? userId,
    $core.String? cvJson,
    $core.String? latestCode,
    $core.bool? shared,
    $core.String? recordJson,
  }) {
    final result = RecruiterCvResponse._();
    if (userId != null) result.userId = userId;
    if (cvJson != null) result.cvJson = cvJson;
    if (latestCode != null) result.latestCode = latestCode;
    if (shared != null) result.shared = shared;
    if (recordJson != null) result.recordJson = recordJson;
    return result;
  }

  RecruiterCvResponse._();

  factory RecruiterCvResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecruiterCvResponse()..mergeFromBuffer(data, registry);
  factory RecruiterCvResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecruiterCvResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecruiterCvResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: RecruiterCvResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'cvJson')
    ..aOS(3, _omitFieldNames ? '' : 'latestCode')
    ..aOB(4, _omitFieldNames ? '' : 'shared')
    ..aOS(5, _omitFieldNames ? '' : 'recordJson')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecruiterCvResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecruiterCvResponse copyWith(void Function(RecruiterCvResponse) updates) =>
      super.copyWith((message) => updates(message as RecruiterCvResponse))
          as RecruiterCvResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use RecruiterCvResponse() / RecruiterCvResponse.new instead')
  static RecruiterCvResponse create() => RecruiterCvResponse._();
  static $pb.GeneratedMessage $_createMessage() => RecruiterCvResponse._();
  @$core.override
  RecruiterCvResponse createEmptyInstance() => RecruiterCvResponse._();
  @$core.pragma('dart2js:noInline')
  static RecruiterCvResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecruiterCvResponse>(
          RecruiterCvResponse.$_createMessage);
  static RecruiterCvResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get cvJson => $_getSZ(1);
  @$pb.TagNumber(2)
  set cvJson($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCvJson() => $_has(1);
  @$pb.TagNumber(2)
  void clearCvJson() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get latestCode => $_getSZ(2);
  @$pb.TagNumber(3)
  set latestCode($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLatestCode() => $_has(2);
  @$pb.TagNumber(3)
  void clearLatestCode() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get shared => $_getBF(3);
  @$pb.TagNumber(4)
  set shared($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasShared() => $_has(3);
  @$pb.TagNumber(4)
  void clearShared() => $_clearField(4);

  /// {code, issued_at, expires_at, key_id, public_key, snapshot, snapshot_hash, signature}, or empty.
  @$pb.TagNumber(5)
  $core.String get recordJson => $_getSZ(4);
  @$pb.TagNumber(5)
  set recordJson($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasRecordJson() => $_has(4);
  @$pb.TagNumber(5)
  void clearRecordJson() => $_clearField(5);
}

class CheckRateLimitRequest extends $pb.GeneratedMessage {
  factory CheckRateLimitRequest({
    $core.String? scope,
    $core.String? subjectHash,
  }) {
    final result = CheckRateLimitRequest._();
    if (scope != null) result.scope = scope;
    if (subjectHash != null) result.subjectHash = subjectHash;
    return result;
  }

  CheckRateLimitRequest._();

  factory CheckRateLimitRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckRateLimitRequest()..mergeFromBuffer(data, registry);
  factory CheckRateLimitRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckRateLimitRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckRateLimitRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: CheckRateLimitRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'scope')
    ..aOS(2, _omitFieldNames ? '' : 'subjectHash')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckRateLimitRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckRateLimitRequest copyWith(
          void Function(CheckRateLimitRequest) updates) =>
      super.copyWith((message) => updates(message as CheckRateLimitRequest))
          as CheckRateLimitRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckRateLimitRequest() / CheckRateLimitRequest.new instead')
  static CheckRateLimitRequest create() => CheckRateLimitRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckRateLimitRequest._();
  @$core.override
  CheckRateLimitRequest createEmptyInstance() => CheckRateLimitRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckRateLimitRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckRateLimitRequest>(
          CheckRateLimitRequest.$_createMessage);
  static CheckRateLimitRequest? _defaultInstance;

  /// cv_verify | cv_pdf | record_pdf
  @$pb.TagNumber(1)
  $core.String get scope => $_getSZ(0);
  @$pb.TagNumber(1)
  set scope($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasScope() => $_has(0);
  @$pb.TagNumber(1)
  void clearScope() => $_clearField(1);

  /// 64-char hex HMAC of the client IP for cv_verify; ignored for user-scoped PDF limits.
  @$pb.TagNumber(2)
  $core.String get subjectHash => $_getSZ(1);
  @$pb.TagNumber(2)
  set subjectHash($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSubjectHash() => $_has(1);
  @$pb.TagNumber(2)
  void clearSubjectHash() => $_clearField(2);
}

class CheckRateLimitResponse extends $pb.GeneratedMessage {
  factory CheckRateLimitResponse({
    $core.bool? allowed,
  }) {
    final result = CheckRateLimitResponse._();
    if (allowed != null) result.allowed = allowed;
    return result;
  }

  CheckRateLimitResponse._();

  factory CheckRateLimitResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckRateLimitResponse()..mergeFromBuffer(data, registry);
  factory CheckRateLimitResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckRateLimitResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckRateLimitResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: CheckRateLimitResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'allowed')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckRateLimitResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckRateLimitResponse copyWith(
          void Function(CheckRateLimitResponse) updates) =>
      super.copyWith((message) => updates(message as CheckRateLimitResponse))
          as CheckRateLimitResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckRateLimitResponse() / CheckRateLimitResponse.new instead')
  static CheckRateLimitResponse create() => CheckRateLimitResponse._();
  static $pb.GeneratedMessage $_createMessage() => CheckRateLimitResponse._();
  @$core.override
  CheckRateLimitResponse createEmptyInstance() => CheckRateLimitResponse._();
  @$core.pragma('dart2js:noInline')
  static CheckRateLimitResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckRateLimitResponse>(
          CheckRateLimitResponse.$_createMessage);
  static CheckRateLimitResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get allowed => $_getBF(0);
  @$pb.TagNumber(1)
  set allowed($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAllowed() => $_has(0);
  @$pb.TagNumber(1)
  void clearAllowed() => $_clearField(1);
}

class ProfileCertificatesRequest extends $pb.GeneratedMessage {
  factory ProfileCertificatesRequest({
    $core.String? userId,
  }) {
    final result = ProfileCertificatesRequest._();
    if (userId != null) result.userId = userId;
    return result;
  }

  ProfileCertificatesRequest._();

  factory ProfileCertificatesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileCertificatesRequest()..mergeFromBuffer(data, registry);
  factory ProfileCertificatesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileCertificatesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProfileCertificatesRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: ProfileCertificatesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileCertificatesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileCertificatesRequest copyWith(
          void Function(ProfileCertificatesRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ProfileCertificatesRequest))
          as ProfileCertificatesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ProfileCertificatesRequest() / ProfileCertificatesRequest.new instead')
  static ProfileCertificatesRequest create() => ProfileCertificatesRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ProfileCertificatesRequest._();
  @$core.override
  ProfileCertificatesRequest createEmptyInstance() =>
      ProfileCertificatesRequest._();
  @$core.pragma('dart2js:noInline')
  static ProfileCertificatesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProfileCertificatesRequest>(
          ProfileCertificatesRequest.$_createMessage);
  static ProfileCertificatesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class ProfileCertificatesResponse extends $pb.GeneratedMessage {
  factory ProfileCertificatesResponse({
    $core.String? json,
  }) {
    final result = ProfileCertificatesResponse._();
    if (json != null) result.json = json;
    return result;
  }

  ProfileCertificatesResponse._();

  factory ProfileCertificatesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileCertificatesResponse()..mergeFromBuffer(data, registry);
  factory ProfileCertificatesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileCertificatesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProfileCertificatesResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: ProfileCertificatesResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileCertificatesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileCertificatesResponse copyWith(
          void Function(ProfileCertificatesResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ProfileCertificatesResponse))
          as ProfileCertificatesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ProfileCertificatesResponse() / ProfileCertificatesResponse.new instead')
  static ProfileCertificatesResponse create() =>
      ProfileCertificatesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ProfileCertificatesResponse._();
  @$core.override
  ProfileCertificatesResponse createEmptyInstance() =>
      ProfileCertificatesResponse._();
  @$core.pragma('dart2js:noInline')
  static ProfileCertificatesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProfileCertificatesResponse>(
          ProfileCertificatesResponse.$_createMessage);
  static ProfileCertificatesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class StartClaimEmailRequest extends $pb.GeneratedMessage {
  factory StartClaimEmailRequest({
    $core.String? email,
  }) {
    final result = StartClaimEmailRequest._();
    if (email != null) result.email = email;
    return result;
  }

  StartClaimEmailRequest._();

  factory StartClaimEmailRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartClaimEmailRequest()..mergeFromBuffer(data, registry);
  factory StartClaimEmailRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartClaimEmailRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartClaimEmailRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: StartClaimEmailRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartClaimEmailRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartClaimEmailRequest copyWith(
          void Function(StartClaimEmailRequest) updates) =>
      super.copyWith((message) => updates(message as StartClaimEmailRequest))
          as StartClaimEmailRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StartClaimEmailRequest() / StartClaimEmailRequest.new instead')
  static StartClaimEmailRequest create() => StartClaimEmailRequest._();
  static $pb.GeneratedMessage $_createMessage() => StartClaimEmailRequest._();
  @$core.override
  StartClaimEmailRequest createEmptyInstance() => StartClaimEmailRequest._();
  @$core.pragma('dart2js:noInline')
  static StartClaimEmailRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartClaimEmailRequest>(
          StartClaimEmailRequest.$_createMessage);
  static StartClaimEmailRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);
}

class StartClaimEmailResponse extends $pb.GeneratedMessage {
  factory StartClaimEmailResponse({
    $core.String? challengeId,
  }) {
    final result = StartClaimEmailResponse._();
    if (challengeId != null) result.challengeId = challengeId;
    return result;
  }

  StartClaimEmailResponse._();

  factory StartClaimEmailResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartClaimEmailResponse()..mergeFromBuffer(data, registry);
  factory StartClaimEmailResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartClaimEmailResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartClaimEmailResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: StartClaimEmailResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'challengeId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartClaimEmailResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartClaimEmailResponse copyWith(
          void Function(StartClaimEmailResponse) updates) =>
      super.copyWith((message) => updates(message as StartClaimEmailResponse))
          as StartClaimEmailResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StartClaimEmailResponse() / StartClaimEmailResponse.new instead')
  static StartClaimEmailResponse create() => StartClaimEmailResponse._();
  static $pb.GeneratedMessage $_createMessage() => StartClaimEmailResponse._();
  @$core.override
  StartClaimEmailResponse createEmptyInstance() => StartClaimEmailResponse._();
  @$core.pragma('dart2js:noInline')
  static StartClaimEmailResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartClaimEmailResponse>(
          StartClaimEmailResponse.$_createMessage);
  static StartClaimEmailResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get challengeId => $_getSZ(0);
  @$pb.TagNumber(1)
  set challengeId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasChallengeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearChallengeId() => $_clearField(1);
}

class ConfirmClaimEmailRequest extends $pb.GeneratedMessage {
  factory ConfirmClaimEmailRequest({
    $core.String? challengeId,
    $core.String? email,
    $core.String? code,
  }) {
    final result = ConfirmClaimEmailRequest._();
    if (challengeId != null) result.challengeId = challengeId;
    if (email != null) result.email = email;
    if (code != null) result.code = code;
    return result;
  }

  ConfirmClaimEmailRequest._();

  factory ConfirmClaimEmailRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmClaimEmailRequest()..mergeFromBuffer(data, registry);
  factory ConfirmClaimEmailRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmClaimEmailRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmClaimEmailRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: ConfirmClaimEmailRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'challengeId')
    ..aOS(2, _omitFieldNames ? '' : 'email')
    ..aOS(3, _omitFieldNames ? '' : 'code')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmClaimEmailRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmClaimEmailRequest copyWith(
          void Function(ConfirmClaimEmailRequest) updates) =>
      super.copyWith((message) => updates(message as ConfirmClaimEmailRequest))
          as ConfirmClaimEmailRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmClaimEmailRequest() / ConfirmClaimEmailRequest.new instead')
  static ConfirmClaimEmailRequest create() => ConfirmClaimEmailRequest._();
  static $pb.GeneratedMessage $_createMessage() => ConfirmClaimEmailRequest._();
  @$core.override
  ConfirmClaimEmailRequest createEmptyInstance() =>
      ConfirmClaimEmailRequest._();
  @$core.pragma('dart2js:noInline')
  static ConfirmClaimEmailRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmClaimEmailRequest>(
          ConfirmClaimEmailRequest.$_createMessage);
  static ConfirmClaimEmailRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get challengeId => $_getSZ(0);
  @$pb.TagNumber(1)
  set challengeId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasChallengeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearChallengeId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get email => $_getSZ(1);
  @$pb.TagNumber(2)
  set email($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmail() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmail() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get code => $_getSZ(2);
  @$pb.TagNumber(3)
  set code($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCode() => $_has(2);
  @$pb.TagNumber(3)
  void clearCode() => $_clearField(3);
}

class ConfirmClaimEmailResponse extends $pb.GeneratedMessage {
  factory ConfirmClaimEmailResponse({
    $core.int? claimed,
  }) {
    final result = ConfirmClaimEmailResponse._();
    if (claimed != null) result.claimed = claimed;
    return result;
  }

  ConfirmClaimEmailResponse._();

  factory ConfirmClaimEmailResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmClaimEmailResponse()..mergeFromBuffer(data, registry);
  factory ConfirmClaimEmailResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmClaimEmailResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmClaimEmailResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.credentials.v1'),
      createEmptyInstance: ConfirmClaimEmailResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'claimed')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmClaimEmailResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmClaimEmailResponse copyWith(
          void Function(ConfirmClaimEmailResponse) updates) =>
      super.copyWith((message) => updates(message as ConfirmClaimEmailResponse))
          as ConfirmClaimEmailResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmClaimEmailResponse() / ConfirmClaimEmailResponse.new instead')
  static ConfirmClaimEmailResponse create() => ConfirmClaimEmailResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfirmClaimEmailResponse._();
  @$core.override
  ConfirmClaimEmailResponse createEmptyInstance() =>
      ConfirmClaimEmailResponse._();
  @$core.pragma('dart2js:noInline')
  static ConfirmClaimEmailResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmClaimEmailResponse>(
          ConfirmClaimEmailResponse.$_createMessage);
  static ConfirmClaimEmailResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get claimed => $_getIZ(0);
  @$pb.TagNumber(1)
  set claimed($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasClaimed() => $_has(0);
  @$pb.TagNumber(1)
  void clearClaimed() => $_clearField(1);
}

/// credentials: the Record (signed co-curricular entries, claims, share links, corrections, officers' confirm,
/// correct, decline and revoke, transcripts and certificates) and verified CVs (CvSnapshotV1, settings, signed
/// versions, re-issue and the monthly refresh, signing keys and the public key file, share links, views, verify,
/// revoke, PDF exports) (docs/azure/prd.md, service catalogue; docs/azure/credentials-function-bins.md maps every
/// ported SQL function to a method here).
///
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/credentials/src/refusals.ts lists
/// each with today's wording for web); wording with a value in it carries the values in x-refusal-values. Times
/// are RFC 3339 strings and dates YYYY-MM-DD; an empty string means none. Page documents are JSON (`json`),
/// shaped as the current stack's functions returned them; names and university names in them are filled from
/// people's batch reads in the same call. Signatures are Ed25519 over the SHA-256 of the RFC 8785 canonical JSON
/// of the envelope, as before the move; codes share one namespace for CVs and Record entries.
class CredentialsServiceApi {
  final $pb.RpcClient _client;

  CredentialsServiceApi(this._client);

  /// MyCv is the student's CV page: settings, versions, share links, view counts, exports, rights, tier.
  $async.Future<MyCvResponse> myCv(
          $pb.ClientContext? ctx, MyCvRequest request) =>
      _client.invoke<MyCvResponse>(
          ctx, 'CredentialsService', 'MyCv', request, MyCvResponse());

  /// CvExportRights: what the student may export now (the upgrade sheet reads it; exports enforce it).
  $async.Future<CvExportRightsResponse> cvExportRights(
          $pb.ClientContext? ctx, CvExportRightsRequest request) =>
      _client.invoke<CvExportRightsResponse>(ctx, 'CredentialsService',
          'CvExportRights', request, CvExportRightsResponse());
  $async.Future<SaveCvSettingsResponse> saveCvSettings(
          $pb.ClientContext? ctx, SaveCvSettingsRequest request) =>
      _client.invoke<SaveCvSettingsResponse>(ctx, 'CredentialsService',
          'SaveCvSettings', request, SaveCvSettingsResponse());

  /// IssueCv: ensure (the first CV), reissue (the revoked newest version's content under a new code) or refresh
  /// (Student Pro, on demand). Returns the newest unrevoked code.
  $async.Future<IssueCvResponse> issueCv(
          $pb.ClientContext? ctx, IssueCvRequest request) =>
      _client.invoke<IssueCvResponse>(
          ctx, 'CredentialsService', 'IssueCv', request, IssueCvResponse());
  $async.Future<RevokeCvResponse> revokeCv(
          $pb.ClientContext? ctx, RevokeCvRequest request) =>
      _client.invoke<RevokeCvResponse>(
          ctx, 'CredentialsService', 'RevokeCv', request, RevokeCvResponse());

  /// CreateCvShareLink makes the token (shown once, never stored: the reply is not kept for retries).
  $async.Future<CreateCvShareLinkResponse> createCvShareLink(
          $pb.ClientContext? ctx, CreateCvShareLinkRequest request) =>
      _client.invoke<CreateCvShareLinkResponse>(ctx, 'CredentialsService',
          'CreateCvShareLink', request, CreateCvShareLinkResponse());
  $async.Future<RevokeCvShareLinkResponse> revokeCvShareLink(
          $pb.ClientContext? ctx, RevokeCvShareLinkRequest request) =>
      _client.invoke<RevokeCvShareLinkResponse>(ctx, 'CredentialsService',
          'RevokeCvShareLink', request, RevokeCvShareLinkResponse());

  /// OpenSharedCv: anyone with the link; always the newest version; one view per viewer key a day.
  $async.Future<OpenSharedCvResponse> openSharedCv(
          $pb.ClientContext? ctx, OpenSharedCvRequest request) =>
      _client.invoke<OpenSharedCvResponse>(ctx, 'CredentialsService',
          'OpenSharedCv', request, OpenSharedCvResponse());

  /// VerifyCv: anyone. A revoked version gives its code and dates only. One database trip.
  $async.Future<VerifyCvResponse> verifyCv(
          $pb.ClientContext? ctx, VerifyCvRequest request) =>
      _client.invoke<VerifyCvResponse>(
          ctx, 'CredentialsService', 'VerifyCv', request, VerifyCvResponse());

  /// RecordCvExport records a PDF web made, with the MAC over its fields (the export secret).
  $async.Future<RecordCvExportResponse> recordCvExport(
          $pb.ClientContext? ctx, RecordCvExportRequest request) =>
      _client.invoke<RecordCvExportResponse>(ctx, 'CredentialsService',
          'RecordCvExport', request, RecordCvExportResponse());

  /// PublicKeys is the document at /.well-known/skilient-cv-keys.json, byte for byte. One database trip.
  $async.Future<PublicKeysResponse> publicKeys(
          $pb.ClientContext? ctx, PublicKeysRequest request) =>
      _client.invoke<PublicKeysResponse>(ctx, 'CredentialsService',
          'PublicKeys', request, PublicKeysResponse());

  /// RequestPdf queues the render job (docs/azure/prd.md, "Jobs") for a CV version, a certificate or a transcript.
  $async.Future<RequestPdfResponse> requestPdf(
          $pb.ClientContext? ctx, RequestPdfRequest request) =>
      _client.invoke<RequestPdfResponse>(ctx, 'CredentialsService',
          'RequestPdf', request, RequestPdfResponse());

  /// PdfStatus: the job's state, and once done the file and its hash. One database trip.
  $async.Future<PdfStatusResponse> pdfStatus(
          $pb.ClientContext? ctx, PdfStatusRequest request) =>
      _client.invoke<PdfStatusResponse>(
          ctx, 'CredentialsService', 'PdfStatus', request, PdfStatusResponse());
  $async.Future<OpsCvRecordsResponse> opsCvRecords(
          $pb.ClientContext? ctx, OpsCvRecordsRequest request) =>
      _client.invoke<OpsCvRecordsResponse>(ctx, 'CredentialsService',
          'OpsCvRecords', request, OpsCvRecordsResponse());
  $async.Future<OpsRevokeCvResponse> opsRevokeCv(
          $pb.ClientContext? ctx, OpsRevokeCvRequest request) =>
      _client.invoke<OpsRevokeCvResponse>(ctx, 'CredentialsService',
          'OpsRevokeCv', request, OpsRevokeCvResponse());
  $async.Future<MyRecordResponse> myRecord(
          $pb.ClientContext? ctx, MyRecordRequest request) =>
      _client.invoke<MyRecordResponse>(
          ctx, 'CredentialsService', 'MyRecord', request, MyRecordResponse());
  $async.Future<SetRecordDisplayResponse> setRecordDisplay(
          $pb.ClientContext? ctx, SetRecordDisplayRequest request) =>
      _client.invoke<SetRecordDisplayResponse>(ctx, 'CredentialsService',
          'SetRecordDisplay', request, SetRecordDisplayResponse());
  $async.Future<ReportRecordMistakeResponse> reportRecordMistake(
          $pb.ClientContext? ctx, ReportRecordMistakeRequest request) =>
      _client.invoke<ReportRecordMistakeResponse>(ctx, 'CredentialsService',
          'ReportRecordMistake', request, ReportRecordMistakeResponse());
  $async.Future<CreateRecordShareLinkResponse> createRecordShareLink(
          $pb.ClientContext? ctx, CreateRecordShareLinkRequest request) =>
      _client.invoke<CreateRecordShareLinkResponse>(ctx, 'CredentialsService',
          'CreateRecordShareLink', request, CreateRecordShareLinkResponse());
  $async.Future<RevokeRecordShareLinkResponse> revokeRecordShareLink(
          $pb.ClientContext? ctx, RevokeRecordShareLinkRequest request) =>
      _client.invoke<RevokeRecordShareLinkResponse>(ctx, 'CredentialsService',
          'RevokeRecordShareLink', request, RevokeRecordShareLinkResponse());

  /// OpenRecordShare: anyone with the link; sealed entries the student shows; one view per viewer key a day.
  $async.Future<OpenRecordShareResponse> openRecordShare(
          $pb.ClientContext? ctx, OpenRecordShareRequest request) =>
      _client.invoke<OpenRecordShareResponse>(ctx, 'CredentialsService',
          'OpenRecordShare', request, OpenRecordShareResponse());

  /// RecordHighlights: pinned entries on a profile, for a signed-in reader with no block either way.
  $async.Future<RecordHighlightsResponse> recordHighlights(
          $pb.ClientContext? ctx, RecordHighlightsRequest request) =>
      _client.invoke<RecordHighlightsResponse>(ctx, 'CredentialsService',
          'RecordHighlights', request, RecordHighlightsResponse());

  /// ProfileCertificates: sealed, shown event certificates for a profile's Credentials section (December 2026 rework, part 3.3).
  $async.Future<ProfileCertificatesResponse> profileCertificates(
          $pb.ClientContext? ctx, ProfileCertificatesRequest request) =>
      _client.invoke<ProfileCertificatesResponse>(ctx, 'CredentialsService',
          'ProfileCertificates', request, ProfileCertificatesResponse());

  /// RecordWaiting counts held entries waiting for this account's verified address.
  $async.Future<RecordWaitingResponse> recordWaiting(
          $pb.ClientContext? ctx, RecordWaitingRequest request) =>
      _client.invoke<RecordWaitingResponse>(ctx, 'CredentialsService',
          'RecordWaiting', request, RecordWaitingResponse());
  $async.Future<ClaimRecordEntriesResponse> claimRecordEntries(
          $pb.ClientContext? ctx, ClaimRecordEntriesRequest request) =>
      _client.invoke<ClaimRecordEntriesResponse>(ctx, 'CredentialsService',
          'ClaimRecordEntries', request, ClaimRecordEntriesResponse());

  /// StartClaimEmail: sends a 6-digit code to another email so a student who registered as a guest with e.g. Gmail can claim held certificates.
  $async.Future<StartClaimEmailResponse> startClaimEmail(
          $pb.ClientContext? ctx, StartClaimEmailRequest request) =>
      _client.invoke<StartClaimEmailResponse>(ctx, 'CredentialsService',
          'StartClaimEmail', request, StartClaimEmailResponse());

  /// ConfirmClaimEmail: verifies the 6-digit code, claims held entries for that email's hash, and publishes record.email_claimed for community.
  $async.Future<ConfirmClaimEmailResponse> confirmClaimEmail(
          $pb.ClientContext? ctx, ConfirmClaimEmailRequest request) =>
      _client.invoke<ConfirmClaimEmailResponse>(ctx, 'CredentialsService',
          'ConfirmClaimEmail', request, ConfirmClaimEmailResponse());
  $async.Future<SaveCvActivitiesResponse> saveCvActivities(
          $pb.ClientContext? ctx, SaveCvActivitiesRequest request) =>
      _client.invoke<SaveCvActivitiesResponse>(ctx, 'CredentialsService',
          'SaveCvActivities', request, SaveCvActivitiesResponse());

  /// CvActivityOptions: the student's sealed entries and the ones chosen for the CV. One database trip.
  $async.Future<CvActivityOptionsResponse> cvActivityOptions(
          $pb.ClientContext? ctx, CvActivityOptionsRequest request) =>
      _client.invoke<CvActivityOptionsResponse>(ctx, 'CredentialsService',
          'CvActivityOptions', request, CvActivityOptionsResponse());

  /// MyEntries: the reader's own entries by id or by source (a proof task, a swap): code, title, line. For the
  /// score page and the task and swap pages. One database trip.
  $async.Future<MyEntriesResponse> myEntries(
          $pb.ClientContext? ctx, MyEntriesRequest request) =>
      _client.invoke<MyEntriesResponse>(
          ctx, 'CredentialsService', 'MyEntries', request, MyEntriesResponse());
  $async.Future<RecordPdfExportResponse> recordPdfExport(
          $pb.ClientContext? ctx, RecordPdfExportRequest request) =>
      _client.invoke<RecordPdfExportResponse>(ctx, 'CredentialsService',
          'RecordPdfExport', request, RecordPdfExportResponse());

  /// VerifyRecordEntry: anyone. A revoked entry gives its code, dates and the reason's category. One database trip.
  $async.Future<VerifyRecordEntryResponse> verifyRecordEntry(
          $pb.ClientContext? ctx, VerifyRecordEntryRequest request) =>
      _client.invoke<VerifyRecordEntryResponse>(ctx, 'CredentialsService',
          'VerifyRecordEntry', request, VerifyRecordEntryResponse());

  /// VerifyRecordTranscript: anyone; every entry on a transcript with its status today. One database trip.
  $async.Future<VerifyRecordTranscriptResponse> verifyRecordTranscript(
          $pb.ClientContext? ctx, VerifyRecordTranscriptRequest request) =>
      _client.invoke<VerifyRecordTranscriptResponse>(ctx, 'CredentialsService',
          'VerifyRecordTranscript', request, VerifyRecordTranscriptResponse());
  $async.Future<SocietyRecordPageResponse> societyRecordPage(
          $pb.ClientContext? ctx, SocietyRecordPageRequest request) =>
      _client.invoke<SocietyRecordPageResponse>(ctx, 'CredentialsService',
          'SocietyRecordPage', request, SocietyRecordPageResponse());
  $async.Future<ConfirmRecordEntryResponse> confirmRecordEntry(
          $pb.ClientContext? ctx, ConfirmRecordEntryRequest request) =>
      _client.invoke<ConfirmRecordEntryResponse>(ctx, 'CredentialsService',
          'ConfirmRecordEntry', request, ConfirmRecordEntryResponse());
  $async.Future<CorrectRecordEntryResponse> correctRecordEntry(
          $pb.ClientContext? ctx, CorrectRecordEntryRequest request) =>
      _client.invoke<CorrectRecordEntryResponse>(ctx, 'CredentialsService',
          'CorrectRecordEntry', request, CorrectRecordEntryResponse());
  $async.Future<DeclineRecordMistakeResponse> declineRecordMistake(
          $pb.ClientContext? ctx, DeclineRecordMistakeRequest request) =>
      _client.invoke<DeclineRecordMistakeResponse>(ctx, 'CredentialsService',
          'DeclineRecordMistake', request, DeclineRecordMistakeResponse());

  /// RevokeRecordEntry: officers of the issuing society, or staff (trust reviewers and moderators, two-factor;
  /// audited before and after).
  $async.Future<RevokeRecordEntryResponse> revokeRecordEntry(
          $pb.ClientContext? ctx, RevokeRecordEntryRequest request) =>
      _client.invoke<RevokeRecordEntryResponse>(ctx, 'CredentialsService',
          'RevokeRecordEntry', request, RevokeRecordEntryResponse());
  $async.Future<OpsRecordEntryResponse> opsRecordEntry(
          $pb.ClientContext? ctx, OpsRecordEntryRequest request) =>
      _client.invoke<OpsRecordEntryResponse>(ctx, 'CredentialsService',
          'OpsRecordEntry', request, OpsRecordEntryResponse());

  /// NoticeFacts: what notify's Record and CV notices snapshot (W9): entries (kind, title, issuer, code, date,
  /// corrected, revoke reason), corrections (the decision note) and CV versions (code, version). At most 200 each.
  $async.Future<NoticeFactsResponse> noticeFacts(
          $pb.ClientContext? ctx, NoticeFactsRequest request) =>
      _client.invoke<NoticeFactsResponse>(ctx, 'CredentialsService',
          'NoticeFacts', request, NoticeFactsResponse());

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  $async.Future<ReportTargetsResponse> reportTargets(
          $pb.ClientContext? ctx, ReportTargetsRequest request) =>
      _client.invoke<ReportTargetsResponse>(ctx, 'CredentialsService',
          'ReportTargets', request, ReportTargetsResponse());

  /// AppealSubjects: decisions a user may appeal, with who decided and when (trust's appeals). One database trip.
  $async.Future<AppealSubjectsResponse> appealSubjects(
          $pb.ClientContext? ctx, AppealSubjectsRequest request) =>
      _client.invoke<AppealSubjectsResponse>(ctx, 'CredentialsService',
          'AppealSubjects', request, AppealSubjectsResponse());

  /// RecruiterCv: what a recruiter or the API sees of a student's CV (market checked the organisation's access):
  /// the live snapshot, the latest valid code, whether it is shared with recruiters, and the signed record. By user
  /// or by code. Market only.
  $async.Future<RecruiterCvResponse> recruiterCv(
          $pb.ClientContext? ctx, RecruiterCvRequest request) =>
      _client.invoke<RecruiterCvResponse>(ctx, 'CredentialsService',
          'RecruiterCv', request, RecruiterCvResponse());

  /// CheckRateLimit: shared database-backed sliding-window limit for public verify lookups (30/min per IP hash)
  /// and PDF exports (5/min per signed-in user) across all web replicas (W13 Q6).
  $async.Future<CheckRateLimitResponse> checkRateLimit(
          $pb.ClientContext? ctx, CheckRateLimitRequest request) =>
      _client.invoke<CheckRateLimitResponse>(ctx, 'CredentialsService',
          'CheckRateLimit', request, CheckRateLimitResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
