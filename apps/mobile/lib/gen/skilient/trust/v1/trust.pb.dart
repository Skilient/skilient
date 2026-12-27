// This is a generated file - do not edit.
//
// Generated from skilient/trust/v1/trust.proto.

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

class NoticeFactsRequest extends $pb.GeneratedMessage {
  factory NoticeFactsRequest({
    $core.Iterable<$core.String>? caseIds,
    $core.Iterable<$core.String>? viewSessionIds,
  }) {
    final result = NoticeFactsRequest._();
    if (caseIds != null) result.caseIds.addAll(caseIds);
    if (viewSessionIds != null) result.viewSessionIds.addAll(viewSessionIds);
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
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: NoticeFactsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'caseIds')
    ..pPS(2, _omitFieldNames ? '' : 'viewSessionIds')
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
  $pb.PbList<$core.String> get caseIds => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get viewSessionIds => $_getList(1);
}

class NoticeFactsResponse_Case extends $pb.GeneratedMessage {
  factory NoticeFactsResponse_Case({
    $core.String? caseId,
    $core.String? targetType,
    $core.String? excerpt,
  }) {
    final result = NoticeFactsResponse_Case._();
    if (caseId != null) result.caseId = caseId;
    if (targetType != null) result.targetType = targetType;
    if (excerpt != null) result.excerpt = excerpt;
    return result;
  }

  NoticeFactsResponse_Case._();

  factory NoticeFactsResponse_Case.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Case()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse_Case.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Case()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse.Case',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: NoticeFactsResponse_Case.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'caseId')
    ..aOS(2, _omitFieldNames ? '' : 'targetType')
    ..aOS(3, _omitFieldNames ? '' : 'excerpt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Case clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Case copyWith(
          void Function(NoticeFactsResponse_Case) updates) =>
      super.copyWith((message) => updates(message as NoticeFactsResponse_Case))
          as NoticeFactsResponse_Case;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NoticeFactsResponse_Case() / NoticeFactsResponse_Case.new instead')
  static NoticeFactsResponse_Case create() => NoticeFactsResponse_Case._();
  static $pb.GeneratedMessage $_createMessage() => NoticeFactsResponse_Case._();
  @$core.override
  NoticeFactsResponse_Case createEmptyInstance() =>
      NoticeFactsResponse_Case._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse_Case getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse_Case>(
          NoticeFactsResponse_Case.$_createMessage);
  static NoticeFactsResponse_Case? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get caseId => $_getSZ(0);
  @$pb.TagNumber(1)
  set caseId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCaseId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCaseId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get targetType => $_getSZ(1);
  @$pb.TagNumber(2)
  set targetType($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTargetType() => $_has(1);
  @$pb.TagNumber(2)
  void clearTargetType() => $_clearField(2);

  /// The first 120 characters of what was reported (body, bio or title).
  @$pb.TagNumber(3)
  $core.String get excerpt => $_getSZ(2);
  @$pb.TagNumber(3)
  set excerpt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasExcerpt() => $_has(2);
  @$pb.TagNumber(3)
  void clearExcerpt() => $_clearField(3);
}

class NoticeFactsResponse_View extends $pb.GeneratedMessage {
  factory NoticeFactsResponse_View({
    $core.String? sessionId,
    $core.String? reason,
  }) {
    final result = NoticeFactsResponse_View._();
    if (sessionId != null) result.sessionId = sessionId;
    if (reason != null) result.reason = reason;
    return result;
  }

  NoticeFactsResponse_View._();

  factory NoticeFactsResponse_View.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_View()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse_View.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_View()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse.View',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: NoticeFactsResponse_View.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..aOS(2, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_View clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_View copyWith(
          void Function(NoticeFactsResponse_View) updates) =>
      super.copyWith((message) => updates(message as NoticeFactsResponse_View))
          as NoticeFactsResponse_View;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NoticeFactsResponse_View() / NoticeFactsResponse_View.new instead')
  static NoticeFactsResponse_View create() => NoticeFactsResponse_View._();
  static $pb.GeneratedMessage $_createMessage() => NoticeFactsResponse_View._();
  @$core.override
  NoticeFactsResponse_View createEmptyInstance() =>
      NoticeFactsResponse_View._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse_View getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse_View>(
          NoticeFactsResponse_View.$_createMessage);
  static NoticeFactsResponse_View? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get reason => $_getSZ(1);
  @$pb.TagNumber(2)
  set reason($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReason() => $_has(1);
  @$pb.TagNumber(2)
  void clearReason() => $_clearField(2);
}

class NoticeFactsResponse extends $pb.GeneratedMessage {
  factory NoticeFactsResponse({
    $core.Iterable<NoticeFactsResponse_Case>? cases,
    $core.Iterable<NoticeFactsResponse_View>? views,
  }) {
    final result = NoticeFactsResponse._();
    if (cases != null) result.cases.addAll(cases);
    if (views != null) result.views.addAll(views);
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
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: NoticeFactsResponse.$_createMessage)
    ..pPM<NoticeFactsResponse_Case>(1, _omitFieldNames ? '' : 'cases',
        subBuilder: NoticeFactsResponse_Case.$_createMessage)
    ..pPM<NoticeFactsResponse_View>(2, _omitFieldNames ? '' : 'views',
        subBuilder: NoticeFactsResponse_View.$_createMessage)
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
  $pb.PbList<NoticeFactsResponse_Case> get cases => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<NoticeFactsResponse_View> get views => $_getList(1);
}

class SubmitReportRequest extends $pb.GeneratedMessage {
  factory SubmitReportRequest({
    $core.String? targetType,
    $core.String? targetId,
    $core.String? reason,
    $core.String? detail,
    $core.Iterable<$core.String>? messageIds,
  }) {
    final result = SubmitReportRequest._();
    if (targetType != null) result.targetType = targetType;
    if (targetId != null) result.targetId = targetId;
    if (reason != null) result.reason = reason;
    if (detail != null) result.detail = detail;
    if (messageIds != null) result.messageIds.addAll(messageIds);
    return result;
  }

  SubmitReportRequest._();

  factory SubmitReportRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitReportRequest()..mergeFromBuffer(data, registry);
  factory SubmitReportRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitReportRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubmitReportRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: SubmitReportRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'targetType')
    ..aOS(2, _omitFieldNames ? '' : 'targetId')
    ..aOS(3, _omitFieldNames ? '' : 'reason')
    ..aOS(4, _omitFieldNames ? '' : 'detail')
    ..pPS(5, _omitFieldNames ? '' : 'messageIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitReportRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitReportRequest copyWith(void Function(SubmitReportRequest) updates) =>
      super.copyWith((message) => updates(message as SubmitReportRequest))
          as SubmitReportRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SubmitReportRequest() / SubmitReportRequest.new instead')
  static SubmitReportRequest create() => SubmitReportRequest._();
  static $pb.GeneratedMessage $_createMessage() => SubmitReportRequest._();
  @$core.override
  SubmitReportRequest createEmptyInstance() => SubmitReportRequest._();
  @$core.pragma('dart2js:noInline')
  static SubmitReportRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubmitReportRequest>(
          SubmitReportRequest.$_createMessage);
  static SubmitReportRequest? _defaultInstance;

  /// post | comment | message | profile | venture | society | event | event_registration | record_entry | swap
  @$pb.TagNumber(1)
  $core.String get targetType => $_getSZ(0);
  @$pb.TagNumber(1)
  set targetType($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTargetType() => $_has(0);
  @$pb.TagNumber(1)
  void clearTargetType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get targetId => $_getSZ(1);
  @$pb.TagNumber(2)
  set targetId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTargetId() => $_has(1);
  @$pb.TagNumber(2)
  void clearTargetId() => $_clearField(2);

  /// spam | harassment | inappropriate | misinformation | impersonation | other
  @$pb.TagNumber(3)
  $core.String get reason => $_getSZ(2);
  @$pb.TagNumber(3)
  set reason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearReason() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get detail => $_getSZ(3);
  @$pb.TagNumber(4)
  set detail($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDetail() => $_has(3);
  @$pb.TagNumber(4)
  void clearDetail() => $_clearField(4);

  /// Up to 10 earlier messages of the same chat, for a message report.
  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get messageIds => $_getList(4);
}

class SubmitReportResponse extends $pb.GeneratedMessage {
  factory SubmitReportResponse({
    $core.String? caseId,
  }) {
    final result = SubmitReportResponse._();
    if (caseId != null) result.caseId = caseId;
    return result;
  }

  SubmitReportResponse._();

  factory SubmitReportResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitReportResponse()..mergeFromBuffer(data, registry);
  factory SubmitReportResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitReportResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubmitReportResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: SubmitReportResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'caseId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitReportResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitReportResponse copyWith(void Function(SubmitReportResponse) updates) =>
      super.copyWith((message) => updates(message as SubmitReportResponse))
          as SubmitReportResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SubmitReportResponse() / SubmitReportResponse.new instead')
  static SubmitReportResponse create() => SubmitReportResponse._();
  static $pb.GeneratedMessage $_createMessage() => SubmitReportResponse._();
  @$core.override
  SubmitReportResponse createEmptyInstance() => SubmitReportResponse._();
  @$core.pragma('dart2js:noInline')
  static SubmitReportResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubmitReportResponse>(
          SubmitReportResponse.$_createMessage);
  static SubmitReportResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get caseId => $_getSZ(0);
  @$pb.TagNumber(1)
  set caseId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCaseId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCaseId() => $_clearField(1);
}

class OpsQueueRequest extends $pb.GeneratedMessage {
  factory OpsQueueRequest({
    $core.String? status,
  }) {
    final result = OpsQueueRequest._();
    if (status != null) result.status = status;
    return result;
  }

  OpsQueueRequest._();

  factory OpsQueueRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsQueueRequest()..mergeFromBuffer(data, registry);
  factory OpsQueueRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsQueueRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsQueueRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsQueueRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsQueueRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsQueueRequest copyWith(void Function(OpsQueueRequest) updates) =>
      super.copyWith((message) => updates(message as OpsQueueRequest))
          as OpsQueueRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsQueueRequest() / OpsQueueRequest.new instead')
  static OpsQueueRequest create() => OpsQueueRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsQueueRequest._();
  @$core.override
  OpsQueueRequest createEmptyInstance() => OpsQueueRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsQueueRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OpsQueueRequest>(
          OpsQueueRequest.$_createMessage);
  static OpsQueueRequest? _defaultInstance;

  /// open | resolved
  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

/// json: [{id, target_type, reports, soft_signal, reasons, excerpt, owner_name, status, claimed_by_name,
/// claimed_by_me, opened_at, last_reported_at}]
class OpsQueueResponse extends $pb.GeneratedMessage {
  factory OpsQueueResponse({
    $core.String? json,
  }) {
    final result = OpsQueueResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsQueueResponse._();

  factory OpsQueueResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsQueueResponse()..mergeFromBuffer(data, registry);
  factory OpsQueueResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsQueueResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsQueueResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsQueueResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsQueueResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsQueueResponse copyWith(void Function(OpsQueueResponse) updates) =>
      super.copyWith((message) => updates(message as OpsQueueResponse))
          as OpsQueueResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsQueueResponse() / OpsQueueResponse.new instead')
  static OpsQueueResponse create() => OpsQueueResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsQueueResponse._();
  @$core.override
  OpsQueueResponse createEmptyInstance() => OpsQueueResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsQueueResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OpsQueueResponse>(
          OpsQueueResponse.$_createMessage);
  static OpsQueueResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsCaseRequest extends $pb.GeneratedMessage {
  factory OpsCaseRequest({
    $core.String? caseId,
  }) {
    final result = OpsCaseRequest._();
    if (caseId != null) result.caseId = caseId;
    return result;
  }

  OpsCaseRequest._();

  factory OpsCaseRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCaseRequest()..mergeFromBuffer(data, registry);
  factory OpsCaseRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCaseRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsCaseRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsCaseRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'caseId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCaseRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCaseRequest copyWith(void Function(OpsCaseRequest) updates) =>
      super.copyWith((message) => updates(message as OpsCaseRequest))
          as OpsCaseRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsCaseRequest() / OpsCaseRequest.new instead')
  static OpsCaseRequest create() => OpsCaseRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsCaseRequest._();
  @$core.override
  OpsCaseRequest createEmptyInstance() => OpsCaseRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsCaseRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OpsCaseRequest>(
          OpsCaseRequest.$_createMessage);
  static OpsCaseRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get caseId => $_getSZ(0);
  @$pb.TagNumber(1)
  set caseId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCaseId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCaseId() => $_clearField(1);
}

/// json: the case document, or "null" when there is no such case.
class OpsCaseResponse extends $pb.GeneratedMessage {
  factory OpsCaseResponse({
    $core.String? json,
  }) {
    final result = OpsCaseResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsCaseResponse._();

  factory OpsCaseResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCaseResponse()..mergeFromBuffer(data, registry);
  factory OpsCaseResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCaseResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsCaseResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsCaseResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCaseResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCaseResponse copyWith(void Function(OpsCaseResponse) updates) =>
      super.copyWith((message) => updates(message as OpsCaseResponse))
          as OpsCaseResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsCaseResponse() / OpsCaseResponse.new instead')
  static OpsCaseResponse create() => OpsCaseResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsCaseResponse._();
  @$core.override
  OpsCaseResponse createEmptyInstance() => OpsCaseResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsCaseResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OpsCaseResponse>(
          OpsCaseResponse.$_createMessage);
  static OpsCaseResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsCaseOwnerRequest extends $pb.GeneratedMessage {
  factory OpsCaseOwnerRequest({
    $core.String? caseId,
  }) {
    final result = OpsCaseOwnerRequest._();
    if (caseId != null) result.caseId = caseId;
    return result;
  }

  OpsCaseOwnerRequest._();

  factory OpsCaseOwnerRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCaseOwnerRequest()..mergeFromBuffer(data, registry);
  factory OpsCaseOwnerRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCaseOwnerRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsCaseOwnerRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsCaseOwnerRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'caseId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCaseOwnerRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCaseOwnerRequest copyWith(void Function(OpsCaseOwnerRequest) updates) =>
      super.copyWith((message) => updates(message as OpsCaseOwnerRequest))
          as OpsCaseOwnerRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use OpsCaseOwnerRequest() / OpsCaseOwnerRequest.new instead')
  static OpsCaseOwnerRequest create() => OpsCaseOwnerRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsCaseOwnerRequest._();
  @$core.override
  OpsCaseOwnerRequest createEmptyInstance() => OpsCaseOwnerRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsCaseOwnerRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsCaseOwnerRequest>(
          OpsCaseOwnerRequest.$_createMessage);
  static OpsCaseOwnerRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get caseId => $_getSZ(0);
  @$pb.TagNumber(1)
  set caseId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCaseId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCaseId() => $_clearField(1);
}

class OpsCaseOwnerResponse extends $pb.GeneratedMessage {
  factory OpsCaseOwnerResponse({
    $core.String? ownerId,
  }) {
    final result = OpsCaseOwnerResponse._();
    if (ownerId != null) result.ownerId = ownerId;
    return result;
  }

  OpsCaseOwnerResponse._();

  factory OpsCaseOwnerResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCaseOwnerResponse()..mergeFromBuffer(data, registry);
  factory OpsCaseOwnerResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCaseOwnerResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsCaseOwnerResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsCaseOwnerResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ownerId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCaseOwnerResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCaseOwnerResponse copyWith(void Function(OpsCaseOwnerResponse) updates) =>
      super.copyWith((message) => updates(message as OpsCaseOwnerResponse))
          as OpsCaseOwnerResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsCaseOwnerResponse() / OpsCaseOwnerResponse.new instead')
  static OpsCaseOwnerResponse create() => OpsCaseOwnerResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsCaseOwnerResponse._();
  @$core.override
  OpsCaseOwnerResponse createEmptyInstance() => OpsCaseOwnerResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsCaseOwnerResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsCaseOwnerResponse>(
          OpsCaseOwnerResponse.$_createMessage);
  static OpsCaseOwnerResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ownerId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ownerId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOwnerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearOwnerId() => $_clearField(1);
}

class ClaimCaseRequest extends $pb.GeneratedMessage {
  factory ClaimCaseRequest({
    $core.String? caseId,
    $core.bool? claim,
  }) {
    final result = ClaimCaseRequest._();
    if (caseId != null) result.caseId = caseId;
    if (claim != null) result.claim = claim;
    return result;
  }

  ClaimCaseRequest._();

  factory ClaimCaseRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimCaseRequest()..mergeFromBuffer(data, registry);
  factory ClaimCaseRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimCaseRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClaimCaseRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: ClaimCaseRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'caseId')
    ..aOB(2, _omitFieldNames ? '' : 'claim')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimCaseRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimCaseRequest copyWith(void Function(ClaimCaseRequest) updates) =>
      super.copyWith((message) => updates(message as ClaimCaseRequest))
          as ClaimCaseRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ClaimCaseRequest() / ClaimCaseRequest.new instead')
  static ClaimCaseRequest create() => ClaimCaseRequest._();
  static $pb.GeneratedMessage $_createMessage() => ClaimCaseRequest._();
  @$core.override
  ClaimCaseRequest createEmptyInstance() => ClaimCaseRequest._();
  @$core.pragma('dart2js:noInline')
  static ClaimCaseRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ClaimCaseRequest>(
          ClaimCaseRequest.$_createMessage);
  static ClaimCaseRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get caseId => $_getSZ(0);
  @$pb.TagNumber(1)
  set caseId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCaseId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCaseId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get claim => $_getBF(1);
  @$pb.TagNumber(2)
  set claim($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasClaim() => $_has(1);
  @$pb.TagNumber(2)
  void clearClaim() => $_clearField(2);
}

class ClaimCaseResponse extends $pb.GeneratedMessage {
  factory ClaimCaseResponse() => ClaimCaseResponse._();

  ClaimCaseResponse._();

  factory ClaimCaseResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimCaseResponse()..mergeFromBuffer(data, registry);
  factory ClaimCaseResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimCaseResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClaimCaseResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: ClaimCaseResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimCaseResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimCaseResponse copyWith(void Function(ClaimCaseResponse) updates) =>
      super.copyWith((message) => updates(message as ClaimCaseResponse))
          as ClaimCaseResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ClaimCaseResponse() / ClaimCaseResponse.new instead')
  static ClaimCaseResponse create() => ClaimCaseResponse._();
  static $pb.GeneratedMessage $_createMessage() => ClaimCaseResponse._();
  @$core.override
  ClaimCaseResponse createEmptyInstance() => ClaimCaseResponse._();
  @$core.pragma('dart2js:noInline')
  static ClaimCaseResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ClaimCaseResponse>(
          ClaimCaseResponse.$_createMessage);
  static ClaimCaseResponse? _defaultInstance;
}

class ResolveCaseRequest extends $pb.GeneratedMessage {
  factory ResolveCaseRequest({
    $core.String? caseId,
    $core.String? action,
    $core.String? reason,
    $core.String? severity,
  }) {
    final result = ResolveCaseRequest._();
    if (caseId != null) result.caseId = caseId;
    if (action != null) result.action = action;
    if (reason != null) result.reason = reason;
    if (severity != null) result.severity = severity;
    return result;
  }

  ResolveCaseRequest._();

  factory ResolveCaseRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveCaseRequest()..mergeFromBuffer(data, registry);
  factory ResolveCaseRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveCaseRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResolveCaseRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: ResolveCaseRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'caseId')
    ..aOS(2, _omitFieldNames ? '' : 'action')
    ..aOS(3, _omitFieldNames ? '' : 'reason')
    ..aOS(4, _omitFieldNames ? '' : 'severity')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveCaseRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveCaseRequest copyWith(void Function(ResolveCaseRequest) updates) =>
      super.copyWith((message) => updates(message as ResolveCaseRequest))
          as ResolveCaseRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ResolveCaseRequest() / ResolveCaseRequest.new instead')
  static ResolveCaseRequest create() => ResolveCaseRequest._();
  static $pb.GeneratedMessage $_createMessage() => ResolveCaseRequest._();
  @$core.override
  ResolveCaseRequest createEmptyInstance() => ResolveCaseRequest._();
  @$core.pragma('dart2js:noInline')
  static ResolveCaseRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResolveCaseRequest>(
          ResolveCaseRequest.$_createMessage);
  static ResolveCaseRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get caseId => $_getSZ(0);
  @$pb.TagNumber(1)
  set caseId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCaseId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCaseId() => $_clearField(1);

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

  /// low | medium | high, or empty.
  @$pb.TagNumber(4)
  $core.String get severity => $_getSZ(3);
  @$pb.TagNumber(4)
  set severity($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSeverity() => $_has(3);
  @$pb.TagNumber(4)
  void clearSeverity() => $_clearField(4);
}

class ResolveCaseResponse extends $pb.GeneratedMessage {
  factory ResolveCaseResponse() => ResolveCaseResponse._();

  ResolveCaseResponse._();

  factory ResolveCaseResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveCaseResponse()..mergeFromBuffer(data, registry);
  factory ResolveCaseResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveCaseResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResolveCaseResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: ResolveCaseResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveCaseResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveCaseResponse copyWith(void Function(ResolveCaseResponse) updates) =>
      super.copyWith((message) => updates(message as ResolveCaseResponse))
          as ResolveCaseResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ResolveCaseResponse() / ResolveCaseResponse.new instead')
  static ResolveCaseResponse create() => ResolveCaseResponse._();
  static $pb.GeneratedMessage $_createMessage() => ResolveCaseResponse._();
  @$core.override
  ResolveCaseResponse createEmptyInstance() => ResolveCaseResponse._();
  @$core.pragma('dart2js:noInline')
  static ResolveCaseResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResolveCaseResponse>(
          ResolveCaseResponse.$_createMessage);
  static ResolveCaseResponse? _defaultInstance;
}

class MyModerationNoticeRequest extends $pb.GeneratedMessage {
  factory MyModerationNoticeRequest({
    $core.String? caseId,
  }) {
    final result = MyModerationNoticeRequest._();
    if (caseId != null) result.caseId = caseId;
    return result;
  }

  MyModerationNoticeRequest._();

  factory MyModerationNoticeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyModerationNoticeRequest()..mergeFromBuffer(data, registry);
  factory MyModerationNoticeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyModerationNoticeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyModerationNoticeRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: MyModerationNoticeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'caseId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyModerationNoticeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyModerationNoticeRequest copyWith(
          void Function(MyModerationNoticeRequest) updates) =>
      super.copyWith((message) => updates(message as MyModerationNoticeRequest))
          as MyModerationNoticeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyModerationNoticeRequest() / MyModerationNoticeRequest.new instead')
  static MyModerationNoticeRequest create() => MyModerationNoticeRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      MyModerationNoticeRequest._();
  @$core.override
  MyModerationNoticeRequest createEmptyInstance() =>
      MyModerationNoticeRequest._();
  @$core.pragma('dart2js:noInline')
  static MyModerationNoticeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyModerationNoticeRequest>(
          MyModerationNoticeRequest.$_createMessage);
  static MyModerationNoticeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get caseId => $_getSZ(0);
  @$pb.TagNumber(1)
  set caseId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCaseId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCaseId() => $_clearField(1);
}

class MyModerationNoticeResponse extends $pb.GeneratedMessage {
  factory MyModerationNoticeResponse({
    $core.bool? found,
    $core.String? targetType,
    $core.String? excerpt,
    $core.String? status,
    $core.String? reason,
    $core.String? action,
  }) {
    final result = MyModerationNoticeResponse._();
    if (found != null) result.found = found;
    if (targetType != null) result.targetType = targetType;
    if (excerpt != null) result.excerpt = excerpt;
    if (status != null) result.status = status;
    if (reason != null) result.reason = reason;
    if (action != null) result.action = action;
    return result;
  }

  MyModerationNoticeResponse._();

  factory MyModerationNoticeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyModerationNoticeResponse()..mergeFromBuffer(data, registry);
  factory MyModerationNoticeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyModerationNoticeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyModerationNoticeResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: MyModerationNoticeResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'found')
    ..aOS(2, _omitFieldNames ? '' : 'targetType')
    ..aOS(3, _omitFieldNames ? '' : 'excerpt')
    ..aOS(4, _omitFieldNames ? '' : 'status')
    ..aOS(5, _omitFieldNames ? '' : 'reason')
    ..aOS(6, _omitFieldNames ? '' : 'action')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyModerationNoticeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyModerationNoticeResponse copyWith(
          void Function(MyModerationNoticeResponse) updates) =>
      super.copyWith(
              (message) => updates(message as MyModerationNoticeResponse))
          as MyModerationNoticeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyModerationNoticeResponse() / MyModerationNoticeResponse.new instead')
  static MyModerationNoticeResponse create() => MyModerationNoticeResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      MyModerationNoticeResponse._();
  @$core.override
  MyModerationNoticeResponse createEmptyInstance() =>
      MyModerationNoticeResponse._();
  @$core.pragma('dart2js:noInline')
  static MyModerationNoticeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyModerationNoticeResponse>(
          MyModerationNoticeResponse.$_createMessage);
  static MyModerationNoticeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get found => $_getBF(0);
  @$pb.TagNumber(1)
  set found($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFound() => $_has(0);
  @$pb.TagNumber(1)
  void clearFound() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get targetType => $_getSZ(1);
  @$pb.TagNumber(2)
  set targetType($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTargetType() => $_has(1);
  @$pb.TagNumber(2)
  void clearTargetType() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get excerpt => $_getSZ(2);
  @$pb.TagNumber(3)
  set excerpt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasExcerpt() => $_has(2);
  @$pb.TagNumber(3)
  void clearExcerpt() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get status => $_getSZ(3);
  @$pb.TagNumber(4)
  set status($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasStatus() => $_has(3);
  @$pb.TagNumber(4)
  void clearStatus() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get reason => $_getSZ(4);
  @$pb.TagNumber(5)
  set reason($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasReason() => $_has(4);
  @$pb.TagNumber(5)
  void clearReason() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get action => $_getSZ(5);
  @$pb.TagNumber(6)
  set action($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAction() => $_has(5);
  @$pb.TagNumber(6)
  void clearAction() => $_clearField(6);
}

class SanctionUserRequest extends $pb.GeneratedMessage {
  factory SanctionUserRequest({
    $core.String? userId,
    $core.String? kind,
    $core.String? until,
    $core.String? reason,
    $core.String? caseId,
  }) {
    final result = SanctionUserRequest._();
    if (userId != null) result.userId = userId;
    if (kind != null) result.kind = kind;
    if (until != null) result.until = until;
    if (reason != null) result.reason = reason;
    if (caseId != null) result.caseId = caseId;
    return result;
  }

  SanctionUserRequest._();

  factory SanctionUserRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SanctionUserRequest()..mergeFromBuffer(data, registry);
  factory SanctionUserRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SanctionUserRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SanctionUserRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: SanctionUserRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'kind')
    ..aOS(3, _omitFieldNames ? '' : 'until')
    ..aOS(4, _omitFieldNames ? '' : 'reason')
    ..aOS(5, _omitFieldNames ? '' : 'caseId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SanctionUserRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SanctionUserRequest copyWith(void Function(SanctionUserRequest) updates) =>
      super.copyWith((message) => updates(message as SanctionUserRequest))
          as SanctionUserRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SanctionUserRequest() / SanctionUserRequest.new instead')
  static SanctionUserRequest create() => SanctionUserRequest._();
  static $pb.GeneratedMessage $_createMessage() => SanctionUserRequest._();
  @$core.override
  SanctionUserRequest createEmptyInstance() => SanctionUserRequest._();
  @$core.pragma('dart2js:noInline')
  static SanctionUserRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SanctionUserRequest>(
          SanctionUserRequest.$_createMessage);
  static SanctionUserRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  /// warn | suspend | ban
  @$pb.TagNumber(2)
  $core.String get kind => $_getSZ(1);
  @$pb.TagNumber(2)
  set kind($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasKind() => $_has(1);
  @$pb.TagNumber(2)
  void clearKind() => $_clearField(2);

  /// RFC 3339; empty for a warning or a permanent ban.
  @$pb.TagNumber(3)
  $core.String get until => $_getSZ(2);
  @$pb.TagNumber(3)
  set until($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUntil() => $_has(2);
  @$pb.TagNumber(3)
  void clearUntil() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get reason => $_getSZ(3);
  @$pb.TagNumber(4)
  set reason($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasReason() => $_has(3);
  @$pb.TagNumber(4)
  void clearReason() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get caseId => $_getSZ(4);
  @$pb.TagNumber(5)
  set caseId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCaseId() => $_has(4);
  @$pb.TagNumber(5)
  void clearCaseId() => $_clearField(5);
}

class SanctionUserResponse extends $pb.GeneratedMessage {
  factory SanctionUserResponse({
    $core.String? sanctionId,
  }) {
    final result = SanctionUserResponse._();
    if (sanctionId != null) result.sanctionId = sanctionId;
    return result;
  }

  SanctionUserResponse._();

  factory SanctionUserResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SanctionUserResponse()..mergeFromBuffer(data, registry);
  factory SanctionUserResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SanctionUserResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SanctionUserResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: SanctionUserResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'sanctionId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SanctionUserResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SanctionUserResponse copyWith(void Function(SanctionUserResponse) updates) =>
      super.copyWith((message) => updates(message as SanctionUserResponse))
          as SanctionUserResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SanctionUserResponse() / SanctionUserResponse.new instead')
  static SanctionUserResponse create() => SanctionUserResponse._();
  static $pb.GeneratedMessage $_createMessage() => SanctionUserResponse._();
  @$core.override
  SanctionUserResponse createEmptyInstance() => SanctionUserResponse._();
  @$core.pragma('dart2js:noInline')
  static SanctionUserResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SanctionUserResponse>(
          SanctionUserResponse.$_createMessage);
  static SanctionUserResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sanctionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sanctionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSanctionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSanctionId() => $_clearField(1);
}

class SanctionOrgRequest extends $pb.GeneratedMessage {
  factory SanctionOrgRequest({
    $core.String? orgId,
    $core.String? kind,
    $core.String? until,
    $core.int? perDay,
    $core.String? reason,
  }) {
    final result = SanctionOrgRequest._();
    if (orgId != null) result.orgId = orgId;
    if (kind != null) result.kind = kind;
    if (until != null) result.until = until;
    if (perDay != null) result.perDay = perDay;
    if (reason != null) result.reason = reason;
    return result;
  }

  SanctionOrgRequest._();

  factory SanctionOrgRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SanctionOrgRequest()..mergeFromBuffer(data, registry);
  factory SanctionOrgRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SanctionOrgRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SanctionOrgRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: SanctionOrgRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'orgId')
    ..aOS(2, _omitFieldNames ? '' : 'kind')
    ..aOS(3, _omitFieldNames ? '' : 'until')
    ..aI(4, _omitFieldNames ? '' : 'perDay')
    ..aOS(5, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SanctionOrgRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SanctionOrgRequest copyWith(void Function(SanctionOrgRequest) updates) =>
      super.copyWith((message) => updates(message as SanctionOrgRequest))
          as SanctionOrgRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SanctionOrgRequest() / SanctionOrgRequest.new instead')
  static SanctionOrgRequest create() => SanctionOrgRequest._();
  static $pb.GeneratedMessage $_createMessage() => SanctionOrgRequest._();
  @$core.override
  SanctionOrgRequest createEmptyInstance() => SanctionOrgRequest._();
  @$core.pragma('dart2js:noInline')
  static SanctionOrgRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SanctionOrgRequest>(
          SanctionOrgRequest.$_createMessage);
  static SanctionOrgRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get orgId => $_getSZ(0);
  @$pb.TagNumber(1)
  set orgId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOrgId() => $_has(0);
  @$pb.TagNumber(1)
  void clearOrgId() => $_clearField(1);

  /// suspend | throttle
  @$pb.TagNumber(2)
  $core.String get kind => $_getSZ(1);
  @$pb.TagNumber(2)
  set kind($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasKind() => $_has(1);
  @$pb.TagNumber(2)
  void clearKind() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get until => $_getSZ(2);
  @$pb.TagNumber(3)
  set until($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUntil() => $_has(2);
  @$pb.TagNumber(3)
  void clearUntil() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get perDay => $_getIZ(3);
  @$pb.TagNumber(4)
  set perDay($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPerDay() => $_has(3);
  @$pb.TagNumber(4)
  void clearPerDay() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get reason => $_getSZ(4);
  @$pb.TagNumber(5)
  set reason($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasReason() => $_has(4);
  @$pb.TagNumber(5)
  void clearReason() => $_clearField(5);
}

class SanctionOrgResponse extends $pb.GeneratedMessage {
  factory SanctionOrgResponse({
    $core.String? sanctionId,
  }) {
    final result = SanctionOrgResponse._();
    if (sanctionId != null) result.sanctionId = sanctionId;
    return result;
  }

  SanctionOrgResponse._();

  factory SanctionOrgResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SanctionOrgResponse()..mergeFromBuffer(data, registry);
  factory SanctionOrgResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SanctionOrgResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SanctionOrgResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: SanctionOrgResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'sanctionId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SanctionOrgResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SanctionOrgResponse copyWith(void Function(SanctionOrgResponse) updates) =>
      super.copyWith((message) => updates(message as SanctionOrgResponse))
          as SanctionOrgResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SanctionOrgResponse() / SanctionOrgResponse.new instead')
  static SanctionOrgResponse create() => SanctionOrgResponse._();
  static $pb.GeneratedMessage $_createMessage() => SanctionOrgResponse._();
  @$core.override
  SanctionOrgResponse createEmptyInstance() => SanctionOrgResponse._();
  @$core.pragma('dart2js:noInline')
  static SanctionOrgResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SanctionOrgResponse>(
          SanctionOrgResponse.$_createMessage);
  static SanctionOrgResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sanctionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sanctionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSanctionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSanctionId() => $_clearField(1);
}

class LiftSanctionRequest extends $pb.GeneratedMessage {
  factory LiftSanctionRequest({
    $core.String? sanctionId,
    $core.String? reason,
  }) {
    final result = LiftSanctionRequest._();
    if (sanctionId != null) result.sanctionId = sanctionId;
    if (reason != null) result.reason = reason;
    return result;
  }

  LiftSanctionRequest._();

  factory LiftSanctionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LiftSanctionRequest()..mergeFromBuffer(data, registry);
  factory LiftSanctionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LiftSanctionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LiftSanctionRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: LiftSanctionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'sanctionId')
    ..aOS(2, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LiftSanctionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LiftSanctionRequest copyWith(void Function(LiftSanctionRequest) updates) =>
      super.copyWith((message) => updates(message as LiftSanctionRequest))
          as LiftSanctionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use LiftSanctionRequest() / LiftSanctionRequest.new instead')
  static LiftSanctionRequest create() => LiftSanctionRequest._();
  static $pb.GeneratedMessage $_createMessage() => LiftSanctionRequest._();
  @$core.override
  LiftSanctionRequest createEmptyInstance() => LiftSanctionRequest._();
  @$core.pragma('dart2js:noInline')
  static LiftSanctionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LiftSanctionRequest>(
          LiftSanctionRequest.$_createMessage);
  static LiftSanctionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sanctionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sanctionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSanctionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSanctionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get reason => $_getSZ(1);
  @$pb.TagNumber(2)
  set reason($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReason() => $_has(1);
  @$pb.TagNumber(2)
  void clearReason() => $_clearField(2);
}

class LiftSanctionResponse extends $pb.GeneratedMessage {
  factory LiftSanctionResponse() => LiftSanctionResponse._();

  LiftSanctionResponse._();

  factory LiftSanctionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LiftSanctionResponse()..mergeFromBuffer(data, registry);
  factory LiftSanctionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LiftSanctionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LiftSanctionResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: LiftSanctionResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LiftSanctionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LiftSanctionResponse copyWith(void Function(LiftSanctionResponse) updates) =>
      super.copyWith((message) => updates(message as LiftSanctionResponse))
          as LiftSanctionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LiftSanctionResponse() / LiftSanctionResponse.new instead')
  static LiftSanctionResponse create() => LiftSanctionResponse._();
  static $pb.GeneratedMessage $_createMessage() => LiftSanctionResponse._();
  @$core.override
  LiftSanctionResponse createEmptyInstance() => LiftSanctionResponse._();
  @$core.pragma('dart2js:noInline')
  static LiftSanctionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LiftSanctionResponse>(
          LiftSanctionResponse.$_createMessage);
  static LiftSanctionResponse? _defaultInstance;
}

class OpsSanctionsRequest extends $pb.GeneratedMessage {
  factory OpsSanctionsRequest({
    $core.bool? active,
  }) {
    final result = OpsSanctionsRequest._();
    if (active != null) result.active = active;
    return result;
  }

  OpsSanctionsRequest._();

  factory OpsSanctionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSanctionsRequest()..mergeFromBuffer(data, registry);
  factory OpsSanctionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSanctionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsSanctionsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsSanctionsRequest.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'active')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSanctionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSanctionsRequest copyWith(void Function(OpsSanctionsRequest) updates) =>
      super.copyWith((message) => updates(message as OpsSanctionsRequest))
          as OpsSanctionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use OpsSanctionsRequest() / OpsSanctionsRequest.new instead')
  static OpsSanctionsRequest create() => OpsSanctionsRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsSanctionsRequest._();
  @$core.override
  OpsSanctionsRequest createEmptyInstance() => OpsSanctionsRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsSanctionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsSanctionsRequest>(
          OpsSanctionsRequest.$_createMessage);
  static OpsSanctionsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get active => $_getBF(0);
  @$pb.TagNumber(1)
  set active($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasActive() => $_has(0);
  @$pb.TagNumber(1)
  void clearActive() => $_clearField(1);
}

class OpsSanctionsResponse extends $pb.GeneratedMessage {
  factory OpsSanctionsResponse({
    $core.String? json,
  }) {
    final result = OpsSanctionsResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsSanctionsResponse._();

  factory OpsSanctionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSanctionsResponse()..mergeFromBuffer(data, registry);
  factory OpsSanctionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSanctionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsSanctionsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsSanctionsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSanctionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSanctionsResponse copyWith(void Function(OpsSanctionsResponse) updates) =>
      super.copyWith((message) => updates(message as OpsSanctionsResponse))
          as OpsSanctionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsSanctionsResponse() / OpsSanctionsResponse.new instead')
  static OpsSanctionsResponse create() => OpsSanctionsResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsSanctionsResponse._();
  @$core.override
  OpsSanctionsResponse createEmptyInstance() => OpsSanctionsResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsSanctionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsSanctionsResponse>(
          OpsSanctionsResponse.$_createMessage);
  static OpsSanctionsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsFindAccountRequest extends $pb.GeneratedMessage {
  factory OpsFindAccountRequest({
    $core.String? query,
  }) {
    final result = OpsFindAccountRequest._();
    if (query != null) result.query = query;
    return result;
  }

  OpsFindAccountRequest._();

  factory OpsFindAccountRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsFindAccountRequest()..mergeFromBuffer(data, registry);
  factory OpsFindAccountRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsFindAccountRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsFindAccountRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsFindAccountRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'query')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsFindAccountRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsFindAccountRequest copyWith(
          void Function(OpsFindAccountRequest) updates) =>
      super.copyWith((message) => updates(message as OpsFindAccountRequest))
          as OpsFindAccountRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsFindAccountRequest() / OpsFindAccountRequest.new instead')
  static OpsFindAccountRequest create() => OpsFindAccountRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsFindAccountRequest._();
  @$core.override
  OpsFindAccountRequest createEmptyInstance() => OpsFindAccountRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsFindAccountRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsFindAccountRequest>(
          OpsFindAccountRequest.$_createMessage);
  static OpsFindAccountRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get query => $_getSZ(0);
  @$pb.TagNumber(1)
  set query($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQuery() => $_has(0);
  @$pb.TagNumber(1)
  void clearQuery() => $_clearField(1);
}

/// json: {user_id, name, username, email, active} or "null".
class OpsFindAccountResponse extends $pb.GeneratedMessage {
  factory OpsFindAccountResponse({
    $core.String? json,
  }) {
    final result = OpsFindAccountResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsFindAccountResponse._();

  factory OpsFindAccountResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsFindAccountResponse()..mergeFromBuffer(data, registry);
  factory OpsFindAccountResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsFindAccountResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsFindAccountResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsFindAccountResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsFindAccountResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsFindAccountResponse copyWith(
          void Function(OpsFindAccountResponse) updates) =>
      super.copyWith((message) => updates(message as OpsFindAccountResponse))
          as OpsFindAccountResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsFindAccountResponse() / OpsFindAccountResponse.new instead')
  static OpsFindAccountResponse create() => OpsFindAccountResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsFindAccountResponse._();
  @$core.override
  OpsFindAccountResponse createEmptyInstance() => OpsFindAccountResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsFindAccountResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsFindAccountResponse>(
          OpsFindAccountResponse.$_createMessage);
  static OpsFindAccountResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class MyRestrictionRequest extends $pb.GeneratedMessage {
  factory MyRestrictionRequest() => MyRestrictionRequest._();

  MyRestrictionRequest._();

  factory MyRestrictionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRestrictionRequest()..mergeFromBuffer(data, registry);
  factory MyRestrictionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRestrictionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyRestrictionRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: MyRestrictionRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRestrictionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRestrictionRequest copyWith(void Function(MyRestrictionRequest) updates) =>
      super.copyWith((message) => updates(message as MyRestrictionRequest))
          as MyRestrictionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyRestrictionRequest() / MyRestrictionRequest.new instead')
  static MyRestrictionRequest create() => MyRestrictionRequest._();
  static $pb.GeneratedMessage $_createMessage() => MyRestrictionRequest._();
  @$core.override
  MyRestrictionRequest createEmptyInstance() => MyRestrictionRequest._();
  @$core.pragma('dart2js:noInline')
  static MyRestrictionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyRestrictionRequest>(
          MyRestrictionRequest.$_createMessage);
  static MyRestrictionRequest? _defaultInstance;
}

/// json: {id, kind, until, reason} or "null".
class MyRestrictionResponse extends $pb.GeneratedMessage {
  factory MyRestrictionResponse({
    $core.String? json,
  }) {
    final result = MyRestrictionResponse._();
    if (json != null) result.json = json;
    return result;
  }

  MyRestrictionResponse._();

  factory MyRestrictionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRestrictionResponse()..mergeFromBuffer(data, registry);
  factory MyRestrictionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRestrictionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyRestrictionResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: MyRestrictionResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRestrictionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRestrictionResponse copyWith(
          void Function(MyRestrictionResponse) updates) =>
      super.copyWith((message) => updates(message as MyRestrictionResponse))
          as MyRestrictionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyRestrictionResponse() / MyRestrictionResponse.new instead')
  static MyRestrictionResponse create() => MyRestrictionResponse._();
  static $pb.GeneratedMessage $_createMessage() => MyRestrictionResponse._();
  @$core.override
  MyRestrictionResponse createEmptyInstance() => MyRestrictionResponse._();
  @$core.pragma('dart2js:noInline')
  static MyRestrictionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyRestrictionResponse>(
          MyRestrictionResponse.$_createMessage);
  static MyRestrictionResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class MyAppealableRequest extends $pb.GeneratedMessage {
  factory MyAppealableRequest() => MyAppealableRequest._();

  MyAppealableRequest._();

  factory MyAppealableRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyAppealableRequest()..mergeFromBuffer(data, registry);
  factory MyAppealableRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyAppealableRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyAppealableRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: MyAppealableRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyAppealableRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyAppealableRequest copyWith(void Function(MyAppealableRequest) updates) =>
      super.copyWith((message) => updates(message as MyAppealableRequest))
          as MyAppealableRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use MyAppealableRequest() / MyAppealableRequest.new instead')
  static MyAppealableRequest create() => MyAppealableRequest._();
  static $pb.GeneratedMessage $_createMessage() => MyAppealableRequest._();
  @$core.override
  MyAppealableRequest createEmptyInstance() => MyAppealableRequest._();
  @$core.pragma('dart2js:noInline')
  static MyAppealableRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyAppealableRequest>(
          MyAppealableRequest.$_createMessage);
  static MyAppealableRequest? _defaultInstance;
}

class MyAppealableResponse extends $pb.GeneratedMessage {
  factory MyAppealableResponse({
    $core.String? json,
  }) {
    final result = MyAppealableResponse._();
    if (json != null) result.json = json;
    return result;
  }

  MyAppealableResponse._();

  factory MyAppealableResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyAppealableResponse()..mergeFromBuffer(data, registry);
  factory MyAppealableResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyAppealableResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyAppealableResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: MyAppealableResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyAppealableResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyAppealableResponse copyWith(void Function(MyAppealableResponse) updates) =>
      super.copyWith((message) => updates(message as MyAppealableResponse))
          as MyAppealableResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyAppealableResponse() / MyAppealableResponse.new instead')
  static MyAppealableResponse create() => MyAppealableResponse._();
  static $pb.GeneratedMessage $_createMessage() => MyAppealableResponse._();
  @$core.override
  MyAppealableResponse createEmptyInstance() => MyAppealableResponse._();
  @$core.pragma('dart2js:noInline')
  static MyAppealableResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyAppealableResponse>(
          MyAppealableResponse.$_createMessage);
  static MyAppealableResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class MyAppealsRequest extends $pb.GeneratedMessage {
  factory MyAppealsRequest() => MyAppealsRequest._();

  MyAppealsRequest._();

  factory MyAppealsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyAppealsRequest()..mergeFromBuffer(data, registry);
  factory MyAppealsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyAppealsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyAppealsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: MyAppealsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyAppealsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyAppealsRequest copyWith(void Function(MyAppealsRequest) updates) =>
      super.copyWith((message) => updates(message as MyAppealsRequest))
          as MyAppealsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyAppealsRequest() / MyAppealsRequest.new instead')
  static MyAppealsRequest create() => MyAppealsRequest._();
  static $pb.GeneratedMessage $_createMessage() => MyAppealsRequest._();
  @$core.override
  MyAppealsRequest createEmptyInstance() => MyAppealsRequest._();
  @$core.pragma('dart2js:noInline')
  static MyAppealsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyAppealsRequest>(
          MyAppealsRequest.$_createMessage);
  static MyAppealsRequest? _defaultInstance;
}

class MyAppealsResponse extends $pb.GeneratedMessage {
  factory MyAppealsResponse({
    $core.String? json,
  }) {
    final result = MyAppealsResponse._();
    if (json != null) result.json = json;
    return result;
  }

  MyAppealsResponse._();

  factory MyAppealsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyAppealsResponse()..mergeFromBuffer(data, registry);
  factory MyAppealsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyAppealsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyAppealsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: MyAppealsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyAppealsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyAppealsResponse copyWith(void Function(MyAppealsResponse) updates) =>
      super.copyWith((message) => updates(message as MyAppealsResponse))
          as MyAppealsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyAppealsResponse() / MyAppealsResponse.new instead')
  static MyAppealsResponse create() => MyAppealsResponse._();
  static $pb.GeneratedMessage $_createMessage() => MyAppealsResponse._();
  @$core.override
  MyAppealsResponse createEmptyInstance() => MyAppealsResponse._();
  @$core.pragma('dart2js:noInline')
  static MyAppealsResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyAppealsResponse>(
          MyAppealsResponse.$_createMessage);
  static MyAppealsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class SubmitAppealRequest extends $pb.GeneratedMessage {
  factory SubmitAppealRequest({
    $core.String? decisionType,
    $core.String? decisionId,
    $core.String? body,
  }) {
    final result = SubmitAppealRequest._();
    if (decisionType != null) result.decisionType = decisionType;
    if (decisionId != null) result.decisionId = decisionId;
    if (body != null) result.body = body;
    return result;
  }

  SubmitAppealRequest._();

  factory SubmitAppealRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitAppealRequest()..mergeFromBuffer(data, registry);
  factory SubmitAppealRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitAppealRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubmitAppealRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: SubmitAppealRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'decisionType')
    ..aOS(2, _omitFieldNames ? '' : 'decisionId')
    ..aOS(3, _omitFieldNames ? '' : 'body')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitAppealRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitAppealRequest copyWith(void Function(SubmitAppealRequest) updates) =>
      super.copyWith((message) => updates(message as SubmitAppealRequest))
          as SubmitAppealRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SubmitAppealRequest() / SubmitAppealRequest.new instead')
  static SubmitAppealRequest create() => SubmitAppealRequest._();
  static $pb.GeneratedMessage $_createMessage() => SubmitAppealRequest._();
  @$core.override
  SubmitAppealRequest createEmptyInstance() => SubmitAppealRequest._();
  @$core.pragma('dart2js:noInline')
  static SubmitAppealRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubmitAppealRequest>(
          SubmitAppealRequest.$_createMessage);
  static SubmitAppealRequest? _defaultInstance;

  /// sanction | report_case | cv_revocation | credential | code_check | record_revocation
  @$pb.TagNumber(1)
  $core.String get decisionType => $_getSZ(0);
  @$pb.TagNumber(1)
  set decisionType($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDecisionType() => $_has(0);
  @$pb.TagNumber(1)
  void clearDecisionType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get decisionId => $_getSZ(1);
  @$pb.TagNumber(2)
  set decisionId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDecisionId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDecisionId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get body => $_getSZ(2);
  @$pb.TagNumber(3)
  set body($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBody() => $_has(2);
  @$pb.TagNumber(3)
  void clearBody() => $_clearField(3);
}

class SubmitAppealResponse extends $pb.GeneratedMessage {
  factory SubmitAppealResponse({
    $core.String? appealId,
  }) {
    final result = SubmitAppealResponse._();
    if (appealId != null) result.appealId = appealId;
    return result;
  }

  SubmitAppealResponse._();

  factory SubmitAppealResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitAppealResponse()..mergeFromBuffer(data, registry);
  factory SubmitAppealResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitAppealResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubmitAppealResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: SubmitAppealResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'appealId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitAppealResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitAppealResponse copyWith(void Function(SubmitAppealResponse) updates) =>
      super.copyWith((message) => updates(message as SubmitAppealResponse))
          as SubmitAppealResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SubmitAppealResponse() / SubmitAppealResponse.new instead')
  static SubmitAppealResponse create() => SubmitAppealResponse._();
  static $pb.GeneratedMessage $_createMessage() => SubmitAppealResponse._();
  @$core.override
  SubmitAppealResponse createEmptyInstance() => SubmitAppealResponse._();
  @$core.pragma('dart2js:noInline')
  static SubmitAppealResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubmitAppealResponse>(
          SubmitAppealResponse.$_createMessage);
  static SubmitAppealResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appealId => $_getSZ(0);
  @$pb.TagNumber(1)
  set appealId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppealId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppealId() => $_clearField(1);
}

class OpsFileAppealRequest extends $pb.GeneratedMessage {
  factory OpsFileAppealRequest({
    $core.String? decisionType,
    $core.String? decisionId,
    $core.String? body,
    $core.String? reason,
  }) {
    final result = OpsFileAppealRequest._();
    if (decisionType != null) result.decisionType = decisionType;
    if (decisionId != null) result.decisionId = decisionId;
    if (body != null) result.body = body;
    if (reason != null) result.reason = reason;
    return result;
  }

  OpsFileAppealRequest._();

  factory OpsFileAppealRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsFileAppealRequest()..mergeFromBuffer(data, registry);
  factory OpsFileAppealRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsFileAppealRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsFileAppealRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsFileAppealRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'decisionType')
    ..aOS(2, _omitFieldNames ? '' : 'decisionId')
    ..aOS(3, _omitFieldNames ? '' : 'body')
    ..aOS(4, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsFileAppealRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsFileAppealRequest copyWith(void Function(OpsFileAppealRequest) updates) =>
      super.copyWith((message) => updates(message as OpsFileAppealRequest))
          as OpsFileAppealRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsFileAppealRequest() / OpsFileAppealRequest.new instead')
  static OpsFileAppealRequest create() => OpsFileAppealRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsFileAppealRequest._();
  @$core.override
  OpsFileAppealRequest createEmptyInstance() => OpsFileAppealRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsFileAppealRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsFileAppealRequest>(
          OpsFileAppealRequest.$_createMessage);
  static OpsFileAppealRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get decisionType => $_getSZ(0);
  @$pb.TagNumber(1)
  set decisionType($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDecisionType() => $_has(0);
  @$pb.TagNumber(1)
  void clearDecisionType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get decisionId => $_getSZ(1);
  @$pb.TagNumber(2)
  set decisionId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDecisionId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDecisionId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get body => $_getSZ(2);
  @$pb.TagNumber(3)
  set body($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBody() => $_has(2);
  @$pb.TagNumber(3)
  void clearBody() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get reason => $_getSZ(3);
  @$pb.TagNumber(4)
  set reason($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasReason() => $_has(3);
  @$pb.TagNumber(4)
  void clearReason() => $_clearField(4);
}

class OpsFileAppealResponse extends $pb.GeneratedMessage {
  factory OpsFileAppealResponse({
    $core.String? appealId,
  }) {
    final result = OpsFileAppealResponse._();
    if (appealId != null) result.appealId = appealId;
    return result;
  }

  OpsFileAppealResponse._();

  factory OpsFileAppealResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsFileAppealResponse()..mergeFromBuffer(data, registry);
  factory OpsFileAppealResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsFileAppealResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsFileAppealResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsFileAppealResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'appealId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsFileAppealResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsFileAppealResponse copyWith(
          void Function(OpsFileAppealResponse) updates) =>
      super.copyWith((message) => updates(message as OpsFileAppealResponse))
          as OpsFileAppealResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsFileAppealResponse() / OpsFileAppealResponse.new instead')
  static OpsFileAppealResponse create() => OpsFileAppealResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsFileAppealResponse._();
  @$core.override
  OpsFileAppealResponse createEmptyInstance() => OpsFileAppealResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsFileAppealResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsFileAppealResponse>(
          OpsFileAppealResponse.$_createMessage);
  static OpsFileAppealResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appealId => $_getSZ(0);
  @$pb.TagNumber(1)
  set appealId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppealId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppealId() => $_clearField(1);
}

class OpsAppealsRequest extends $pb.GeneratedMessage {
  factory OpsAppealsRequest({
    $core.bool? open,
  }) {
    final result = OpsAppealsRequest._();
    if (open != null) result.open = open;
    return result;
  }

  OpsAppealsRequest._();

  factory OpsAppealsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAppealsRequest()..mergeFromBuffer(data, registry);
  factory OpsAppealsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAppealsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsAppealsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsAppealsRequest.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'open')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAppealsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAppealsRequest copyWith(void Function(OpsAppealsRequest) updates) =>
      super.copyWith((message) => updates(message as OpsAppealsRequest))
          as OpsAppealsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsAppealsRequest() / OpsAppealsRequest.new instead')
  static OpsAppealsRequest create() => OpsAppealsRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsAppealsRequest._();
  @$core.override
  OpsAppealsRequest createEmptyInstance() => OpsAppealsRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsAppealsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OpsAppealsRequest>(
          OpsAppealsRequest.$_createMessage);
  static OpsAppealsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get open => $_getBF(0);
  @$pb.TagNumber(1)
  set open($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOpen() => $_has(0);
  @$pb.TagNumber(1)
  void clearOpen() => $_clearField(1);
}

class OpsAppealsResponse extends $pb.GeneratedMessage {
  factory OpsAppealsResponse({
    $core.String? json,
  }) {
    final result = OpsAppealsResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsAppealsResponse._();

  factory OpsAppealsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAppealsResponse()..mergeFromBuffer(data, registry);
  factory OpsAppealsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAppealsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsAppealsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsAppealsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAppealsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAppealsResponse copyWith(void Function(OpsAppealsResponse) updates) =>
      super.copyWith((message) => updates(message as OpsAppealsResponse))
          as OpsAppealsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsAppealsResponse() / OpsAppealsResponse.new instead')
  static OpsAppealsResponse create() => OpsAppealsResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsAppealsResponse._();
  @$core.override
  OpsAppealsResponse createEmptyInstance() => OpsAppealsResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsAppealsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsAppealsResponse>(
          OpsAppealsResponse.$_createMessage);
  static OpsAppealsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsAppealCaseRequest extends $pb.GeneratedMessage {
  factory OpsAppealCaseRequest({
    $core.String? appealId,
  }) {
    final result = OpsAppealCaseRequest._();
    if (appealId != null) result.appealId = appealId;
    return result;
  }

  OpsAppealCaseRequest._();

  factory OpsAppealCaseRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAppealCaseRequest()..mergeFromBuffer(data, registry);
  factory OpsAppealCaseRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAppealCaseRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsAppealCaseRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsAppealCaseRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'appealId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAppealCaseRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAppealCaseRequest copyWith(void Function(OpsAppealCaseRequest) updates) =>
      super.copyWith((message) => updates(message as OpsAppealCaseRequest))
          as OpsAppealCaseRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsAppealCaseRequest() / OpsAppealCaseRequest.new instead')
  static OpsAppealCaseRequest create() => OpsAppealCaseRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsAppealCaseRequest._();
  @$core.override
  OpsAppealCaseRequest createEmptyInstance() => OpsAppealCaseRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsAppealCaseRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsAppealCaseRequest>(
          OpsAppealCaseRequest.$_createMessage);
  static OpsAppealCaseRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appealId => $_getSZ(0);
  @$pb.TagNumber(1)
  set appealId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppealId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppealId() => $_clearField(1);
}

class OpsAppealCaseResponse extends $pb.GeneratedMessage {
  factory OpsAppealCaseResponse({
    $core.String? json,
  }) {
    final result = OpsAppealCaseResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsAppealCaseResponse._();

  factory OpsAppealCaseResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAppealCaseResponse()..mergeFromBuffer(data, registry);
  factory OpsAppealCaseResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAppealCaseResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsAppealCaseResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsAppealCaseResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAppealCaseResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAppealCaseResponse copyWith(
          void Function(OpsAppealCaseResponse) updates) =>
      super.copyWith((message) => updates(message as OpsAppealCaseResponse))
          as OpsAppealCaseResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsAppealCaseResponse() / OpsAppealCaseResponse.new instead')
  static OpsAppealCaseResponse create() => OpsAppealCaseResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsAppealCaseResponse._();
  @$core.override
  OpsAppealCaseResponse createEmptyInstance() => OpsAppealCaseResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsAppealCaseResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsAppealCaseResponse>(
          OpsAppealCaseResponse.$_createMessage);
  static OpsAppealCaseResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class ClaimAppealRequest extends $pb.GeneratedMessage {
  factory ClaimAppealRequest({
    $core.String? appealId,
    $core.bool? claim,
  }) {
    final result = ClaimAppealRequest._();
    if (appealId != null) result.appealId = appealId;
    if (claim != null) result.claim = claim;
    return result;
  }

  ClaimAppealRequest._();

  factory ClaimAppealRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimAppealRequest()..mergeFromBuffer(data, registry);
  factory ClaimAppealRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimAppealRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClaimAppealRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: ClaimAppealRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'appealId')
    ..aOB(2, _omitFieldNames ? '' : 'claim')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimAppealRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimAppealRequest copyWith(void Function(ClaimAppealRequest) updates) =>
      super.copyWith((message) => updates(message as ClaimAppealRequest))
          as ClaimAppealRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ClaimAppealRequest() / ClaimAppealRequest.new instead')
  static ClaimAppealRequest create() => ClaimAppealRequest._();
  static $pb.GeneratedMessage $_createMessage() => ClaimAppealRequest._();
  @$core.override
  ClaimAppealRequest createEmptyInstance() => ClaimAppealRequest._();
  @$core.pragma('dart2js:noInline')
  static ClaimAppealRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClaimAppealRequest>(
          ClaimAppealRequest.$_createMessage);
  static ClaimAppealRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appealId => $_getSZ(0);
  @$pb.TagNumber(1)
  set appealId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppealId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppealId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get claim => $_getBF(1);
  @$pb.TagNumber(2)
  set claim($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasClaim() => $_has(1);
  @$pb.TagNumber(2)
  void clearClaim() => $_clearField(2);
}

class ClaimAppealResponse extends $pb.GeneratedMessage {
  factory ClaimAppealResponse() => ClaimAppealResponse._();

  ClaimAppealResponse._();

  factory ClaimAppealResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimAppealResponse()..mergeFromBuffer(data, registry);
  factory ClaimAppealResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimAppealResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClaimAppealResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: ClaimAppealResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimAppealResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimAppealResponse copyWith(void Function(ClaimAppealResponse) updates) =>
      super.copyWith((message) => updates(message as ClaimAppealResponse))
          as ClaimAppealResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ClaimAppealResponse() / ClaimAppealResponse.new instead')
  static ClaimAppealResponse create() => ClaimAppealResponse._();
  static $pb.GeneratedMessage $_createMessage() => ClaimAppealResponse._();
  @$core.override
  ClaimAppealResponse createEmptyInstance() => ClaimAppealResponse._();
  @$core.pragma('dart2js:noInline')
  static ClaimAppealResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClaimAppealResponse>(
          ClaimAppealResponse.$_createMessage);
  static ClaimAppealResponse? _defaultInstance;
}

class DecideAppealRequest extends $pb.GeneratedMessage {
  factory DecideAppealRequest({
    $core.String? appealId,
    $core.String? outcome,
    $core.String? reason,
  }) {
    final result = DecideAppealRequest._();
    if (appealId != null) result.appealId = appealId;
    if (outcome != null) result.outcome = outcome;
    if (reason != null) result.reason = reason;
    return result;
  }

  DecideAppealRequest._();

  factory DecideAppealRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideAppealRequest()..mergeFromBuffer(data, registry);
  factory DecideAppealRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideAppealRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DecideAppealRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: DecideAppealRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'appealId')
    ..aOS(2, _omitFieldNames ? '' : 'outcome')
    ..aOS(3, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideAppealRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideAppealRequest copyWith(void Function(DecideAppealRequest) updates) =>
      super.copyWith((message) => updates(message as DecideAppealRequest))
          as DecideAppealRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use DecideAppealRequest() / DecideAppealRequest.new instead')
  static DecideAppealRequest create() => DecideAppealRequest._();
  static $pb.GeneratedMessage $_createMessage() => DecideAppealRequest._();
  @$core.override
  DecideAppealRequest createEmptyInstance() => DecideAppealRequest._();
  @$core.pragma('dart2js:noInline')
  static DecideAppealRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DecideAppealRequest>(
          DecideAppealRequest.$_createMessage);
  static DecideAppealRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get appealId => $_getSZ(0);
  @$pb.TagNumber(1)
  set appealId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppealId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppealId() => $_clearField(1);

  /// upheld | overturned
  @$pb.TagNumber(2)
  $core.String get outcome => $_getSZ(1);
  @$pb.TagNumber(2)
  set outcome($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOutcome() => $_has(1);
  @$pb.TagNumber(2)
  void clearOutcome() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get reason => $_getSZ(2);
  @$pb.TagNumber(3)
  set reason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearReason() => $_clearField(3);
}

class DecideAppealResponse extends $pb.GeneratedMessage {
  factory DecideAppealResponse() => DecideAppealResponse._();

  DecideAppealResponse._();

  factory DecideAppealResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideAppealResponse()..mergeFromBuffer(data, registry);
  factory DecideAppealResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideAppealResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DecideAppealResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: DecideAppealResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideAppealResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideAppealResponse copyWith(void Function(DecideAppealResponse) updates) =>
      super.copyWith((message) => updates(message as DecideAppealResponse))
          as DecideAppealResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DecideAppealResponse() / DecideAppealResponse.new instead')
  static DecideAppealResponse create() => DecideAppealResponse._();
  static $pb.GeneratedMessage $_createMessage() => DecideAppealResponse._();
  @$core.override
  DecideAppealResponse createEmptyInstance() => DecideAppealResponse._();
  @$core.pragma('dart2js:noInline')
  static DecideAppealResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DecideAppealResponse>(
          DecideAppealResponse.$_createMessage);
  static DecideAppealResponse? _defaultInstance;
}

class OpsAuditSearchRequest extends $pb.GeneratedMessage {
  factory OpsAuditSearchRequest({
    $core.String? staffId,
    $core.String? action,
    $core.String? targetType,
    $core.String? targetId,
    $core.String? from,
    $core.String? to,
    $core.String? before,
    $core.int? limit,
  }) {
    final result = OpsAuditSearchRequest._();
    if (staffId != null) result.staffId = staffId;
    if (action != null) result.action = action;
    if (targetType != null) result.targetType = targetType;
    if (targetId != null) result.targetId = targetId;
    if (from != null) result.from = from;
    if (to != null) result.to = to;
    if (before != null) result.before = before;
    if (limit != null) result.limit = limit;
    return result;
  }

  OpsAuditSearchRequest._();

  factory OpsAuditSearchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAuditSearchRequest()..mergeFromBuffer(data, registry);
  factory OpsAuditSearchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAuditSearchRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsAuditSearchRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsAuditSearchRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'staffId')
    ..aOS(2, _omitFieldNames ? '' : 'action')
    ..aOS(3, _omitFieldNames ? '' : 'targetType')
    ..aOS(4, _omitFieldNames ? '' : 'targetId')
    ..aOS(5, _omitFieldNames ? '' : 'from')
    ..aOS(6, _omitFieldNames ? '' : 'to')
    ..aOS(7, _omitFieldNames ? '' : 'before')
    ..aI(8, _omitFieldNames ? '' : 'limit')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAuditSearchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAuditSearchRequest copyWith(
          void Function(OpsAuditSearchRequest) updates) =>
      super.copyWith((message) => updates(message as OpsAuditSearchRequest))
          as OpsAuditSearchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsAuditSearchRequest() / OpsAuditSearchRequest.new instead')
  static OpsAuditSearchRequest create() => OpsAuditSearchRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsAuditSearchRequest._();
  @$core.override
  OpsAuditSearchRequest createEmptyInstance() => OpsAuditSearchRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsAuditSearchRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsAuditSearchRequest>(
          OpsAuditSearchRequest.$_createMessage);
  static OpsAuditSearchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get staffId => $_getSZ(0);
  @$pb.TagNumber(1)
  set staffId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStaffId() => $_has(0);
  @$pb.TagNumber(1)
  void clearStaffId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get action => $_getSZ(1);
  @$pb.TagNumber(2)
  set action($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAction() => $_has(1);
  @$pb.TagNumber(2)
  void clearAction() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get targetType => $_getSZ(2);
  @$pb.TagNumber(3)
  set targetType($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTargetType() => $_has(2);
  @$pb.TagNumber(3)
  void clearTargetType() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get targetId => $_getSZ(3);
  @$pb.TagNumber(4)
  set targetId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTargetId() => $_has(3);
  @$pb.TagNumber(4)
  void clearTargetId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get from => $_getSZ(4);
  @$pb.TagNumber(5)
  set from($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasFrom() => $_has(4);
  @$pb.TagNumber(5)
  void clearFrom() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get to => $_getSZ(5);
  @$pb.TagNumber(6)
  set to($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTo() => $_has(5);
  @$pb.TagNumber(6)
  void clearTo() => $_clearField(6);

  /// Keyset paging: rows older than this.
  @$pb.TagNumber(7)
  $core.String get before => $_getSZ(6);
  @$pb.TagNumber(7)
  set before($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasBefore() => $_has(6);
  @$pb.TagNumber(7)
  void clearBefore() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get limit => $_getIZ(7);
  @$pb.TagNumber(8)
  set limit($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasLimit() => $_has(7);
  @$pb.TagNumber(8)
  void clearLimit() => $_clearField(8);
}

class OpsAuditSearchResponse extends $pb.GeneratedMessage {
  factory OpsAuditSearchResponse({
    $core.String? json,
  }) {
    final result = OpsAuditSearchResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsAuditSearchResponse._();

  factory OpsAuditSearchResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAuditSearchResponse()..mergeFromBuffer(data, registry);
  factory OpsAuditSearchResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAuditSearchResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsAuditSearchResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsAuditSearchResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAuditSearchResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAuditSearchResponse copyWith(
          void Function(OpsAuditSearchResponse) updates) =>
      super.copyWith((message) => updates(message as OpsAuditSearchResponse))
          as OpsAuditSearchResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsAuditSearchResponse() / OpsAuditSearchResponse.new instead')
  static OpsAuditSearchResponse create() => OpsAuditSearchResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsAuditSearchResponse._();
  @$core.override
  OpsAuditSearchResponse createEmptyInstance() => OpsAuditSearchResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsAuditSearchResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsAuditSearchResponse>(
          OpsAuditSearchResponse.$_createMessage);
  static OpsAuditSearchResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsAuditFiltersRequest extends $pb.GeneratedMessage {
  factory OpsAuditFiltersRequest() => OpsAuditFiltersRequest._();

  OpsAuditFiltersRequest._();

  factory OpsAuditFiltersRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAuditFiltersRequest()..mergeFromBuffer(data, registry);
  factory OpsAuditFiltersRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAuditFiltersRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsAuditFiltersRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsAuditFiltersRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAuditFiltersRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAuditFiltersRequest copyWith(
          void Function(OpsAuditFiltersRequest) updates) =>
      super.copyWith((message) => updates(message as OpsAuditFiltersRequest))
          as OpsAuditFiltersRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsAuditFiltersRequest() / OpsAuditFiltersRequest.new instead')
  static OpsAuditFiltersRequest create() => OpsAuditFiltersRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsAuditFiltersRequest._();
  @$core.override
  OpsAuditFiltersRequest createEmptyInstance() => OpsAuditFiltersRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsAuditFiltersRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsAuditFiltersRequest>(
          OpsAuditFiltersRequest.$_createMessage);
  static OpsAuditFiltersRequest? _defaultInstance;
}

class OpsAuditFiltersResponse extends $pb.GeneratedMessage {
  factory OpsAuditFiltersResponse({
    $core.String? json,
  }) {
    final result = OpsAuditFiltersResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsAuditFiltersResponse._();

  factory OpsAuditFiltersResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAuditFiltersResponse()..mergeFromBuffer(data, registry);
  factory OpsAuditFiltersResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAuditFiltersResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsAuditFiltersResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsAuditFiltersResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAuditFiltersResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAuditFiltersResponse copyWith(
          void Function(OpsAuditFiltersResponse) updates) =>
      super.copyWith((message) => updates(message as OpsAuditFiltersResponse))
          as OpsAuditFiltersResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsAuditFiltersResponse() / OpsAuditFiltersResponse.new instead')
  static OpsAuditFiltersResponse create() => OpsAuditFiltersResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsAuditFiltersResponse._();
  @$core.override
  OpsAuditFiltersResponse createEmptyInstance() => OpsAuditFiltersResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsAuditFiltersResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsAuditFiltersResponse>(
          OpsAuditFiltersResponse.$_createMessage);
  static OpsAuditFiltersResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsAuditExportRequest extends $pb.GeneratedMessage {
  factory OpsAuditExportRequest({
    $core.String? reason,
    $core.String? staffId,
    $core.String? action,
    $core.String? targetType,
    $core.String? from,
    $core.String? to,
  }) {
    final result = OpsAuditExportRequest._();
    if (reason != null) result.reason = reason;
    if (staffId != null) result.staffId = staffId;
    if (action != null) result.action = action;
    if (targetType != null) result.targetType = targetType;
    if (from != null) result.from = from;
    if (to != null) result.to = to;
    return result;
  }

  OpsAuditExportRequest._();

  factory OpsAuditExportRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAuditExportRequest()..mergeFromBuffer(data, registry);
  factory OpsAuditExportRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAuditExportRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsAuditExportRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsAuditExportRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'reason')
    ..aOS(2, _omitFieldNames ? '' : 'staffId')
    ..aOS(3, _omitFieldNames ? '' : 'action')
    ..aOS(4, _omitFieldNames ? '' : 'targetType')
    ..aOS(5, _omitFieldNames ? '' : 'from')
    ..aOS(6, _omitFieldNames ? '' : 'to')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAuditExportRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAuditExportRequest copyWith(
          void Function(OpsAuditExportRequest) updates) =>
      super.copyWith((message) => updates(message as OpsAuditExportRequest))
          as OpsAuditExportRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsAuditExportRequest() / OpsAuditExportRequest.new instead')
  static OpsAuditExportRequest create() => OpsAuditExportRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsAuditExportRequest._();
  @$core.override
  OpsAuditExportRequest createEmptyInstance() => OpsAuditExportRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsAuditExportRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsAuditExportRequest>(
          OpsAuditExportRequest.$_createMessage);
  static OpsAuditExportRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get reason => $_getSZ(0);
  @$pb.TagNumber(1)
  set reason($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasReason() => $_has(0);
  @$pb.TagNumber(1)
  void clearReason() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get staffId => $_getSZ(1);
  @$pb.TagNumber(2)
  set staffId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStaffId() => $_has(1);
  @$pb.TagNumber(2)
  void clearStaffId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get action => $_getSZ(2);
  @$pb.TagNumber(3)
  set action($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAction() => $_has(2);
  @$pb.TagNumber(3)
  void clearAction() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get targetType => $_getSZ(3);
  @$pb.TagNumber(4)
  set targetType($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTargetType() => $_has(3);
  @$pb.TagNumber(4)
  void clearTargetType() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get from => $_getSZ(4);
  @$pb.TagNumber(5)
  set from($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasFrom() => $_has(4);
  @$pb.TagNumber(5)
  void clearFrom() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get to => $_getSZ(5);
  @$pb.TagNumber(6)
  set to($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTo() => $_has(5);
  @$pb.TagNumber(6)
  void clearTo() => $_clearField(6);
}

class OpsAuditExportResponse extends $pb.GeneratedMessage {
  factory OpsAuditExportResponse({
    $core.String? json,
  }) {
    final result = OpsAuditExportResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsAuditExportResponse._();

  factory OpsAuditExportResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAuditExportResponse()..mergeFromBuffer(data, registry);
  factory OpsAuditExportResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAuditExportResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsAuditExportResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsAuditExportResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAuditExportResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAuditExportResponse copyWith(
          void Function(OpsAuditExportResponse) updates) =>
      super.copyWith((message) => updates(message as OpsAuditExportResponse))
          as OpsAuditExportResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsAuditExportResponse() / OpsAuditExportResponse.new instead')
  static OpsAuditExportResponse create() => OpsAuditExportResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsAuditExportResponse._();
  @$core.override
  OpsAuditExportResponse createEmptyInstance() => OpsAuditExportResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsAuditExportResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsAuditExportResponse>(
          OpsAuditExportResponse.$_createMessage);
  static OpsAuditExportResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsInboxRequest extends $pb.GeneratedMessage {
  factory OpsInboxRequest({
    $core.String? queue,
  }) {
    final result = OpsInboxRequest._();
    if (queue != null) result.queue = queue;
    return result;
  }

  OpsInboxRequest._();

  factory OpsInboxRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsInboxRequest()..mergeFromBuffer(data, registry);
  factory OpsInboxRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsInboxRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsInboxRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsInboxRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'queue')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsInboxRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsInboxRequest copyWith(void Function(OpsInboxRequest) updates) =>
      super.copyWith((message) => updates(message as OpsInboxRequest))
          as OpsInboxRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsInboxRequest() / OpsInboxRequest.new instead')
  static OpsInboxRequest create() => OpsInboxRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsInboxRequest._();
  @$core.override
  OpsInboxRequest createEmptyInstance() => OpsInboxRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsInboxRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OpsInboxRequest>(
          OpsInboxRequest.$_createMessage);
  static OpsInboxRequest? _defaultInstance;

  /// One queue's items, or empty for all.
  @$pb.TagNumber(1)
  $core.String get queue => $_getSZ(0);
  @$pb.TagNumber(1)
  set queue($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQueue() => $_has(0);
  @$pb.TagNumber(1)
  void clearQueue() => $_clearField(1);
}

/// json: {queues: [{queue, total, unclaimed, mine, overdue, oldest, sla_hours, claimable}], items: [...]}
class OpsInboxResponse extends $pb.GeneratedMessage {
  factory OpsInboxResponse({
    $core.String? json,
  }) {
    final result = OpsInboxResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsInboxResponse._();

  factory OpsInboxResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsInboxResponse()..mergeFromBuffer(data, registry);
  factory OpsInboxResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsInboxResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsInboxResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsInboxResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsInboxResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsInboxResponse copyWith(void Function(OpsInboxResponse) updates) =>
      super.copyWith((message) => updates(message as OpsInboxResponse))
          as OpsInboxResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsInboxResponse() / OpsInboxResponse.new instead')
  static OpsInboxResponse create() => OpsInboxResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsInboxResponse._();
  @$core.override
  OpsInboxResponse createEmptyInstance() => OpsInboxResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsInboxResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OpsInboxResponse>(
          OpsInboxResponse.$_createMessage);
  static OpsInboxResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsUserSearchRequest extends $pb.GeneratedMessage {
  factory OpsUserSearchRequest({
    $core.String? query,
  }) {
    final result = OpsUserSearchRequest._();
    if (query != null) result.query = query;
    return result;
  }

  OpsUserSearchRequest._();

  factory OpsUserSearchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsUserSearchRequest()..mergeFromBuffer(data, registry);
  factory OpsUserSearchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsUserSearchRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsUserSearchRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsUserSearchRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'query')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsUserSearchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsUserSearchRequest copyWith(void Function(OpsUserSearchRequest) updates) =>
      super.copyWith((message) => updates(message as OpsUserSearchRequest))
          as OpsUserSearchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsUserSearchRequest() / OpsUserSearchRequest.new instead')
  static OpsUserSearchRequest create() => OpsUserSearchRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsUserSearchRequest._();
  @$core.override
  OpsUserSearchRequest createEmptyInstance() => OpsUserSearchRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsUserSearchRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsUserSearchRequest>(
          OpsUserSearchRequest.$_createMessage);
  static OpsUserSearchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get query => $_getSZ(0);
  @$pb.TagNumber(1)
  set query($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQuery() => $_has(0);
  @$pb.TagNumber(1)
  void clearQuery() => $_clearField(1);
}

class OpsUserSearchResponse extends $pb.GeneratedMessage {
  factory OpsUserSearchResponse({
    $core.String? json,
  }) {
    final result = OpsUserSearchResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsUserSearchResponse._();

  factory OpsUserSearchResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsUserSearchResponse()..mergeFromBuffer(data, registry);
  factory OpsUserSearchResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsUserSearchResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsUserSearchResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsUserSearchResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsUserSearchResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsUserSearchResponse copyWith(
          void Function(OpsUserSearchResponse) updates) =>
      super.copyWith((message) => updates(message as OpsUserSearchResponse))
          as OpsUserSearchResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsUserSearchResponse() / OpsUserSearchResponse.new instead')
  static OpsUserSearchResponse create() => OpsUserSearchResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsUserSearchResponse._();
  @$core.override
  OpsUserSearchResponse createEmptyInstance() => OpsUserSearchResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsUserSearchResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsUserSearchResponse>(
          OpsUserSearchResponse.$_createMessage);
  static OpsUserSearchResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsUserRecordRequest extends $pb.GeneratedMessage {
  factory OpsUserRecordRequest({
    $core.String? userId,
  }) {
    final result = OpsUserRecordRequest._();
    if (userId != null) result.userId = userId;
    return result;
  }

  OpsUserRecordRequest._();

  factory OpsUserRecordRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsUserRecordRequest()..mergeFromBuffer(data, registry);
  factory OpsUserRecordRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsUserRecordRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsUserRecordRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsUserRecordRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsUserRecordRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsUserRecordRequest copyWith(void Function(OpsUserRecordRequest) updates) =>
      super.copyWith((message) => updates(message as OpsUserRecordRequest))
          as OpsUserRecordRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsUserRecordRequest() / OpsUserRecordRequest.new instead')
  static OpsUserRecordRequest create() => OpsUserRecordRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsUserRecordRequest._();
  @$core.override
  OpsUserRecordRequest createEmptyInstance() => OpsUserRecordRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsUserRecordRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsUserRecordRequest>(
          OpsUserRecordRequest.$_createMessage);
  static OpsUserRecordRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class OpsUserRecordResponse extends $pb.GeneratedMessage {
  factory OpsUserRecordResponse({
    $core.String? json,
  }) {
    final result = OpsUserRecordResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsUserRecordResponse._();

  factory OpsUserRecordResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsUserRecordResponse()..mergeFromBuffer(data, registry);
  factory OpsUserRecordResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsUserRecordResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsUserRecordResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsUserRecordResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsUserRecordResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsUserRecordResponse copyWith(
          void Function(OpsUserRecordResponse) updates) =>
      super.copyWith((message) => updates(message as OpsUserRecordResponse))
          as OpsUserRecordResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsUserRecordResponse() / OpsUserRecordResponse.new instead')
  static OpsUserRecordResponse create() => OpsUserRecordResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsUserRecordResponse._();
  @$core.override
  OpsUserRecordResponse createEmptyInstance() => OpsUserRecordResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsUserRecordResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsUserRecordResponse>(
          OpsUserRecordResponse.$_createMessage);
  static OpsUserRecordResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsViewAsStartRequest extends $pb.GeneratedMessage {
  factory OpsViewAsStartRequest({
    $core.String? userId,
    $core.String? reason,
  }) {
    final result = OpsViewAsStartRequest._();
    if (userId != null) result.userId = userId;
    if (reason != null) result.reason = reason;
    return result;
  }

  OpsViewAsStartRequest._();

  factory OpsViewAsStartRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsViewAsStartRequest()..mergeFromBuffer(data, registry);
  factory OpsViewAsStartRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsViewAsStartRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsViewAsStartRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsViewAsStartRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsViewAsStartRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsViewAsStartRequest copyWith(
          void Function(OpsViewAsStartRequest) updates) =>
      super.copyWith((message) => updates(message as OpsViewAsStartRequest))
          as OpsViewAsStartRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsViewAsStartRequest() / OpsViewAsStartRequest.new instead')
  static OpsViewAsStartRequest create() => OpsViewAsStartRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsViewAsStartRequest._();
  @$core.override
  OpsViewAsStartRequest createEmptyInstance() => OpsViewAsStartRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsViewAsStartRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsViewAsStartRequest>(
          OpsViewAsStartRequest.$_createMessage);
  static OpsViewAsStartRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get reason => $_getSZ(1);
  @$pb.TagNumber(2)
  set reason($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReason() => $_has(1);
  @$pb.TagNumber(2)
  void clearReason() => $_clearField(2);
}

class OpsViewAsStartResponse extends $pb.GeneratedMessage {
  factory OpsViewAsStartResponse({
    $core.String? sessionId,
    $core.String? expiresAt,
  }) {
    final result = OpsViewAsStartResponse._();
    if (sessionId != null) result.sessionId = sessionId;
    if (expiresAt != null) result.expiresAt = expiresAt;
    return result;
  }

  OpsViewAsStartResponse._();

  factory OpsViewAsStartResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsViewAsStartResponse()..mergeFromBuffer(data, registry);
  factory OpsViewAsStartResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsViewAsStartResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsViewAsStartResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsViewAsStartResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..aOS(2, _omitFieldNames ? '' : 'expiresAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsViewAsStartResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsViewAsStartResponse copyWith(
          void Function(OpsViewAsStartResponse) updates) =>
      super.copyWith((message) => updates(message as OpsViewAsStartResponse))
          as OpsViewAsStartResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsViewAsStartResponse() / OpsViewAsStartResponse.new instead')
  static OpsViewAsStartResponse create() => OpsViewAsStartResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsViewAsStartResponse._();
  @$core.override
  OpsViewAsStartResponse createEmptyInstance() => OpsViewAsStartResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsViewAsStartResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsViewAsStartResponse>(
          OpsViewAsStartResponse.$_createMessage);
  static OpsViewAsStartResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get expiresAt => $_getSZ(1);
  @$pb.TagNumber(2)
  set expiresAt($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasExpiresAt() => $_has(1);
  @$pb.TagNumber(2)
  void clearExpiresAt() => $_clearField(2);
}

class OpsViewAsPageRequest extends $pb.GeneratedMessage {
  factory OpsViewAsPageRequest({
    $core.String? userId,
    $core.String? page,
  }) {
    final result = OpsViewAsPageRequest._();
    if (userId != null) result.userId = userId;
    if (page != null) result.page = page;
    return result;
  }

  OpsViewAsPageRequest._();

  factory OpsViewAsPageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsViewAsPageRequest()..mergeFromBuffer(data, registry);
  factory OpsViewAsPageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsViewAsPageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsViewAsPageRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsViewAsPageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'page')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsViewAsPageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsViewAsPageRequest copyWith(void Function(OpsViewAsPageRequest) updates) =>
      super.copyWith((message) => updates(message as OpsViewAsPageRequest))
          as OpsViewAsPageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsViewAsPageRequest() / OpsViewAsPageRequest.new instead')
  static OpsViewAsPageRequest create() => OpsViewAsPageRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsViewAsPageRequest._();
  @$core.override
  OpsViewAsPageRequest createEmptyInstance() => OpsViewAsPageRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsViewAsPageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsViewAsPageRequest>(
          OpsViewAsPageRequest.$_createMessage);
  static OpsViewAsPageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  /// profile | me | cv | opportunities | privacy | notifications
  @$pb.TagNumber(2)
  $core.String get page => $_getSZ(1);
  @$pb.TagNumber(2)
  set page($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPage() => $_has(1);
  @$pb.TagNumber(2)
  void clearPage() => $_clearField(2);
}

class OpsViewAsPageResponse extends $pb.GeneratedMessage {
  factory OpsViewAsPageResponse({
    $core.String? sessionId,
    $core.String? page,
    $core.String? expiresAt,
  }) {
    final result = OpsViewAsPageResponse._();
    if (sessionId != null) result.sessionId = sessionId;
    if (page != null) result.page = page;
    if (expiresAt != null) result.expiresAt = expiresAt;
    return result;
  }

  OpsViewAsPageResponse._();

  factory OpsViewAsPageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsViewAsPageResponse()..mergeFromBuffer(data, registry);
  factory OpsViewAsPageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsViewAsPageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsViewAsPageResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsViewAsPageResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..aOS(2, _omitFieldNames ? '' : 'page')
    ..aOS(3, _omitFieldNames ? '' : 'expiresAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsViewAsPageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsViewAsPageResponse copyWith(
          void Function(OpsViewAsPageResponse) updates) =>
      super.copyWith((message) => updates(message as OpsViewAsPageResponse))
          as OpsViewAsPageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsViewAsPageResponse() / OpsViewAsPageResponse.new instead')
  static OpsViewAsPageResponse create() => OpsViewAsPageResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsViewAsPageResponse._();
  @$core.override
  OpsViewAsPageResponse createEmptyInstance() => OpsViewAsPageResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsViewAsPageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsViewAsPageResponse>(
          OpsViewAsPageResponse.$_createMessage);
  static OpsViewAsPageResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get page => $_getSZ(1);
  @$pb.TagNumber(2)
  set page($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPage() => $_has(1);
  @$pb.TagNumber(2)
  void clearPage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get expiresAt => $_getSZ(2);
  @$pb.TagNumber(3)
  set expiresAt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasExpiresAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearExpiresAt() => $_clearField(3);
}

class OpsConfigKeysRequest extends $pb.GeneratedMessage {
  factory OpsConfigKeysRequest() => OpsConfigKeysRequest._();

  OpsConfigKeysRequest._();

  factory OpsConfigKeysRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsConfigKeysRequest()..mergeFromBuffer(data, registry);
  factory OpsConfigKeysRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsConfigKeysRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsConfigKeysRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsConfigKeysRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsConfigKeysRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsConfigKeysRequest copyWith(void Function(OpsConfigKeysRequest) updates) =>
      super.copyWith((message) => updates(message as OpsConfigKeysRequest))
          as OpsConfigKeysRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsConfigKeysRequest() / OpsConfigKeysRequest.new instead')
  static OpsConfigKeysRequest create() => OpsConfigKeysRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsConfigKeysRequest._();
  @$core.override
  OpsConfigKeysRequest createEmptyInstance() => OpsConfigKeysRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsConfigKeysRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsConfigKeysRequest>(
          OpsConfigKeysRequest.$_createMessage);
  static OpsConfigKeysRequest? _defaultInstance;
}

class OpsConfigKeysResponse extends $pb.GeneratedMessage {
  factory OpsConfigKeysResponse({
    $core.String? json,
  }) {
    final result = OpsConfigKeysResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsConfigKeysResponse._();

  factory OpsConfigKeysResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsConfigKeysResponse()..mergeFromBuffer(data, registry);
  factory OpsConfigKeysResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsConfigKeysResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsConfigKeysResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsConfigKeysResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsConfigKeysResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsConfigKeysResponse copyWith(
          void Function(OpsConfigKeysResponse) updates) =>
      super.copyWith((message) => updates(message as OpsConfigKeysResponse))
          as OpsConfigKeysResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsConfigKeysResponse() / OpsConfigKeysResponse.new instead')
  static OpsConfigKeysResponse create() => OpsConfigKeysResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsConfigKeysResponse._();
  @$core.override
  OpsConfigKeysResponse createEmptyInstance() => OpsConfigKeysResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsConfigKeysResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsConfigKeysResponse>(
          OpsConfigKeysResponse.$_createMessage);
  static OpsConfigKeysResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsConfigHistoryRequest extends $pb.GeneratedMessage {
  factory OpsConfigHistoryRequest({
    $core.String? key,
  }) {
    final result = OpsConfigHistoryRequest._();
    if (key != null) result.key = key;
    return result;
  }

  OpsConfigHistoryRequest._();

  factory OpsConfigHistoryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsConfigHistoryRequest()..mergeFromBuffer(data, registry);
  factory OpsConfigHistoryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsConfigHistoryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsConfigHistoryRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsConfigHistoryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'key')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsConfigHistoryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsConfigHistoryRequest copyWith(
          void Function(OpsConfigHistoryRequest) updates) =>
      super.copyWith((message) => updates(message as OpsConfigHistoryRequest))
          as OpsConfigHistoryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsConfigHistoryRequest() / OpsConfigHistoryRequest.new instead')
  static OpsConfigHistoryRequest create() => OpsConfigHistoryRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsConfigHistoryRequest._();
  @$core.override
  OpsConfigHistoryRequest createEmptyInstance() => OpsConfigHistoryRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsConfigHistoryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsConfigHistoryRequest>(
          OpsConfigHistoryRequest.$_createMessage);
  static OpsConfigHistoryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get key => $_getSZ(0);
  @$pb.TagNumber(1)
  set key($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearKey() => $_clearField(1);
}

class OpsConfigHistoryResponse extends $pb.GeneratedMessage {
  factory OpsConfigHistoryResponse({
    $core.String? json,
  }) {
    final result = OpsConfigHistoryResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsConfigHistoryResponse._();

  factory OpsConfigHistoryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsConfigHistoryResponse()..mergeFromBuffer(data, registry);
  factory OpsConfigHistoryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsConfigHistoryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsConfigHistoryResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsConfigHistoryResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsConfigHistoryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsConfigHistoryResponse copyWith(
          void Function(OpsConfigHistoryResponse) updates) =>
      super.copyWith((message) => updates(message as OpsConfigHistoryResponse))
          as OpsConfigHistoryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsConfigHistoryResponse() / OpsConfigHistoryResponse.new instead')
  static OpsConfigHistoryResponse create() => OpsConfigHistoryResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsConfigHistoryResponse._();
  @$core.override
  OpsConfigHistoryResponse createEmptyInstance() =>
      OpsConfigHistoryResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsConfigHistoryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsConfigHistoryResponse>(
          OpsConfigHistoryResponse.$_createMessage);
  static OpsConfigHistoryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsSetConfigRequest extends $pb.GeneratedMessage {
  factory OpsSetConfigRequest({
    $core.String? key,
    $core.String? valueJson,
    $core.String? reason,
    $core.int? expectedVersion,
  }) {
    final result = OpsSetConfigRequest._();
    if (key != null) result.key = key;
    if (valueJson != null) result.valueJson = valueJson;
    if (reason != null) result.reason = reason;
    if (expectedVersion != null) result.expectedVersion = expectedVersion;
    return result;
  }

  OpsSetConfigRequest._();

  factory OpsSetConfigRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSetConfigRequest()..mergeFromBuffer(data, registry);
  factory OpsSetConfigRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSetConfigRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsSetConfigRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsSetConfigRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'key')
    ..aOS(2, _omitFieldNames ? '' : 'valueJson')
    ..aOS(3, _omitFieldNames ? '' : 'reason')
    ..aI(4, _omitFieldNames ? '' : 'expectedVersion')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSetConfigRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSetConfigRequest copyWith(void Function(OpsSetConfigRequest) updates) =>
      super.copyWith((message) => updates(message as OpsSetConfigRequest))
          as OpsSetConfigRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use OpsSetConfigRequest() / OpsSetConfigRequest.new instead')
  static OpsSetConfigRequest create() => OpsSetConfigRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsSetConfigRequest._();
  @$core.override
  OpsSetConfigRequest createEmptyInstance() => OpsSetConfigRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsSetConfigRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsSetConfigRequest>(
          OpsSetConfigRequest.$_createMessage);
  static OpsSetConfigRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get key => $_getSZ(0);
  @$pb.TagNumber(1)
  set key($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearKey() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get valueJson => $_getSZ(1);
  @$pb.TagNumber(2)
  set valueJson($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasValueJson() => $_has(1);
  @$pb.TagNumber(2)
  void clearValueJson() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get reason => $_getSZ(2);
  @$pb.TagNumber(3)
  set reason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearReason() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get expectedVersion => $_getIZ(3);
  @$pb.TagNumber(4)
  set expectedVersion($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasExpectedVersion() => $_has(3);
  @$pb.TagNumber(4)
  void clearExpectedVersion() => $_clearField(4);
}

class OpsSetConfigResponse extends $pb.GeneratedMessage {
  factory OpsSetConfigResponse({
    $core.int? version,
  }) {
    final result = OpsSetConfigResponse._();
    if (version != null) result.version = version;
    return result;
  }

  OpsSetConfigResponse._();

  factory OpsSetConfigResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSetConfigResponse()..mergeFromBuffer(data, registry);
  factory OpsSetConfigResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSetConfigResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsSetConfigResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsSetConfigResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'version')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSetConfigResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSetConfigResponse copyWith(void Function(OpsSetConfigResponse) updates) =>
      super.copyWith((message) => updates(message as OpsSetConfigResponse))
          as OpsSetConfigResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsSetConfigResponse() / OpsSetConfigResponse.new instead')
  static OpsSetConfigResponse create() => OpsSetConfigResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsSetConfigResponse._();
  @$core.override
  OpsSetConfigResponse createEmptyInstance() => OpsSetConfigResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsSetConfigResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsSetConfigResponse>(
          OpsSetConfigResponse.$_createMessage);
  static OpsSetConfigResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get version => $_getIZ(0);
  @$pb.TagNumber(1)
  set version($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);
}

class ConfigValuesRequest extends $pb.GeneratedMessage {
  factory ConfigValuesRequest({
    $core.Iterable<$core.String>? keys,
  }) {
    final result = ConfigValuesRequest._();
    if (keys != null) result.keys.addAll(keys);
    return result;
  }

  ConfigValuesRequest._();

  factory ConfigValuesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfigValuesRequest()..mergeFromBuffer(data, registry);
  factory ConfigValuesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfigValuesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfigValuesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: ConfigValuesRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'keys')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfigValuesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfigValuesRequest copyWith(void Function(ConfigValuesRequest) updates) =>
      super.copyWith((message) => updates(message as ConfigValuesRequest))
          as ConfigValuesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ConfigValuesRequest() / ConfigValuesRequest.new instead')
  static ConfigValuesRequest create() => ConfigValuesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ConfigValuesRequest._();
  @$core.override
  ConfigValuesRequest createEmptyInstance() => ConfigValuesRequest._();
  @$core.pragma('dart2js:noInline')
  static ConfigValuesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfigValuesRequest>(
          ConfigValuesRequest.$_createMessage);
  static ConfigValuesRequest? _defaultInstance;

  /// At most 50; empty for every key.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get keys => $_getList(0);
}

class ConfigValuesResponse_Value extends $pb.GeneratedMessage {
  factory ConfigValuesResponse_Value({
    $core.String? key,
    $core.int? version,
    $core.String? valueJson,
  }) {
    final result = ConfigValuesResponse_Value._();
    if (key != null) result.key = key;
    if (version != null) result.version = version;
    if (valueJson != null) result.valueJson = valueJson;
    return result;
  }

  ConfigValuesResponse_Value._();

  factory ConfigValuesResponse_Value.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfigValuesResponse_Value()..mergeFromBuffer(data, registry);
  factory ConfigValuesResponse_Value.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfigValuesResponse_Value()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfigValuesResponse.Value',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: ConfigValuesResponse_Value.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'key')
    ..aI(2, _omitFieldNames ? '' : 'version')
    ..aOS(3, _omitFieldNames ? '' : 'valueJson')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfigValuesResponse_Value clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfigValuesResponse_Value copyWith(
          void Function(ConfigValuesResponse_Value) updates) =>
      super.copyWith(
              (message) => updates(message as ConfigValuesResponse_Value))
          as ConfigValuesResponse_Value;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfigValuesResponse_Value() / ConfigValuesResponse_Value.new instead')
  static ConfigValuesResponse_Value create() => ConfigValuesResponse_Value._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfigValuesResponse_Value._();
  @$core.override
  ConfigValuesResponse_Value createEmptyInstance() =>
      ConfigValuesResponse_Value._();
  @$core.pragma('dart2js:noInline')
  static ConfigValuesResponse_Value getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfigValuesResponse_Value>(
          ConfigValuesResponse_Value.$_createMessage);
  static ConfigValuesResponse_Value? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get key => $_getSZ(0);
  @$pb.TagNumber(1)
  set key($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearKey() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get version => $_getIZ(1);
  @$pb.TagNumber(2)
  set version($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasVersion() => $_has(1);
  @$pb.TagNumber(2)
  void clearVersion() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get valueJson => $_getSZ(2);
  @$pb.TagNumber(3)
  set valueJson($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasValueJson() => $_has(2);
  @$pb.TagNumber(3)
  void clearValueJson() => $_clearField(3);
}

class ConfigValuesResponse extends $pb.GeneratedMessage {
  factory ConfigValuesResponse({
    $core.Iterable<ConfigValuesResponse_Value>? values,
  }) {
    final result = ConfigValuesResponse._();
    if (values != null) result.values.addAll(values);
    return result;
  }

  ConfigValuesResponse._();

  factory ConfigValuesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfigValuesResponse()..mergeFromBuffer(data, registry);
  factory ConfigValuesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfigValuesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfigValuesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: ConfigValuesResponse.$_createMessage)
    ..pPM<ConfigValuesResponse_Value>(1, _omitFieldNames ? '' : 'values',
        subBuilder: ConfigValuesResponse_Value.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfigValuesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfigValuesResponse copyWith(void Function(ConfigValuesResponse) updates) =>
      super.copyWith((message) => updates(message as ConfigValuesResponse))
          as ConfigValuesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfigValuesResponse() / ConfigValuesResponse.new instead')
  static ConfigValuesResponse create() => ConfigValuesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ConfigValuesResponse._();
  @$core.override
  ConfigValuesResponse createEmptyInstance() => ConfigValuesResponse._();
  @$core.pragma('dart2js:noInline')
  static ConfigValuesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfigValuesResponse>(
          ConfigValuesResponse.$_createMessage);
  static ConfigValuesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ConfigValuesResponse_Value> get values => $_getList(0);
}

class SubmitFeedbackRequest extends $pb.GeneratedMessage {
  factory SubmitFeedbackRequest({
    $core.String? type,
    $core.String? body,
    $core.String? screenshotPath,
    $core.String? page,
    $core.String? device,
    $core.String? appVersion,
  }) {
    final result = SubmitFeedbackRequest._();
    if (type != null) result.type = type;
    if (body != null) result.body = body;
    if (screenshotPath != null) result.screenshotPath = screenshotPath;
    if (page != null) result.page = page;
    if (device != null) result.device = device;
    if (appVersion != null) result.appVersion = appVersion;
    return result;
  }

  SubmitFeedbackRequest._();

  factory SubmitFeedbackRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitFeedbackRequest()..mergeFromBuffer(data, registry);
  factory SubmitFeedbackRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitFeedbackRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubmitFeedbackRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: SubmitFeedbackRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'type')
    ..aOS(2, _omitFieldNames ? '' : 'body')
    ..aOS(3, _omitFieldNames ? '' : 'screenshotPath')
    ..aOS(4, _omitFieldNames ? '' : 'page')
    ..aOS(5, _omitFieldNames ? '' : 'device')
    ..aOS(6, _omitFieldNames ? '' : 'appVersion')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitFeedbackRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitFeedbackRequest copyWith(
          void Function(SubmitFeedbackRequest) updates) =>
      super.copyWith((message) => updates(message as SubmitFeedbackRequest))
          as SubmitFeedbackRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SubmitFeedbackRequest() / SubmitFeedbackRequest.new instead')
  static SubmitFeedbackRequest create() => SubmitFeedbackRequest._();
  static $pb.GeneratedMessage $_createMessage() => SubmitFeedbackRequest._();
  @$core.override
  SubmitFeedbackRequest createEmptyInstance() => SubmitFeedbackRequest._();
  @$core.pragma('dart2js:noInline')
  static SubmitFeedbackRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubmitFeedbackRequest>(
          SubmitFeedbackRequest.$_createMessage);
  static SubmitFeedbackRequest? _defaultInstance;

  /// bug | idea | confusing | praise
  @$pb.TagNumber(1)
  $core.String get type => $_getSZ(0);
  @$pb.TagNumber(1)
  set type($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get body => $_getSZ(1);
  @$pb.TagNumber(2)
  set body($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBody() => $_has(1);
  @$pb.TagNumber(2)
  void clearBody() => $_clearField(2);

  /// A file the caller uploaded to media's feedback bucket, or empty.
  @$pb.TagNumber(3)
  $core.String get screenshotPath => $_getSZ(2);
  @$pb.TagNumber(3)
  set screenshotPath($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasScreenshotPath() => $_has(2);
  @$pb.TagNumber(3)
  void clearScreenshotPath() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get page => $_getSZ(3);
  @$pb.TagNumber(4)
  set page($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPage() => $_has(3);
  @$pb.TagNumber(4)
  void clearPage() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get device => $_getSZ(4);
  @$pb.TagNumber(5)
  set device($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDevice() => $_has(4);
  @$pb.TagNumber(5)
  void clearDevice() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get appVersion => $_getSZ(5);
  @$pb.TagNumber(6)
  set appVersion($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAppVersion() => $_has(5);
  @$pb.TagNumber(6)
  void clearAppVersion() => $_clearField(6);
}

class SubmitFeedbackResponse extends $pb.GeneratedMessage {
  factory SubmitFeedbackResponse({
    $core.String? feedbackId,
  }) {
    final result = SubmitFeedbackResponse._();
    if (feedbackId != null) result.feedbackId = feedbackId;
    return result;
  }

  SubmitFeedbackResponse._();

  factory SubmitFeedbackResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitFeedbackResponse()..mergeFromBuffer(data, registry);
  factory SubmitFeedbackResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitFeedbackResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubmitFeedbackResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: SubmitFeedbackResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'feedbackId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitFeedbackResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitFeedbackResponse copyWith(
          void Function(SubmitFeedbackResponse) updates) =>
      super.copyWith((message) => updates(message as SubmitFeedbackResponse))
          as SubmitFeedbackResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SubmitFeedbackResponse() / SubmitFeedbackResponse.new instead')
  static SubmitFeedbackResponse create() => SubmitFeedbackResponse._();
  static $pb.GeneratedMessage $_createMessage() => SubmitFeedbackResponse._();
  @$core.override
  SubmitFeedbackResponse createEmptyInstance() => SubmitFeedbackResponse._();
  @$core.pragma('dart2js:noInline')
  static SubmitFeedbackResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubmitFeedbackResponse>(
          SubmitFeedbackResponse.$_createMessage);
  static SubmitFeedbackResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get feedbackId => $_getSZ(0);
  @$pb.TagNumber(1)
  set feedbackId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFeedbackId() => $_has(0);
  @$pb.TagNumber(1)
  void clearFeedbackId() => $_clearField(1);
}

class MyFeedbackRequest extends $pb.GeneratedMessage {
  factory MyFeedbackRequest() => MyFeedbackRequest._();

  MyFeedbackRequest._();

  factory MyFeedbackRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyFeedbackRequest()..mergeFromBuffer(data, registry);
  factory MyFeedbackRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyFeedbackRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyFeedbackRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: MyFeedbackRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyFeedbackRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyFeedbackRequest copyWith(void Function(MyFeedbackRequest) updates) =>
      super.copyWith((message) => updates(message as MyFeedbackRequest))
          as MyFeedbackRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyFeedbackRequest() / MyFeedbackRequest.new instead')
  static MyFeedbackRequest create() => MyFeedbackRequest._();
  static $pb.GeneratedMessage $_createMessage() => MyFeedbackRequest._();
  @$core.override
  MyFeedbackRequest createEmptyInstance() => MyFeedbackRequest._();
  @$core.pragma('dart2js:noInline')
  static MyFeedbackRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyFeedbackRequest>(
          MyFeedbackRequest.$_createMessage);
  static MyFeedbackRequest? _defaultInstance;
}

class MyFeedbackResponse extends $pb.GeneratedMessage {
  factory MyFeedbackResponse({
    $core.String? json,
  }) {
    final result = MyFeedbackResponse._();
    if (json != null) result.json = json;
    return result;
  }

  MyFeedbackResponse._();

  factory MyFeedbackResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyFeedbackResponse()..mergeFromBuffer(data, registry);
  factory MyFeedbackResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyFeedbackResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyFeedbackResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: MyFeedbackResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyFeedbackResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyFeedbackResponse copyWith(void Function(MyFeedbackResponse) updates) =>
      super.copyWith((message) => updates(message as MyFeedbackResponse))
          as MyFeedbackResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyFeedbackResponse() / MyFeedbackResponse.new instead')
  static MyFeedbackResponse create() => MyFeedbackResponse._();
  static $pb.GeneratedMessage $_createMessage() => MyFeedbackResponse._();
  @$core.override
  MyFeedbackResponse createEmptyInstance() => MyFeedbackResponse._();
  @$core.pragma('dart2js:noInline')
  static MyFeedbackResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyFeedbackResponse>(
          MyFeedbackResponse.$_createMessage);
  static MyFeedbackResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class FeedbackQueueRequest extends $pb.GeneratedMessage {
  factory FeedbackQueueRequest({
    $core.bool? open,
  }) {
    final result = FeedbackQueueRequest._();
    if (open != null) result.open = open;
    return result;
  }

  FeedbackQueueRequest._();

  factory FeedbackQueueRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FeedbackQueueRequest()..mergeFromBuffer(data, registry);
  factory FeedbackQueueRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FeedbackQueueRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FeedbackQueueRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: FeedbackQueueRequest.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'open')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FeedbackQueueRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FeedbackQueueRequest copyWith(void Function(FeedbackQueueRequest) updates) =>
      super.copyWith((message) => updates(message as FeedbackQueueRequest))
          as FeedbackQueueRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FeedbackQueueRequest() / FeedbackQueueRequest.new instead')
  static FeedbackQueueRequest create() => FeedbackQueueRequest._();
  static $pb.GeneratedMessage $_createMessage() => FeedbackQueueRequest._();
  @$core.override
  FeedbackQueueRequest createEmptyInstance() => FeedbackQueueRequest._();
  @$core.pragma('dart2js:noInline')
  static FeedbackQueueRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FeedbackQueueRequest>(
          FeedbackQueueRequest.$_createMessage);
  static FeedbackQueueRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get open => $_getBF(0);
  @$pb.TagNumber(1)
  set open($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOpen() => $_has(0);
  @$pb.TagNumber(1)
  void clearOpen() => $_clearField(1);
}

class FeedbackQueueResponse extends $pb.GeneratedMessage {
  factory FeedbackQueueResponse({
    $core.String? json,
  }) {
    final result = FeedbackQueueResponse._();
    if (json != null) result.json = json;
    return result;
  }

  FeedbackQueueResponse._();

  factory FeedbackQueueResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FeedbackQueueResponse()..mergeFromBuffer(data, registry);
  factory FeedbackQueueResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FeedbackQueueResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FeedbackQueueResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: FeedbackQueueResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FeedbackQueueResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FeedbackQueueResponse copyWith(
          void Function(FeedbackQueueResponse) updates) =>
      super.copyWith((message) => updates(message as FeedbackQueueResponse))
          as FeedbackQueueResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FeedbackQueueResponse() / FeedbackQueueResponse.new instead')
  static FeedbackQueueResponse create() => FeedbackQueueResponse._();
  static $pb.GeneratedMessage $_createMessage() => FeedbackQueueResponse._();
  @$core.override
  FeedbackQueueResponse createEmptyInstance() => FeedbackQueueResponse._();
  @$core.pragma('dart2js:noInline')
  static FeedbackQueueResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FeedbackQueueResponse>(
          FeedbackQueueResponse.$_createMessage);
  static FeedbackQueueResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class FeedbackCaseRequest extends $pb.GeneratedMessage {
  factory FeedbackCaseRequest({
    $core.String? feedbackId,
  }) {
    final result = FeedbackCaseRequest._();
    if (feedbackId != null) result.feedbackId = feedbackId;
    return result;
  }

  FeedbackCaseRequest._();

  factory FeedbackCaseRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FeedbackCaseRequest()..mergeFromBuffer(data, registry);
  factory FeedbackCaseRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FeedbackCaseRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FeedbackCaseRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: FeedbackCaseRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'feedbackId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FeedbackCaseRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FeedbackCaseRequest copyWith(void Function(FeedbackCaseRequest) updates) =>
      super.copyWith((message) => updates(message as FeedbackCaseRequest))
          as FeedbackCaseRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use FeedbackCaseRequest() / FeedbackCaseRequest.new instead')
  static FeedbackCaseRequest create() => FeedbackCaseRequest._();
  static $pb.GeneratedMessage $_createMessage() => FeedbackCaseRequest._();
  @$core.override
  FeedbackCaseRequest createEmptyInstance() => FeedbackCaseRequest._();
  @$core.pragma('dart2js:noInline')
  static FeedbackCaseRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FeedbackCaseRequest>(
          FeedbackCaseRequest.$_createMessage);
  static FeedbackCaseRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get feedbackId => $_getSZ(0);
  @$pb.TagNumber(1)
  set feedbackId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFeedbackId() => $_has(0);
  @$pb.TagNumber(1)
  void clearFeedbackId() => $_clearField(1);
}

class FeedbackCaseResponse extends $pb.GeneratedMessage {
  factory FeedbackCaseResponse({
    $core.String? json,
  }) {
    final result = FeedbackCaseResponse._();
    if (json != null) result.json = json;
    return result;
  }

  FeedbackCaseResponse._();

  factory FeedbackCaseResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FeedbackCaseResponse()..mergeFromBuffer(data, registry);
  factory FeedbackCaseResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FeedbackCaseResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FeedbackCaseResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: FeedbackCaseResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FeedbackCaseResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FeedbackCaseResponse copyWith(void Function(FeedbackCaseResponse) updates) =>
      super.copyWith((message) => updates(message as FeedbackCaseResponse))
          as FeedbackCaseResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FeedbackCaseResponse() / FeedbackCaseResponse.new instead')
  static FeedbackCaseResponse create() => FeedbackCaseResponse._();
  static $pb.GeneratedMessage $_createMessage() => FeedbackCaseResponse._();
  @$core.override
  FeedbackCaseResponse createEmptyInstance() => FeedbackCaseResponse._();
  @$core.pragma('dart2js:noInline')
  static FeedbackCaseResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FeedbackCaseResponse>(
          FeedbackCaseResponse.$_createMessage);
  static FeedbackCaseResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class ClaimFeedbackRequest extends $pb.GeneratedMessage {
  factory ClaimFeedbackRequest({
    $core.String? feedbackId,
    $core.bool? claim,
  }) {
    final result = ClaimFeedbackRequest._();
    if (feedbackId != null) result.feedbackId = feedbackId;
    if (claim != null) result.claim = claim;
    return result;
  }

  ClaimFeedbackRequest._();

  factory ClaimFeedbackRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimFeedbackRequest()..mergeFromBuffer(data, registry);
  factory ClaimFeedbackRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimFeedbackRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClaimFeedbackRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: ClaimFeedbackRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'feedbackId')
    ..aOB(2, _omitFieldNames ? '' : 'claim')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimFeedbackRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimFeedbackRequest copyWith(void Function(ClaimFeedbackRequest) updates) =>
      super.copyWith((message) => updates(message as ClaimFeedbackRequest))
          as ClaimFeedbackRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ClaimFeedbackRequest() / ClaimFeedbackRequest.new instead')
  static ClaimFeedbackRequest create() => ClaimFeedbackRequest._();
  static $pb.GeneratedMessage $_createMessage() => ClaimFeedbackRequest._();
  @$core.override
  ClaimFeedbackRequest createEmptyInstance() => ClaimFeedbackRequest._();
  @$core.pragma('dart2js:noInline')
  static ClaimFeedbackRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClaimFeedbackRequest>(
          ClaimFeedbackRequest.$_createMessage);
  static ClaimFeedbackRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get feedbackId => $_getSZ(0);
  @$pb.TagNumber(1)
  set feedbackId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFeedbackId() => $_has(0);
  @$pb.TagNumber(1)
  void clearFeedbackId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get claim => $_getBF(1);
  @$pb.TagNumber(2)
  set claim($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasClaim() => $_has(1);
  @$pb.TagNumber(2)
  void clearClaim() => $_clearField(2);
}

class ClaimFeedbackResponse extends $pb.GeneratedMessage {
  factory ClaimFeedbackResponse() => ClaimFeedbackResponse._();

  ClaimFeedbackResponse._();

  factory ClaimFeedbackResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimFeedbackResponse()..mergeFromBuffer(data, registry);
  factory ClaimFeedbackResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimFeedbackResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClaimFeedbackResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: ClaimFeedbackResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimFeedbackResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimFeedbackResponse copyWith(
          void Function(ClaimFeedbackResponse) updates) =>
      super.copyWith((message) => updates(message as ClaimFeedbackResponse))
          as ClaimFeedbackResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ClaimFeedbackResponse() / ClaimFeedbackResponse.new instead')
  static ClaimFeedbackResponse create() => ClaimFeedbackResponse._();
  static $pb.GeneratedMessage $_createMessage() => ClaimFeedbackResponse._();
  @$core.override
  ClaimFeedbackResponse createEmptyInstance() => ClaimFeedbackResponse._();
  @$core.pragma('dart2js:noInline')
  static ClaimFeedbackResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClaimFeedbackResponse>(
          ClaimFeedbackResponse.$_createMessage);
  static ClaimFeedbackResponse? _defaultInstance;
}

class RespondFeedbackRequest extends $pb.GeneratedMessage {
  factory RespondFeedbackRequest({
    $core.String? feedbackId,
    $core.String? status,
    $core.String? reply,
  }) {
    final result = RespondFeedbackRequest._();
    if (feedbackId != null) result.feedbackId = feedbackId;
    if (status != null) result.status = status;
    if (reply != null) result.reply = reply;
    return result;
  }

  RespondFeedbackRequest._();

  factory RespondFeedbackRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondFeedbackRequest()..mergeFromBuffer(data, registry);
  factory RespondFeedbackRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondFeedbackRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RespondFeedbackRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: RespondFeedbackRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'feedbackId')
    ..aOS(2, _omitFieldNames ? '' : 'status')
    ..aOS(3, _omitFieldNames ? '' : 'reply')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondFeedbackRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondFeedbackRequest copyWith(
          void Function(RespondFeedbackRequest) updates) =>
      super.copyWith((message) => updates(message as RespondFeedbackRequest))
          as RespondFeedbackRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RespondFeedbackRequest() / RespondFeedbackRequest.new instead')
  static RespondFeedbackRequest create() => RespondFeedbackRequest._();
  static $pb.GeneratedMessage $_createMessage() => RespondFeedbackRequest._();
  @$core.override
  RespondFeedbackRequest createEmptyInstance() => RespondFeedbackRequest._();
  @$core.pragma('dart2js:noInline')
  static RespondFeedbackRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RespondFeedbackRequest>(
          RespondFeedbackRequest.$_createMessage);
  static RespondFeedbackRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get feedbackId => $_getSZ(0);
  @$pb.TagNumber(1)
  set feedbackId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFeedbackId() => $_has(0);
  @$pb.TagNumber(1)
  void clearFeedbackId() => $_clearField(1);

  /// received | reviewing | planned | shipped | wont_do
  @$pb.TagNumber(2)
  $core.String get status => $_getSZ(1);
  @$pb.TagNumber(2)
  set status($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatus() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get reply => $_getSZ(2);
  @$pb.TagNumber(3)
  set reply($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReply() => $_has(2);
  @$pb.TagNumber(3)
  void clearReply() => $_clearField(3);
}

class RespondFeedbackResponse extends $pb.GeneratedMessage {
  factory RespondFeedbackResponse() => RespondFeedbackResponse._();

  RespondFeedbackResponse._();

  factory RespondFeedbackResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondFeedbackResponse()..mergeFromBuffer(data, registry);
  factory RespondFeedbackResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondFeedbackResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RespondFeedbackResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: RespondFeedbackResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondFeedbackResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondFeedbackResponse copyWith(
          void Function(RespondFeedbackResponse) updates) =>
      super.copyWith((message) => updates(message as RespondFeedbackResponse))
          as RespondFeedbackResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RespondFeedbackResponse() / RespondFeedbackResponse.new instead')
  static RespondFeedbackResponse create() => RespondFeedbackResponse._();
  static $pb.GeneratedMessage $_createMessage() => RespondFeedbackResponse._();
  @$core.override
  RespondFeedbackResponse createEmptyInstance() => RespondFeedbackResponse._();
  @$core.pragma('dart2js:noInline')
  static RespondFeedbackResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RespondFeedbackResponse>(
          RespondFeedbackResponse.$_createMessage);
  static RespondFeedbackResponse? _defaultInstance;
}

class OpsMetricsRequest extends $pb.GeneratedMessage {
  factory OpsMetricsRequest() => OpsMetricsRequest._();

  OpsMetricsRequest._();

  factory OpsMetricsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsMetricsRequest()..mergeFromBuffer(data, registry);
  factory OpsMetricsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsMetricsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsMetricsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsMetricsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsMetricsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsMetricsRequest copyWith(void Function(OpsMetricsRequest) updates) =>
      super.copyWith((message) => updates(message as OpsMetricsRequest))
          as OpsMetricsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsMetricsRequest() / OpsMetricsRequest.new instead')
  static OpsMetricsRequest create() => OpsMetricsRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsMetricsRequest._();
  @$core.override
  OpsMetricsRequest createEmptyInstance() => OpsMetricsRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsMetricsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OpsMetricsRequest>(
          OpsMetricsRequest.$_createMessage);
  static OpsMetricsRequest? _defaultInstance;
}

class OpsMetricsResponse extends $pb.GeneratedMessage {
  factory OpsMetricsResponse({
    $core.String? json,
  }) {
    final result = OpsMetricsResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsMetricsResponse._();

  factory OpsMetricsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsMetricsResponse()..mergeFromBuffer(data, registry);
  factory OpsMetricsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsMetricsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsMetricsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpsMetricsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsMetricsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsMetricsResponse copyWith(void Function(OpsMetricsResponse) updates) =>
      super.copyWith((message) => updates(message as OpsMetricsResponse))
          as OpsMetricsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsMetricsResponse() / OpsMetricsResponse.new instead')
  static OpsMetricsResponse create() => OpsMetricsResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsMetricsResponse._();
  @$core.override
  OpsMetricsResponse createEmptyInstance() => OpsMetricsResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsMetricsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsMetricsResponse>(
          OpsMetricsResponse.$_createMessage);
  static OpsMetricsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class RecordServiceSignalRequest extends $pb.GeneratedMessage {
  factory RecordServiceSignalRequest({
    $core.String? kind,
    $core.double? value,
  }) {
    final result = RecordServiceSignalRequest._();
    if (kind != null) result.kind = kind;
    if (value != null) result.value = value;
    return result;
  }

  RecordServiceSignalRequest._();

  factory RecordServiceSignalRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordServiceSignalRequest()..mergeFromBuffer(data, registry);
  factory RecordServiceSignalRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordServiceSignalRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordServiceSignalRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: RecordServiceSignalRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'kind')
    ..aD(2, _omitFieldNames ? '' : 'value')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordServiceSignalRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordServiceSignalRequest copyWith(
          void Function(RecordServiceSignalRequest) updates) =>
      super.copyWith(
              (message) => updates(message as RecordServiceSignalRequest))
          as RecordServiceSignalRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordServiceSignalRequest() / RecordServiceSignalRequest.new instead')
  static RecordServiceSignalRequest create() => RecordServiceSignalRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      RecordServiceSignalRequest._();
  @$core.override
  RecordServiceSignalRequest createEmptyInstance() =>
      RecordServiceSignalRequest._();
  @$core.pragma('dart2js:noInline')
  static RecordServiceSignalRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordServiceSignalRequest>(
          RecordServiceSignalRequest.$_createMessage);
  static RecordServiceSignalRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get kind => $_getSZ(0);
  @$pb.TagNumber(1)
  set kind($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get value => $_getN(1);
  @$pb.TagNumber(2)
  set value($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasValue() => $_has(1);
  @$pb.TagNumber(2)
  void clearValue() => $_clearField(2);
}

class RecordServiceSignalResponse extends $pb.GeneratedMessage {
  factory RecordServiceSignalResponse() => RecordServiceSignalResponse._();

  RecordServiceSignalResponse._();

  factory RecordServiceSignalResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordServiceSignalResponse()..mergeFromBuffer(data, registry);
  factory RecordServiceSignalResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordServiceSignalResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordServiceSignalResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: RecordServiceSignalResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordServiceSignalResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordServiceSignalResponse copyWith(
          void Function(RecordServiceSignalResponse) updates) =>
      super.copyWith(
              (message) => updates(message as RecordServiceSignalResponse))
          as RecordServiceSignalResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordServiceSignalResponse() / RecordServiceSignalResponse.new instead')
  static RecordServiceSignalResponse create() =>
      RecordServiceSignalResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RecordServiceSignalResponse._();
  @$core.override
  RecordServiceSignalResponse createEmptyInstance() =>
      RecordServiceSignalResponse._();
  @$core.pragma('dart2js:noInline')
  static RecordServiceSignalResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordServiceSignalResponse>(
          RecordServiceSignalResponse.$_createMessage);
  static RecordServiceSignalResponse? _defaultInstance;
}

class RecordWebVitalsRequest extends $pb.GeneratedMessage {
  factory RecordWebVitalsRequest({
    $core.String? route,
    $core.String? metricsJson,
  }) {
    final result = RecordWebVitalsRequest._();
    if (route != null) result.route = route;
    if (metricsJson != null) result.metricsJson = metricsJson;
    return result;
  }

  RecordWebVitalsRequest._();

  factory RecordWebVitalsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordWebVitalsRequest()..mergeFromBuffer(data, registry);
  factory RecordWebVitalsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordWebVitalsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordWebVitalsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: RecordWebVitalsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'route')
    ..aOS(2, _omitFieldNames ? '' : 'metricsJson')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordWebVitalsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordWebVitalsRequest copyWith(
          void Function(RecordWebVitalsRequest) updates) =>
      super.copyWith((message) => updates(message as RecordWebVitalsRequest))
          as RecordWebVitalsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordWebVitalsRequest() / RecordWebVitalsRequest.new instead')
  static RecordWebVitalsRequest create() => RecordWebVitalsRequest._();
  static $pb.GeneratedMessage $_createMessage() => RecordWebVitalsRequest._();
  @$core.override
  RecordWebVitalsRequest createEmptyInstance() => RecordWebVitalsRequest._();
  @$core.pragma('dart2js:noInline')
  static RecordWebVitalsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordWebVitalsRequest>(
          RecordWebVitalsRequest.$_createMessage);
  static RecordWebVitalsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get route => $_getSZ(0);
  @$pb.TagNumber(1)
  set route($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRoute() => $_has(0);
  @$pb.TagNumber(1)
  void clearRoute() => $_clearField(1);

  /// {"LCP": ms, "INP": ms, "CLS": score}
  @$pb.TagNumber(2)
  $core.String get metricsJson => $_getSZ(1);
  @$pb.TagNumber(2)
  set metricsJson($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMetricsJson() => $_has(1);
  @$pb.TagNumber(2)
  void clearMetricsJson() => $_clearField(2);
}

class RecordWebVitalsResponse extends $pb.GeneratedMessage {
  factory RecordWebVitalsResponse() => RecordWebVitalsResponse._();

  RecordWebVitalsResponse._();

  factory RecordWebVitalsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordWebVitalsResponse()..mergeFromBuffer(data, registry);
  factory RecordWebVitalsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordWebVitalsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordWebVitalsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: RecordWebVitalsResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordWebVitalsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordWebVitalsResponse copyWith(
          void Function(RecordWebVitalsResponse) updates) =>
      super.copyWith((message) => updates(message as RecordWebVitalsResponse))
          as RecordWebVitalsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordWebVitalsResponse() / RecordWebVitalsResponse.new instead')
  static RecordWebVitalsResponse create() => RecordWebVitalsResponse._();
  static $pb.GeneratedMessage $_createMessage() => RecordWebVitalsResponse._();
  @$core.override
  RecordWebVitalsResponse createEmptyInstance() => RecordWebVitalsResponse._();
  @$core.pragma('dart2js:noInline')
  static RecordWebVitalsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordWebVitalsResponse>(
          RecordWebVitalsResponse.$_createMessage);
  static RecordWebVitalsResponse? _defaultInstance;
}

class RecordEmailSignalRequest extends $pb.GeneratedMessage {
  factory RecordEmailSignalRequest({
    $core.String? eventKey,
    $core.String? kind,
  }) {
    final result = RecordEmailSignalRequest._();
    if (eventKey != null) result.eventKey = eventKey;
    if (kind != null) result.kind = kind;
    return result;
  }

  RecordEmailSignalRequest._();

  factory RecordEmailSignalRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordEmailSignalRequest()..mergeFromBuffer(data, registry);
  factory RecordEmailSignalRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordEmailSignalRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordEmailSignalRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: RecordEmailSignalRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventKey')
    ..aOS(2, _omitFieldNames ? '' : 'kind')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordEmailSignalRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordEmailSignalRequest copyWith(
          void Function(RecordEmailSignalRequest) updates) =>
      super.copyWith((message) => updates(message as RecordEmailSignalRequest))
          as RecordEmailSignalRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordEmailSignalRequest() / RecordEmailSignalRequest.new instead')
  static RecordEmailSignalRequest create() => RecordEmailSignalRequest._();
  static $pb.GeneratedMessage $_createMessage() => RecordEmailSignalRequest._();
  @$core.override
  RecordEmailSignalRequest createEmptyInstance() =>
      RecordEmailSignalRequest._();
  @$core.pragma('dart2js:noInline')
  static RecordEmailSignalRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordEmailSignalRequest>(
          RecordEmailSignalRequest.$_createMessage);
  static RecordEmailSignalRequest? _defaultInstance;

  /// sha256 hex of the delivery report's id.
  @$pb.TagNumber(1)
  $core.String get eventKey => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventKey($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventKey() => $_clearField(1);

  /// email_delivered | email_bounced
  @$pb.TagNumber(2)
  $core.String get kind => $_getSZ(1);
  @$pb.TagNumber(2)
  set kind($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasKind() => $_has(1);
  @$pb.TagNumber(2)
  void clearKind() => $_clearField(2);
}

class RecordEmailSignalResponse extends $pb.GeneratedMessage {
  factory RecordEmailSignalResponse() => RecordEmailSignalResponse._();

  RecordEmailSignalResponse._();

  factory RecordEmailSignalResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordEmailSignalResponse()..mergeFromBuffer(data, registry);
  factory RecordEmailSignalResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordEmailSignalResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordEmailSignalResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: RecordEmailSignalResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordEmailSignalResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordEmailSignalResponse copyWith(
          void Function(RecordEmailSignalResponse) updates) =>
      super.copyWith((message) => updates(message as RecordEmailSignalResponse))
          as RecordEmailSignalResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordEmailSignalResponse() / RecordEmailSignalResponse.new instead')
  static RecordEmailSignalResponse create() => RecordEmailSignalResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RecordEmailSignalResponse._();
  @$core.override
  RecordEmailSignalResponse createEmptyInstance() =>
      RecordEmailSignalResponse._();
  @$core.pragma('dart2js:noInline')
  static RecordEmailSignalResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordEmailSignalResponse>(
          RecordEmailSignalResponse.$_createMessage);
  static RecordEmailSignalResponse? _defaultInstance;
}

class OpenUniversityCaseRequest extends $pb.GeneratedMessage {
  factory OpenUniversityCaseRequest({
    $core.String? targetType,
    $core.String? targetId,
    $core.String? ownerId,
    $core.String? snapshotJson,
    $core.String? universityId,
    $core.String? reason,
  }) {
    final result = OpenUniversityCaseRequest._();
    if (targetType != null) result.targetType = targetType;
    if (targetId != null) result.targetId = targetId;
    if (ownerId != null) result.ownerId = ownerId;
    if (snapshotJson != null) result.snapshotJson = snapshotJson;
    if (universityId != null) result.universityId = universityId;
    if (reason != null) result.reason = reason;
    return result;
  }

  OpenUniversityCaseRequest._();

  factory OpenUniversityCaseRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenUniversityCaseRequest()..mergeFromBuffer(data, registry);
  factory OpenUniversityCaseRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenUniversityCaseRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpenUniversityCaseRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpenUniversityCaseRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'targetType')
    ..aOS(2, _omitFieldNames ? '' : 'targetId')
    ..aOS(3, _omitFieldNames ? '' : 'ownerId')
    ..aOS(4, _omitFieldNames ? '' : 'snapshotJson')
    ..aOS(5, _omitFieldNames ? '' : 'universityId')
    ..aOS(6, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenUniversityCaseRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenUniversityCaseRequest copyWith(
          void Function(OpenUniversityCaseRequest) updates) =>
      super.copyWith((message) => updates(message as OpenUniversityCaseRequest))
          as OpenUniversityCaseRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpenUniversityCaseRequest() / OpenUniversityCaseRequest.new instead')
  static OpenUniversityCaseRequest create() => OpenUniversityCaseRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpenUniversityCaseRequest._();
  @$core.override
  OpenUniversityCaseRequest createEmptyInstance() =>
      OpenUniversityCaseRequest._();
  @$core.pragma('dart2js:noInline')
  static OpenUniversityCaseRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpenUniversityCaseRequest>(
          OpenUniversityCaseRequest.$_createMessage);
  static OpenUniversityCaseRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get targetType => $_getSZ(0);
  @$pb.TagNumber(1)
  set targetType($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTargetType() => $_has(0);
  @$pb.TagNumber(1)
  void clearTargetType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get targetId => $_getSZ(1);
  @$pb.TagNumber(2)
  set targetId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTargetId() => $_has(1);
  @$pb.TagNumber(2)
  void clearTargetId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get ownerId => $_getSZ(2);
  @$pb.TagNumber(3)
  set ownerId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOwnerId() => $_has(2);
  @$pb.TagNumber(3)
  void clearOwnerId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get snapshotJson => $_getSZ(3);
  @$pb.TagNumber(4)
  set snapshotJson($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSnapshotJson() => $_has(3);
  @$pb.TagNumber(4)
  void clearSnapshotJson() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get universityId => $_getSZ(4);
  @$pb.TagNumber(5)
  set universityId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasUniversityId() => $_has(4);
  @$pb.TagNumber(5)
  void clearUniversityId() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get reason => $_getSZ(5);
  @$pb.TagNumber(6)
  set reason($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasReason() => $_has(5);
  @$pb.TagNumber(6)
  void clearReason() => $_clearField(6);
}

class OpenUniversityCaseResponse extends $pb.GeneratedMessage {
  factory OpenUniversityCaseResponse({
    $core.String? caseId,
  }) {
    final result = OpenUniversityCaseResponse._();
    if (caseId != null) result.caseId = caseId;
    return result;
  }

  OpenUniversityCaseResponse._();

  factory OpenUniversityCaseResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenUniversityCaseResponse()..mergeFromBuffer(data, registry);
  factory OpenUniversityCaseResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenUniversityCaseResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpenUniversityCaseResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.trust.v1'),
      createEmptyInstance: OpenUniversityCaseResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'caseId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenUniversityCaseResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenUniversityCaseResponse copyWith(
          void Function(OpenUniversityCaseResponse) updates) =>
      super.copyWith(
              (message) => updates(message as OpenUniversityCaseResponse))
          as OpenUniversityCaseResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpenUniversityCaseResponse() / OpenUniversityCaseResponse.new instead')
  static OpenUniversityCaseResponse create() => OpenUniversityCaseResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpenUniversityCaseResponse._();
  @$core.override
  OpenUniversityCaseResponse createEmptyInstance() =>
      OpenUniversityCaseResponse._();
  @$core.pragma('dart2js:noInline')
  static OpenUniversityCaseResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpenUniversityCaseResponse>(
          OpenUniversityCaseResponse.$_createMessage);
  static OpenUniversityCaseResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get caseId => $_getSZ(0);
  @$pb.TagNumber(1)
  set caseId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCaseId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCaseId() => $_clearField(1);
}

/// trust: reports and cases, sanctions, appeals, the staff audit log (its own and a copy of every service's
/// audit.recorded), the /ops inbox, view-as, platform config, feedback, ops metrics, alerts and analytics forwarding
/// (docs/azure/prd.md, service catalogue; docs/azure/trust-function-bins.md maps every ported SQL function and the
/// analytics worker's logic to a method, a consumer or a job here).
///
/// Staff methods need the role and a two-factor session (aal2); every staff write is audited before and after in its
/// transaction. Refusals carry a short snake_case reason in the x-refusal metadata (services/trust/src/refusals.ts
/// lists each with today's wording). Times are RFC 3339 strings; an empty string means none. Documents (`json`) have
/// the shape the stack's function returned, so web reads them as it does today.
class TrustServiceApi {
  final $pb.RpcClient _client;

  TrustServiceApi(this._client);

  /// SubmitReport: one report per reporter and target; opens or joins the target's case. What was reported is read
  /// from its owner (one call); earlier messages of a reported message are copied as context.
  $async.Future<SubmitReportResponse> submitReport(
          $pb.ClientContext? ctx, SubmitReportRequest request) =>
      _client.invoke<SubmitReportResponse>(
          ctx, 'TrustService', 'SubmitReport', request, SubmitReportResponse());

  /// OpsQueue: open or resolved cases (moderators). One database trip and one call to people for names.
  $async.Future<OpsQueueResponse> opsQueue(
          $pb.ClientContext? ctx, OpsQueueRequest request) =>
      _client.invoke<OpsQueueResponse>(
          ctx, 'TrustService', 'OpsQueue', request, OpsQueueResponse());

  /// OpsCase: one case with its reports and copied messages (moderators).
  $async.Future<OpsCaseResponse> opsCase(
          $pb.ClientContext? ctx, OpsCaseRequest request) =>
      _client.invoke<OpsCaseResponse>(
          ctx, 'TrustService', 'OpsCase', request, OpsCaseResponse());

  /// OpsCaseOwner: the case's owner, for the sanction form (moderators). One database trip.
  $async.Future<OpsCaseOwnerResponse> opsCaseOwner(
          $pb.ClientContext? ctx, OpsCaseOwnerRequest request) =>
      _client.invoke<OpsCaseOwnerResponse>(
          ctx, 'TrustService', 'OpsCaseOwner', request, OpsCaseOwnerResponse());
  $async.Future<ClaimCaseResponse> claimCase(
          $pb.ClientContext? ctx, ClaimCaseRequest request) =>
      _client.invoke<ClaimCaseResponse>(
          ctx, 'TrustService', 'ClaimCase', request, ClaimCaseResponse());

  /// ResolveCase: dismiss | remove | clear_profile | unlist | warn, with a severity where it costs points.
  $async.Future<ResolveCaseResponse> resolveCase(
          $pb.ClientContext? ctx, ResolveCaseRequest request) =>
      _client.invoke<ResolveCaseResponse>(
          ctx, 'TrustService', 'ResolveCase', request, ResolveCaseResponse());

  /// MyModerationNotice: what was decided about the caller's content (/moderation/[id]). One database trip.
  $async.Future<MyModerationNoticeResponse> myModerationNotice(
          $pb.ClientContext? ctx, MyModerationNoticeRequest request) =>
      _client.invoke<MyModerationNoticeResponse>(ctx, 'TrustService',
          'MyModerationNotice', request, MyModerationNoticeResponse());

  /// SanctionUser: warn | suspend (moderators, at most 7 days) | ban (super admins); identity applies its half.
  $async.Future<SanctionUserResponse> sanctionUser(
          $pb.ClientContext? ctx, SanctionUserRequest request) =>
      _client.invoke<SanctionUserResponse>(
          ctx, 'TrustService', 'SanctionUser', request, SanctionUserResponse());

  /// SanctionOrg: an organisation's suspension or contact throttle (accounts staff); market applies it (W11).
  $async.Future<SanctionOrgResponse> sanctionOrg(
          $pb.ClientContext? ctx, SanctionOrgRequest request) =>
      _client.invoke<SanctionOrgResponse>(
          ctx, 'TrustService', 'SanctionOrg', request, SanctionOrgResponse());
  $async.Future<LiftSanctionResponse> liftSanction(
          $pb.ClientContext? ctx, LiftSanctionRequest request) =>
      _client.invoke<LiftSanctionResponse>(
          ctx, 'TrustService', 'LiftSanction', request, LiftSanctionResponse());
  $async.Future<OpsSanctionsResponse> opsSanctions(
          $pb.ClientContext? ctx, OpsSanctionsRequest request) =>
      _client.invoke<OpsSanctionsResponse>(
          ctx, 'TrustService', 'OpsSanctions', request, OpsSanctionsResponse());

  /// OpsFindAccount: by address or @username (moderators).
  $async.Future<OpsFindAccountResponse> opsFindAccount(
          $pb.ClientContext? ctx, OpsFindAccountRequest request) =>
      _client.invoke<OpsFindAccountResponse>(ctx, 'TrustService',
          'OpsFindAccount', request, OpsFindAccountResponse());

  /// MyRestriction: the caller's suspension or ban in force, for the banner. One database trip.
  $async.Future<MyRestrictionResponse> myRestriction(
          $pb.ClientContext? ctx, MyRestrictionRequest request) =>
      _client.invoke<MyRestrictionResponse>(ctx, 'TrustService',
          'MyRestriction', request, MyRestrictionResponse());
  $async.Future<MyAppealableResponse> myAppealable(
          $pb.ClientContext? ctx, MyAppealableRequest request) =>
      _client.invoke<MyAppealableResponse>(
          ctx, 'TrustService', 'MyAppealable', request, MyAppealableResponse());

  /// MyAppeals: the caller's appeals. One database trip.
  $async.Future<MyAppealsResponse> myAppeals(
          $pb.ClientContext? ctx, MyAppealsRequest request) =>
      _client.invoke<MyAppealsResponse>(
          ctx, 'TrustService', 'MyAppeals', request, MyAppealsResponse());
  $async.Future<SubmitAppealResponse> submitAppeal(
          $pb.ClientContext? ctx, SubmitAppealRequest request) =>
      _client.invoke<SubmitAppealResponse>(
          ctx, 'TrustService', 'SubmitAppeal', request, SubmitAppealResponse());
  $async.Future<OpsFileAppealResponse> opsFileAppeal(
          $pb.ClientContext? ctx, OpsFileAppealRequest request) =>
      _client.invoke<OpsFileAppealResponse>(ctx, 'TrustService',
          'OpsFileAppeal', request, OpsFileAppealResponse());
  $async.Future<OpsAppealsResponse> opsAppeals(
          $pb.ClientContext? ctx, OpsAppealsRequest request) =>
      _client.invoke<OpsAppealsResponse>(
          ctx, 'TrustService', 'OpsAppeals', request, OpsAppealsResponse());
  $async.Future<OpsAppealCaseResponse> opsAppealCase(
          $pb.ClientContext? ctx, OpsAppealCaseRequest request) =>
      _client.invoke<OpsAppealCaseResponse>(ctx, 'TrustService',
          'OpsAppealCase', request, OpsAppealCaseResponse());
  $async.Future<ClaimAppealResponse> claimAppeal(
          $pb.ClientContext? ctx, ClaimAppealRequest request) =>
      _client.invoke<ClaimAppealResponse>(
          ctx, 'TrustService', 'ClaimAppeal', request, ClaimAppealResponse());

  /// DecideAppeal: upheld | overturned; never by the original decider.
  $async.Future<DecideAppealResponse> decideAppeal(
          $pb.ClientContext? ctx, DecideAppealRequest request) =>
      _client.invoke<DecideAppealResponse>(
          ctx, 'TrustService', 'DecideAppeal', request, DecideAppealResponse());
  $async.Future<OpsAuditSearchResponse> opsAuditSearch(
          $pb.ClientContext? ctx, OpsAuditSearchRequest request) =>
      _client.invoke<OpsAuditSearchResponse>(ctx, 'TrustService',
          'OpsAuditSearch', request, OpsAuditSearchResponse());
  $async.Future<OpsAuditFiltersResponse> opsAuditFilters(
          $pb.ClientContext? ctx, OpsAuditFiltersRequest request) =>
      _client.invoke<OpsAuditFiltersResponse>(ctx, 'TrustService',
          'OpsAuditFilters', request, OpsAuditFiltersResponse());

  /// OpsAuditExport: up to 10,000 rows (super admins; audited; the reply is not kept for retries).
  $async.Future<OpsAuditExportResponse> opsAuditExport(
          $pb.ClientContext? ctx, OpsAuditExportRequest request) =>
      _client.invoke<OpsAuditExportResponse>(ctx, 'TrustService',
          'OpsAuditExport', request, OpsAuditExportResponse());

  /// OpsInbox: counts, ages and claims across every queue the caller's roles open, with each owner's queue read once.
  $async.Future<OpsInboxResponse> opsInbox(
          $pb.ClientContext? ctx, OpsInboxRequest request) =>
      _client.invoke<OpsInboxResponse>(
          ctx, 'TrustService', 'OpsInbox', request, OpsInboxResponse());
  $async.Future<OpsUserSearchResponse> opsUserSearch(
          $pb.ClientContext? ctx, OpsUserSearchRequest request) =>
      _client.invoke<OpsUserSearchResponse>(ctx, 'TrustService',
          'OpsUserSearch', request, OpsUserSearchResponse());
  $async.Future<OpsUserRecordResponse> opsUserRecord(
          $pb.ClientContext? ctx, OpsUserRecordRequest request) =>
      _client.invoke<OpsUserRecordResponse>(ctx, 'TrustService',
          'OpsUserRecord', request, OpsUserRecordResponse());

  /// OpsViewAsStart: one hour, with a reason the user reads (account_viewed notice).
  $async.Future<OpsViewAsStartResponse> opsViewAsStart(
          $pb.ClientContext? ctx, OpsViewAsStartRequest request) =>
      _client.invoke<OpsViewAsStartResponse>(ctx, 'TrustService',
          'OpsViewAsStart', request, OpsViewAsStartResponse());

  /// OpsViewAsPage: records the page in the session (never chats).
  $async.Future<OpsViewAsPageResponse> opsViewAsPage(
          $pb.ClientContext? ctx, OpsViewAsPageRequest request) =>
      _client.invoke<OpsViewAsPageResponse>(ctx, 'TrustService',
          'OpsViewAsPage', request, OpsViewAsPageResponse());
  $async.Future<OpsConfigKeysResponse> opsConfigKeys(
          $pb.ClientContext? ctx, OpsConfigKeysRequest request) =>
      _client.invoke<OpsConfigKeysResponse>(ctx, 'TrustService',
          'OpsConfigKeys', request, OpsConfigKeysResponse());
  $async.Future<OpsConfigHistoryResponse> opsConfigHistory(
          $pb.ClientContext? ctx, OpsConfigHistoryRequest request) =>
      _client.invoke<OpsConfigHistoryResponse>(ctx, 'TrustService',
          'OpsConfigHistory', request, OpsConfigHistoryResponse());

  /// OpsSetConfig: super admins; the value must match the key's schema; `expected_version` guards against a newer save.
  $async.Future<OpsSetConfigResponse> opsSetConfig(
          $pb.ClientContext? ctx, OpsSetConfigRequest request) =>
      _client.invoke<OpsSetConfigResponse>(
          ctx, 'TrustService', 'OpsSetConfig', request, OpsSetConfigResponse());

  /// ConfigValues: current values (services and web). One database trip.
  $async.Future<ConfigValuesResponse> configValues(
          $pb.ClientContext? ctx, ConfigValuesRequest request) =>
      _client.invoke<ConfigValuesResponse>(
          ctx, 'TrustService', 'ConfigValues', request, ConfigValuesResponse());
  $async.Future<SubmitFeedbackResponse> submitFeedback(
          $pb.ClientContext? ctx, SubmitFeedbackRequest request) =>
      _client.invoke<SubmitFeedbackResponse>(ctx, 'TrustService',
          'SubmitFeedback', request, SubmitFeedbackResponse());

  /// MyFeedback: the caller's last 50. One database trip.
  $async.Future<MyFeedbackResponse> myFeedback(
          $pb.ClientContext? ctx, MyFeedbackRequest request) =>
      _client.invoke<MyFeedbackResponse>(
          ctx, 'TrustService', 'MyFeedback', request, MyFeedbackResponse());
  $async.Future<FeedbackQueueResponse> feedbackQueue(
          $pb.ClientContext? ctx, FeedbackQueueRequest request) =>
      _client.invoke<FeedbackQueueResponse>(ctx, 'TrustService',
          'FeedbackQueue', request, FeedbackQueueResponse());

  /// FeedbackCase: with a short-lived link to the screenshot (media).
  $async.Future<FeedbackCaseResponse> feedbackCase(
          $pb.ClientContext? ctx, FeedbackCaseRequest request) =>
      _client.invoke<FeedbackCaseResponse>(
          ctx, 'TrustService', 'FeedbackCase', request, FeedbackCaseResponse());
  $async.Future<ClaimFeedbackResponse> claimFeedback(
          $pb.ClientContext? ctx, ClaimFeedbackRequest request) =>
      _client.invoke<ClaimFeedbackResponse>(ctx, 'TrustService',
          'ClaimFeedback', request, ClaimFeedbackResponse());
  $async.Future<RespondFeedbackResponse> respondFeedback(
          $pb.ClientContext? ctx, RespondFeedbackRequest request) =>
      _client.invoke<RespondFeedbackResponse>(ctx, 'TrustService',
          'RespondFeedback', request, RespondFeedbackResponse());
  $async.Future<OpsMetricsResponse> opsMetrics(
          $pb.ClientContext? ctx, OpsMetricsRequest request) =>
      _client.invoke<OpsMetricsResponse>(
          ctx, 'TrustService', 'OpsMetrics', request, OpsMetricsResponse());

  /// RecordServiceSignal: a count or level from a service or web (billing webhooks, GitHub headroom).
  $async.Future<RecordServiceSignalResponse> recordServiceSignal(
          $pb.ClientContext? ctx, RecordServiceSignalRequest request) =>
      _client.invoke<RecordServiceSignalResponse>(ctx, 'TrustService',
          'RecordServiceSignal', request, RecordServiceSignalResponse());

  /// RecordWebVitals: LCP, INP and CLS from a page (web, for anyone; capped a day).
  $async.Future<RecordWebVitalsResponse> recordWebVitals(
          $pb.ClientContext? ctx, RecordWebVitalsRequest request) =>
      _client.invoke<RecordWebVitalsResponse>(ctx, 'TrustService',
          'RecordWebVitals', request, RecordWebVitalsResponse());

  /// RecordEmailSignal: a delivery or bounce from Azure Communication Services (through Event Grid and web), once.
  $async.Future<RecordEmailSignalResponse> recordEmailSignal(
          $pb.ClientContext? ctx, RecordEmailSignalRequest request) =>
      _client.invoke<RecordEmailSignalResponse>(ctx, 'TrustService',
          'RecordEmailSignal', request, RecordEmailSignalResponse());

  /// NoticeFacts: what trust's notices quote (a case's excerpt, a view's reason), for notify. One database trip.
  $async.Future<NoticeFactsResponse> noticeFacts(
          $pb.ClientContext? ctx, NoticeFactsRequest request) =>
      _client.invoke<NoticeFactsResponse>(
          ctx, 'TrustService', 'NoticeFacts', request, NoticeFactsResponse());

  /// OpenUniversityCase: a university hid a post or comment; a case opens (or the open one is joined) for moderators.
  $async.Future<OpenUniversityCaseResponse> openUniversityCase(
          $pb.ClientContext? ctx, OpenUniversityCaseRequest request) =>
      _client.invoke<OpenUniversityCaseResponse>(ctx, 'TrustService',
          'OpenUniversityCase', request, OpenUniversityCaseResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
