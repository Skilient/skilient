// This is a generated file - do not edit.
//
// Generated from skilient/work/v1/work.proto.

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

class RoleInput extends $pb.GeneratedMessage {
  factory RoleInput({
    $core.String? title,
    $core.Iterable<$core.String>? skillIds,
    $core.int? slots,
  }) {
    final result = RoleInput._();
    if (title != null) result.title = title;
    if (skillIds != null) result.skillIds.addAll(skillIds);
    if (slots != null) result.slots = slots;
    return result;
  }

  RoleInput._();

  factory RoleInput.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RoleInput()..mergeFromBuffer(data, registry);
  factory RoleInput.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RoleInput()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RoleInput',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: RoleInput.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'title')
    ..pPS(2, _omitFieldNames ? '' : 'skillIds')
    ..aI(3, _omitFieldNames ? '' : 'slots')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RoleInput clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RoleInput copyWith(void Function(RoleInput) updates) =>
      super.copyWith((message) => updates(message as RoleInput)) as RoleInput;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RoleInput() / RoleInput.new instead')
  static RoleInput create() => RoleInput._();
  static $pb.GeneratedMessage $_createMessage() => RoleInput._();
  @$core.override
  RoleInput createEmptyInstance() => RoleInput._();
  @$core.pragma('dart2js:noInline')
  static RoleInput getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RoleInput>(RoleInput.$_createMessage);
  static RoleInput? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get title => $_getSZ(0);
  @$pb.TagNumber(1)
  set title($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTitle() => $_has(0);
  @$pb.TagNumber(1)
  void clearTitle() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get skillIds => $_getList(1);

  @$pb.TagNumber(3)
  $core.int get slots => $_getIZ(2);
  @$pb.TagNumber(3)
  set slots($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSlots() => $_has(2);
  @$pb.TagNumber(3)
  void clearSlots() => $_clearField(3);
}

class CreateVentureRequest extends $pb.GeneratedMessage {
  factory CreateVentureRequest({
    $core.String? type,
    $core.String? title,
    $core.String? description,
    $core.String? visibility,
    $core.String? stage,
    $core.String? pitchUrl,
    $core.String? affiliation,
    $core.Iterable<$core.String>? skillIds,
    $core.int? teamSize,
    $core.Iterable<RoleInput>? roles,
    $core.Iterable<$core.String>? questions,
    $core.String? ideaId,
  }) {
    final result = CreateVentureRequest._();
    if (type != null) result.type = type;
    if (title != null) result.title = title;
    if (description != null) result.description = description;
    if (visibility != null) result.visibility = visibility;
    if (stage != null) result.stage = stage;
    if (pitchUrl != null) result.pitchUrl = pitchUrl;
    if (affiliation != null) result.affiliation = affiliation;
    if (skillIds != null) result.skillIds.addAll(skillIds);
    if (teamSize != null) result.teamSize = teamSize;
    if (roles != null) result.roles.addAll(roles);
    if (questions != null) result.questions.addAll(questions);
    if (ideaId != null) result.ideaId = ideaId;
    return result;
  }

  CreateVentureRequest._();

  factory CreateVentureRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateVentureRequest()..mergeFromBuffer(data, registry);
  factory CreateVentureRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateVentureRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateVentureRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: CreateVentureRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'type')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..aOS(4, _omitFieldNames ? '' : 'visibility')
    ..aOS(5, _omitFieldNames ? '' : 'stage')
    ..aOS(6, _omitFieldNames ? '' : 'pitchUrl')
    ..aOS(7, _omitFieldNames ? '' : 'affiliation')
    ..pPS(8, _omitFieldNames ? '' : 'skillIds')
    ..aI(9, _omitFieldNames ? '' : 'teamSize')
    ..pPM<RoleInput>(10, _omitFieldNames ? '' : 'roles',
        subBuilder: RoleInput.$_createMessage)
    ..pPS(11, _omitFieldNames ? '' : 'questions')
    ..aOS(12, _omitFieldNames ? '' : 'ideaId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateVentureRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateVentureRequest copyWith(void Function(CreateVentureRequest) updates) =>
      super.copyWith((message) => updates(message as CreateVentureRequest))
          as CreateVentureRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateVentureRequest() / CreateVentureRequest.new instead')
  static CreateVentureRequest create() => CreateVentureRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateVentureRequest._();
  @$core.override
  CreateVentureRequest createEmptyInstance() => CreateVentureRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateVentureRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateVentureRequest>(
          CreateVentureRequest.$_createMessage);
  static CreateVentureRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get type => $_getSZ(0);
  @$pb.TagNumber(1)
  set type($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get description => $_getSZ(2);
  @$pb.TagNumber(3)
  set description($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDescription() => $_has(2);
  @$pb.TagNumber(3)
  void clearDescription() => $_clearField(3);

  /// Empty means public.
  @$pb.TagNumber(4)
  $core.String get visibility => $_getSZ(3);
  @$pb.TagNumber(4)
  set visibility($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVisibility() => $_has(3);
  @$pb.TagNumber(4)
  void clearVisibility() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get stage => $_getSZ(4);
  @$pb.TagNumber(5)
  set stage($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasStage() => $_has(4);
  @$pb.TagNumber(5)
  void clearStage() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get pitchUrl => $_getSZ(5);
  @$pb.TagNumber(6)
  set pitchUrl($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPitchUrl() => $_has(5);
  @$pb.TagNumber(6)
  void clearPitchUrl() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get affiliation => $_getSZ(6);
  @$pb.TagNumber(7)
  set affiliation($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasAffiliation() => $_has(6);
  @$pb.TagNumber(7)
  void clearAffiliation() => $_clearField(7);

  @$pb.TagNumber(8)
  $pb.PbList<$core.String> get skillIds => $_getList(7);

  /// 0 means 4.
  @$pb.TagNumber(9)
  $core.int get teamSize => $_getIZ(8);
  @$pb.TagNumber(9)
  set teamSize($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasTeamSize() => $_has(8);
  @$pb.TagNumber(9)
  void clearTeamSize() => $_clearField(9);

  /// At most 6.
  @$pb.TagNumber(10)
  $pb.PbList<RoleInput> get roles => $_getList(9);

  /// At most 3.
  @$pb.TagNumber(11)
  $pb.PbList<$core.String> get questions => $_getList(10);

  /// Optional project idea this venture was started from (December 2026 rework, part 4).
  @$pb.TagNumber(12)
  $core.String get ideaId => $_getSZ(11);
  @$pb.TagNumber(12)
  set ideaId($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasIdeaId() => $_has(11);
  @$pb.TagNumber(12)
  void clearIdeaId() => $_clearField(12);
}

class CreateVentureResponse extends $pb.GeneratedMessage {
  factory CreateVentureResponse({
    $core.String? ventureId,
  }) {
    final result = CreateVentureResponse._();
    if (ventureId != null) result.ventureId = ventureId;
    return result;
  }

  CreateVentureResponse._();

  factory CreateVentureResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateVentureResponse()..mergeFromBuffer(data, registry);
  factory CreateVentureResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateVentureResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateVentureResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: CreateVentureResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateVentureResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateVentureResponse copyWith(
          void Function(CreateVentureResponse) updates) =>
      super.copyWith((message) => updates(message as CreateVentureResponse))
          as CreateVentureResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateVentureResponse() / CreateVentureResponse.new instead')
  static CreateVentureResponse create() => CreateVentureResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreateVentureResponse._();
  @$core.override
  CreateVentureResponse createEmptyInstance() => CreateVentureResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateVentureResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateVentureResponse>(
          CreateVentureResponse.$_createMessage);
  static CreateVentureResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);
}

class UpdateVentureRequest extends $pb.GeneratedMessage {
  factory UpdateVentureRequest({
    $core.String? ventureId,
    $core.String? title,
    $core.String? description,
    $core.String? visibility,
    $core.String? stage,
    $core.String? pitchUrl,
    $core.String? affiliation,
    $core.bool? setSkillIds,
    $core.Iterable<$core.String>? skillIds,
    $core.int? teamSize,
  }) {
    final result = UpdateVentureRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    if (title != null) result.title = title;
    if (description != null) result.description = description;
    if (visibility != null) result.visibility = visibility;
    if (stage != null) result.stage = stage;
    if (pitchUrl != null) result.pitchUrl = pitchUrl;
    if (affiliation != null) result.affiliation = affiliation;
    if (setSkillIds != null) result.setSkillIds = setSkillIds;
    if (skillIds != null) result.skillIds.addAll(skillIds);
    if (teamSize != null) result.teamSize = teamSize;
    return result;
  }

  UpdateVentureRequest._();

  factory UpdateVentureRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateVentureRequest()..mergeFromBuffer(data, registry);
  factory UpdateVentureRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateVentureRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateVentureRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: UpdateVentureRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..aOS(4, _omitFieldNames ? '' : 'visibility')
    ..aOS(5, _omitFieldNames ? '' : 'stage')
    ..aOS(6, _omitFieldNames ? '' : 'pitchUrl')
    ..aOS(7, _omitFieldNames ? '' : 'affiliation')
    ..aOB(8, _omitFieldNames ? '' : 'setSkillIds')
    ..pPS(9, _omitFieldNames ? '' : 'skillIds')
    ..aI(10, _omitFieldNames ? '' : 'teamSize')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateVentureRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateVentureRequest copyWith(void Function(UpdateVentureRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateVentureRequest))
          as UpdateVentureRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateVentureRequest() / UpdateVentureRequest.new instead')
  static UpdateVentureRequest create() => UpdateVentureRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateVentureRequest._();
  @$core.override
  UpdateVentureRequest createEmptyInstance() => UpdateVentureRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateVentureRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateVentureRequest>(
          UpdateVentureRequest.$_createMessage);
  static UpdateVentureRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get description => $_getSZ(2);
  @$pb.TagNumber(3)
  set description($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDescription() => $_has(2);
  @$pb.TagNumber(3)
  void clearDescription() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get visibility => $_getSZ(3);
  @$pb.TagNumber(4)
  set visibility($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVisibility() => $_has(3);
  @$pb.TagNumber(4)
  void clearVisibility() => $_clearField(4);

  /// Present and empty clears the stage, the pitch link or the affiliation.
  @$pb.TagNumber(5)
  $core.String get stage => $_getSZ(4);
  @$pb.TagNumber(5)
  set stage($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasStage() => $_has(4);
  @$pb.TagNumber(5)
  void clearStage() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get pitchUrl => $_getSZ(5);
  @$pb.TagNumber(6)
  set pitchUrl($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPitchUrl() => $_has(5);
  @$pb.TagNumber(6)
  void clearPitchUrl() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get affiliation => $_getSZ(6);
  @$pb.TagNumber(7)
  set affiliation($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasAffiliation() => $_has(6);
  @$pb.TagNumber(7)
  void clearAffiliation() => $_clearField(7);

  /// Replaces the tags when set_skill_ids is true.
  @$pb.TagNumber(8)
  $core.bool get setSkillIds => $_getBF(7);
  @$pb.TagNumber(8)
  set setSkillIds($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasSetSkillIds() => $_has(7);
  @$pb.TagNumber(8)
  void clearSetSkillIds() => $_clearField(8);

  @$pb.TagNumber(9)
  $pb.PbList<$core.String> get skillIds => $_getList(8);

  @$pb.TagNumber(10)
  $core.int get teamSize => $_getIZ(9);
  @$pb.TagNumber(10)
  set teamSize($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasTeamSize() => $_has(9);
  @$pb.TagNumber(10)
  void clearTeamSize() => $_clearField(10);
}

class UpdateVentureResponse extends $pb.GeneratedMessage {
  factory UpdateVentureResponse() => UpdateVentureResponse._();

  UpdateVentureResponse._();

  factory UpdateVentureResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateVentureResponse()..mergeFromBuffer(data, registry);
  factory UpdateVentureResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateVentureResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateVentureResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: UpdateVentureResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateVentureResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateVentureResponse copyWith(
          void Function(UpdateVentureResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateVentureResponse))
          as UpdateVentureResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateVentureResponse() / UpdateVentureResponse.new instead')
  static UpdateVentureResponse create() => UpdateVentureResponse._();
  static $pb.GeneratedMessage $_createMessage() => UpdateVentureResponse._();
  @$core.override
  UpdateVentureResponse createEmptyInstance() => UpdateVentureResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateVentureResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateVentureResponse>(
          UpdateVentureResponse.$_createMessage);
  static UpdateVentureResponse? _defaultInstance;
}

class TransitionVentureRequest extends $pb.GeneratedMessage {
  factory TransitionVentureRequest({
    $core.String? ventureId,
    $core.String? to,
  }) {
    final result = TransitionVentureRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    if (to != null) result.to = to;
    return result;
  }

  TransitionVentureRequest._();

  factory TransitionVentureRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TransitionVentureRequest()..mergeFromBuffer(data, registry);
  factory TransitionVentureRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TransitionVentureRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TransitionVentureRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: TransitionVentureRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..aOS(2, _omitFieldNames ? '' : 'to')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TransitionVentureRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TransitionVentureRequest copyWith(
          void Function(TransitionVentureRequest) updates) =>
      super.copyWith((message) => updates(message as TransitionVentureRequest))
          as TransitionVentureRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use TransitionVentureRequest() / TransitionVentureRequest.new instead')
  static TransitionVentureRequest create() => TransitionVentureRequest._();
  static $pb.GeneratedMessage $_createMessage() => TransitionVentureRequest._();
  @$core.override
  TransitionVentureRequest createEmptyInstance() =>
      TransitionVentureRequest._();
  @$core.pragma('dart2js:noInline')
  static TransitionVentureRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TransitionVentureRequest>(
          TransitionVentureRequest.$_createMessage);
  static TransitionVentureRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get to => $_getSZ(1);
  @$pb.TagNumber(2)
  set to($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTo() => $_has(1);
  @$pb.TagNumber(2)
  void clearTo() => $_clearField(2);
}

class TransitionVentureResponse extends $pb.GeneratedMessage {
  factory TransitionVentureResponse() => TransitionVentureResponse._();

  TransitionVentureResponse._();

  factory TransitionVentureResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TransitionVentureResponse()..mergeFromBuffer(data, registry);
  factory TransitionVentureResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TransitionVentureResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TransitionVentureResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: TransitionVentureResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TransitionVentureResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TransitionVentureResponse copyWith(
          void Function(TransitionVentureResponse) updates) =>
      super.copyWith((message) => updates(message as TransitionVentureResponse))
          as TransitionVentureResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use TransitionVentureResponse() / TransitionVentureResponse.new instead')
  static TransitionVentureResponse create() => TransitionVentureResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      TransitionVentureResponse._();
  @$core.override
  TransitionVentureResponse createEmptyInstance() =>
      TransitionVentureResponse._();
  @$core.pragma('dart2js:noInline')
  static TransitionVentureResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TransitionVentureResponse>(
          TransitionVentureResponse.$_createMessage);
  static TransitionVentureResponse? _defaultInstance;
}

class GetVentureRequest extends $pb.GeneratedMessage {
  factory GetVentureRequest({
    $core.String? ventureId,
  }) {
    final result = GetVentureRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    return result;
  }

  GetVentureRequest._();

  factory GetVentureRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetVentureRequest()..mergeFromBuffer(data, registry);
  factory GetVentureRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetVentureRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetVentureRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: GetVentureRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetVentureRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetVentureRequest copyWith(void Function(GetVentureRequest) updates) =>
      super.copyWith((message) => updates(message as GetVentureRequest))
          as GetVentureRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetVentureRequest() / GetVentureRequest.new instead')
  static GetVentureRequest create() => GetVentureRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetVentureRequest._();
  @$core.override
  GetVentureRequest createEmptyInstance() => GetVentureRequest._();
  @$core.pragma('dart2js:noInline')
  static GetVentureRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetVentureRequest>(
          GetVentureRequest.$_createMessage);
  static GetVentureRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);
}

class Venture extends $pb.GeneratedMessage {
  factory Venture({
    $core.String? id,
    $core.String? type,
    $core.String? title,
    $core.String? description,
    $core.String? status,
    $core.String? visibility,
    $core.String? stage,
    $core.String? pitchUrl,
    $core.String? affiliation,
    $core.Iterable<$core.String>? skillIds,
    $core.int? teamSize,
    $core.String? ownerId,
    $core.String? universityId,
    $core.String? repoFullName,
    $core.String? createdAt,
    $core.String? completedAt,
    $core.String? abandonedAt,
    $fixnum.Int64? repoId,
    $core.String? ideaId,
  }) {
    final result = Venture._();
    if (id != null) result.id = id;
    if (type != null) result.type = type;
    if (title != null) result.title = title;
    if (description != null) result.description = description;
    if (status != null) result.status = status;
    if (visibility != null) result.visibility = visibility;
    if (stage != null) result.stage = stage;
    if (pitchUrl != null) result.pitchUrl = pitchUrl;
    if (affiliation != null) result.affiliation = affiliation;
    if (skillIds != null) result.skillIds.addAll(skillIds);
    if (teamSize != null) result.teamSize = teamSize;
    if (ownerId != null) result.ownerId = ownerId;
    if (universityId != null) result.universityId = universityId;
    if (repoFullName != null) result.repoFullName = repoFullName;
    if (createdAt != null) result.createdAt = createdAt;
    if (completedAt != null) result.completedAt = completedAt;
    if (abandonedAt != null) result.abandonedAt = abandonedAt;
    if (repoId != null) result.repoId = repoId;
    if (ideaId != null) result.ideaId = ideaId;
    return result;
  }

  Venture._();

  factory Venture.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Venture()..mergeFromBuffer(data, registry);
  factory Venture.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Venture()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Venture',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: Venture.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'type')
    ..aOS(3, _omitFieldNames ? '' : 'title')
    ..aOS(4, _omitFieldNames ? '' : 'description')
    ..aOS(5, _omitFieldNames ? '' : 'status')
    ..aOS(6, _omitFieldNames ? '' : 'visibility')
    ..aOS(7, _omitFieldNames ? '' : 'stage')
    ..aOS(8, _omitFieldNames ? '' : 'pitchUrl')
    ..aOS(9, _omitFieldNames ? '' : 'affiliation')
    ..pPS(10, _omitFieldNames ? '' : 'skillIds')
    ..aI(11, _omitFieldNames ? '' : 'teamSize')
    ..aOS(12, _omitFieldNames ? '' : 'ownerId')
    ..aOS(13, _omitFieldNames ? '' : 'universityId')
    ..aOS(14, _omitFieldNames ? '' : 'repoFullName')
    ..aOS(15, _omitFieldNames ? '' : 'createdAt')
    ..aOS(16, _omitFieldNames ? '' : 'completedAt')
    ..aOS(17, _omitFieldNames ? '' : 'abandonedAt')
    ..aInt64(18, _omitFieldNames ? '' : 'repoId')
    ..aOS(19, _omitFieldNames ? '' : 'ideaId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Venture clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Venture copyWith(void Function(Venture) updates) =>
      super.copyWith((message) => updates(message as Venture)) as Venture;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Venture() / Venture.new instead')
  static Venture create() => Venture._();
  static $pb.GeneratedMessage $_createMessage() => Venture._();
  @$core.override
  Venture createEmptyInstance() => Venture._();
  @$core.pragma('dart2js:noInline')
  static Venture getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Venture>(Venture.$_createMessage);
  static Venture? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get type => $_getSZ(1);
  @$pb.TagNumber(2)
  set type($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasType() => $_has(1);
  @$pb.TagNumber(2)
  void clearType() => $_clearField(2);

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
  $core.String get status => $_getSZ(4);
  @$pb.TagNumber(5)
  set status($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasStatus() => $_has(4);
  @$pb.TagNumber(5)
  void clearStatus() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get visibility => $_getSZ(5);
  @$pb.TagNumber(6)
  set visibility($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasVisibility() => $_has(5);
  @$pb.TagNumber(6)
  void clearVisibility() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get stage => $_getSZ(6);
  @$pb.TagNumber(7)
  set stage($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasStage() => $_has(6);
  @$pb.TagNumber(7)
  void clearStage() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get pitchUrl => $_getSZ(7);
  @$pb.TagNumber(8)
  set pitchUrl($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasPitchUrl() => $_has(7);
  @$pb.TagNumber(8)
  void clearPitchUrl() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get affiliation => $_getSZ(8);
  @$pb.TagNumber(9)
  set affiliation($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasAffiliation() => $_has(8);
  @$pb.TagNumber(9)
  void clearAffiliation() => $_clearField(9);

  @$pb.TagNumber(10)
  $pb.PbList<$core.String> get skillIds => $_getList(9);

  @$pb.TagNumber(11)
  $core.int get teamSize => $_getIZ(10);
  @$pb.TagNumber(11)
  set teamSize($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasTeamSize() => $_has(10);
  @$pb.TagNumber(11)
  void clearTeamSize() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get ownerId => $_getSZ(11);
  @$pb.TagNumber(12)
  set ownerId($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasOwnerId() => $_has(11);
  @$pb.TagNumber(12)
  void clearOwnerId() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get universityId => $_getSZ(12);
  @$pb.TagNumber(13)
  set universityId($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasUniversityId() => $_has(12);
  @$pb.TagNumber(13)
  void clearUniversityId() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get repoFullName => $_getSZ(13);
  @$pb.TagNumber(14)
  set repoFullName($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasRepoFullName() => $_has(13);
  @$pb.TagNumber(14)
  void clearRepoFullName() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get createdAt => $_getSZ(14);
  @$pb.TagNumber(15)
  set createdAt($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasCreatedAt() => $_has(14);
  @$pb.TagNumber(15)
  void clearCreatedAt() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.String get completedAt => $_getSZ(15);
  @$pb.TagNumber(16)
  set completedAt($core.String value) => $_setString(15, value);
  @$pb.TagNumber(16)
  $core.bool hasCompletedAt() => $_has(15);
  @$pb.TagNumber(16)
  void clearCompletedAt() => $_clearField(16);

  @$pb.TagNumber(17)
  $core.String get abandonedAt => $_getSZ(16);
  @$pb.TagNumber(17)
  set abandonedAt($core.String value) => $_setString(16, value);
  @$pb.TagNumber(17)
  $core.bool hasAbandonedAt() => $_has(16);
  @$pb.TagNumber(17)
  void clearAbandonedAt() => $_clearField(17);

  @$pb.TagNumber(18)
  $fixnum.Int64 get repoId => $_getI64(17);
  @$pb.TagNumber(18)
  set repoId($fixnum.Int64 value) => $_setInt64(17, value);
  @$pb.TagNumber(18)
  $core.bool hasRepoId() => $_has(17);
  @$pb.TagNumber(18)
  void clearRepoId() => $_clearField(18);

  /// Optional project idea id this venture was started from (part 4).
  @$pb.TagNumber(19)
  $core.String get ideaId => $_getSZ(18);
  @$pb.TagNumber(19)
  set ideaId($core.String value) => $_setString(18, value);
  @$pb.TagNumber(19)
  $core.bool hasIdeaId() => $_has(18);
  @$pb.TagNumber(19)
  void clearIdeaId() => $_clearField(19);
}

class TeamMember extends $pb.GeneratedMessage {
  factory TeamMember({
    $core.String? userId,
    $core.String? teamRole,
    $core.String? joinedAt,
    $core.bool? isOwner,
    $core.bool? profileVisible,
  }) {
    final result = TeamMember._();
    if (userId != null) result.userId = userId;
    if (teamRole != null) result.teamRole = teamRole;
    if (joinedAt != null) result.joinedAt = joinedAt;
    if (isOwner != null) result.isOwner = isOwner;
    if (profileVisible != null) result.profileVisible = profileVisible;
    return result;
  }

  TeamMember._();

  factory TeamMember.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TeamMember()..mergeFromBuffer(data, registry);
  factory TeamMember.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TeamMember()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TeamMember',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: TeamMember.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'teamRole')
    ..aOS(3, _omitFieldNames ? '' : 'joinedAt')
    ..aOB(4, _omitFieldNames ? '' : 'isOwner')
    ..aOB(5, _omitFieldNames ? '' : 'profileVisible')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TeamMember clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TeamMember copyWith(void Function(TeamMember) updates) =>
      super.copyWith((message) => updates(message as TeamMember)) as TeamMember;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TeamMember() / TeamMember.new instead')
  static TeamMember create() => TeamMember._();
  static $pb.GeneratedMessage $_createMessage() => TeamMember._();
  @$core.override
  TeamMember createEmptyInstance() => TeamMember._();
  @$core.pragma('dart2js:noInline')
  static TeamMember getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TeamMember>(TeamMember.$_createMessage);
  static TeamMember? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get teamRole => $_getSZ(1);
  @$pb.TagNumber(2)
  set teamRole($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTeamRole() => $_has(1);
  @$pb.TagNumber(2)
  void clearTeamRole() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get joinedAt => $_getSZ(2);
  @$pb.TagNumber(3)
  set joinedAt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasJoinedAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearJoinedAt() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get isOwner => $_getBF(3);
  @$pb.TagNumber(4)
  set isOwner($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIsOwner() => $_has(3);
  @$pb.TagNumber(4)
  void clearIsOwner() => $_clearField(4);

  /// Whether the reader may open this member's profile (username and avatar shown).
  @$pb.TagNumber(5)
  $core.bool get profileVisible => $_getBF(4);
  @$pb.TagNumber(5)
  set profileVisible($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasProfileVisible() => $_has(4);
  @$pb.TagNumber(5)
  void clearProfileVisible() => $_clearField(5);
}

class VentureRole extends $pb.GeneratedMessage {
  factory VentureRole({
    $core.String? id,
    $core.String? title,
    $core.Iterable<$core.String>? skillIds,
    $core.int? slots,
    $core.int? filled,
  }) {
    final result = VentureRole._();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (skillIds != null) result.skillIds.addAll(skillIds);
    if (slots != null) result.slots = slots;
    if (filled != null) result.filled = filled;
    return result;
  }

  VentureRole._();

  factory VentureRole.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureRole()..mergeFromBuffer(data, registry);
  factory VentureRole.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureRole()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VentureRole',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VentureRole.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..pPS(3, _omitFieldNames ? '' : 'skillIds')
    ..aI(4, _omitFieldNames ? '' : 'slots')
    ..aI(5, _omitFieldNames ? '' : 'filled')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureRole clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureRole copyWith(void Function(VentureRole) updates) =>
      super.copyWith((message) => updates(message as VentureRole))
          as VentureRole;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VentureRole() / VentureRole.new instead')
  static VentureRole create() => VentureRole._();
  static $pb.GeneratedMessage $_createMessage() => VentureRole._();
  @$core.override
  VentureRole createEmptyInstance() => VentureRole._();
  @$core.pragma('dart2js:noInline')
  static VentureRole getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VentureRole>(
          VentureRole.$_createMessage);
  static VentureRole? _defaultInstance;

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
  $pb.PbList<$core.String> get skillIds => $_getList(2);

  @$pb.TagNumber(4)
  $core.int get slots => $_getIZ(3);
  @$pb.TagNumber(4)
  set slots($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSlots() => $_has(3);
  @$pb.TagNumber(4)
  void clearSlots() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get filled => $_getIZ(4);
  @$pb.TagNumber(5)
  set filled($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasFilled() => $_has(4);
  @$pb.TagNumber(5)
  void clearFilled() => $_clearField(5);
}

class VentureQuestion extends $pb.GeneratedMessage {
  factory VentureQuestion({
    $core.int? position,
    $core.String? body,
  }) {
    final result = VentureQuestion._();
    if (position != null) result.position = position;
    if (body != null) result.body = body;
    return result;
  }

  VentureQuestion._();

  factory VentureQuestion.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureQuestion()..mergeFromBuffer(data, registry);
  factory VentureQuestion.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureQuestion()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VentureQuestion',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VentureQuestion.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'position')
    ..aOS(2, _omitFieldNames ? '' : 'body')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureQuestion clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureQuestion copyWith(void Function(VentureQuestion) updates) =>
      super.copyWith((message) => updates(message as VentureQuestion))
          as VentureQuestion;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VentureQuestion() / VentureQuestion.new instead')
  static VentureQuestion create() => VentureQuestion._();
  static $pb.GeneratedMessage $_createMessage() => VentureQuestion._();
  @$core.override
  VentureQuestion createEmptyInstance() => VentureQuestion._();
  @$core.pragma('dart2js:noInline')
  static VentureQuestion getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VentureQuestion>(
          VentureQuestion.$_createMessage);
  static VentureQuestion? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get position => $_getIZ(0);
  @$pb.TagNumber(1)
  set position($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPosition() => $_has(0);
  @$pb.TagNumber(1)
  void clearPosition() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get body => $_getSZ(1);
  @$pb.TagNumber(2)
  set body($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBody() => $_has(1);
  @$pb.TagNumber(2)
  void clearBody() => $_clearField(2);
}

class GetVentureResponse extends $pb.GeneratedMessage {
  factory GetVentureResponse({
    Venture? venture,
    $core.bool? byLinkOnly,
    $core.Iterable<TeamMember>? team,
    $core.Iterable<VentureRole>? roles,
    $core.Iterable<VentureQuestion>? questions,
    $core.int? members,
    $core.int? followers,
    $core.int? deliverables,
    $core.int? updates,
    $core.bool? isMember,
    $core.bool? isOwner,
    $core.bool? following,
    $core.String? pendingApplicationId,
    $core.String? pendingInviteId,
    $core.String? viewerUniversityId,
  }) {
    final result = GetVentureResponse._();
    if (venture != null) result.venture = venture;
    if (byLinkOnly != null) result.byLinkOnly = byLinkOnly;
    if (team != null) result.team.addAll(team);
    if (roles != null) result.roles.addAll(roles);
    if (questions != null) result.questions.addAll(questions);
    if (members != null) result.members = members;
    if (followers != null) result.followers = followers;
    if (deliverables != null) result.deliverables = deliverables;
    if (updates != null) result.updates = updates;
    if (isMember != null) result.isMember = isMember;
    if (isOwner != null) result.isOwner = isOwner;
    if (following != null) result.following = following;
    if (pendingApplicationId != null)
      result.pendingApplicationId = pendingApplicationId;
    if (pendingInviteId != null) result.pendingInviteId = pendingInviteId;
    if (viewerUniversityId != null)
      result.viewerUniversityId = viewerUniversityId;
    return result;
  }

  GetVentureResponse._();

  factory GetVentureResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetVentureResponse()..mergeFromBuffer(data, registry);
  factory GetVentureResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetVentureResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetVentureResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: GetVentureResponse.$_createMessage)
    ..aOM<Venture>(1, _omitFieldNames ? '' : 'venture',
        subBuilder: Venture.$_createMessage)
    ..aOB(2, _omitFieldNames ? '' : 'byLinkOnly')
    ..pPM<TeamMember>(3, _omitFieldNames ? '' : 'team',
        subBuilder: TeamMember.$_createMessage)
    ..pPM<VentureRole>(4, _omitFieldNames ? '' : 'roles',
        subBuilder: VentureRole.$_createMessage)
    ..pPM<VentureQuestion>(5, _omitFieldNames ? '' : 'questions',
        subBuilder: VentureQuestion.$_createMessage)
    ..aI(6, _omitFieldNames ? '' : 'members')
    ..aI(7, _omitFieldNames ? '' : 'followers')
    ..aI(8, _omitFieldNames ? '' : 'deliverables')
    ..aI(9, _omitFieldNames ? '' : 'updates')
    ..aOB(10, _omitFieldNames ? '' : 'isMember')
    ..aOB(11, _omitFieldNames ? '' : 'isOwner')
    ..aOB(12, _omitFieldNames ? '' : 'following')
    ..aOS(13, _omitFieldNames ? '' : 'pendingApplicationId')
    ..aOS(14, _omitFieldNames ? '' : 'pendingInviteId')
    ..aOS(15, _omitFieldNames ? '' : 'viewerUniversityId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetVentureResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetVentureResponse copyWith(void Function(GetVentureResponse) updates) =>
      super.copyWith((message) => updates(message as GetVentureResponse))
          as GetVentureResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetVentureResponse() / GetVentureResponse.new instead')
  static GetVentureResponse create() => GetVentureResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetVentureResponse._();
  @$core.override
  GetVentureResponse createEmptyInstance() => GetVentureResponse._();
  @$core.pragma('dart2js:noInline')
  static GetVentureResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetVentureResponse>(
          GetVentureResponse.$_createMessage);
  static GetVentureResponse? _defaultInstance;

  /// Unset when the reader can't see the venture.
  @$pb.TagNumber(1)
  Venture get venture => $_getN(0);
  @$pb.TagNumber(1)
  set venture(Venture value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasVenture() => $_has(0);
  @$pb.TagNumber(1)
  void clearVenture() => $_clearField(1);
  @$pb.TagNumber(1)
  Venture ensureVenture() => $_ensure(0);

  /// Reached by its link only (an unlisted venture the reader isn't part of): no roles or questions.
  @$pb.TagNumber(2)
  $core.bool get byLinkOnly => $_getBF(1);
  @$pb.TagNumber(2)
  set byLinkOnly($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasByLinkOnly() => $_has(1);
  @$pb.TagNumber(2)
  void clearByLinkOnly() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<TeamMember> get team => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<VentureRole> get roles => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<VentureQuestion> get questions => $_getList(4);

  @$pb.TagNumber(6)
  $core.int get members => $_getIZ(5);
  @$pb.TagNumber(6)
  set members($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasMembers() => $_has(5);
  @$pb.TagNumber(6)
  void clearMembers() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get followers => $_getIZ(6);
  @$pb.TagNumber(7)
  set followers($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasFollowers() => $_has(6);
  @$pb.TagNumber(7)
  void clearFollowers() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get deliverables => $_getIZ(7);
  @$pb.TagNumber(8)
  set deliverables($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDeliverables() => $_has(7);
  @$pb.TagNumber(8)
  void clearDeliverables() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get updates => $_getIZ(8);
  @$pb.TagNumber(9)
  set updates($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasUpdates() => $_has(8);
  @$pb.TagNumber(9)
  void clearUpdates() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get isMember => $_getBF(9);
  @$pb.TagNumber(10)
  set isMember($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasIsMember() => $_has(9);
  @$pb.TagNumber(10)
  void clearIsMember() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.bool get isOwner => $_getBF(10);
  @$pb.TagNumber(11)
  set isOwner($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasIsOwner() => $_has(10);
  @$pb.TagNumber(11)
  void clearIsOwner() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.bool get following => $_getBF(11);
  @$pb.TagNumber(12)
  set following($core.bool value) => $_setBool(11, value);
  @$pb.TagNumber(12)
  $core.bool hasFollowing() => $_has(11);
  @$pb.TagNumber(12)
  void clearFollowing() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get pendingApplicationId => $_getSZ(12);
  @$pb.TagNumber(13)
  set pendingApplicationId($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasPendingApplicationId() => $_has(12);
  @$pb.TagNumber(13)
  void clearPendingApplicationId() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get pendingInviteId => $_getSZ(13);
  @$pb.TagNumber(14)
  set pendingInviteId($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasPendingInviteId() => $_has(13);
  @$pb.TagNumber(14)
  void clearPendingInviteId() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get viewerUniversityId => $_getSZ(14);
  @$pb.TagNumber(15)
  set viewerUniversityId($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasViewerUniversityId() => $_has(14);
  @$pb.TagNumber(15)
  void clearViewerUniversityId() => $_clearField(15);
}

class BrowseVenturesRequest extends $pb.GeneratedMessage {
  factory BrowseVenturesRequest({
    $core.String? type,
    $core.String? status,
    $core.bool? openRoles,
    $core.bool? myUniversity,
    $core.String? before,
    $core.int? limit,
  }) {
    final result = BrowseVenturesRequest._();
    if (type != null) result.type = type;
    if (status != null) result.status = status;
    if (openRoles != null) result.openRoles = openRoles;
    if (myUniversity != null) result.myUniversity = myUniversity;
    if (before != null) result.before = before;
    if (limit != null) result.limit = limit;
    return result;
  }

  BrowseVenturesRequest._();

  factory BrowseVenturesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BrowseVenturesRequest()..mergeFromBuffer(data, registry);
  factory BrowseVenturesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BrowseVenturesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BrowseVenturesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: BrowseVenturesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'type')
    ..aOS(2, _omitFieldNames ? '' : 'status')
    ..aOB(3, _omitFieldNames ? '' : 'openRoles')
    ..aOB(4, _omitFieldNames ? '' : 'myUniversity')
    ..aOS(5, _omitFieldNames ? '' : 'before')
    ..aI(6, _omitFieldNames ? '' : 'limit')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BrowseVenturesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BrowseVenturesRequest copyWith(
          void Function(BrowseVenturesRequest) updates) =>
      super.copyWith((message) => updates(message as BrowseVenturesRequest))
          as BrowseVenturesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use BrowseVenturesRequest() / BrowseVenturesRequest.new instead')
  static BrowseVenturesRequest create() => BrowseVenturesRequest._();
  static $pb.GeneratedMessage $_createMessage() => BrowseVenturesRequest._();
  @$core.override
  BrowseVenturesRequest createEmptyInstance() => BrowseVenturesRequest._();
  @$core.pragma('dart2js:noInline')
  static BrowseVenturesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BrowseVenturesRequest>(
          BrowseVenturesRequest.$_createMessage);
  static BrowseVenturesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get type => $_getSZ(0);
  @$pb.TagNumber(1)
  set type($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get status => $_getSZ(1);
  @$pb.TagNumber(2)
  set status($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatus() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get openRoles => $_getBF(2);
  @$pb.TagNumber(3)
  set openRoles($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOpenRoles() => $_has(2);
  @$pb.TagNumber(3)
  void clearOpenRoles() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get myUniversity => $_getBF(3);
  @$pb.TagNumber(4)
  set myUniversity($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMyUniversity() => $_has(3);
  @$pb.TagNumber(4)
  void clearMyUniversity() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get before => $_getSZ(4);
  @$pb.TagNumber(5)
  set before($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBefore() => $_has(4);
  @$pb.TagNumber(5)
  void clearBefore() => $_clearField(5);

  /// 0 means 20; at most 50.
  @$pb.TagNumber(6)
  $core.int get limit => $_getIZ(5);
  @$pb.TagNumber(6)
  set limit($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasLimit() => $_has(5);
  @$pb.TagNumber(6)
  void clearLimit() => $_clearField(6);
}

class SearchVenturesRequest extends $pb.GeneratedMessage {
  factory SearchVenturesRequest({
    $core.String? q,
    $core.String? type,
    $core.String? skillId,
    $core.String? universityId,
    $core.int? offset,
  }) {
    final result = SearchVenturesRequest._();
    if (q != null) result.q = q;
    if (type != null) result.type = type;
    if (skillId != null) result.skillId = skillId;
    if (universityId != null) result.universityId = universityId;
    if (offset != null) result.offset = offset;
    return result;
  }

  SearchVenturesRequest._();

  factory SearchVenturesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchVenturesRequest()..mergeFromBuffer(data, registry);
  factory SearchVenturesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchVenturesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SearchVenturesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SearchVenturesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'q')
    ..aOS(2, _omitFieldNames ? '' : 'type')
    ..aOS(3, _omitFieldNames ? '' : 'skillId')
    ..aOS(4, _omitFieldNames ? '' : 'universityId')
    ..aI(5, _omitFieldNames ? '' : 'offset')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchVenturesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchVenturesRequest copyWith(
          void Function(SearchVenturesRequest) updates) =>
      super.copyWith((message) => updates(message as SearchVenturesRequest))
          as SearchVenturesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SearchVenturesRequest() / SearchVenturesRequest.new instead')
  static SearchVenturesRequest create() => SearchVenturesRequest._();
  static $pb.GeneratedMessage $_createMessage() => SearchVenturesRequest._();
  @$core.override
  SearchVenturesRequest createEmptyInstance() => SearchVenturesRequest._();
  @$core.pragma('dart2js:noInline')
  static SearchVenturesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SearchVenturesRequest>(
          SearchVenturesRequest.$_createMessage);
  static SearchVenturesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get q => $_getSZ(0);
  @$pb.TagNumber(1)
  set q($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQ() => $_has(0);
  @$pb.TagNumber(1)
  void clearQ() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get type => $_getSZ(1);
  @$pb.TagNumber(2)
  set type($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasType() => $_has(1);
  @$pb.TagNumber(2)
  void clearType() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get skillId => $_getSZ(2);
  @$pb.TagNumber(3)
  set skillId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSkillId() => $_has(2);
  @$pb.TagNumber(3)
  void clearSkillId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get universityId => $_getSZ(3);
  @$pb.TagNumber(4)
  set universityId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUniversityId() => $_has(3);
  @$pb.TagNumber(4)
  void clearUniversityId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get offset => $_getIZ(4);
  @$pb.TagNumber(5)
  set offset($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasOffset() => $_has(4);
  @$pb.TagNumber(5)
  void clearOffset() => $_clearField(5);
}

class VentureSummary extends $pb.GeneratedMessage {
  factory VentureSummary({
    $core.String? id,
    $core.String? type,
    $core.String? title,
    $core.String? summary,
    $core.String? status,
    $core.String? visibility,
    $core.String? stage,
    $core.Iterable<$core.String>? skillIds,
    $core.String? universityId,
    $core.String? ownerId,
    $core.int? members,
    $core.int? teamSize,
    $core.int? openSlots,
    $core.String? createdAt,
  }) {
    final result = VentureSummary._();
    if (id != null) result.id = id;
    if (type != null) result.type = type;
    if (title != null) result.title = title;
    if (summary != null) result.summary = summary;
    if (status != null) result.status = status;
    if (visibility != null) result.visibility = visibility;
    if (stage != null) result.stage = stage;
    if (skillIds != null) result.skillIds.addAll(skillIds);
    if (universityId != null) result.universityId = universityId;
    if (ownerId != null) result.ownerId = ownerId;
    if (members != null) result.members = members;
    if (teamSize != null) result.teamSize = teamSize;
    if (openSlots != null) result.openSlots = openSlots;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  VentureSummary._();

  factory VentureSummary.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureSummary()..mergeFromBuffer(data, registry);
  factory VentureSummary.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureSummary()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VentureSummary',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VentureSummary.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'type')
    ..aOS(3, _omitFieldNames ? '' : 'title')
    ..aOS(4, _omitFieldNames ? '' : 'summary')
    ..aOS(5, _omitFieldNames ? '' : 'status')
    ..aOS(6, _omitFieldNames ? '' : 'visibility')
    ..aOS(7, _omitFieldNames ? '' : 'stage')
    ..pPS(8, _omitFieldNames ? '' : 'skillIds')
    ..aOS(9, _omitFieldNames ? '' : 'universityId')
    ..aOS(10, _omitFieldNames ? '' : 'ownerId')
    ..aI(11, _omitFieldNames ? '' : 'members')
    ..aI(12, _omitFieldNames ? '' : 'teamSize')
    ..aI(13, _omitFieldNames ? '' : 'openSlots')
    ..aOS(14, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureSummary clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureSummary copyWith(void Function(VentureSummary) updates) =>
      super.copyWith((message) => updates(message as VentureSummary))
          as VentureSummary;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VentureSummary() / VentureSummary.new instead')
  static VentureSummary create() => VentureSummary._();
  static $pb.GeneratedMessage $_createMessage() => VentureSummary._();
  @$core.override
  VentureSummary createEmptyInstance() => VentureSummary._();
  @$core.pragma('dart2js:noInline')
  static VentureSummary getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VentureSummary>(
          VentureSummary.$_createMessage);
  static VentureSummary? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get type => $_getSZ(1);
  @$pb.TagNumber(2)
  set type($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasType() => $_has(1);
  @$pb.TagNumber(2)
  void clearType() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get title => $_getSZ(2);
  @$pb.TagNumber(3)
  set title($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTitle() => $_has(2);
  @$pb.TagNumber(3)
  void clearTitle() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get summary => $_getSZ(3);
  @$pb.TagNumber(4)
  set summary($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSummary() => $_has(3);
  @$pb.TagNumber(4)
  void clearSummary() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get status => $_getSZ(4);
  @$pb.TagNumber(5)
  set status($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasStatus() => $_has(4);
  @$pb.TagNumber(5)
  void clearStatus() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get visibility => $_getSZ(5);
  @$pb.TagNumber(6)
  set visibility($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasVisibility() => $_has(5);
  @$pb.TagNumber(6)
  void clearVisibility() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get stage => $_getSZ(6);
  @$pb.TagNumber(7)
  set stage($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasStage() => $_has(6);
  @$pb.TagNumber(7)
  void clearStage() => $_clearField(7);

  @$pb.TagNumber(8)
  $pb.PbList<$core.String> get skillIds => $_getList(7);

  @$pb.TagNumber(9)
  $core.String get universityId => $_getSZ(8);
  @$pb.TagNumber(9)
  set universityId($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasUniversityId() => $_has(8);
  @$pb.TagNumber(9)
  void clearUniversityId() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get ownerId => $_getSZ(9);
  @$pb.TagNumber(10)
  set ownerId($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasOwnerId() => $_has(9);
  @$pb.TagNumber(10)
  void clearOwnerId() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get members => $_getIZ(10);
  @$pb.TagNumber(11)
  set members($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasMembers() => $_has(10);
  @$pb.TagNumber(11)
  void clearMembers() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get teamSize => $_getIZ(11);
  @$pb.TagNumber(12)
  set teamSize($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasTeamSize() => $_has(11);
  @$pb.TagNumber(12)
  void clearTeamSize() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.int get openSlots => $_getIZ(12);
  @$pb.TagNumber(13)
  set openSlots($core.int value) => $_setSignedInt32(12, value);
  @$pb.TagNumber(13)
  $core.bool hasOpenSlots() => $_has(12);
  @$pb.TagNumber(13)
  void clearOpenSlots() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get createdAt => $_getSZ(13);
  @$pb.TagNumber(14)
  set createdAt($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasCreatedAt() => $_has(13);
  @$pb.TagNumber(14)
  void clearCreatedAt() => $_clearField(14);
}

class BrowseVenturesResponse extends $pb.GeneratedMessage {
  factory BrowseVenturesResponse({
    $core.Iterable<VentureSummary>? ventures,
  }) {
    final result = BrowseVenturesResponse._();
    if (ventures != null) result.ventures.addAll(ventures);
    return result;
  }

  BrowseVenturesResponse._();

  factory BrowseVenturesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BrowseVenturesResponse()..mergeFromBuffer(data, registry);
  factory BrowseVenturesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BrowseVenturesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BrowseVenturesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: BrowseVenturesResponse.$_createMessage)
    ..pPM<VentureSummary>(1, _omitFieldNames ? '' : 'ventures',
        subBuilder: VentureSummary.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BrowseVenturesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BrowseVenturesResponse copyWith(
          void Function(BrowseVenturesResponse) updates) =>
      super.copyWith((message) => updates(message as BrowseVenturesResponse))
          as BrowseVenturesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use BrowseVenturesResponse() / BrowseVenturesResponse.new instead')
  static BrowseVenturesResponse create() => BrowseVenturesResponse._();
  static $pb.GeneratedMessage $_createMessage() => BrowseVenturesResponse._();
  @$core.override
  BrowseVenturesResponse createEmptyInstance() => BrowseVenturesResponse._();
  @$core.pragma('dart2js:noInline')
  static BrowseVenturesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BrowseVenturesResponse>(
          BrowseVenturesResponse.$_createMessage);
  static BrowseVenturesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<VentureSummary> get ventures => $_getList(0);
}

class ProfileVenturesRequest extends $pb.GeneratedMessage {
  factory ProfileVenturesRequest({
    $core.String? userId,
  }) {
    final result = ProfileVenturesRequest._();
    if (userId != null) result.userId = userId;
    return result;
  }

  ProfileVenturesRequest._();

  factory ProfileVenturesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileVenturesRequest()..mergeFromBuffer(data, registry);
  factory ProfileVenturesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileVenturesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProfileVenturesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ProfileVenturesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileVenturesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileVenturesRequest copyWith(
          void Function(ProfileVenturesRequest) updates) =>
      super.copyWith((message) => updates(message as ProfileVenturesRequest))
          as ProfileVenturesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ProfileVenturesRequest() / ProfileVenturesRequest.new instead')
  static ProfileVenturesRequest create() => ProfileVenturesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ProfileVenturesRequest._();
  @$core.override
  ProfileVenturesRequest createEmptyInstance() => ProfileVenturesRequest._();
  @$core.pragma('dart2js:noInline')
  static ProfileVenturesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProfileVenturesRequest>(
          ProfileVenturesRequest.$_createMessage);
  static ProfileVenturesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class ProfileVenturesResponse_Entry extends $pb.GeneratedMessage {
  factory ProfileVenturesResponse_Entry({
    $core.String? id,
    $core.String? type,
    $core.String? title,
    $core.String? status,
    $core.String? teamRole,
    $core.bool? isOwner,
    $core.String? joinedAt,
  }) {
    final result = ProfileVenturesResponse_Entry._();
    if (id != null) result.id = id;
    if (type != null) result.type = type;
    if (title != null) result.title = title;
    if (status != null) result.status = status;
    if (teamRole != null) result.teamRole = teamRole;
    if (isOwner != null) result.isOwner = isOwner;
    if (joinedAt != null) result.joinedAt = joinedAt;
    return result;
  }

  ProfileVenturesResponse_Entry._();

  factory ProfileVenturesResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileVenturesResponse_Entry()..mergeFromBuffer(data, registry);
  factory ProfileVenturesResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileVenturesResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProfileVenturesResponse.Entry',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ProfileVenturesResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'type')
    ..aOS(3, _omitFieldNames ? '' : 'title')
    ..aOS(4, _omitFieldNames ? '' : 'status')
    ..aOS(5, _omitFieldNames ? '' : 'teamRole')
    ..aOB(6, _omitFieldNames ? '' : 'isOwner')
    ..aOS(7, _omitFieldNames ? '' : 'joinedAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileVenturesResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileVenturesResponse_Entry copyWith(
          void Function(ProfileVenturesResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as ProfileVenturesResponse_Entry))
          as ProfileVenturesResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ProfileVenturesResponse_Entry() / ProfileVenturesResponse_Entry.new instead')
  static ProfileVenturesResponse_Entry create() =>
      ProfileVenturesResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      ProfileVenturesResponse_Entry._();
  @$core.override
  ProfileVenturesResponse_Entry createEmptyInstance() =>
      ProfileVenturesResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static ProfileVenturesResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProfileVenturesResponse_Entry>(
          ProfileVenturesResponse_Entry.$_createMessage);
  static ProfileVenturesResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get type => $_getSZ(1);
  @$pb.TagNumber(2)
  set type($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasType() => $_has(1);
  @$pb.TagNumber(2)
  void clearType() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get title => $_getSZ(2);
  @$pb.TagNumber(3)
  set title($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTitle() => $_has(2);
  @$pb.TagNumber(3)
  void clearTitle() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get status => $_getSZ(3);
  @$pb.TagNumber(4)
  set status($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasStatus() => $_has(3);
  @$pb.TagNumber(4)
  void clearStatus() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get teamRole => $_getSZ(4);
  @$pb.TagNumber(5)
  set teamRole($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTeamRole() => $_has(4);
  @$pb.TagNumber(5)
  void clearTeamRole() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get isOwner => $_getBF(5);
  @$pb.TagNumber(6)
  set isOwner($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasIsOwner() => $_has(5);
  @$pb.TagNumber(6)
  void clearIsOwner() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get joinedAt => $_getSZ(6);
  @$pb.TagNumber(7)
  set joinedAt($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasJoinedAt() => $_has(6);
  @$pb.TagNumber(7)
  void clearJoinedAt() => $_clearField(7);
}

class ProfileVenturesResponse extends $pb.GeneratedMessage {
  factory ProfileVenturesResponse({
    $core.Iterable<ProfileVenturesResponse_Entry>? ventures,
  }) {
    final result = ProfileVenturesResponse._();
    if (ventures != null) result.ventures.addAll(ventures);
    return result;
  }

  ProfileVenturesResponse._();

  factory ProfileVenturesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileVenturesResponse()..mergeFromBuffer(data, registry);
  factory ProfileVenturesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileVenturesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProfileVenturesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ProfileVenturesResponse.$_createMessage)
    ..pPM<ProfileVenturesResponse_Entry>(1, _omitFieldNames ? '' : 'ventures',
        subBuilder: ProfileVenturesResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileVenturesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileVenturesResponse copyWith(
          void Function(ProfileVenturesResponse) updates) =>
      super.copyWith((message) => updates(message as ProfileVenturesResponse))
          as ProfileVenturesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ProfileVenturesResponse() / ProfileVenturesResponse.new instead')
  static ProfileVenturesResponse create() => ProfileVenturesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ProfileVenturesResponse._();
  @$core.override
  ProfileVenturesResponse createEmptyInstance() => ProfileVenturesResponse._();
  @$core.pragma('dart2js:noInline')
  static ProfileVenturesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProfileVenturesResponse>(
          ProfileVenturesResponse.$_createMessage);
  static ProfileVenturesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ProfileVenturesResponse_Entry> get ventures => $_getList(0);
}

class Media extends $pb.GeneratedMessage {
  factory Media({
    $core.String? path,
    $core.int? width,
    $core.int? height,
  }) {
    final result = Media._();
    if (path != null) result.path = path;
    if (width != null) result.width = width;
    if (height != null) result.height = height;
    return result;
  }

  Media._();

  factory Media.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Media()..mergeFromBuffer(data, registry);
  factory Media.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Media()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Media',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: Media.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aI(2, _omitFieldNames ? '' : 'width')
    ..aI(3, _omitFieldNames ? '' : 'height')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Media clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Media copyWith(void Function(Media) updates) =>
      super.copyWith((message) => updates(message as Media)) as Media;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Media() / Media.new instead')
  static Media create() => Media._();
  static $pb.GeneratedMessage $_createMessage() => Media._();
  @$core.override
  Media createEmptyInstance() => Media._();
  @$core.pragma('dart2js:noInline')
  static Media getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Media>(Media.$_createMessage);
  static Media? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get width => $_getIZ(1);
  @$pb.TagNumber(2)
  set width($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasWidth() => $_has(1);
  @$pb.TagNumber(2)
  void clearWidth() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get height => $_getIZ(2);
  @$pb.TagNumber(3)
  set height($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHeight() => $_has(2);
  @$pb.TagNumber(3)
  void clearHeight() => $_clearField(3);
}

class VentureUpdatesRequest extends $pb.GeneratedMessage {
  factory VentureUpdatesRequest({
    $core.String? ventureId,
  }) {
    final result = VentureUpdatesRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    return result;
  }

  VentureUpdatesRequest._();

  factory VentureUpdatesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureUpdatesRequest()..mergeFromBuffer(data, registry);
  factory VentureUpdatesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureUpdatesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VentureUpdatesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VentureUpdatesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureUpdatesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureUpdatesRequest copyWith(
          void Function(VentureUpdatesRequest) updates) =>
      super.copyWith((message) => updates(message as VentureUpdatesRequest))
          as VentureUpdatesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VentureUpdatesRequest() / VentureUpdatesRequest.new instead')
  static VentureUpdatesRequest create() => VentureUpdatesRequest._();
  static $pb.GeneratedMessage $_createMessage() => VentureUpdatesRequest._();
  @$core.override
  VentureUpdatesRequest createEmptyInstance() => VentureUpdatesRequest._();
  @$core.pragma('dart2js:noInline')
  static VentureUpdatesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VentureUpdatesRequest>(
          VentureUpdatesRequest.$_createMessage);
  static VentureUpdatesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);
}

class FollowedVentureUpdatesRequest extends $pb.GeneratedMessage {
  factory FollowedVentureUpdatesRequest() => FollowedVentureUpdatesRequest._();

  FollowedVentureUpdatesRequest._();

  factory FollowedVentureUpdatesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FollowedVentureUpdatesRequest()..mergeFromBuffer(data, registry);
  factory FollowedVentureUpdatesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FollowedVentureUpdatesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FollowedVentureUpdatesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: FollowedVentureUpdatesRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FollowedVentureUpdatesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FollowedVentureUpdatesRequest copyWith(
          void Function(FollowedVentureUpdatesRequest) updates) =>
      super.copyWith(
              (message) => updates(message as FollowedVentureUpdatesRequest))
          as FollowedVentureUpdatesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FollowedVentureUpdatesRequest() / FollowedVentureUpdatesRequest.new instead')
  static FollowedVentureUpdatesRequest create() =>
      FollowedVentureUpdatesRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      FollowedVentureUpdatesRequest._();
  @$core.override
  FollowedVentureUpdatesRequest createEmptyInstance() =>
      FollowedVentureUpdatesRequest._();
  @$core.pragma('dart2js:noInline')
  static FollowedVentureUpdatesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FollowedVentureUpdatesRequest>(
          FollowedVentureUpdatesRequest.$_createMessage);
  static FollowedVentureUpdatesRequest? _defaultInstance;
}

class VentureUpdate extends $pb.GeneratedMessage {
  factory VentureUpdate({
    $core.String? id,
    $core.String? ventureId,
    $core.String? ventureTitle,
    $core.String? authorId,
    $core.String? body,
    $core.Iterable<Media>? media,
    $core.String? createdAt,
    $core.bool? canDelete,
  }) {
    final result = VentureUpdate._();
    if (id != null) result.id = id;
    if (ventureId != null) result.ventureId = ventureId;
    if (ventureTitle != null) result.ventureTitle = ventureTitle;
    if (authorId != null) result.authorId = authorId;
    if (body != null) result.body = body;
    if (media != null) result.media.addAll(media);
    if (createdAt != null) result.createdAt = createdAt;
    if (canDelete != null) result.canDelete = canDelete;
    return result;
  }

  VentureUpdate._();

  factory VentureUpdate.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureUpdate()..mergeFromBuffer(data, registry);
  factory VentureUpdate.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureUpdate()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VentureUpdate',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VentureUpdate.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'ventureId')
    ..aOS(3, _omitFieldNames ? '' : 'ventureTitle')
    ..aOS(4, _omitFieldNames ? '' : 'authorId')
    ..aOS(5, _omitFieldNames ? '' : 'body')
    ..pPM<Media>(6, _omitFieldNames ? '' : 'media',
        subBuilder: Media.$_createMessage)
    ..aOS(7, _omitFieldNames ? '' : 'createdAt')
    ..aOB(8, _omitFieldNames ? '' : 'canDelete')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureUpdate clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureUpdate copyWith(void Function(VentureUpdate) updates) =>
      super.copyWith((message) => updates(message as VentureUpdate))
          as VentureUpdate;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VentureUpdate() / VentureUpdate.new instead')
  static VentureUpdate create() => VentureUpdate._();
  static $pb.GeneratedMessage $_createMessage() => VentureUpdate._();
  @$core.override
  VentureUpdate createEmptyInstance() => VentureUpdate._();
  @$core.pragma('dart2js:noInline')
  static VentureUpdate getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VentureUpdate>(
          VentureUpdate.$_createMessage);
  static VentureUpdate? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get ventureId => $_getSZ(1);
  @$pb.TagNumber(2)
  set ventureId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasVentureId() => $_has(1);
  @$pb.TagNumber(2)
  void clearVentureId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get ventureTitle => $_getSZ(2);
  @$pb.TagNumber(3)
  set ventureTitle($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasVentureTitle() => $_has(2);
  @$pb.TagNumber(3)
  void clearVentureTitle() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get authorId => $_getSZ(3);
  @$pb.TagNumber(4)
  set authorId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAuthorId() => $_has(3);
  @$pb.TagNumber(4)
  void clearAuthorId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get body => $_getSZ(4);
  @$pb.TagNumber(5)
  set body($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBody() => $_has(4);
  @$pb.TagNumber(5)
  void clearBody() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<Media> get media => $_getList(5);

  @$pb.TagNumber(7)
  $core.String get createdAt => $_getSZ(6);
  @$pb.TagNumber(7)
  set createdAt($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCreatedAt() => $_has(6);
  @$pb.TagNumber(7)
  void clearCreatedAt() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.bool get canDelete => $_getBF(7);
  @$pb.TagNumber(8)
  set canDelete($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCanDelete() => $_has(7);
  @$pb.TagNumber(8)
  void clearCanDelete() => $_clearField(8);
}

class VentureUpdatesResponse extends $pb.GeneratedMessage {
  factory VentureUpdatesResponse({
    $core.Iterable<VentureUpdate>? updates,
  }) {
    final result = VentureUpdatesResponse._();
    if (updates != null) result.updates.addAll(updates);
    return result;
  }

  VentureUpdatesResponse._();

  factory VentureUpdatesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureUpdatesResponse()..mergeFromBuffer(data, registry);
  factory VentureUpdatesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureUpdatesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VentureUpdatesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VentureUpdatesResponse.$_createMessage)
    ..pPM<VentureUpdate>(1, _omitFieldNames ? '' : 'updates',
        subBuilder: VentureUpdate.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureUpdatesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureUpdatesResponse copyWith(
          void Function(VentureUpdatesResponse) updates) =>
      super.copyWith((message) => updates(message as VentureUpdatesResponse))
          as VentureUpdatesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VentureUpdatesResponse() / VentureUpdatesResponse.new instead')
  static VentureUpdatesResponse create() => VentureUpdatesResponse._();
  static $pb.GeneratedMessage $_createMessage() => VentureUpdatesResponse._();
  @$core.override
  VentureUpdatesResponse createEmptyInstance() => VentureUpdatesResponse._();
  @$core.pragma('dart2js:noInline')
  static VentureUpdatesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VentureUpdatesResponse>(
          VentureUpdatesResponse.$_createMessage);
  static VentureUpdatesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<VentureUpdate> get updates => $_getList(0);
}

class DeliverablesRequest extends $pb.GeneratedMessage {
  factory DeliverablesRequest({
    $core.String? ventureId,
  }) {
    final result = DeliverablesRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    return result;
  }

  DeliverablesRequest._();

  factory DeliverablesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeliverablesRequest()..mergeFromBuffer(data, registry);
  factory DeliverablesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeliverablesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeliverablesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: DeliverablesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeliverablesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeliverablesRequest copyWith(void Function(DeliverablesRequest) updates) =>
      super.copyWith((message) => updates(message as DeliverablesRequest))
          as DeliverablesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use DeliverablesRequest() / DeliverablesRequest.new instead')
  static DeliverablesRequest create() => DeliverablesRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeliverablesRequest._();
  @$core.override
  DeliverablesRequest createEmptyInstance() => DeliverablesRequest._();
  @$core.pragma('dart2js:noInline')
  static DeliverablesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeliverablesRequest>(
          DeliverablesRequest.$_createMessage);
  static DeliverablesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);
}

class DeliverablesResponse_Entry extends $pb.GeneratedMessage {
  factory DeliverablesResponse_Entry({
    $core.String? id,
    $core.String? label,
    $core.String? url,
    $core.String? addedBy,
    $core.String? createdAt,
  }) {
    final result = DeliverablesResponse_Entry._();
    if (id != null) result.id = id;
    if (label != null) result.label = label;
    if (url != null) result.url = url;
    if (addedBy != null) result.addedBy = addedBy;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  DeliverablesResponse_Entry._();

  factory DeliverablesResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeliverablesResponse_Entry()..mergeFromBuffer(data, registry);
  factory DeliverablesResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeliverablesResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeliverablesResponse.Entry',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: DeliverablesResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'label')
    ..aOS(3, _omitFieldNames ? '' : 'url')
    ..aOS(4, _omitFieldNames ? '' : 'addedBy')
    ..aOS(5, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeliverablesResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeliverablesResponse_Entry copyWith(
          void Function(DeliverablesResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as DeliverablesResponse_Entry))
          as DeliverablesResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeliverablesResponse_Entry() / DeliverablesResponse_Entry.new instead')
  static DeliverablesResponse_Entry create() => DeliverablesResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeliverablesResponse_Entry._();
  @$core.override
  DeliverablesResponse_Entry createEmptyInstance() =>
      DeliverablesResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static DeliverablesResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeliverablesResponse_Entry>(
          DeliverablesResponse_Entry.$_createMessage);
  static DeliverablesResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get label => $_getSZ(1);
  @$pb.TagNumber(2)
  set label($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLabel() => $_has(1);
  @$pb.TagNumber(2)
  void clearLabel() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get url => $_getSZ(2);
  @$pb.TagNumber(3)
  set url($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearUrl() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get addedBy => $_getSZ(3);
  @$pb.TagNumber(4)
  set addedBy($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAddedBy() => $_has(3);
  @$pb.TagNumber(4)
  void clearAddedBy() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get createdAt => $_getSZ(4);
  @$pb.TagNumber(5)
  set createdAt($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCreatedAt() => $_has(4);
  @$pb.TagNumber(5)
  void clearCreatedAt() => $_clearField(5);
}

class DeliverablesResponse extends $pb.GeneratedMessage {
  factory DeliverablesResponse({
    $core.Iterable<DeliverablesResponse_Entry>? deliverables,
  }) {
    final result = DeliverablesResponse._();
    if (deliverables != null) result.deliverables.addAll(deliverables);
    return result;
  }

  DeliverablesResponse._();

  factory DeliverablesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeliverablesResponse()..mergeFromBuffer(data, registry);
  factory DeliverablesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeliverablesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeliverablesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: DeliverablesResponse.$_createMessage)
    ..pPM<DeliverablesResponse_Entry>(1, _omitFieldNames ? '' : 'deliverables',
        subBuilder: DeliverablesResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeliverablesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeliverablesResponse copyWith(void Function(DeliverablesResponse) updates) =>
      super.copyWith((message) => updates(message as DeliverablesResponse))
          as DeliverablesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeliverablesResponse() / DeliverablesResponse.new instead')
  static DeliverablesResponse create() => DeliverablesResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeliverablesResponse._();
  @$core.override
  DeliverablesResponse createEmptyInstance() => DeliverablesResponse._();
  @$core.pragma('dart2js:noInline')
  static DeliverablesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeliverablesResponse>(
          DeliverablesResponse.$_createMessage);
  static DeliverablesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<DeliverablesResponse_Entry> get deliverables => $_getList(0);
}

class OwnerInvitesRequest extends $pb.GeneratedMessage {
  factory OwnerInvitesRequest({
    $core.String? ventureId,
  }) {
    final result = OwnerInvitesRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    return result;
  }

  OwnerInvitesRequest._();

  factory OwnerInvitesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OwnerInvitesRequest()..mergeFromBuffer(data, registry);
  factory OwnerInvitesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OwnerInvitesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OwnerInvitesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OwnerInvitesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OwnerInvitesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OwnerInvitesRequest copyWith(void Function(OwnerInvitesRequest) updates) =>
      super.copyWith((message) => updates(message as OwnerInvitesRequest))
          as OwnerInvitesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use OwnerInvitesRequest() / OwnerInvitesRequest.new instead')
  static OwnerInvitesRequest create() => OwnerInvitesRequest._();
  static $pb.GeneratedMessage $_createMessage() => OwnerInvitesRequest._();
  @$core.override
  OwnerInvitesRequest createEmptyInstance() => OwnerInvitesRequest._();
  @$core.pragma('dart2js:noInline')
  static OwnerInvitesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OwnerInvitesRequest>(
          OwnerInvitesRequest.$_createMessage);
  static OwnerInvitesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);
}

class OwnerInvitesResponse_Entry extends $pb.GeneratedMessage {
  factory OwnerInvitesResponse_Entry({
    $core.String? id,
    $core.String? inviteeId,
    $core.String? createdAt,
  }) {
    final result = OwnerInvitesResponse_Entry._();
    if (id != null) result.id = id;
    if (inviteeId != null) result.inviteeId = inviteeId;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  OwnerInvitesResponse_Entry._();

  factory OwnerInvitesResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OwnerInvitesResponse_Entry()..mergeFromBuffer(data, registry);
  factory OwnerInvitesResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OwnerInvitesResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OwnerInvitesResponse.Entry',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OwnerInvitesResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'inviteeId')
    ..aOS(3, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OwnerInvitesResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OwnerInvitesResponse_Entry copyWith(
          void Function(OwnerInvitesResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as OwnerInvitesResponse_Entry))
          as OwnerInvitesResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OwnerInvitesResponse_Entry() / OwnerInvitesResponse_Entry.new instead')
  static OwnerInvitesResponse_Entry create() => OwnerInvitesResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      OwnerInvitesResponse_Entry._();
  @$core.override
  OwnerInvitesResponse_Entry createEmptyInstance() =>
      OwnerInvitesResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static OwnerInvitesResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OwnerInvitesResponse_Entry>(
          OwnerInvitesResponse_Entry.$_createMessage);
  static OwnerInvitesResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get inviteeId => $_getSZ(1);
  @$pb.TagNumber(2)
  set inviteeId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasInviteeId() => $_has(1);
  @$pb.TagNumber(2)
  void clearInviteeId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get createdAt => $_getSZ(2);
  @$pb.TagNumber(3)
  set createdAt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCreatedAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearCreatedAt() => $_clearField(3);
}

class OwnerInvitesResponse extends $pb.GeneratedMessage {
  factory OwnerInvitesResponse({
    $core.Iterable<OwnerInvitesResponse_Entry>? invites,
  }) {
    final result = OwnerInvitesResponse._();
    if (invites != null) result.invites.addAll(invites);
    return result;
  }

  OwnerInvitesResponse._();

  factory OwnerInvitesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OwnerInvitesResponse()..mergeFromBuffer(data, registry);
  factory OwnerInvitesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OwnerInvitesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OwnerInvitesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OwnerInvitesResponse.$_createMessage)
    ..pPM<OwnerInvitesResponse_Entry>(1, _omitFieldNames ? '' : 'invites',
        subBuilder: OwnerInvitesResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OwnerInvitesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OwnerInvitesResponse copyWith(void Function(OwnerInvitesResponse) updates) =>
      super.copyWith((message) => updates(message as OwnerInvitesResponse))
          as OwnerInvitesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OwnerInvitesResponse() / OwnerInvitesResponse.new instead')
  static OwnerInvitesResponse create() => OwnerInvitesResponse._();
  static $pb.GeneratedMessage $_createMessage() => OwnerInvitesResponse._();
  @$core.override
  OwnerInvitesResponse createEmptyInstance() => OwnerInvitesResponse._();
  @$core.pragma('dart2js:noInline')
  static OwnerInvitesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OwnerInvitesResponse>(
          OwnerInvitesResponse.$_createMessage);
  static OwnerInvitesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<OwnerInvitesResponse_Entry> get invites => $_getList(0);
}

class MyRequestsRequest extends $pb.GeneratedMessage {
  factory MyRequestsRequest() => MyRequestsRequest._();

  MyRequestsRequest._();

  factory MyRequestsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRequestsRequest()..mergeFromBuffer(data, registry);
  factory MyRequestsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRequestsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyRequestsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: MyRequestsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRequestsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRequestsRequest copyWith(void Function(MyRequestsRequest) updates) =>
      super.copyWith((message) => updates(message as MyRequestsRequest))
          as MyRequestsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyRequestsRequest() / MyRequestsRequest.new instead')
  static MyRequestsRequest create() => MyRequestsRequest._();
  static $pb.GeneratedMessage $_createMessage() => MyRequestsRequest._();
  @$core.override
  MyRequestsRequest createEmptyInstance() => MyRequestsRequest._();
  @$core.pragma('dart2js:noInline')
  static MyRequestsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyRequestsRequest>(
          MyRequestsRequest.$_createMessage);
  static MyRequestsRequest? _defaultInstance;
}

class MyRequestsResponse_Message extends $pb.GeneratedMessage {
  factory MyRequestsResponse_Message({
    $fixnum.Int64? id,
    $core.String? senderId,
    $core.String? body,
    $core.String? createdAt,
  }) {
    final result = MyRequestsResponse_Message._();
    if (id != null) result.id = id;
    if (senderId != null) result.senderId = senderId;
    if (body != null) result.body = body;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  MyRequestsResponse_Message._();

  factory MyRequestsResponse_Message.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRequestsResponse_Message()..mergeFromBuffer(data, registry);
  factory MyRequestsResponse_Message.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRequestsResponse_Message()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyRequestsResponse.Message',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: MyRequestsResponse_Message.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'senderId')
    ..aOS(3, _omitFieldNames ? '' : 'body')
    ..aOS(4, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRequestsResponse_Message clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRequestsResponse_Message copyWith(
          void Function(MyRequestsResponse_Message) updates) =>
      super.copyWith(
              (message) => updates(message as MyRequestsResponse_Message))
          as MyRequestsResponse_Message;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyRequestsResponse_Message() / MyRequestsResponse_Message.new instead')
  static MyRequestsResponse_Message create() => MyRequestsResponse_Message._();
  static $pb.GeneratedMessage $_createMessage() =>
      MyRequestsResponse_Message._();
  @$core.override
  MyRequestsResponse_Message createEmptyInstance() =>
      MyRequestsResponse_Message._();
  @$core.pragma('dart2js:noInline')
  static MyRequestsResponse_Message getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyRequestsResponse_Message>(
          MyRequestsResponse_Message.$_createMessage);
  static MyRequestsResponse_Message? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get senderId => $_getSZ(1);
  @$pb.TagNumber(2)
  set senderId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSenderId() => $_has(1);
  @$pb.TagNumber(2)
  void clearSenderId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get body => $_getSZ(2);
  @$pb.TagNumber(3)
  set body($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBody() => $_has(2);
  @$pb.TagNumber(3)
  void clearBody() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get createdAt => $_getSZ(3);
  @$pb.TagNumber(4)
  set createdAt($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCreatedAt() => $_has(3);
  @$pb.TagNumber(4)
  void clearCreatedAt() => $_clearField(4);
}

class MyRequestsResponse_Application extends $pb.GeneratedMessage {
  factory MyRequestsResponse_Application({
    $core.String? id,
    $core.String? ventureId,
    $core.String? ventureTitle,
    $core.String? ventureType,
    $core.String? roleId,
    $core.String? roleTitle,
    $core.String? candidateId,
    $core.String? ownerId,
    $core.String? status,
    $core.String? message,
    $core.String? answersJson,
    $core.String? createdAt,
    $core.String? decidedAt,
    $core.Iterable<MyRequestsResponse_Message>? messages,
    $core.bool? sent,
  }) {
    final result = MyRequestsResponse_Application._();
    if (id != null) result.id = id;
    if (ventureId != null) result.ventureId = ventureId;
    if (ventureTitle != null) result.ventureTitle = ventureTitle;
    if (ventureType != null) result.ventureType = ventureType;
    if (roleId != null) result.roleId = roleId;
    if (roleTitle != null) result.roleTitle = roleTitle;
    if (candidateId != null) result.candidateId = candidateId;
    if (ownerId != null) result.ownerId = ownerId;
    if (status != null) result.status = status;
    if (message != null) result.message = message;
    if (answersJson != null) result.answersJson = answersJson;
    if (createdAt != null) result.createdAt = createdAt;
    if (decidedAt != null) result.decidedAt = decidedAt;
    if (messages != null) result.messages.addAll(messages);
    if (sent != null) result.sent = sent;
    return result;
  }

  MyRequestsResponse_Application._();

  factory MyRequestsResponse_Application.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRequestsResponse_Application()..mergeFromBuffer(data, registry);
  factory MyRequestsResponse_Application.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRequestsResponse_Application()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyRequestsResponse.Application',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: MyRequestsResponse_Application.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'ventureId')
    ..aOS(3, _omitFieldNames ? '' : 'ventureTitle')
    ..aOS(4, _omitFieldNames ? '' : 'ventureType')
    ..aOS(5, _omitFieldNames ? '' : 'roleId')
    ..aOS(6, _omitFieldNames ? '' : 'roleTitle')
    ..aOS(7, _omitFieldNames ? '' : 'candidateId')
    ..aOS(8, _omitFieldNames ? '' : 'ownerId')
    ..aOS(9, _omitFieldNames ? '' : 'status')
    ..aOS(10, _omitFieldNames ? '' : 'message')
    ..aOS(11, _omitFieldNames ? '' : 'answersJson')
    ..aOS(12, _omitFieldNames ? '' : 'createdAt')
    ..aOS(13, _omitFieldNames ? '' : 'decidedAt')
    ..pPM<MyRequestsResponse_Message>(14, _omitFieldNames ? '' : 'messages',
        subBuilder: MyRequestsResponse_Message.$_createMessage)
    ..aOB(15, _omitFieldNames ? '' : 'sent')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRequestsResponse_Application clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRequestsResponse_Application copyWith(
          void Function(MyRequestsResponse_Application) updates) =>
      super.copyWith(
              (message) => updates(message as MyRequestsResponse_Application))
          as MyRequestsResponse_Application;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyRequestsResponse_Application() / MyRequestsResponse_Application.new instead')
  static MyRequestsResponse_Application create() =>
      MyRequestsResponse_Application._();
  static $pb.GeneratedMessage $_createMessage() =>
      MyRequestsResponse_Application._();
  @$core.override
  MyRequestsResponse_Application createEmptyInstance() =>
      MyRequestsResponse_Application._();
  @$core.pragma('dart2js:noInline')
  static MyRequestsResponse_Application getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyRequestsResponse_Application>(
          MyRequestsResponse_Application.$_createMessage);
  static MyRequestsResponse_Application? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get ventureId => $_getSZ(1);
  @$pb.TagNumber(2)
  set ventureId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasVentureId() => $_has(1);
  @$pb.TagNumber(2)
  void clearVentureId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get ventureTitle => $_getSZ(2);
  @$pb.TagNumber(3)
  set ventureTitle($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasVentureTitle() => $_has(2);
  @$pb.TagNumber(3)
  void clearVentureTitle() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get ventureType => $_getSZ(3);
  @$pb.TagNumber(4)
  set ventureType($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVentureType() => $_has(3);
  @$pb.TagNumber(4)
  void clearVentureType() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get roleId => $_getSZ(4);
  @$pb.TagNumber(5)
  set roleId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasRoleId() => $_has(4);
  @$pb.TagNumber(5)
  void clearRoleId() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get roleTitle => $_getSZ(5);
  @$pb.TagNumber(6)
  set roleTitle($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasRoleTitle() => $_has(5);
  @$pb.TagNumber(6)
  void clearRoleTitle() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get candidateId => $_getSZ(6);
  @$pb.TagNumber(7)
  set candidateId($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCandidateId() => $_has(6);
  @$pb.TagNumber(7)
  void clearCandidateId() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get ownerId => $_getSZ(7);
  @$pb.TagNumber(8)
  set ownerId($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasOwnerId() => $_has(7);
  @$pb.TagNumber(8)
  void clearOwnerId() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get status => $_getSZ(8);
  @$pb.TagNumber(9)
  set status($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasStatus() => $_has(8);
  @$pb.TagNumber(9)
  void clearStatus() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get message => $_getSZ(9);
  @$pb.TagNumber(10)
  set message($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasMessage() => $_has(9);
  @$pb.TagNumber(10)
  void clearMessage() => $_clearField(10);

  /// The answers as JSON: [{position, question, answer}].
  @$pb.TagNumber(11)
  $core.String get answersJson => $_getSZ(10);
  @$pb.TagNumber(11)
  set answersJson($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasAnswersJson() => $_has(10);
  @$pb.TagNumber(11)
  void clearAnswersJson() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get createdAt => $_getSZ(11);
  @$pb.TagNumber(12)
  set createdAt($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasCreatedAt() => $_has(11);
  @$pb.TagNumber(12)
  void clearCreatedAt() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get decidedAt => $_getSZ(12);
  @$pb.TagNumber(13)
  set decidedAt($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasDecidedAt() => $_has(12);
  @$pb.TagNumber(13)
  void clearDecidedAt() => $_clearField(13);

  @$pb.TagNumber(14)
  $pb.PbList<MyRequestsResponse_Message> get messages => $_getList(13);

  /// Whether the reader is the candidate (sent) or the owner (received).
  @$pb.TagNumber(15)
  $core.bool get sent => $_getBF(14);
  @$pb.TagNumber(15)
  set sent($core.bool value) => $_setBool(14, value);
  @$pb.TagNumber(15)
  $core.bool hasSent() => $_has(14);
  @$pb.TagNumber(15)
  void clearSent() => $_clearField(15);
}

class MyRequestsResponse_Invite extends $pb.GeneratedMessage {
  factory MyRequestsResponse_Invite({
    $core.String? id,
    $core.String? ventureId,
    $core.String? ventureTitle,
    $core.String? ventureType,
    $core.String? inviterId,
    $core.String? status,
    $core.String? createdAt,
  }) {
    final result = MyRequestsResponse_Invite._();
    if (id != null) result.id = id;
    if (ventureId != null) result.ventureId = ventureId;
    if (ventureTitle != null) result.ventureTitle = ventureTitle;
    if (ventureType != null) result.ventureType = ventureType;
    if (inviterId != null) result.inviterId = inviterId;
    if (status != null) result.status = status;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  MyRequestsResponse_Invite._();

  factory MyRequestsResponse_Invite.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRequestsResponse_Invite()..mergeFromBuffer(data, registry);
  factory MyRequestsResponse_Invite.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRequestsResponse_Invite()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyRequestsResponse.Invite',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: MyRequestsResponse_Invite.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'ventureId')
    ..aOS(3, _omitFieldNames ? '' : 'ventureTitle')
    ..aOS(4, _omitFieldNames ? '' : 'ventureType')
    ..aOS(5, _omitFieldNames ? '' : 'inviterId')
    ..aOS(6, _omitFieldNames ? '' : 'status')
    ..aOS(7, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRequestsResponse_Invite clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRequestsResponse_Invite copyWith(
          void Function(MyRequestsResponse_Invite) updates) =>
      super.copyWith((message) => updates(message as MyRequestsResponse_Invite))
          as MyRequestsResponse_Invite;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyRequestsResponse_Invite() / MyRequestsResponse_Invite.new instead')
  static MyRequestsResponse_Invite create() => MyRequestsResponse_Invite._();
  static $pb.GeneratedMessage $_createMessage() =>
      MyRequestsResponse_Invite._();
  @$core.override
  MyRequestsResponse_Invite createEmptyInstance() =>
      MyRequestsResponse_Invite._();
  @$core.pragma('dart2js:noInline')
  static MyRequestsResponse_Invite getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyRequestsResponse_Invite>(
          MyRequestsResponse_Invite.$_createMessage);
  static MyRequestsResponse_Invite? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get ventureId => $_getSZ(1);
  @$pb.TagNumber(2)
  set ventureId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasVentureId() => $_has(1);
  @$pb.TagNumber(2)
  void clearVentureId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get ventureTitle => $_getSZ(2);
  @$pb.TagNumber(3)
  set ventureTitle($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasVentureTitle() => $_has(2);
  @$pb.TagNumber(3)
  void clearVentureTitle() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get ventureType => $_getSZ(3);
  @$pb.TagNumber(4)
  set ventureType($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVentureType() => $_has(3);
  @$pb.TagNumber(4)
  void clearVentureType() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get inviterId => $_getSZ(4);
  @$pb.TagNumber(5)
  set inviterId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasInviterId() => $_has(4);
  @$pb.TagNumber(5)
  void clearInviterId() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get status => $_getSZ(5);
  @$pb.TagNumber(6)
  set status($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasStatus() => $_has(5);
  @$pb.TagNumber(6)
  void clearStatus() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get createdAt => $_getSZ(6);
  @$pb.TagNumber(7)
  set createdAt($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCreatedAt() => $_has(6);
  @$pb.TagNumber(7)
  void clearCreatedAt() => $_clearField(7);
}

class MyRequestsResponse extends $pb.GeneratedMessage {
  factory MyRequestsResponse({
    $core.Iterable<MyRequestsResponse_Application>? applications,
    $core.Iterable<MyRequestsResponse_Invite>? invites,
  }) {
    final result = MyRequestsResponse._();
    if (applications != null) result.applications.addAll(applications);
    if (invites != null) result.invites.addAll(invites);
    return result;
  }

  MyRequestsResponse._();

  factory MyRequestsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRequestsResponse()..mergeFromBuffer(data, registry);
  factory MyRequestsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyRequestsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyRequestsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: MyRequestsResponse.$_createMessage)
    ..pPM<MyRequestsResponse_Application>(
        1, _omitFieldNames ? '' : 'applications',
        subBuilder: MyRequestsResponse_Application.$_createMessage)
    ..pPM<MyRequestsResponse_Invite>(2, _omitFieldNames ? '' : 'invites',
        subBuilder: MyRequestsResponse_Invite.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRequestsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyRequestsResponse copyWith(void Function(MyRequestsResponse) updates) =>
      super.copyWith((message) => updates(message as MyRequestsResponse))
          as MyRequestsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyRequestsResponse() / MyRequestsResponse.new instead')
  static MyRequestsResponse create() => MyRequestsResponse._();
  static $pb.GeneratedMessage $_createMessage() => MyRequestsResponse._();
  @$core.override
  MyRequestsResponse createEmptyInstance() => MyRequestsResponse._();
  @$core.pragma('dart2js:noInline')
  static MyRequestsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyRequestsResponse>(
          MyRequestsResponse.$_createMessage);
  static MyRequestsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<MyRequestsResponse_Application> get applications => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<MyRequestsResponse_Invite> get invites => $_getList(1);
}

class ApplyToVentureRequest extends $pb.GeneratedMessage {
  factory ApplyToVentureRequest({
    $core.String? ventureId,
    $core.String? roleId,
    $core.String? message,
    $core.Iterable<$core.String>? answers,
  }) {
    final result = ApplyToVentureRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    if (roleId != null) result.roleId = roleId;
    if (message != null) result.message = message;
    if (answers != null) result.answers.addAll(answers);
    return result;
  }

  ApplyToVentureRequest._();

  factory ApplyToVentureRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApplyToVentureRequest()..mergeFromBuffer(data, registry);
  factory ApplyToVentureRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApplyToVentureRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ApplyToVentureRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ApplyToVentureRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..aOS(2, _omitFieldNames ? '' : 'roleId')
    ..aOS(3, _omitFieldNames ? '' : 'message')
    ..pPS(4, _omitFieldNames ? '' : 'answers')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApplyToVentureRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApplyToVentureRequest copyWith(
          void Function(ApplyToVentureRequest) updates) =>
      super.copyWith((message) => updates(message as ApplyToVentureRequest))
          as ApplyToVentureRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ApplyToVentureRequest() / ApplyToVentureRequest.new instead')
  static ApplyToVentureRequest create() => ApplyToVentureRequest._();
  static $pb.GeneratedMessage $_createMessage() => ApplyToVentureRequest._();
  @$core.override
  ApplyToVentureRequest createEmptyInstance() => ApplyToVentureRequest._();
  @$core.pragma('dart2js:noInline')
  static ApplyToVentureRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ApplyToVentureRequest>(
          ApplyToVentureRequest.$_createMessage);
  static ApplyToVentureRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get roleId => $_getSZ(1);
  @$pb.TagNumber(2)
  set roleId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRoleId() => $_has(1);
  @$pb.TagNumber(2)
  void clearRoleId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get message => $_getSZ(2);
  @$pb.TagNumber(3)
  set message($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMessage() => $_has(2);
  @$pb.TagNumber(3)
  void clearMessage() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get answers => $_getList(3);
}

class ApplyToVentureResponse extends $pb.GeneratedMessage {
  factory ApplyToVentureResponse({
    $core.String? applicationId,
  }) {
    final result = ApplyToVentureResponse._();
    if (applicationId != null) result.applicationId = applicationId;
    return result;
  }

  ApplyToVentureResponse._();

  factory ApplyToVentureResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApplyToVentureResponse()..mergeFromBuffer(data, registry);
  factory ApplyToVentureResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ApplyToVentureResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ApplyToVentureResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ApplyToVentureResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'applicationId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApplyToVentureResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ApplyToVentureResponse copyWith(
          void Function(ApplyToVentureResponse) updates) =>
      super.copyWith((message) => updates(message as ApplyToVentureResponse))
          as ApplyToVentureResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ApplyToVentureResponse() / ApplyToVentureResponse.new instead')
  static ApplyToVentureResponse create() => ApplyToVentureResponse._();
  static $pb.GeneratedMessage $_createMessage() => ApplyToVentureResponse._();
  @$core.override
  ApplyToVentureResponse createEmptyInstance() => ApplyToVentureResponse._();
  @$core.pragma('dart2js:noInline')
  static ApplyToVentureResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ApplyToVentureResponse>(
          ApplyToVentureResponse.$_createMessage);
  static ApplyToVentureResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get applicationId => $_getSZ(0);
  @$pb.TagNumber(1)
  set applicationId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasApplicationId() => $_has(0);
  @$pb.TagNumber(1)
  void clearApplicationId() => $_clearField(1);
}

class DecideApplicationRequest extends $pb.GeneratedMessage {
  factory DecideApplicationRequest({
    $core.String? applicationId,
    $core.bool? accept,
  }) {
    final result = DecideApplicationRequest._();
    if (applicationId != null) result.applicationId = applicationId;
    if (accept != null) result.accept = accept;
    return result;
  }

  DecideApplicationRequest._();

  factory DecideApplicationRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideApplicationRequest()..mergeFromBuffer(data, registry);
  factory DecideApplicationRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideApplicationRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DecideApplicationRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: DecideApplicationRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'applicationId')
    ..aOB(2, _omitFieldNames ? '' : 'accept')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideApplicationRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideApplicationRequest copyWith(
          void Function(DecideApplicationRequest) updates) =>
      super.copyWith((message) => updates(message as DecideApplicationRequest))
          as DecideApplicationRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DecideApplicationRequest() / DecideApplicationRequest.new instead')
  static DecideApplicationRequest create() => DecideApplicationRequest._();
  static $pb.GeneratedMessage $_createMessage() => DecideApplicationRequest._();
  @$core.override
  DecideApplicationRequest createEmptyInstance() =>
      DecideApplicationRequest._();
  @$core.pragma('dart2js:noInline')
  static DecideApplicationRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DecideApplicationRequest>(
          DecideApplicationRequest.$_createMessage);
  static DecideApplicationRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get applicationId => $_getSZ(0);
  @$pb.TagNumber(1)
  set applicationId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasApplicationId() => $_has(0);
  @$pb.TagNumber(1)
  void clearApplicationId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get accept => $_getBF(1);
  @$pb.TagNumber(2)
  set accept($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAccept() => $_has(1);
  @$pb.TagNumber(2)
  void clearAccept() => $_clearField(2);
}

class DecideApplicationResponse extends $pb.GeneratedMessage {
  factory DecideApplicationResponse({
    $core.String? status,
  }) {
    final result = DecideApplicationResponse._();
    if (status != null) result.status = status;
    return result;
  }

  DecideApplicationResponse._();

  factory DecideApplicationResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideApplicationResponse()..mergeFromBuffer(data, registry);
  factory DecideApplicationResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DecideApplicationResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DecideApplicationResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: DecideApplicationResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideApplicationResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DecideApplicationResponse copyWith(
          void Function(DecideApplicationResponse) updates) =>
      super.copyWith((message) => updates(message as DecideApplicationResponse))
          as DecideApplicationResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DecideApplicationResponse() / DecideApplicationResponse.new instead')
  static DecideApplicationResponse create() => DecideApplicationResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      DecideApplicationResponse._();
  @$core.override
  DecideApplicationResponse createEmptyInstance() =>
      DecideApplicationResponse._();
  @$core.pragma('dart2js:noInline')
  static DecideApplicationResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DecideApplicationResponse>(
          DecideApplicationResponse.$_createMessage);
  static DecideApplicationResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

class WithdrawApplicationRequest extends $pb.GeneratedMessage {
  factory WithdrawApplicationRequest({
    $core.String? applicationId,
  }) {
    final result = WithdrawApplicationRequest._();
    if (applicationId != null) result.applicationId = applicationId;
    return result;
  }

  WithdrawApplicationRequest._();

  factory WithdrawApplicationRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WithdrawApplicationRequest()..mergeFromBuffer(data, registry);
  factory WithdrawApplicationRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WithdrawApplicationRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WithdrawApplicationRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: WithdrawApplicationRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'applicationId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WithdrawApplicationRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WithdrawApplicationRequest copyWith(
          void Function(WithdrawApplicationRequest) updates) =>
      super.copyWith(
              (message) => updates(message as WithdrawApplicationRequest))
          as WithdrawApplicationRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use WithdrawApplicationRequest() / WithdrawApplicationRequest.new instead')
  static WithdrawApplicationRequest create() => WithdrawApplicationRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      WithdrawApplicationRequest._();
  @$core.override
  WithdrawApplicationRequest createEmptyInstance() =>
      WithdrawApplicationRequest._();
  @$core.pragma('dart2js:noInline')
  static WithdrawApplicationRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WithdrawApplicationRequest>(
          WithdrawApplicationRequest.$_createMessage);
  static WithdrawApplicationRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get applicationId => $_getSZ(0);
  @$pb.TagNumber(1)
  set applicationId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasApplicationId() => $_has(0);
  @$pb.TagNumber(1)
  void clearApplicationId() => $_clearField(1);
}

class WithdrawApplicationResponse extends $pb.GeneratedMessage {
  factory WithdrawApplicationResponse({
    $core.bool? withdrawn,
  }) {
    final result = WithdrawApplicationResponse._();
    if (withdrawn != null) result.withdrawn = withdrawn;
    return result;
  }

  WithdrawApplicationResponse._();

  factory WithdrawApplicationResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WithdrawApplicationResponse()..mergeFromBuffer(data, registry);
  factory WithdrawApplicationResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WithdrawApplicationResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WithdrawApplicationResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: WithdrawApplicationResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'withdrawn')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WithdrawApplicationResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WithdrawApplicationResponse copyWith(
          void Function(WithdrawApplicationResponse) updates) =>
      super.copyWith(
              (message) => updates(message as WithdrawApplicationResponse))
          as WithdrawApplicationResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use WithdrawApplicationResponse() / WithdrawApplicationResponse.new instead')
  static WithdrawApplicationResponse create() =>
      WithdrawApplicationResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      WithdrawApplicationResponse._();
  @$core.override
  WithdrawApplicationResponse createEmptyInstance() =>
      WithdrawApplicationResponse._();
  @$core.pragma('dart2js:noInline')
  static WithdrawApplicationResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WithdrawApplicationResponse>(
          WithdrawApplicationResponse.$_createMessage);
  static WithdrawApplicationResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get withdrawn => $_getBF(0);
  @$pb.TagNumber(1)
  set withdrawn($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWithdrawn() => $_has(0);
  @$pb.TagNumber(1)
  void clearWithdrawn() => $_clearField(1);
}

class AddApplicationMessageRequest extends $pb.GeneratedMessage {
  factory AddApplicationMessageRequest({
    $core.String? applicationId,
    $core.String? body,
  }) {
    final result = AddApplicationMessageRequest._();
    if (applicationId != null) result.applicationId = applicationId;
    if (body != null) result.body = body;
    return result;
  }

  AddApplicationMessageRequest._();

  factory AddApplicationMessageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddApplicationMessageRequest()..mergeFromBuffer(data, registry);
  factory AddApplicationMessageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddApplicationMessageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddApplicationMessageRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: AddApplicationMessageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'applicationId')
    ..aOS(2, _omitFieldNames ? '' : 'body')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddApplicationMessageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddApplicationMessageRequest copyWith(
          void Function(AddApplicationMessageRequest) updates) =>
      super.copyWith(
              (message) => updates(message as AddApplicationMessageRequest))
          as AddApplicationMessageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AddApplicationMessageRequest() / AddApplicationMessageRequest.new instead')
  static AddApplicationMessageRequest create() =>
      AddApplicationMessageRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      AddApplicationMessageRequest._();
  @$core.override
  AddApplicationMessageRequest createEmptyInstance() =>
      AddApplicationMessageRequest._();
  @$core.pragma('dart2js:noInline')
  static AddApplicationMessageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddApplicationMessageRequest>(
          AddApplicationMessageRequest.$_createMessage);
  static AddApplicationMessageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get applicationId => $_getSZ(0);
  @$pb.TagNumber(1)
  set applicationId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasApplicationId() => $_has(0);
  @$pb.TagNumber(1)
  void clearApplicationId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get body => $_getSZ(1);
  @$pb.TagNumber(2)
  set body($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBody() => $_has(1);
  @$pb.TagNumber(2)
  void clearBody() => $_clearField(2);
}

class AddApplicationMessageResponse extends $pb.GeneratedMessage {
  factory AddApplicationMessageResponse({
    $fixnum.Int64? messageId,
  }) {
    final result = AddApplicationMessageResponse._();
    if (messageId != null) result.messageId = messageId;
    return result;
  }

  AddApplicationMessageResponse._();

  factory AddApplicationMessageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddApplicationMessageResponse()..mergeFromBuffer(data, registry);
  factory AddApplicationMessageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddApplicationMessageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddApplicationMessageResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: AddApplicationMessageResponse.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'messageId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddApplicationMessageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddApplicationMessageResponse copyWith(
          void Function(AddApplicationMessageResponse) updates) =>
      super.copyWith(
              (message) => updates(message as AddApplicationMessageResponse))
          as AddApplicationMessageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AddApplicationMessageResponse() / AddApplicationMessageResponse.new instead')
  static AddApplicationMessageResponse create() =>
      AddApplicationMessageResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      AddApplicationMessageResponse._();
  @$core.override
  AddApplicationMessageResponse createEmptyInstance() =>
      AddApplicationMessageResponse._();
  @$core.pragma('dart2js:noInline')
  static AddApplicationMessageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddApplicationMessageResponse>(
          AddApplicationMessageResponse.$_createMessage);
  static AddApplicationMessageResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get messageId => $_getI64(0);
  @$pb.TagNumber(1)
  set messageId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMessageId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMessageId() => $_clearField(1);
}

class InviteToVentureRequest extends $pb.GeneratedMessage {
  factory InviteToVentureRequest({
    $core.String? ventureId,
    $core.String? username,
  }) {
    final result = InviteToVentureRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    if (username != null) result.username = username;
    return result;
  }

  InviteToVentureRequest._();

  factory InviteToVentureRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InviteToVentureRequest()..mergeFromBuffer(data, registry);
  factory InviteToVentureRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InviteToVentureRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'InviteToVentureRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: InviteToVentureRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..aOS(2, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InviteToVentureRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InviteToVentureRequest copyWith(
          void Function(InviteToVentureRequest) updates) =>
      super.copyWith((message) => updates(message as InviteToVentureRequest))
          as InviteToVentureRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use InviteToVentureRequest() / InviteToVentureRequest.new instead')
  static InviteToVentureRequest create() => InviteToVentureRequest._();
  static $pb.GeneratedMessage $_createMessage() => InviteToVentureRequest._();
  @$core.override
  InviteToVentureRequest createEmptyInstance() => InviteToVentureRequest._();
  @$core.pragma('dart2js:noInline')
  static InviteToVentureRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<InviteToVentureRequest>(
          InviteToVentureRequest.$_createMessage);
  static InviteToVentureRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get username => $_getSZ(1);
  @$pb.TagNumber(2)
  set username($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUsername() => $_has(1);
  @$pb.TagNumber(2)
  void clearUsername() => $_clearField(2);
}

class InviteToVentureResponse extends $pb.GeneratedMessage {
  factory InviteToVentureResponse({
    $core.String? inviteId,
  }) {
    final result = InviteToVentureResponse._();
    if (inviteId != null) result.inviteId = inviteId;
    return result;
  }

  InviteToVentureResponse._();

  factory InviteToVentureResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InviteToVentureResponse()..mergeFromBuffer(data, registry);
  factory InviteToVentureResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InviteToVentureResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'InviteToVentureResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: InviteToVentureResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'inviteId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InviteToVentureResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InviteToVentureResponse copyWith(
          void Function(InviteToVentureResponse) updates) =>
      super.copyWith((message) => updates(message as InviteToVentureResponse))
          as InviteToVentureResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use InviteToVentureResponse() / InviteToVentureResponse.new instead')
  static InviteToVentureResponse create() => InviteToVentureResponse._();
  static $pb.GeneratedMessage $_createMessage() => InviteToVentureResponse._();
  @$core.override
  InviteToVentureResponse createEmptyInstance() => InviteToVentureResponse._();
  @$core.pragma('dart2js:noInline')
  static InviteToVentureResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<InviteToVentureResponse>(
          InviteToVentureResponse.$_createMessage);
  static InviteToVentureResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get inviteId => $_getSZ(0);
  @$pb.TagNumber(1)
  set inviteId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasInviteId() => $_has(0);
  @$pb.TagNumber(1)
  void clearInviteId() => $_clearField(1);
}

class RespondInviteRequest extends $pb.GeneratedMessage {
  factory RespondInviteRequest({
    $core.String? inviteId,
    $core.bool? accept,
  }) {
    final result = RespondInviteRequest._();
    if (inviteId != null) result.inviteId = inviteId;
    if (accept != null) result.accept = accept;
    return result;
  }

  RespondInviteRequest._();

  factory RespondInviteRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondInviteRequest()..mergeFromBuffer(data, registry);
  factory RespondInviteRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondInviteRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RespondInviteRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: RespondInviteRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'inviteId')
    ..aOB(2, _omitFieldNames ? '' : 'accept')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondInviteRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondInviteRequest copyWith(void Function(RespondInviteRequest) updates) =>
      super.copyWith((message) => updates(message as RespondInviteRequest))
          as RespondInviteRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RespondInviteRequest() / RespondInviteRequest.new instead')
  static RespondInviteRequest create() => RespondInviteRequest._();
  static $pb.GeneratedMessage $_createMessage() => RespondInviteRequest._();
  @$core.override
  RespondInviteRequest createEmptyInstance() => RespondInviteRequest._();
  @$core.pragma('dart2js:noInline')
  static RespondInviteRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RespondInviteRequest>(
          RespondInviteRequest.$_createMessage);
  static RespondInviteRequest? _defaultInstance;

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

class RespondInviteResponse extends $pb.GeneratedMessage {
  factory RespondInviteResponse({
    $core.String? status,
  }) {
    final result = RespondInviteResponse._();
    if (status != null) result.status = status;
    return result;
  }

  RespondInviteResponse._();

  factory RespondInviteResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondInviteResponse()..mergeFromBuffer(data, registry);
  factory RespondInviteResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondInviteResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RespondInviteResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: RespondInviteResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondInviteResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondInviteResponse copyWith(
          void Function(RespondInviteResponse) updates) =>
      super.copyWith((message) => updates(message as RespondInviteResponse))
          as RespondInviteResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RespondInviteResponse() / RespondInviteResponse.new instead')
  static RespondInviteResponse create() => RespondInviteResponse._();
  static $pb.GeneratedMessage $_createMessage() => RespondInviteResponse._();
  @$core.override
  RespondInviteResponse createEmptyInstance() => RespondInviteResponse._();
  @$core.pragma('dart2js:noInline')
  static RespondInviteResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RespondInviteResponse>(
          RespondInviteResponse.$_createMessage);
  static RespondInviteResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

class MarkRequestsSeenRequest extends $pb.GeneratedMessage {
  factory MarkRequestsSeenRequest() => MarkRequestsSeenRequest._();

  MarkRequestsSeenRequest._();

  factory MarkRequestsSeenRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkRequestsSeenRequest()..mergeFromBuffer(data, registry);
  factory MarkRequestsSeenRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkRequestsSeenRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkRequestsSeenRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: MarkRequestsSeenRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkRequestsSeenRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkRequestsSeenRequest copyWith(
          void Function(MarkRequestsSeenRequest) updates) =>
      super.copyWith((message) => updates(message as MarkRequestsSeenRequest))
          as MarkRequestsSeenRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MarkRequestsSeenRequest() / MarkRequestsSeenRequest.new instead')
  static MarkRequestsSeenRequest create() => MarkRequestsSeenRequest._();
  static $pb.GeneratedMessage $_createMessage() => MarkRequestsSeenRequest._();
  @$core.override
  MarkRequestsSeenRequest createEmptyInstance() => MarkRequestsSeenRequest._();
  @$core.pragma('dart2js:noInline')
  static MarkRequestsSeenRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MarkRequestsSeenRequest>(
          MarkRequestsSeenRequest.$_createMessage);
  static MarkRequestsSeenRequest? _defaultInstance;
}

class MarkRequestsSeenResponse extends $pb.GeneratedMessage {
  factory MarkRequestsSeenResponse() => MarkRequestsSeenResponse._();

  MarkRequestsSeenResponse._();

  factory MarkRequestsSeenResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkRequestsSeenResponse()..mergeFromBuffer(data, registry);
  factory MarkRequestsSeenResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkRequestsSeenResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkRequestsSeenResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: MarkRequestsSeenResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkRequestsSeenResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkRequestsSeenResponse copyWith(
          void Function(MarkRequestsSeenResponse) updates) =>
      super.copyWith((message) => updates(message as MarkRequestsSeenResponse))
          as MarkRequestsSeenResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MarkRequestsSeenResponse() / MarkRequestsSeenResponse.new instead')
  static MarkRequestsSeenResponse create() => MarkRequestsSeenResponse._();
  static $pb.GeneratedMessage $_createMessage() => MarkRequestsSeenResponse._();
  @$core.override
  MarkRequestsSeenResponse createEmptyInstance() =>
      MarkRequestsSeenResponse._();
  @$core.pragma('dart2js:noInline')
  static MarkRequestsSeenResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MarkRequestsSeenResponse>(
          MarkRequestsSeenResponse.$_createMessage);
  static MarkRequestsSeenResponse? _defaultInstance;
}

class RevokeInviteRequest extends $pb.GeneratedMessage {
  factory RevokeInviteRequest({
    $core.String? inviteId,
  }) {
    final result = RevokeInviteRequest._();
    if (inviteId != null) result.inviteId = inviteId;
    return result;
  }

  RevokeInviteRequest._();

  factory RevokeInviteRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeInviteRequest()..mergeFromBuffer(data, registry);
  factory RevokeInviteRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeInviteRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RevokeInviteRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: RevokeInviteRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'inviteId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeInviteRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeInviteRequest copyWith(void Function(RevokeInviteRequest) updates) =>
      super.copyWith((message) => updates(message as RevokeInviteRequest))
          as RevokeInviteRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use RevokeInviteRequest() / RevokeInviteRequest.new instead')
  static RevokeInviteRequest create() => RevokeInviteRequest._();
  static $pb.GeneratedMessage $_createMessage() => RevokeInviteRequest._();
  @$core.override
  RevokeInviteRequest createEmptyInstance() => RevokeInviteRequest._();
  @$core.pragma('dart2js:noInline')
  static RevokeInviteRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RevokeInviteRequest>(
          RevokeInviteRequest.$_createMessage);
  static RevokeInviteRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get inviteId => $_getSZ(0);
  @$pb.TagNumber(1)
  set inviteId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasInviteId() => $_has(0);
  @$pb.TagNumber(1)
  void clearInviteId() => $_clearField(1);
}

class RevokeInviteResponse extends $pb.GeneratedMessage {
  factory RevokeInviteResponse({
    $core.bool? revoked,
  }) {
    final result = RevokeInviteResponse._();
    if (revoked != null) result.revoked = revoked;
    return result;
  }

  RevokeInviteResponse._();

  factory RevokeInviteResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeInviteResponse()..mergeFromBuffer(data, registry);
  factory RevokeInviteResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeInviteResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RevokeInviteResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: RevokeInviteResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'revoked')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeInviteResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeInviteResponse copyWith(void Function(RevokeInviteResponse) updates) =>
      super.copyWith((message) => updates(message as RevokeInviteResponse))
          as RevokeInviteResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RevokeInviteResponse() / RevokeInviteResponse.new instead')
  static RevokeInviteResponse create() => RevokeInviteResponse._();
  static $pb.GeneratedMessage $_createMessage() => RevokeInviteResponse._();
  @$core.override
  RevokeInviteResponse createEmptyInstance() => RevokeInviteResponse._();
  @$core.pragma('dart2js:noInline')
  static RevokeInviteResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RevokeInviteResponse>(
          RevokeInviteResponse.$_createMessage);
  static RevokeInviteResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get revoked => $_getBF(0);
  @$pb.TagNumber(1)
  set revoked($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRevoked() => $_has(0);
  @$pb.TagNumber(1)
  void clearRevoked() => $_clearField(1);
}

class LeaveVentureRequest extends $pb.GeneratedMessage {
  factory LeaveVentureRequest({
    $core.String? ventureId,
  }) {
    final result = LeaveVentureRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    return result;
  }

  LeaveVentureRequest._();

  factory LeaveVentureRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaveVentureRequest()..mergeFromBuffer(data, registry);
  factory LeaveVentureRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaveVentureRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LeaveVentureRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: LeaveVentureRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaveVentureRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaveVentureRequest copyWith(void Function(LeaveVentureRequest) updates) =>
      super.copyWith((message) => updates(message as LeaveVentureRequest))
          as LeaveVentureRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use LeaveVentureRequest() / LeaveVentureRequest.new instead')
  static LeaveVentureRequest create() => LeaveVentureRequest._();
  static $pb.GeneratedMessage $_createMessage() => LeaveVentureRequest._();
  @$core.override
  LeaveVentureRequest createEmptyInstance() => LeaveVentureRequest._();
  @$core.pragma('dart2js:noInline')
  static LeaveVentureRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LeaveVentureRequest>(
          LeaveVentureRequest.$_createMessage);
  static LeaveVentureRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);
}

class LeaveVentureResponse extends $pb.GeneratedMessage {
  factory LeaveVentureResponse() => LeaveVentureResponse._();

  LeaveVentureResponse._();

  factory LeaveVentureResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaveVentureResponse()..mergeFromBuffer(data, registry);
  factory LeaveVentureResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaveVentureResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LeaveVentureResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: LeaveVentureResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaveVentureResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaveVentureResponse copyWith(void Function(LeaveVentureResponse) updates) =>
      super.copyWith((message) => updates(message as LeaveVentureResponse))
          as LeaveVentureResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LeaveVentureResponse() / LeaveVentureResponse.new instead')
  static LeaveVentureResponse create() => LeaveVentureResponse._();
  static $pb.GeneratedMessage $_createMessage() => LeaveVentureResponse._();
  @$core.override
  LeaveVentureResponse createEmptyInstance() => LeaveVentureResponse._();
  @$core.pragma('dart2js:noInline')
  static LeaveVentureResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LeaveVentureResponse>(
          LeaveVentureResponse.$_createMessage);
  static LeaveVentureResponse? _defaultInstance;
}

class RemoveVentureMemberRequest extends $pb.GeneratedMessage {
  factory RemoveVentureMemberRequest({
    $core.String? ventureId,
    $core.String? memberId,
  }) {
    final result = RemoveVentureMemberRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    if (memberId != null) result.memberId = memberId;
    return result;
  }

  RemoveVentureMemberRequest._();

  factory RemoveVentureMemberRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveVentureMemberRequest()..mergeFromBuffer(data, registry);
  factory RemoveVentureMemberRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveVentureMemberRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveVentureMemberRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: RemoveVentureMemberRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..aOS(2, _omitFieldNames ? '' : 'memberId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveVentureMemberRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveVentureMemberRequest copyWith(
          void Function(RemoveVentureMemberRequest) updates) =>
      super.copyWith(
              (message) => updates(message as RemoveVentureMemberRequest))
          as RemoveVentureMemberRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveVentureMemberRequest() / RemoveVentureMemberRequest.new instead')
  static RemoveVentureMemberRequest create() => RemoveVentureMemberRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      RemoveVentureMemberRequest._();
  @$core.override
  RemoveVentureMemberRequest createEmptyInstance() =>
      RemoveVentureMemberRequest._();
  @$core.pragma('dart2js:noInline')
  static RemoveVentureMemberRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveVentureMemberRequest>(
          RemoveVentureMemberRequest.$_createMessage);
  static RemoveVentureMemberRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get memberId => $_getSZ(1);
  @$pb.TagNumber(2)
  set memberId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMemberId() => $_has(1);
  @$pb.TagNumber(2)
  void clearMemberId() => $_clearField(2);
}

class RemoveVentureMemberResponse extends $pb.GeneratedMessage {
  factory RemoveVentureMemberResponse() => RemoveVentureMemberResponse._();

  RemoveVentureMemberResponse._();

  factory RemoveVentureMemberResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveVentureMemberResponse()..mergeFromBuffer(data, registry);
  factory RemoveVentureMemberResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveVentureMemberResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveVentureMemberResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: RemoveVentureMemberResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveVentureMemberResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveVentureMemberResponse copyWith(
          void Function(RemoveVentureMemberResponse) updates) =>
      super.copyWith(
              (message) => updates(message as RemoveVentureMemberResponse))
          as RemoveVentureMemberResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveVentureMemberResponse() / RemoveVentureMemberResponse.new instead')
  static RemoveVentureMemberResponse create() =>
      RemoveVentureMemberResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RemoveVentureMemberResponse._();
  @$core.override
  RemoveVentureMemberResponse createEmptyInstance() =>
      RemoveVentureMemberResponse._();
  @$core.pragma('dart2js:noInline')
  static RemoveVentureMemberResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveVentureMemberResponse>(
          RemoveVentureMemberResponse.$_createMessage);
  static RemoveVentureMemberResponse? _defaultInstance;
}

class SetMemberRoleRequest extends $pb.GeneratedMessage {
  factory SetMemberRoleRequest({
    $core.String? ventureId,
    $core.String? memberId,
    $core.String? teamRole,
  }) {
    final result = SetMemberRoleRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    if (memberId != null) result.memberId = memberId;
    if (teamRole != null) result.teamRole = teamRole;
    return result;
  }

  SetMemberRoleRequest._();

  factory SetMemberRoleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetMemberRoleRequest()..mergeFromBuffer(data, registry);
  factory SetMemberRoleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetMemberRoleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetMemberRoleRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SetMemberRoleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..aOS(2, _omitFieldNames ? '' : 'memberId')
    ..aOS(3, _omitFieldNames ? '' : 'teamRole')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetMemberRoleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetMemberRoleRequest copyWith(void Function(SetMemberRoleRequest) updates) =>
      super.copyWith((message) => updates(message as SetMemberRoleRequest))
          as SetMemberRoleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetMemberRoleRequest() / SetMemberRoleRequest.new instead')
  static SetMemberRoleRequest create() => SetMemberRoleRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetMemberRoleRequest._();
  @$core.override
  SetMemberRoleRequest createEmptyInstance() => SetMemberRoleRequest._();
  @$core.pragma('dart2js:noInline')
  static SetMemberRoleRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetMemberRoleRequest>(
          SetMemberRoleRequest.$_createMessage);
  static SetMemberRoleRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get memberId => $_getSZ(1);
  @$pb.TagNumber(2)
  set memberId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMemberId() => $_has(1);
  @$pb.TagNumber(2)
  void clearMemberId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get teamRole => $_getSZ(2);
  @$pb.TagNumber(3)
  set teamRole($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTeamRole() => $_has(2);
  @$pb.TagNumber(3)
  void clearTeamRole() => $_clearField(3);
}

class SetMemberRoleResponse extends $pb.GeneratedMessage {
  factory SetMemberRoleResponse() => SetMemberRoleResponse._();

  SetMemberRoleResponse._();

  factory SetMemberRoleResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetMemberRoleResponse()..mergeFromBuffer(data, registry);
  factory SetMemberRoleResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetMemberRoleResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetMemberRoleResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SetMemberRoleResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetMemberRoleResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetMemberRoleResponse copyWith(
          void Function(SetMemberRoleResponse) updates) =>
      super.copyWith((message) => updates(message as SetMemberRoleResponse))
          as SetMemberRoleResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetMemberRoleResponse() / SetMemberRoleResponse.new instead')
  static SetMemberRoleResponse create() => SetMemberRoleResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetMemberRoleResponse._();
  @$core.override
  SetMemberRoleResponse createEmptyInstance() => SetMemberRoleResponse._();
  @$core.pragma('dart2js:noInline')
  static SetMemberRoleResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetMemberRoleResponse>(
          SetMemberRoleResponse.$_createMessage);
  static SetMemberRoleResponse? _defaultInstance;
}

class TransferVentureOwnershipRequest extends $pb.GeneratedMessage {
  factory TransferVentureOwnershipRequest({
    $core.String? ventureId,
    $core.String? memberId,
  }) {
    final result = TransferVentureOwnershipRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    if (memberId != null) result.memberId = memberId;
    return result;
  }

  TransferVentureOwnershipRequest._();

  factory TransferVentureOwnershipRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TransferVentureOwnershipRequest()..mergeFromBuffer(data, registry);
  factory TransferVentureOwnershipRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TransferVentureOwnershipRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TransferVentureOwnershipRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: TransferVentureOwnershipRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..aOS(2, _omitFieldNames ? '' : 'memberId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TransferVentureOwnershipRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TransferVentureOwnershipRequest copyWith(
          void Function(TransferVentureOwnershipRequest) updates) =>
      super.copyWith(
              (message) => updates(message as TransferVentureOwnershipRequest))
          as TransferVentureOwnershipRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use TransferVentureOwnershipRequest() / TransferVentureOwnershipRequest.new instead')
  static TransferVentureOwnershipRequest create() =>
      TransferVentureOwnershipRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      TransferVentureOwnershipRequest._();
  @$core.override
  TransferVentureOwnershipRequest createEmptyInstance() =>
      TransferVentureOwnershipRequest._();
  @$core.pragma('dart2js:noInline')
  static TransferVentureOwnershipRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TransferVentureOwnershipRequest>(
          TransferVentureOwnershipRequest.$_createMessage);
  static TransferVentureOwnershipRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get memberId => $_getSZ(1);
  @$pb.TagNumber(2)
  set memberId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMemberId() => $_has(1);
  @$pb.TagNumber(2)
  void clearMemberId() => $_clearField(2);
}

class TransferVentureOwnershipResponse extends $pb.GeneratedMessage {
  factory TransferVentureOwnershipResponse() =>
      TransferVentureOwnershipResponse._();

  TransferVentureOwnershipResponse._();

  factory TransferVentureOwnershipResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TransferVentureOwnershipResponse()..mergeFromBuffer(data, registry);
  factory TransferVentureOwnershipResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TransferVentureOwnershipResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TransferVentureOwnershipResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: TransferVentureOwnershipResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TransferVentureOwnershipResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TransferVentureOwnershipResponse copyWith(
          void Function(TransferVentureOwnershipResponse) updates) =>
      super.copyWith(
              (message) => updates(message as TransferVentureOwnershipResponse))
          as TransferVentureOwnershipResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use TransferVentureOwnershipResponse() / TransferVentureOwnershipResponse.new instead')
  static TransferVentureOwnershipResponse create() =>
      TransferVentureOwnershipResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      TransferVentureOwnershipResponse._();
  @$core.override
  TransferVentureOwnershipResponse createEmptyInstance() =>
      TransferVentureOwnershipResponse._();
  @$core.pragma('dart2js:noInline')
  static TransferVentureOwnershipResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TransferVentureOwnershipResponse>(
          TransferVentureOwnershipResponse.$_createMessage);
  static TransferVentureOwnershipResponse? _defaultInstance;
}

class SaveVentureRoleRequest extends $pb.GeneratedMessage {
  factory SaveVentureRoleRequest({
    $core.String? ventureId,
    $core.String? roleId,
    $core.String? title,
    $core.Iterable<$core.String>? skillIds,
    $core.int? slots,
  }) {
    final result = SaveVentureRoleRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    if (roleId != null) result.roleId = roleId;
    if (title != null) result.title = title;
    if (skillIds != null) result.skillIds.addAll(skillIds);
    if (slots != null) result.slots = slots;
    return result;
  }

  SaveVentureRoleRequest._();

  factory SaveVentureRoleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveVentureRoleRequest()..mergeFromBuffer(data, registry);
  factory SaveVentureRoleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveVentureRoleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveVentureRoleRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SaveVentureRoleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..aOS(2, _omitFieldNames ? '' : 'roleId')
    ..aOS(3, _omitFieldNames ? '' : 'title')
    ..pPS(4, _omitFieldNames ? '' : 'skillIds')
    ..aI(5, _omitFieldNames ? '' : 'slots')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveVentureRoleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveVentureRoleRequest copyWith(
          void Function(SaveVentureRoleRequest) updates) =>
      super.copyWith((message) => updates(message as SaveVentureRoleRequest))
          as SaveVentureRoleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveVentureRoleRequest() / SaveVentureRoleRequest.new instead')
  static SaveVentureRoleRequest create() => SaveVentureRoleRequest._();
  static $pb.GeneratedMessage $_createMessage() => SaveVentureRoleRequest._();
  @$core.override
  SaveVentureRoleRequest createEmptyInstance() => SaveVentureRoleRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveVentureRoleRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveVentureRoleRequest>(
          SaveVentureRoleRequest.$_createMessage);
  static SaveVentureRoleRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  /// Empty adds a role.
  @$pb.TagNumber(2)
  $core.String get roleId => $_getSZ(1);
  @$pb.TagNumber(2)
  set roleId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRoleId() => $_has(1);
  @$pb.TagNumber(2)
  void clearRoleId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get title => $_getSZ(2);
  @$pb.TagNumber(3)
  set title($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTitle() => $_has(2);
  @$pb.TagNumber(3)
  void clearTitle() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get skillIds => $_getList(3);

  @$pb.TagNumber(5)
  $core.int get slots => $_getIZ(4);
  @$pb.TagNumber(5)
  set slots($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSlots() => $_has(4);
  @$pb.TagNumber(5)
  void clearSlots() => $_clearField(5);
}

class SaveVentureRoleResponse extends $pb.GeneratedMessage {
  factory SaveVentureRoleResponse({
    $core.String? roleId,
  }) {
    final result = SaveVentureRoleResponse._();
    if (roleId != null) result.roleId = roleId;
    return result;
  }

  SaveVentureRoleResponse._();

  factory SaveVentureRoleResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveVentureRoleResponse()..mergeFromBuffer(data, registry);
  factory SaveVentureRoleResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveVentureRoleResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveVentureRoleResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SaveVentureRoleResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'roleId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveVentureRoleResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveVentureRoleResponse copyWith(
          void Function(SaveVentureRoleResponse) updates) =>
      super.copyWith((message) => updates(message as SaveVentureRoleResponse))
          as SaveVentureRoleResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveVentureRoleResponse() / SaveVentureRoleResponse.new instead')
  static SaveVentureRoleResponse create() => SaveVentureRoleResponse._();
  static $pb.GeneratedMessage $_createMessage() => SaveVentureRoleResponse._();
  @$core.override
  SaveVentureRoleResponse createEmptyInstance() => SaveVentureRoleResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveVentureRoleResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveVentureRoleResponse>(
          SaveVentureRoleResponse.$_createMessage);
  static SaveVentureRoleResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get roleId => $_getSZ(0);
  @$pb.TagNumber(1)
  set roleId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRoleId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRoleId() => $_clearField(1);
}

class DeleteVentureRoleRequest extends $pb.GeneratedMessage {
  factory DeleteVentureRoleRequest({
    $core.String? ventureId,
    $core.String? roleId,
  }) {
    final result = DeleteVentureRoleRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    if (roleId != null) result.roleId = roleId;
    return result;
  }

  DeleteVentureRoleRequest._();

  factory DeleteVentureRoleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteVentureRoleRequest()..mergeFromBuffer(data, registry);
  factory DeleteVentureRoleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteVentureRoleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteVentureRoleRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: DeleteVentureRoleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..aOS(2, _omitFieldNames ? '' : 'roleId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteVentureRoleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteVentureRoleRequest copyWith(
          void Function(DeleteVentureRoleRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteVentureRoleRequest))
          as DeleteVentureRoleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteVentureRoleRequest() / DeleteVentureRoleRequest.new instead')
  static DeleteVentureRoleRequest create() => DeleteVentureRoleRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteVentureRoleRequest._();
  @$core.override
  DeleteVentureRoleRequest createEmptyInstance() =>
      DeleteVentureRoleRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteVentureRoleRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteVentureRoleRequest>(
          DeleteVentureRoleRequest.$_createMessage);
  static DeleteVentureRoleRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get roleId => $_getSZ(1);
  @$pb.TagNumber(2)
  set roleId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRoleId() => $_has(1);
  @$pb.TagNumber(2)
  void clearRoleId() => $_clearField(2);
}

class DeleteVentureRoleResponse extends $pb.GeneratedMessage {
  factory DeleteVentureRoleResponse() => DeleteVentureRoleResponse._();

  DeleteVentureRoleResponse._();

  factory DeleteVentureRoleResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteVentureRoleResponse()..mergeFromBuffer(data, registry);
  factory DeleteVentureRoleResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteVentureRoleResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteVentureRoleResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: DeleteVentureRoleResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteVentureRoleResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteVentureRoleResponse copyWith(
          void Function(DeleteVentureRoleResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteVentureRoleResponse))
          as DeleteVentureRoleResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteVentureRoleResponse() / DeleteVentureRoleResponse.new instead')
  static DeleteVentureRoleResponse create() => DeleteVentureRoleResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeleteVentureRoleResponse._();
  @$core.override
  DeleteVentureRoleResponse createEmptyInstance() =>
      DeleteVentureRoleResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteVentureRoleResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteVentureRoleResponse>(
          DeleteVentureRoleResponse.$_createMessage);
  static DeleteVentureRoleResponse? _defaultInstance;
}

class SetVentureQuestionsRequest extends $pb.GeneratedMessage {
  factory SetVentureQuestionsRequest({
    $core.String? ventureId,
    $core.Iterable<$core.String>? questions,
  }) {
    final result = SetVentureQuestionsRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    if (questions != null) result.questions.addAll(questions);
    return result;
  }

  SetVentureQuestionsRequest._();

  factory SetVentureQuestionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetVentureQuestionsRequest()..mergeFromBuffer(data, registry);
  factory SetVentureQuestionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetVentureQuestionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetVentureQuestionsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SetVentureQuestionsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..pPS(2, _omitFieldNames ? '' : 'questions')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetVentureQuestionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetVentureQuestionsRequest copyWith(
          void Function(SetVentureQuestionsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as SetVentureQuestionsRequest))
          as SetVentureQuestionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetVentureQuestionsRequest() / SetVentureQuestionsRequest.new instead')
  static SetVentureQuestionsRequest create() => SetVentureQuestionsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SetVentureQuestionsRequest._();
  @$core.override
  SetVentureQuestionsRequest createEmptyInstance() =>
      SetVentureQuestionsRequest._();
  @$core.pragma('dart2js:noInline')
  static SetVentureQuestionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetVentureQuestionsRequest>(
          SetVentureQuestionsRequest.$_createMessage);
  static SetVentureQuestionsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get questions => $_getList(1);
}

class SetVentureQuestionsResponse extends $pb.GeneratedMessage {
  factory SetVentureQuestionsResponse() => SetVentureQuestionsResponse._();

  SetVentureQuestionsResponse._();

  factory SetVentureQuestionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetVentureQuestionsResponse()..mergeFromBuffer(data, registry);
  factory SetVentureQuestionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetVentureQuestionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetVentureQuestionsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SetVentureQuestionsResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetVentureQuestionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetVentureQuestionsResponse copyWith(
          void Function(SetVentureQuestionsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as SetVentureQuestionsResponse))
          as SetVentureQuestionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetVentureQuestionsResponse() / SetVentureQuestionsResponse.new instead')
  static SetVentureQuestionsResponse create() =>
      SetVentureQuestionsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SetVentureQuestionsResponse._();
  @$core.override
  SetVentureQuestionsResponse createEmptyInstance() =>
      SetVentureQuestionsResponse._();
  @$core.pragma('dart2js:noInline')
  static SetVentureQuestionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetVentureQuestionsResponse>(
          SetVentureQuestionsResponse.$_createMessage);
  static SetVentureQuestionsResponse? _defaultInstance;
}

class AddVentureDeliverableRequest extends $pb.GeneratedMessage {
  factory AddVentureDeliverableRequest({
    $core.String? ventureId,
    $core.String? label,
    $core.String? url,
  }) {
    final result = AddVentureDeliverableRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    if (label != null) result.label = label;
    if (url != null) result.url = url;
    return result;
  }

  AddVentureDeliverableRequest._();

  factory AddVentureDeliverableRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddVentureDeliverableRequest()..mergeFromBuffer(data, registry);
  factory AddVentureDeliverableRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddVentureDeliverableRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddVentureDeliverableRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: AddVentureDeliverableRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..aOS(2, _omitFieldNames ? '' : 'label')
    ..aOS(3, _omitFieldNames ? '' : 'url')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddVentureDeliverableRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddVentureDeliverableRequest copyWith(
          void Function(AddVentureDeliverableRequest) updates) =>
      super.copyWith(
              (message) => updates(message as AddVentureDeliverableRequest))
          as AddVentureDeliverableRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AddVentureDeliverableRequest() / AddVentureDeliverableRequest.new instead')
  static AddVentureDeliverableRequest create() =>
      AddVentureDeliverableRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      AddVentureDeliverableRequest._();
  @$core.override
  AddVentureDeliverableRequest createEmptyInstance() =>
      AddVentureDeliverableRequest._();
  @$core.pragma('dart2js:noInline')
  static AddVentureDeliverableRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddVentureDeliverableRequest>(
          AddVentureDeliverableRequest.$_createMessage);
  static AddVentureDeliverableRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get label => $_getSZ(1);
  @$pb.TagNumber(2)
  set label($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLabel() => $_has(1);
  @$pb.TagNumber(2)
  void clearLabel() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get url => $_getSZ(2);
  @$pb.TagNumber(3)
  set url($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearUrl() => $_clearField(3);
}

class AddVentureDeliverableResponse extends $pb.GeneratedMessage {
  factory AddVentureDeliverableResponse({
    $core.String? deliverableId,
  }) {
    final result = AddVentureDeliverableResponse._();
    if (deliverableId != null) result.deliverableId = deliverableId;
    return result;
  }

  AddVentureDeliverableResponse._();

  factory AddVentureDeliverableResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddVentureDeliverableResponse()..mergeFromBuffer(data, registry);
  factory AddVentureDeliverableResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddVentureDeliverableResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddVentureDeliverableResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: AddVentureDeliverableResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'deliverableId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddVentureDeliverableResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddVentureDeliverableResponse copyWith(
          void Function(AddVentureDeliverableResponse) updates) =>
      super.copyWith(
              (message) => updates(message as AddVentureDeliverableResponse))
          as AddVentureDeliverableResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AddVentureDeliverableResponse() / AddVentureDeliverableResponse.new instead')
  static AddVentureDeliverableResponse create() =>
      AddVentureDeliverableResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      AddVentureDeliverableResponse._();
  @$core.override
  AddVentureDeliverableResponse createEmptyInstance() =>
      AddVentureDeliverableResponse._();
  @$core.pragma('dart2js:noInline')
  static AddVentureDeliverableResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddVentureDeliverableResponse>(
          AddVentureDeliverableResponse.$_createMessage);
  static AddVentureDeliverableResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get deliverableId => $_getSZ(0);
  @$pb.TagNumber(1)
  set deliverableId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeliverableId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeliverableId() => $_clearField(1);
}

class RemoveVentureDeliverableRequest extends $pb.GeneratedMessage {
  factory RemoveVentureDeliverableRequest({
    $core.String? deliverableId,
  }) {
    final result = RemoveVentureDeliverableRequest._();
    if (deliverableId != null) result.deliverableId = deliverableId;
    return result;
  }

  RemoveVentureDeliverableRequest._();

  factory RemoveVentureDeliverableRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveVentureDeliverableRequest()..mergeFromBuffer(data, registry);
  factory RemoveVentureDeliverableRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveVentureDeliverableRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveVentureDeliverableRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: RemoveVentureDeliverableRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'deliverableId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveVentureDeliverableRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveVentureDeliverableRequest copyWith(
          void Function(RemoveVentureDeliverableRequest) updates) =>
      super.copyWith(
              (message) => updates(message as RemoveVentureDeliverableRequest))
          as RemoveVentureDeliverableRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveVentureDeliverableRequest() / RemoveVentureDeliverableRequest.new instead')
  static RemoveVentureDeliverableRequest create() =>
      RemoveVentureDeliverableRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      RemoveVentureDeliverableRequest._();
  @$core.override
  RemoveVentureDeliverableRequest createEmptyInstance() =>
      RemoveVentureDeliverableRequest._();
  @$core.pragma('dart2js:noInline')
  static RemoveVentureDeliverableRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveVentureDeliverableRequest>(
          RemoveVentureDeliverableRequest.$_createMessage);
  static RemoveVentureDeliverableRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get deliverableId => $_getSZ(0);
  @$pb.TagNumber(1)
  set deliverableId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeliverableId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeliverableId() => $_clearField(1);
}

class RemoveVentureDeliverableResponse extends $pb.GeneratedMessage {
  factory RemoveVentureDeliverableResponse({
    $core.bool? removed,
  }) {
    final result = RemoveVentureDeliverableResponse._();
    if (removed != null) result.removed = removed;
    return result;
  }

  RemoveVentureDeliverableResponse._();

  factory RemoveVentureDeliverableResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveVentureDeliverableResponse()..mergeFromBuffer(data, registry);
  factory RemoveVentureDeliverableResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveVentureDeliverableResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveVentureDeliverableResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: RemoveVentureDeliverableResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'removed')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveVentureDeliverableResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveVentureDeliverableResponse copyWith(
          void Function(RemoveVentureDeliverableResponse) updates) =>
      super.copyWith(
              (message) => updates(message as RemoveVentureDeliverableResponse))
          as RemoveVentureDeliverableResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveVentureDeliverableResponse() / RemoveVentureDeliverableResponse.new instead')
  static RemoveVentureDeliverableResponse create() =>
      RemoveVentureDeliverableResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RemoveVentureDeliverableResponse._();
  @$core.override
  RemoveVentureDeliverableResponse createEmptyInstance() =>
      RemoveVentureDeliverableResponse._();
  @$core.pragma('dart2js:noInline')
  static RemoveVentureDeliverableResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveVentureDeliverableResponse>(
          RemoveVentureDeliverableResponse.$_createMessage);
  static RemoveVentureDeliverableResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get removed => $_getBF(0);
  @$pb.TagNumber(1)
  set removed($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRemoved() => $_has(0);
  @$pb.TagNumber(1)
  void clearRemoved() => $_clearField(1);
}

class FollowVentureRequest extends $pb.GeneratedMessage {
  factory FollowVentureRequest({
    $core.String? ventureId,
    $core.bool? follow,
  }) {
    final result = FollowVentureRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    if (follow != null) result.follow = follow;
    return result;
  }

  FollowVentureRequest._();

  factory FollowVentureRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FollowVentureRequest()..mergeFromBuffer(data, registry);
  factory FollowVentureRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FollowVentureRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FollowVentureRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: FollowVentureRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..aOB(2, _omitFieldNames ? '' : 'follow')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FollowVentureRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FollowVentureRequest copyWith(void Function(FollowVentureRequest) updates) =>
      super.copyWith((message) => updates(message as FollowVentureRequest))
          as FollowVentureRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FollowVentureRequest() / FollowVentureRequest.new instead')
  static FollowVentureRequest create() => FollowVentureRequest._();
  static $pb.GeneratedMessage $_createMessage() => FollowVentureRequest._();
  @$core.override
  FollowVentureRequest createEmptyInstance() => FollowVentureRequest._();
  @$core.pragma('dart2js:noInline')
  static FollowVentureRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FollowVentureRequest>(
          FollowVentureRequest.$_createMessage);
  static FollowVentureRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get follow => $_getBF(1);
  @$pb.TagNumber(2)
  set follow($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFollow() => $_has(1);
  @$pb.TagNumber(2)
  void clearFollow() => $_clearField(2);
}

class FollowVentureResponse extends $pb.GeneratedMessage {
  factory FollowVentureResponse({
    $core.bool? following,
  }) {
    final result = FollowVentureResponse._();
    if (following != null) result.following = following;
    return result;
  }

  FollowVentureResponse._();

  factory FollowVentureResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FollowVentureResponse()..mergeFromBuffer(data, registry);
  factory FollowVentureResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FollowVentureResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FollowVentureResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: FollowVentureResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'following')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FollowVentureResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FollowVentureResponse copyWith(
          void Function(FollowVentureResponse) updates) =>
      super.copyWith((message) => updates(message as FollowVentureResponse))
          as FollowVentureResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FollowVentureResponse() / FollowVentureResponse.new instead')
  static FollowVentureResponse create() => FollowVentureResponse._();
  static $pb.GeneratedMessage $_createMessage() => FollowVentureResponse._();
  @$core.override
  FollowVentureResponse createEmptyInstance() => FollowVentureResponse._();
  @$core.pragma('dart2js:noInline')
  static FollowVentureResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FollowVentureResponse>(
          FollowVentureResponse.$_createMessage);
  static FollowVentureResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get following => $_getBF(0);
  @$pb.TagNumber(1)
  set following($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFollowing() => $_has(0);
  @$pb.TagNumber(1)
  void clearFollowing() => $_clearField(1);
}

class PostVentureUpdateRequest extends $pb.GeneratedMessage {
  factory PostVentureUpdateRequest({
    $core.String? ventureId,
    $core.String? body,
    $core.Iterable<Media>? media,
  }) {
    final result = PostVentureUpdateRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    if (body != null) result.body = body;
    if (media != null) result.media.addAll(media);
    return result;
  }

  PostVentureUpdateRequest._();

  factory PostVentureUpdateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostVentureUpdateRequest()..mergeFromBuffer(data, registry);
  factory PostVentureUpdateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostVentureUpdateRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PostVentureUpdateRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: PostVentureUpdateRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..aOS(2, _omitFieldNames ? '' : 'body')
    ..pPM<Media>(3, _omitFieldNames ? '' : 'media',
        subBuilder: Media.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostVentureUpdateRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostVentureUpdateRequest copyWith(
          void Function(PostVentureUpdateRequest) updates) =>
      super.copyWith((message) => updates(message as PostVentureUpdateRequest))
          as PostVentureUpdateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PostVentureUpdateRequest() / PostVentureUpdateRequest.new instead')
  static PostVentureUpdateRequest create() => PostVentureUpdateRequest._();
  static $pb.GeneratedMessage $_createMessage() => PostVentureUpdateRequest._();
  @$core.override
  PostVentureUpdateRequest createEmptyInstance() =>
      PostVentureUpdateRequest._();
  @$core.pragma('dart2js:noInline')
  static PostVentureUpdateRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PostVentureUpdateRequest>(
          PostVentureUpdateRequest.$_createMessage);
  static PostVentureUpdateRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get body => $_getSZ(1);
  @$pb.TagNumber(2)
  set body($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBody() => $_has(1);
  @$pb.TagNumber(2)
  void clearBody() => $_clearField(2);

  /// At most 4; each in the poster's folder of the venture-media bucket.
  @$pb.TagNumber(3)
  $pb.PbList<Media> get media => $_getList(2);
}

class PostVentureUpdateResponse extends $pb.GeneratedMessage {
  factory PostVentureUpdateResponse({
    $core.String? updateId,
  }) {
    final result = PostVentureUpdateResponse._();
    if (updateId != null) result.updateId = updateId;
    return result;
  }

  PostVentureUpdateResponse._();

  factory PostVentureUpdateResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostVentureUpdateResponse()..mergeFromBuffer(data, registry);
  factory PostVentureUpdateResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostVentureUpdateResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PostVentureUpdateResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: PostVentureUpdateResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'updateId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostVentureUpdateResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostVentureUpdateResponse copyWith(
          void Function(PostVentureUpdateResponse) updates) =>
      super.copyWith((message) => updates(message as PostVentureUpdateResponse))
          as PostVentureUpdateResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PostVentureUpdateResponse() / PostVentureUpdateResponse.new instead')
  static PostVentureUpdateResponse create() => PostVentureUpdateResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      PostVentureUpdateResponse._();
  @$core.override
  PostVentureUpdateResponse createEmptyInstance() =>
      PostVentureUpdateResponse._();
  @$core.pragma('dart2js:noInline')
  static PostVentureUpdateResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PostVentureUpdateResponse>(
          PostVentureUpdateResponse.$_createMessage);
  static PostVentureUpdateResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get updateId => $_getSZ(0);
  @$pb.TagNumber(1)
  set updateId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUpdateId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUpdateId() => $_clearField(1);
}

class DeleteVentureUpdateRequest extends $pb.GeneratedMessage {
  factory DeleteVentureUpdateRequest({
    $core.String? updateId,
  }) {
    final result = DeleteVentureUpdateRequest._();
    if (updateId != null) result.updateId = updateId;
    return result;
  }

  DeleteVentureUpdateRequest._();

  factory DeleteVentureUpdateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteVentureUpdateRequest()..mergeFromBuffer(data, registry);
  factory DeleteVentureUpdateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteVentureUpdateRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteVentureUpdateRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: DeleteVentureUpdateRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'updateId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteVentureUpdateRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteVentureUpdateRequest copyWith(
          void Function(DeleteVentureUpdateRequest) updates) =>
      super.copyWith(
              (message) => updates(message as DeleteVentureUpdateRequest))
          as DeleteVentureUpdateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteVentureUpdateRequest() / DeleteVentureUpdateRequest.new instead')
  static DeleteVentureUpdateRequest create() => DeleteVentureUpdateRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeleteVentureUpdateRequest._();
  @$core.override
  DeleteVentureUpdateRequest createEmptyInstance() =>
      DeleteVentureUpdateRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteVentureUpdateRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteVentureUpdateRequest>(
          DeleteVentureUpdateRequest.$_createMessage);
  static DeleteVentureUpdateRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get updateId => $_getSZ(0);
  @$pb.TagNumber(1)
  set updateId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUpdateId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUpdateId() => $_clearField(1);
}

class DeleteVentureUpdateResponse extends $pb.GeneratedMessage {
  factory DeleteVentureUpdateResponse({
    $core.bool? deleted,
  }) {
    final result = DeleteVentureUpdateResponse._();
    if (deleted != null) result.deleted = deleted;
    return result;
  }

  DeleteVentureUpdateResponse._();

  factory DeleteVentureUpdateResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteVentureUpdateResponse()..mergeFromBuffer(data, registry);
  factory DeleteVentureUpdateResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteVentureUpdateResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteVentureUpdateResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: DeleteVentureUpdateResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'deleted')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteVentureUpdateResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteVentureUpdateResponse copyWith(
          void Function(DeleteVentureUpdateResponse) updates) =>
      super.copyWith(
              (message) => updates(message as DeleteVentureUpdateResponse))
          as DeleteVentureUpdateResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteVentureUpdateResponse() / DeleteVentureUpdateResponse.new instead')
  static DeleteVentureUpdateResponse create() =>
      DeleteVentureUpdateResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeleteVentureUpdateResponse._();
  @$core.override
  DeleteVentureUpdateResponse createEmptyInstance() =>
      DeleteVentureUpdateResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteVentureUpdateResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteVentureUpdateResponse>(
          DeleteVentureUpdateResponse.$_createMessage);
  static DeleteVentureUpdateResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get deleted => $_getBF(0);
  @$pb.TagNumber(1)
  set deleted($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeleted() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeleted() => $_clearField(1);
}

class LogContributionRequest extends $pb.GeneratedMessage {
  factory LogContributionRequest({
    $core.String? ventureId,
    $core.String? kind,
    $core.String? description,
    $core.String? evidenceUrl,
    $core.double? hours,
    $core.Iterable<$core.String>? skillIds,
  }) {
    final result = LogContributionRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    if (kind != null) result.kind = kind;
    if (description != null) result.description = description;
    if (evidenceUrl != null) result.evidenceUrl = evidenceUrl;
    if (hours != null) result.hours = hours;
    if (skillIds != null) result.skillIds.addAll(skillIds);
    return result;
  }

  LogContributionRequest._();

  factory LogContributionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogContributionRequest()..mergeFromBuffer(data, registry);
  factory LogContributionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogContributionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LogContributionRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: LogContributionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..aOS(2, _omitFieldNames ? '' : 'kind')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..aOS(4, _omitFieldNames ? '' : 'evidenceUrl')
    ..aD(5, _omitFieldNames ? '' : 'hours')
    ..pPS(6, _omitFieldNames ? '' : 'skillIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogContributionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogContributionRequest copyWith(
          void Function(LogContributionRequest) updates) =>
      super.copyWith((message) => updates(message as LogContributionRequest))
          as LogContributionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LogContributionRequest() / LogContributionRequest.new instead')
  static LogContributionRequest create() => LogContributionRequest._();
  static $pb.GeneratedMessage $_createMessage() => LogContributionRequest._();
  @$core.override
  LogContributionRequest createEmptyInstance() => LogContributionRequest._();
  @$core.pragma('dart2js:noInline')
  static LogContributionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LogContributionRequest>(
          LogContributionRequest.$_createMessage);
  static LogContributionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  /// code | design | research | docs | management | other
  @$pb.TagNumber(2)
  $core.String get kind => $_getSZ(1);
  @$pb.TagNumber(2)
  set kind($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasKind() => $_has(1);
  @$pb.TagNumber(2)
  void clearKind() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get description => $_getSZ(2);
  @$pb.TagNumber(3)
  set description($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDescription() => $_has(2);
  @$pb.TagNumber(3)
  void clearDescription() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get evidenceUrl => $_getSZ(3);
  @$pb.TagNumber(4)
  set evidenceUrl($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasEvidenceUrl() => $_has(3);
  @$pb.TagNumber(4)
  void clearEvidenceUrl() => $_clearField(4);

  /// 0 means none; up to 100.
  @$pb.TagNumber(5)
  $core.double get hours => $_getN(4);
  @$pb.TagNumber(5)
  set hours($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasHours() => $_has(4);
  @$pb.TagNumber(5)
  void clearHours() => $_clearField(5);

  /// Up to 3 of the venture's own skills.
  @$pb.TagNumber(6)
  $pb.PbList<$core.String> get skillIds => $_getList(5);
}

class LogContributionResponse extends $pb.GeneratedMessage {
  factory LogContributionResponse({
    $core.String? contributionId,
  }) {
    final result = LogContributionResponse._();
    if (contributionId != null) result.contributionId = contributionId;
    return result;
  }

  LogContributionResponse._();

  factory LogContributionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogContributionResponse()..mergeFromBuffer(data, registry);
  factory LogContributionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogContributionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LogContributionResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: LogContributionResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'contributionId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogContributionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogContributionResponse copyWith(
          void Function(LogContributionResponse) updates) =>
      super.copyWith((message) => updates(message as LogContributionResponse))
          as LogContributionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LogContributionResponse() / LogContributionResponse.new instead')
  static LogContributionResponse create() => LogContributionResponse._();
  static $pb.GeneratedMessage $_createMessage() => LogContributionResponse._();
  @$core.override
  LogContributionResponse createEmptyInstance() => LogContributionResponse._();
  @$core.pragma('dart2js:noInline')
  static LogContributionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LogContributionResponse>(
          LogContributionResponse.$_createMessage);
  static LogContributionResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get contributionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set contributionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasContributionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearContributionId() => $_clearField(1);
}

class CorrectContributionRequest extends $pb.GeneratedMessage {
  factory CorrectContributionRequest({
    $core.String? originalId,
    $core.String? kind,
    $core.String? description,
    $core.String? evidenceUrl,
    $core.double? hours,
    $core.Iterable<$core.String>? skillIds,
  }) {
    final result = CorrectContributionRequest._();
    if (originalId != null) result.originalId = originalId;
    if (kind != null) result.kind = kind;
    if (description != null) result.description = description;
    if (evidenceUrl != null) result.evidenceUrl = evidenceUrl;
    if (hours != null) result.hours = hours;
    if (skillIds != null) result.skillIds.addAll(skillIds);
    return result;
  }

  CorrectContributionRequest._();

  factory CorrectContributionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CorrectContributionRequest()..mergeFromBuffer(data, registry);
  factory CorrectContributionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CorrectContributionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CorrectContributionRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: CorrectContributionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'originalId')
    ..aOS(2, _omitFieldNames ? '' : 'kind')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..aOS(4, _omitFieldNames ? '' : 'evidenceUrl')
    ..aD(5, _omitFieldNames ? '' : 'hours')
    ..pPS(6, _omitFieldNames ? '' : 'skillIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CorrectContributionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CorrectContributionRequest copyWith(
          void Function(CorrectContributionRequest) updates) =>
      super.copyWith(
              (message) => updates(message as CorrectContributionRequest))
          as CorrectContributionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CorrectContributionRequest() / CorrectContributionRequest.new instead')
  static CorrectContributionRequest create() => CorrectContributionRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CorrectContributionRequest._();
  @$core.override
  CorrectContributionRequest createEmptyInstance() =>
      CorrectContributionRequest._();
  @$core.pragma('dart2js:noInline')
  static CorrectContributionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CorrectContributionRequest>(
          CorrectContributionRequest.$_createMessage);
  static CorrectContributionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get originalId => $_getSZ(0);
  @$pb.TagNumber(1)
  set originalId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOriginalId() => $_has(0);
  @$pb.TagNumber(1)
  void clearOriginalId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get kind => $_getSZ(1);
  @$pb.TagNumber(2)
  set kind($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasKind() => $_has(1);
  @$pb.TagNumber(2)
  void clearKind() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get description => $_getSZ(2);
  @$pb.TagNumber(3)
  set description($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDescription() => $_has(2);
  @$pb.TagNumber(3)
  void clearDescription() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get evidenceUrl => $_getSZ(3);
  @$pb.TagNumber(4)
  set evidenceUrl($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasEvidenceUrl() => $_has(3);
  @$pb.TagNumber(4)
  void clearEvidenceUrl() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.double get hours => $_getN(4);
  @$pb.TagNumber(5)
  set hours($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasHours() => $_has(4);
  @$pb.TagNumber(5)
  void clearHours() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<$core.String> get skillIds => $_getList(5);
}

class ConfirmContributionRequest extends $pb.GeneratedMessage {
  factory ConfirmContributionRequest({
    $core.String? contributionId,
  }) {
    final result = ConfirmContributionRequest._();
    if (contributionId != null) result.contributionId = contributionId;
    return result;
  }

  ConfirmContributionRequest._();

  factory ConfirmContributionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmContributionRequest()..mergeFromBuffer(data, registry);
  factory ConfirmContributionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmContributionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmContributionRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ConfirmContributionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'contributionId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmContributionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmContributionRequest copyWith(
          void Function(ConfirmContributionRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ConfirmContributionRequest))
          as ConfirmContributionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmContributionRequest() / ConfirmContributionRequest.new instead')
  static ConfirmContributionRequest create() => ConfirmContributionRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfirmContributionRequest._();
  @$core.override
  ConfirmContributionRequest createEmptyInstance() =>
      ConfirmContributionRequest._();
  @$core.pragma('dart2js:noInline')
  static ConfirmContributionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmContributionRequest>(
          ConfirmContributionRequest.$_createMessage);
  static ConfirmContributionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get contributionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set contributionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasContributionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearContributionId() => $_clearField(1);
}

class ConfirmContributionResponse extends $pb.GeneratedMessage {
  factory ConfirmContributionResponse({
    $core.bool? confirmed,
  }) {
    final result = ConfirmContributionResponse._();
    if (confirmed != null) result.confirmed = confirmed;
    return result;
  }

  ConfirmContributionResponse._();

  factory ConfirmContributionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmContributionResponse()..mergeFromBuffer(data, registry);
  factory ConfirmContributionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmContributionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmContributionResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ConfirmContributionResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'confirmed')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmContributionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmContributionResponse copyWith(
          void Function(ConfirmContributionResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ConfirmContributionResponse))
          as ConfirmContributionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmContributionResponse() / ConfirmContributionResponse.new instead')
  static ConfirmContributionResponse create() =>
      ConfirmContributionResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfirmContributionResponse._();
  @$core.override
  ConfirmContributionResponse createEmptyInstance() =>
      ConfirmContributionResponse._();
  @$core.pragma('dart2js:noInline')
  static ConfirmContributionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmContributionResponse>(
          ConfirmContributionResponse.$_createMessage);
  static ConfirmContributionResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get confirmed => $_getBF(0);
  @$pb.TagNumber(1)
  set confirmed($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasConfirmed() => $_has(0);
  @$pb.TagNumber(1)
  void clearConfirmed() => $_clearField(1);
}

class ContributionsRequest extends $pb.GeneratedMessage {
  factory ContributionsRequest({
    $core.String? ventureId,
  }) {
    final result = ContributionsRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    return result;
  }

  ContributionsRequest._();

  factory ContributionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ContributionsRequest()..mergeFromBuffer(data, registry);
  factory ContributionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ContributionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ContributionsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ContributionsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ContributionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ContributionsRequest copyWith(void Function(ContributionsRequest) updates) =>
      super.copyWith((message) => updates(message as ContributionsRequest))
          as ContributionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ContributionsRequest() / ContributionsRequest.new instead')
  static ContributionsRequest create() => ContributionsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ContributionsRequest._();
  @$core.override
  ContributionsRequest createEmptyInstance() => ContributionsRequest._();
  @$core.pragma('dart2js:noInline')
  static ContributionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ContributionsRequest>(
          ContributionsRequest.$_createMessage);
  static ContributionsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);
}

class Contribution extends $pb.GeneratedMessage {
  factory Contribution({
    $core.String? id,
    $core.String? ventureId,
    $core.String? userId,
    $core.String? currentId,
    $core.String? kind,
    $core.String? description,
    $core.String? evidenceUrl,
    $core.double? hours,
    $core.String? source,
    $core.String? commitSha,
    $core.String? createdAt,
    $core.String? correctedAt,
    $core.int? confirmations,
    $core.bool? verified,
    $core.bool? beforeVenture,
    $core.Iterable<$core.String>? skillIds,
    $core.String? aiAgent,
    $core.bool? confirmedByMe,
    $core.bool? byMember,
  }) {
    final result = Contribution._();
    if (id != null) result.id = id;
    if (ventureId != null) result.ventureId = ventureId;
    if (userId != null) result.userId = userId;
    if (currentId != null) result.currentId = currentId;
    if (kind != null) result.kind = kind;
    if (description != null) result.description = description;
    if (evidenceUrl != null) result.evidenceUrl = evidenceUrl;
    if (hours != null) result.hours = hours;
    if (source != null) result.source = source;
    if (commitSha != null) result.commitSha = commitSha;
    if (createdAt != null) result.createdAt = createdAt;
    if (correctedAt != null) result.correctedAt = correctedAt;
    if (confirmations != null) result.confirmations = confirmations;
    if (verified != null) result.verified = verified;
    if (beforeVenture != null) result.beforeVenture = beforeVenture;
    if (skillIds != null) result.skillIds.addAll(skillIds);
    if (aiAgent != null) result.aiAgent = aiAgent;
    if (confirmedByMe != null) result.confirmedByMe = confirmedByMe;
    if (byMember != null) result.byMember = byMember;
    return result;
  }

  Contribution._();

  factory Contribution.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Contribution()..mergeFromBuffer(data, registry);
  factory Contribution.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Contribution()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Contribution',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: Contribution.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'ventureId')
    ..aOS(3, _omitFieldNames ? '' : 'userId')
    ..aOS(4, _omitFieldNames ? '' : 'currentId')
    ..aOS(5, _omitFieldNames ? '' : 'kind')
    ..aOS(6, _omitFieldNames ? '' : 'description')
    ..aOS(7, _omitFieldNames ? '' : 'evidenceUrl')
    ..aD(8, _omitFieldNames ? '' : 'hours')
    ..aOS(9, _omitFieldNames ? '' : 'source')
    ..aOS(10, _omitFieldNames ? '' : 'commitSha')
    ..aOS(11, _omitFieldNames ? '' : 'createdAt')
    ..aOS(12, _omitFieldNames ? '' : 'correctedAt')
    ..aI(13, _omitFieldNames ? '' : 'confirmations')
    ..aOB(14, _omitFieldNames ? '' : 'verified')
    ..aOB(15, _omitFieldNames ? '' : 'beforeVenture')
    ..pPS(16, _omitFieldNames ? '' : 'skillIds')
    ..aOS(17, _omitFieldNames ? '' : 'aiAgent')
    ..aOB(18, _omitFieldNames ? '' : 'confirmedByMe')
    ..aOB(19, _omitFieldNames ? '' : 'byMember')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Contribution clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Contribution copyWith(void Function(Contribution) updates) =>
      super.copyWith((message) => updates(message as Contribution))
          as Contribution;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Contribution() / Contribution.new instead')
  static Contribution create() => Contribution._();
  static $pb.GeneratedMessage $_createMessage() => Contribution._();
  @$core.override
  Contribution createEmptyInstance() => Contribution._();
  @$core.pragma('dart2js:noInline')
  static Contribution getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Contribution>(
          Contribution.$_createMessage);
  static Contribution? _defaultInstance;

  /// The original entry's id; current_id is its newest correction (or itself).
  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get ventureId => $_getSZ(1);
  @$pb.TagNumber(2)
  set ventureId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasVentureId() => $_has(1);
  @$pb.TagNumber(2)
  void clearVentureId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get userId => $_getSZ(2);
  @$pb.TagNumber(3)
  set userId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUserId() => $_has(2);
  @$pb.TagNumber(3)
  void clearUserId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get currentId => $_getSZ(3);
  @$pb.TagNumber(4)
  set currentId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCurrentId() => $_has(3);
  @$pb.TagNumber(4)
  void clearCurrentId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get kind => $_getSZ(4);
  @$pb.TagNumber(5)
  set kind($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasKind() => $_has(4);
  @$pb.TagNumber(5)
  void clearKind() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get description => $_getSZ(5);
  @$pb.TagNumber(6)
  set description($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDescription() => $_has(5);
  @$pb.TagNumber(6)
  void clearDescription() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get evidenceUrl => $_getSZ(6);
  @$pb.TagNumber(7)
  set evidenceUrl($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasEvidenceUrl() => $_has(6);
  @$pb.TagNumber(7)
  void clearEvidenceUrl() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.double get hours => $_getN(7);
  @$pb.TagNumber(8)
  set hours($core.double value) => $_setDouble(7, value);
  @$pb.TagNumber(8)
  $core.bool hasHours() => $_has(7);
  @$pb.TagNumber(8)
  void clearHours() => $_clearField(8);

  /// manual | github
  @$pb.TagNumber(9)
  $core.String get source => $_getSZ(8);
  @$pb.TagNumber(9)
  set source($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasSource() => $_has(8);
  @$pb.TagNumber(9)
  void clearSource() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get commitSha => $_getSZ(9);
  @$pb.TagNumber(10)
  set commitSha($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasCommitSha() => $_has(9);
  @$pb.TagNumber(10)
  void clearCommitSha() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get createdAt => $_getSZ(10);
  @$pb.TagNumber(11)
  set createdAt($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasCreatedAt() => $_has(10);
  @$pb.TagNumber(11)
  void clearCreatedAt() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get correctedAt => $_getSZ(11);
  @$pb.TagNumber(12)
  set correctedAt($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasCorrectedAt() => $_has(11);
  @$pb.TagNumber(12)
  void clearCorrectedAt() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.int get confirmations => $_getIZ(12);
  @$pb.TagNumber(13)
  set confirmations($core.int value) => $_setSignedInt32(12, value);
  @$pb.TagNumber(13)
  $core.bool hasConfirmations() => $_has(12);
  @$pb.TagNumber(13)
  void clearConfirmations() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.bool get verified => $_getBF(13);
  @$pb.TagNumber(14)
  set verified($core.bool value) => $_setBool(13, value);
  @$pb.TagNumber(14)
  $core.bool hasVerified() => $_has(13);
  @$pb.TagNumber(14)
  void clearVerified() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.bool get beforeVenture => $_getBF(14);
  @$pb.TagNumber(15)
  set beforeVenture($core.bool value) => $_setBool(14, value);
  @$pb.TagNumber(15)
  $core.bool hasBeforeVenture() => $_has(14);
  @$pb.TagNumber(15)
  void clearBeforeVenture() => $_clearField(15);

  @$pb.TagNumber(16)
  $pb.PbList<$core.String> get skillIds => $_getList(15);

  @$pb.TagNumber(17)
  $core.String get aiAgent => $_getSZ(16);
  @$pb.TagNumber(17)
  set aiAgent($core.String value) => $_setString(16, value);
  @$pb.TagNumber(17)
  $core.bool hasAiAgent() => $_has(16);
  @$pb.TagNumber(17)
  void clearAiAgent() => $_clearField(17);

  /// The reader has confirmed the current text.
  @$pb.TagNumber(18)
  $core.bool get confirmedByMe => $_getBF(17);
  @$pb.TagNumber(18)
  set confirmedByMe($core.bool value) => $_setBool(17, value);
  @$pb.TagNumber(18)
  $core.bool hasConfirmedByMe() => $_has(17);
  @$pb.TagNumber(18)
  void clearConfirmedByMe() => $_clearField(18);

  /// The author is still on the team.
  @$pb.TagNumber(19)
  $core.bool get byMember => $_getBF(18);
  @$pb.TagNumber(19)
  set byMember($core.bool value) => $_setBool(18, value);
  @$pb.TagNumber(19)
  $core.bool hasByMember() => $_has(18);
  @$pb.TagNumber(19)
  void clearByMember() => $_clearField(19);
}

class ContributionsResponse extends $pb.GeneratedMessage {
  factory ContributionsResponse({
    $core.Iterable<Contribution>? contributions,
  }) {
    final result = ContributionsResponse._();
    if (contributions != null) result.contributions.addAll(contributions);
    return result;
  }

  ContributionsResponse._();

  factory ContributionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ContributionsResponse()..mergeFromBuffer(data, registry);
  factory ContributionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ContributionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ContributionsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ContributionsResponse.$_createMessage)
    ..pPM<Contribution>(1, _omitFieldNames ? '' : 'contributions',
        subBuilder: Contribution.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ContributionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ContributionsResponse copyWith(
          void Function(ContributionsResponse) updates) =>
      super.copyWith((message) => updates(message as ContributionsResponse))
          as ContributionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ContributionsResponse() / ContributionsResponse.new instead')
  static ContributionsResponse create() => ContributionsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ContributionsResponse._();
  @$core.override
  ContributionsResponse createEmptyInstance() => ContributionsResponse._();
  @$core.pragma('dart2js:noInline')
  static ContributionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ContributionsResponse>(
          ContributionsResponse.$_createMessage);
  static ContributionsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Contribution> get contributions => $_getList(0);
}

class VerifiedContributorsRequest extends $pb.GeneratedMessage {
  factory VerifiedContributorsRequest({
    $core.String? ventureId,
  }) {
    final result = VerifiedContributorsRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    return result;
  }

  VerifiedContributorsRequest._();

  factory VerifiedContributorsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifiedContributorsRequest()..mergeFromBuffer(data, registry);
  factory VerifiedContributorsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifiedContributorsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifiedContributorsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VerifiedContributorsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifiedContributorsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifiedContributorsRequest copyWith(
          void Function(VerifiedContributorsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as VerifiedContributorsRequest))
          as VerifiedContributorsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VerifiedContributorsRequest() / VerifiedContributorsRequest.new instead')
  static VerifiedContributorsRequest create() =>
      VerifiedContributorsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      VerifiedContributorsRequest._();
  @$core.override
  VerifiedContributorsRequest createEmptyInstance() =>
      VerifiedContributorsRequest._();
  @$core.pragma('dart2js:noInline')
  static VerifiedContributorsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VerifiedContributorsRequest>(
          VerifiedContributorsRequest.$_createMessage);
  static VerifiedContributorsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);
}

class VerifiedContributorsResponse extends $pb.GeneratedMessage {
  factory VerifiedContributorsResponse({
    $core.int? count,
  }) {
    final result = VerifiedContributorsResponse._();
    if (count != null) result.count = count;
    return result;
  }

  VerifiedContributorsResponse._();

  factory VerifiedContributorsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifiedContributorsResponse()..mergeFromBuffer(data, registry);
  factory VerifiedContributorsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifiedContributorsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifiedContributorsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VerifiedContributorsResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'count')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifiedContributorsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifiedContributorsResponse copyWith(
          void Function(VerifiedContributorsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as VerifiedContributorsResponse))
          as VerifiedContributorsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VerifiedContributorsResponse() / VerifiedContributorsResponse.new instead')
  static VerifiedContributorsResponse create() =>
      VerifiedContributorsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      VerifiedContributorsResponse._();
  @$core.override
  VerifiedContributorsResponse createEmptyInstance() =>
      VerifiedContributorsResponse._();
  @$core.pragma('dart2js:noInline')
  static VerifiedContributorsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VerifiedContributorsResponse>(
          VerifiedContributorsResponse.$_createMessage);
  static VerifiedContributorsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get count => $_getIZ(0);
  @$pb.TagNumber(1)
  set count($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCount() => $_has(0);
  @$pb.TagNumber(1)
  void clearCount() => $_clearField(1);
}

class ContributionSummaryRequest extends $pb.GeneratedMessage {
  factory ContributionSummaryRequest({
    $core.String? userId,
  }) {
    final result = ContributionSummaryRequest._();
    if (userId != null) result.userId = userId;
    return result;
  }

  ContributionSummaryRequest._();

  factory ContributionSummaryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ContributionSummaryRequest()..mergeFromBuffer(data, registry);
  factory ContributionSummaryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ContributionSummaryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ContributionSummaryRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ContributionSummaryRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ContributionSummaryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ContributionSummaryRequest copyWith(
          void Function(ContributionSummaryRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ContributionSummaryRequest))
          as ContributionSummaryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ContributionSummaryRequest() / ContributionSummaryRequest.new instead')
  static ContributionSummaryRequest create() => ContributionSummaryRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ContributionSummaryRequest._();
  @$core.override
  ContributionSummaryRequest createEmptyInstance() =>
      ContributionSummaryRequest._();
  @$core.pragma('dart2js:noInline')
  static ContributionSummaryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ContributionSummaryRequest>(
          ContributionSummaryRequest.$_createMessage);
  static ContributionSummaryRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class ContributionSummaryResponse_Entry extends $pb.GeneratedMessage {
  factory ContributionSummaryResponse_Entry({
    $core.String? ventureId,
    $core.int? entries,
    $core.int? verified,
  }) {
    final result = ContributionSummaryResponse_Entry._();
    if (ventureId != null) result.ventureId = ventureId;
    if (entries != null) result.entries = entries;
    if (verified != null) result.verified = verified;
    return result;
  }

  ContributionSummaryResponse_Entry._();

  factory ContributionSummaryResponse_Entry.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ContributionSummaryResponse_Entry()..mergeFromBuffer(data, registry);
  factory ContributionSummaryResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ContributionSummaryResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ContributionSummaryResponse.Entry',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ContributionSummaryResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..aI(2, _omitFieldNames ? '' : 'entries')
    ..aI(3, _omitFieldNames ? '' : 'verified')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ContributionSummaryResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ContributionSummaryResponse_Entry copyWith(
          void Function(ContributionSummaryResponse_Entry) updates) =>
      super.copyWith((message) =>
              updates(message as ContributionSummaryResponse_Entry))
          as ContributionSummaryResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ContributionSummaryResponse_Entry() / ContributionSummaryResponse_Entry.new instead')
  static ContributionSummaryResponse_Entry create() =>
      ContributionSummaryResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      ContributionSummaryResponse_Entry._();
  @$core.override
  ContributionSummaryResponse_Entry createEmptyInstance() =>
      ContributionSummaryResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static ContributionSummaryResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ContributionSummaryResponse_Entry>(
          ContributionSummaryResponse_Entry.$_createMessage);
  static ContributionSummaryResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get entries => $_getIZ(1);
  @$pb.TagNumber(2)
  set entries($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEntries() => $_has(1);
  @$pb.TagNumber(2)
  void clearEntries() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get verified => $_getIZ(2);
  @$pb.TagNumber(3)
  set verified($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasVerified() => $_has(2);
  @$pb.TagNumber(3)
  void clearVerified() => $_clearField(3);
}

class ContributionSummaryResponse extends $pb.GeneratedMessage {
  factory ContributionSummaryResponse({
    $core.Iterable<ContributionSummaryResponse_Entry>? ventures,
  }) {
    final result = ContributionSummaryResponse._();
    if (ventures != null) result.ventures.addAll(ventures);
    return result;
  }

  ContributionSummaryResponse._();

  factory ContributionSummaryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ContributionSummaryResponse()..mergeFromBuffer(data, registry);
  factory ContributionSummaryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ContributionSummaryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ContributionSummaryResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ContributionSummaryResponse.$_createMessage)
    ..pPM<ContributionSummaryResponse_Entry>(
        1, _omitFieldNames ? '' : 'ventures',
        subBuilder: ContributionSummaryResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ContributionSummaryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ContributionSummaryResponse copyWith(
          void Function(ContributionSummaryResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ContributionSummaryResponse))
          as ContributionSummaryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ContributionSummaryResponse() / ContributionSummaryResponse.new instead')
  static ContributionSummaryResponse create() =>
      ContributionSummaryResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ContributionSummaryResponse._();
  @$core.override
  ContributionSummaryResponse createEmptyInstance() =>
      ContributionSummaryResponse._();
  @$core.pragma('dart2js:noInline')
  static ContributionSummaryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ContributionSummaryResponse>(
          ContributionSummaryResponse.$_createMessage);
  static ContributionSummaryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ContributionSummaryResponse_Entry> get ventures => $_getList(0);
}

class VentureCardsRequest extends $pb.GeneratedMessage {
  factory VentureCardsRequest({
    $core.String? viewerId,
    $core.Iterable<$core.String>? ventureIds,
  }) {
    final result = VentureCardsRequest._();
    if (viewerId != null) result.viewerId = viewerId;
    if (ventureIds != null) result.ventureIds.addAll(ventureIds);
    return result;
  }

  VentureCardsRequest._();

  factory VentureCardsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureCardsRequest()..mergeFromBuffer(data, registry);
  factory VentureCardsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureCardsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VentureCardsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VentureCardsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'viewerId')
    ..pPS(2, _omitFieldNames ? '' : 'ventureIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureCardsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureCardsRequest copyWith(void Function(VentureCardsRequest) updates) =>
      super.copyWith((message) => updates(message as VentureCardsRequest))
          as VentureCardsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use VentureCardsRequest() / VentureCardsRequest.new instead')
  static VentureCardsRequest create() => VentureCardsRequest._();
  static $pb.GeneratedMessage $_createMessage() => VentureCardsRequest._();
  @$core.override
  VentureCardsRequest createEmptyInstance() => VentureCardsRequest._();
  @$core.pragma('dart2js:noInline')
  static VentureCardsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VentureCardsRequest>(
          VentureCardsRequest.$_createMessage);
  static VentureCardsRequest? _defaultInstance;

  /// The reader; empty for none.
  @$pb.TagNumber(1)
  $core.String get viewerId => $_getSZ(0);
  @$pb.TagNumber(1)
  set viewerId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasViewerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearViewerId() => $_clearField(1);

  /// At most 200.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get ventureIds => $_getList(1);
}

class VentureCardsResponse_Role extends $pb.GeneratedMessage {
  factory VentureCardsResponse_Role({
    $core.String? title,
    $core.int? open,
  }) {
    final result = VentureCardsResponse_Role._();
    if (title != null) result.title = title;
    if (open != null) result.open = open;
    return result;
  }

  VentureCardsResponse_Role._();

  factory VentureCardsResponse_Role.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureCardsResponse_Role()..mergeFromBuffer(data, registry);
  factory VentureCardsResponse_Role.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureCardsResponse_Role()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VentureCardsResponse.Role',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VentureCardsResponse_Role.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'title')
    ..aI(2, _omitFieldNames ? '' : 'open')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureCardsResponse_Role clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureCardsResponse_Role copyWith(
          void Function(VentureCardsResponse_Role) updates) =>
      super.copyWith((message) => updates(message as VentureCardsResponse_Role))
          as VentureCardsResponse_Role;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VentureCardsResponse_Role() / VentureCardsResponse_Role.new instead')
  static VentureCardsResponse_Role create() => VentureCardsResponse_Role._();
  static $pb.GeneratedMessage $_createMessage() =>
      VentureCardsResponse_Role._();
  @$core.override
  VentureCardsResponse_Role createEmptyInstance() =>
      VentureCardsResponse_Role._();
  @$core.pragma('dart2js:noInline')
  static VentureCardsResponse_Role getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VentureCardsResponse_Role>(
          VentureCardsResponse_Role.$_createMessage);
  static VentureCardsResponse_Role? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get title => $_getSZ(0);
  @$pb.TagNumber(1)
  set title($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTitle() => $_has(0);
  @$pb.TagNumber(1)
  void clearTitle() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get open => $_getIZ(1);
  @$pb.TagNumber(2)
  set open($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOpen() => $_has(1);
  @$pb.TagNumber(2)
  void clearOpen() => $_clearField(2);
}

class VentureCardsResponse_Member extends $pb.GeneratedMessage {
  factory VentureCardsResponse_Member({
    $core.String? userId,
    $core.bool? profileVisible,
  }) {
    final result = VentureCardsResponse_Member._();
    if (userId != null) result.userId = userId;
    if (profileVisible != null) result.profileVisible = profileVisible;
    return result;
  }

  VentureCardsResponse_Member._();

  factory VentureCardsResponse_Member.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureCardsResponse_Member()..mergeFromBuffer(data, registry);
  factory VentureCardsResponse_Member.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureCardsResponse_Member()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VentureCardsResponse.Member',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VentureCardsResponse_Member.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOB(2, _omitFieldNames ? '' : 'profileVisible')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureCardsResponse_Member clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureCardsResponse_Member copyWith(
          void Function(VentureCardsResponse_Member) updates) =>
      super.copyWith(
              (message) => updates(message as VentureCardsResponse_Member))
          as VentureCardsResponse_Member;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VentureCardsResponse_Member() / VentureCardsResponse_Member.new instead')
  static VentureCardsResponse_Member create() =>
      VentureCardsResponse_Member._();
  static $pb.GeneratedMessage $_createMessage() =>
      VentureCardsResponse_Member._();
  @$core.override
  VentureCardsResponse_Member createEmptyInstance() =>
      VentureCardsResponse_Member._();
  @$core.pragma('dart2js:noInline')
  static VentureCardsResponse_Member getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VentureCardsResponse_Member>(
          VentureCardsResponse_Member.$_createMessage);
  static VentureCardsResponse_Member? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  /// Whether the reader may open this member's profile.
  @$pb.TagNumber(2)
  $core.bool get profileVisible => $_getBF(1);
  @$pb.TagNumber(2)
  set profileVisible($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasProfileVisible() => $_has(1);
  @$pb.TagNumber(2)
  void clearProfileVisible() => $_clearField(2);
}

class VentureCardsResponse_Card extends $pb.GeneratedMessage {
  factory VentureCardsResponse_Card({
    $core.String? id,
    $core.String? title,
    $core.String? type,
    $core.String? status,
    $core.String? visibility,
    $core.int? members,
    $core.int? teamSize,
    $core.bool? isMember,
    $core.String? myApplication,
    $core.Iterable<VentureCardsResponse_Role>? roles,
    $core.Iterable<VentureCardsResponse_Member>? team,
  }) {
    final result = VentureCardsResponse_Card._();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (type != null) result.type = type;
    if (status != null) result.status = status;
    if (visibility != null) result.visibility = visibility;
    if (members != null) result.members = members;
    if (teamSize != null) result.teamSize = teamSize;
    if (isMember != null) result.isMember = isMember;
    if (myApplication != null) result.myApplication = myApplication;
    if (roles != null) result.roles.addAll(roles);
    if (team != null) result.team.addAll(team);
    return result;
  }

  VentureCardsResponse_Card._();

  factory VentureCardsResponse_Card.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureCardsResponse_Card()..mergeFromBuffer(data, registry);
  factory VentureCardsResponse_Card.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureCardsResponse_Card()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VentureCardsResponse.Card',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VentureCardsResponse_Card.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'type')
    ..aOS(4, _omitFieldNames ? '' : 'status')
    ..aOS(5, _omitFieldNames ? '' : 'visibility')
    ..aI(6, _omitFieldNames ? '' : 'members')
    ..aI(7, _omitFieldNames ? '' : 'teamSize')
    ..aOB(8, _omitFieldNames ? '' : 'isMember')
    ..aOS(9, _omitFieldNames ? '' : 'myApplication')
    ..pPM<VentureCardsResponse_Role>(10, _omitFieldNames ? '' : 'roles',
        subBuilder: VentureCardsResponse_Role.$_createMessage)
    ..pPM<VentureCardsResponse_Member>(11, _omitFieldNames ? '' : 'team',
        subBuilder: VentureCardsResponse_Member.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureCardsResponse_Card clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureCardsResponse_Card copyWith(
          void Function(VentureCardsResponse_Card) updates) =>
      super.copyWith((message) => updates(message as VentureCardsResponse_Card))
          as VentureCardsResponse_Card;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VentureCardsResponse_Card() / VentureCardsResponse_Card.new instead')
  static VentureCardsResponse_Card create() => VentureCardsResponse_Card._();
  static $pb.GeneratedMessage $_createMessage() =>
      VentureCardsResponse_Card._();
  @$core.override
  VentureCardsResponse_Card createEmptyInstance() =>
      VentureCardsResponse_Card._();
  @$core.pragma('dart2js:noInline')
  static VentureCardsResponse_Card getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VentureCardsResponse_Card>(
          VentureCardsResponse_Card.$_createMessage);
  static VentureCardsResponse_Card? _defaultInstance;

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
  $core.String get type => $_getSZ(2);
  @$pb.TagNumber(3)
  set type($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasType() => $_has(2);
  @$pb.TagNumber(3)
  void clearType() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get status => $_getSZ(3);
  @$pb.TagNumber(4)
  set status($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasStatus() => $_has(3);
  @$pb.TagNumber(4)
  void clearStatus() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get visibility => $_getSZ(4);
  @$pb.TagNumber(5)
  set visibility($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasVisibility() => $_has(4);
  @$pb.TagNumber(5)
  void clearVisibility() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get members => $_getIZ(5);
  @$pb.TagNumber(6)
  set members($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasMembers() => $_has(5);
  @$pb.TagNumber(6)
  void clearMembers() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get teamSize => $_getIZ(6);
  @$pb.TagNumber(7)
  set teamSize($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasTeamSize() => $_has(6);
  @$pb.TagNumber(7)
  void clearTeamSize() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.bool get isMember => $_getBF(7);
  @$pb.TagNumber(8)
  set isMember($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasIsMember() => $_has(7);
  @$pb.TagNumber(8)
  void clearIsMember() => $_clearField(8);

  /// The reader's newest application status, or empty.
  @$pb.TagNumber(9)
  $core.String get myApplication => $_getSZ(8);
  @$pb.TagNumber(9)
  set myApplication($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasMyApplication() => $_has(8);
  @$pb.TagNumber(9)
  void clearMyApplication() => $_clearField(9);

  @$pb.TagNumber(10)
  $pb.PbList<VentureCardsResponse_Role> get roles => $_getList(9);

  /// Owner first, then by joining; members blocked with the reader left out.
  @$pb.TagNumber(11)
  $pb.PbList<VentureCardsResponse_Member> get team => $_getList(10);
}

class VentureCardsResponse extends $pb.GeneratedMessage {
  factory VentureCardsResponse({
    $core.Iterable<VentureCardsResponse_Card>? cards,
  }) {
    final result = VentureCardsResponse._();
    if (cards != null) result.cards.addAll(cards);
    return result;
  }

  VentureCardsResponse._();

  factory VentureCardsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureCardsResponse()..mergeFromBuffer(data, registry);
  factory VentureCardsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureCardsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VentureCardsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VentureCardsResponse.$_createMessage)
    ..pPM<VentureCardsResponse_Card>(1, _omitFieldNames ? '' : 'cards',
        subBuilder: VentureCardsResponse_Card.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureCardsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureCardsResponse copyWith(void Function(VentureCardsResponse) updates) =>
      super.copyWith((message) => updates(message as VentureCardsResponse))
          as VentureCardsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VentureCardsResponse() / VentureCardsResponse.new instead')
  static VentureCardsResponse create() => VentureCardsResponse._();
  static $pb.GeneratedMessage $_createMessage() => VentureCardsResponse._();
  @$core.override
  VentureCardsResponse createEmptyInstance() => VentureCardsResponse._();
  @$core.pragma('dart2js:noInline')
  static VentureCardsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VentureCardsResponse>(
          VentureCardsResponse.$_createMessage);
  static VentureCardsResponse? _defaultInstance;

  /// Only the ventures the reader may see.
  @$pb.TagNumber(1)
  $pb.PbList<VentureCardsResponse_Card> get cards => $_getList(0);
}

class VentureTitlesRequest extends $pb.GeneratedMessage {
  factory VentureTitlesRequest({
    $core.Iterable<$core.String>? ventureIds,
  }) {
    final result = VentureTitlesRequest._();
    if (ventureIds != null) result.ventureIds.addAll(ventureIds);
    return result;
  }

  VentureTitlesRequest._();

  factory VentureTitlesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureTitlesRequest()..mergeFromBuffer(data, registry);
  factory VentureTitlesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureTitlesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VentureTitlesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VentureTitlesRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'ventureIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureTitlesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureTitlesRequest copyWith(void Function(VentureTitlesRequest) updates) =>
      super.copyWith((message) => updates(message as VentureTitlesRequest))
          as VentureTitlesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VentureTitlesRequest() / VentureTitlesRequest.new instead')
  static VentureTitlesRequest create() => VentureTitlesRequest._();
  static $pb.GeneratedMessage $_createMessage() => VentureTitlesRequest._();
  @$core.override
  VentureTitlesRequest createEmptyInstance() => VentureTitlesRequest._();
  @$core.pragma('dart2js:noInline')
  static VentureTitlesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VentureTitlesRequest>(
          VentureTitlesRequest.$_createMessage);
  static VentureTitlesRequest? _defaultInstance;

  /// At most 500.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get ventureIds => $_getList(0);
}

class VentureTitlesResponse_Entry extends $pb.GeneratedMessage {
  factory VentureTitlesResponse_Entry({
    $core.String? ventureId,
    $core.String? title,
  }) {
    final result = VentureTitlesResponse_Entry._();
    if (ventureId != null) result.ventureId = ventureId;
    if (title != null) result.title = title;
    return result;
  }

  VentureTitlesResponse_Entry._();

  factory VentureTitlesResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureTitlesResponse_Entry()..mergeFromBuffer(data, registry);
  factory VentureTitlesResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureTitlesResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VentureTitlesResponse.Entry',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VentureTitlesResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureTitlesResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureTitlesResponse_Entry copyWith(
          void Function(VentureTitlesResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as VentureTitlesResponse_Entry))
          as VentureTitlesResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VentureTitlesResponse_Entry() / VentureTitlesResponse_Entry.new instead')
  static VentureTitlesResponse_Entry create() =>
      VentureTitlesResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      VentureTitlesResponse_Entry._();
  @$core.override
  VentureTitlesResponse_Entry createEmptyInstance() =>
      VentureTitlesResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static VentureTitlesResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VentureTitlesResponse_Entry>(
          VentureTitlesResponse_Entry.$_createMessage);
  static VentureTitlesResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);
}

class VentureTitlesResponse extends $pb.GeneratedMessage {
  factory VentureTitlesResponse({
    $core.Iterable<VentureTitlesResponse_Entry>? ventures,
  }) {
    final result = VentureTitlesResponse._();
    if (ventures != null) result.ventures.addAll(ventures);
    return result;
  }

  VentureTitlesResponse._();

  factory VentureTitlesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureTitlesResponse()..mergeFromBuffer(data, registry);
  factory VentureTitlesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureTitlesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VentureTitlesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VentureTitlesResponse.$_createMessage)
    ..pPM<VentureTitlesResponse_Entry>(1, _omitFieldNames ? '' : 'ventures',
        subBuilder: VentureTitlesResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureTitlesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureTitlesResponse copyWith(
          void Function(VentureTitlesResponse) updates) =>
      super.copyWith((message) => updates(message as VentureTitlesResponse))
          as VentureTitlesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VentureTitlesResponse() / VentureTitlesResponse.new instead')
  static VentureTitlesResponse create() => VentureTitlesResponse._();
  static $pb.GeneratedMessage $_createMessage() => VentureTitlesResponse._();
  @$core.override
  VentureTitlesResponse createEmptyInstance() => VentureTitlesResponse._();
  @$core.pragma('dart2js:noInline')
  static VentureTitlesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VentureTitlesResponse>(
          VentureTitlesResponse.$_createMessage);
  static VentureTitlesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<VentureTitlesResponse_Entry> get ventures => $_getList(0);
}

class ConnectGithubRequest extends $pb.GeneratedMessage {
  factory ConnectGithubRequest({
    $core.String? code,
    $fixnum.Int64? installationId,
  }) {
    final result = ConnectGithubRequest._();
    if (code != null) result.code = code;
    if (installationId != null) result.installationId = installationId;
    return result;
  }

  ConnectGithubRequest._();

  factory ConnectGithubRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectGithubRequest()..mergeFromBuffer(data, registry);
  factory ConnectGithubRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectGithubRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConnectGithubRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ConnectGithubRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..aInt64(2, _omitFieldNames ? '' : 'installationId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectGithubRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectGithubRequest copyWith(void Function(ConnectGithubRequest) updates) =>
      super.copyWith((message) => updates(message as ConnectGithubRequest))
          as ConnectGithubRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConnectGithubRequest() / ConnectGithubRequest.new instead')
  static ConnectGithubRequest create() => ConnectGithubRequest._();
  static $pb.GeneratedMessage $_createMessage() => ConnectGithubRequest._();
  @$core.override
  ConnectGithubRequest createEmptyInstance() => ConnectGithubRequest._();
  @$core.pragma('dart2js:noInline')
  static ConnectGithubRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConnectGithubRequest>(
          ConnectGithubRequest.$_createMessage);
  static ConnectGithubRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  /// 0 when GitHub sent none.
  @$pb.TagNumber(2)
  $fixnum.Int64 get installationId => $_getI64(1);
  @$pb.TagNumber(2)
  set installationId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasInstallationId() => $_has(1);
  @$pb.TagNumber(2)
  void clearInstallationId() => $_clearField(2);
}

class ConnectGithubResponse extends $pb.GeneratedMessage {
  factory ConnectGithubResponse({
    $core.String? status,
  }) {
    final result = ConnectGithubResponse._();
    if (status != null) result.status = status;
    return result;
  }

  ConnectGithubResponse._();

  factory ConnectGithubResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectGithubResponse()..mergeFromBuffer(data, registry);
  factory ConnectGithubResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectGithubResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConnectGithubResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ConnectGithubResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectGithubResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectGithubResponse copyWith(
          void Function(ConnectGithubResponse) updates) =>
      super.copyWith((message) => updates(message as ConnectGithubResponse))
          as ConnectGithubResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConnectGithubResponse() / ConnectGithubResponse.new instead')
  static ConnectGithubResponse create() => ConnectGithubResponse._();
  static $pb.GeneratedMessage $_createMessage() => ConnectGithubResponse._();
  @$core.override
  ConnectGithubResponse createEmptyInstance() => ConnectGithubResponse._();
  @$core.pragma('dart2js:noInline')
  static ConnectGithubResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConnectGithubResponse>(
          ConnectGithubResponse.$_createMessage);
  static ConnectGithubResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

class DisconnectGithubRequest extends $pb.GeneratedMessage {
  factory DisconnectGithubRequest() => DisconnectGithubRequest._();

  DisconnectGithubRequest._();

  factory DisconnectGithubRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisconnectGithubRequest()..mergeFromBuffer(data, registry);
  factory DisconnectGithubRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisconnectGithubRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DisconnectGithubRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: DisconnectGithubRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisconnectGithubRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisconnectGithubRequest copyWith(
          void Function(DisconnectGithubRequest) updates) =>
      super.copyWith((message) => updates(message as DisconnectGithubRequest))
          as DisconnectGithubRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DisconnectGithubRequest() / DisconnectGithubRequest.new instead')
  static DisconnectGithubRequest create() => DisconnectGithubRequest._();
  static $pb.GeneratedMessage $_createMessage() => DisconnectGithubRequest._();
  @$core.override
  DisconnectGithubRequest createEmptyInstance() => DisconnectGithubRequest._();
  @$core.pragma('dart2js:noInline')
  static DisconnectGithubRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DisconnectGithubRequest>(
          DisconnectGithubRequest.$_createMessage);
  static DisconnectGithubRequest? _defaultInstance;
}

class DisconnectGithubResponse extends $pb.GeneratedMessage {
  factory DisconnectGithubResponse({
    $core.bool? disconnected,
  }) {
    final result = DisconnectGithubResponse._();
    if (disconnected != null) result.disconnected = disconnected;
    return result;
  }

  DisconnectGithubResponse._();

  factory DisconnectGithubResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisconnectGithubResponse()..mergeFromBuffer(data, registry);
  factory DisconnectGithubResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisconnectGithubResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DisconnectGithubResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: DisconnectGithubResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'disconnected')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisconnectGithubResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisconnectGithubResponse copyWith(
          void Function(DisconnectGithubResponse) updates) =>
      super.copyWith((message) => updates(message as DisconnectGithubResponse))
          as DisconnectGithubResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DisconnectGithubResponse() / DisconnectGithubResponse.new instead')
  static DisconnectGithubResponse create() => DisconnectGithubResponse._();
  static $pb.GeneratedMessage $_createMessage() => DisconnectGithubResponse._();
  @$core.override
  DisconnectGithubResponse createEmptyInstance() =>
      DisconnectGithubResponse._();
  @$core.pragma('dart2js:noInline')
  static DisconnectGithubResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DisconnectGithubResponse>(
          DisconnectGithubResponse.$_createMessage);
  static DisconnectGithubResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get disconnected => $_getBF(0);
  @$pb.TagNumber(1)
  set disconnected($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDisconnected() => $_has(0);
  @$pb.TagNumber(1)
  void clearDisconnected() => $_clearField(1);
}

class RequestGithubResyncRequest extends $pb.GeneratedMessage {
  factory RequestGithubResyncRequest() => RequestGithubResyncRequest._();

  RequestGithubResyncRequest._();

  factory RequestGithubResyncRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestGithubResyncRequest()..mergeFromBuffer(data, registry);
  factory RequestGithubResyncRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestGithubResyncRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestGithubResyncRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: RequestGithubResyncRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestGithubResyncRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestGithubResyncRequest copyWith(
          void Function(RequestGithubResyncRequest) updates) =>
      super.copyWith(
              (message) => updates(message as RequestGithubResyncRequest))
          as RequestGithubResyncRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RequestGithubResyncRequest() / RequestGithubResyncRequest.new instead')
  static RequestGithubResyncRequest create() => RequestGithubResyncRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      RequestGithubResyncRequest._();
  @$core.override
  RequestGithubResyncRequest createEmptyInstance() =>
      RequestGithubResyncRequest._();
  @$core.pragma('dart2js:noInline')
  static RequestGithubResyncRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestGithubResyncRequest>(
          RequestGithubResyncRequest.$_createMessage);
  static RequestGithubResyncRequest? _defaultInstance;
}

class RequestGithubResyncResponse extends $pb.GeneratedMessage {
  factory RequestGithubResyncResponse({
    $core.bool? started,
  }) {
    final result = RequestGithubResyncResponse._();
    if (started != null) result.started = started;
    return result;
  }

  RequestGithubResyncResponse._();

  factory RequestGithubResyncResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestGithubResyncResponse()..mergeFromBuffer(data, registry);
  factory RequestGithubResyncResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestGithubResyncResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestGithubResyncResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: RequestGithubResyncResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'started')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestGithubResyncResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestGithubResyncResponse copyWith(
          void Function(RequestGithubResyncResponse) updates) =>
      super.copyWith(
              (message) => updates(message as RequestGithubResyncResponse))
          as RequestGithubResyncResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RequestGithubResyncResponse() / RequestGithubResyncResponse.new instead')
  static RequestGithubResyncResponse create() =>
      RequestGithubResyncResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RequestGithubResyncResponse._();
  @$core.override
  RequestGithubResyncResponse createEmptyInstance() =>
      RequestGithubResyncResponse._();
  @$core.pragma('dart2js:noInline')
  static RequestGithubResyncResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestGithubResyncResponse>(
          RequestGithubResyncResponse.$_createMessage);
  static RequestGithubResyncResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get started => $_getBF(0);
  @$pb.TagNumber(1)
  set started($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStarted() => $_has(0);
  @$pb.TagNumber(1)
  void clearStarted() => $_clearField(1);
}

class SetRepoExcludedRequest extends $pb.GeneratedMessage {
  factory SetRepoExcludedRequest({
    $fixnum.Int64? repoId,
    $core.bool? excluded,
  }) {
    final result = SetRepoExcludedRequest._();
    if (repoId != null) result.repoId = repoId;
    if (excluded != null) result.excluded = excluded;
    return result;
  }

  SetRepoExcludedRequest._();

  factory SetRepoExcludedRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetRepoExcludedRequest()..mergeFromBuffer(data, registry);
  factory SetRepoExcludedRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetRepoExcludedRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetRepoExcludedRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SetRepoExcludedRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'repoId')
    ..aOB(2, _omitFieldNames ? '' : 'excluded')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetRepoExcludedRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetRepoExcludedRequest copyWith(
          void Function(SetRepoExcludedRequest) updates) =>
      super.copyWith((message) => updates(message as SetRepoExcludedRequest))
          as SetRepoExcludedRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetRepoExcludedRequest() / SetRepoExcludedRequest.new instead')
  static SetRepoExcludedRequest create() => SetRepoExcludedRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetRepoExcludedRequest._();
  @$core.override
  SetRepoExcludedRequest createEmptyInstance() => SetRepoExcludedRequest._();
  @$core.pragma('dart2js:noInline')
  static SetRepoExcludedRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetRepoExcludedRequest>(
          SetRepoExcludedRequest.$_createMessage);
  static SetRepoExcludedRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get repoId => $_getI64(0);
  @$pb.TagNumber(1)
  set repoId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRepoId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRepoId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get excluded => $_getBF(1);
  @$pb.TagNumber(2)
  set excluded($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasExcluded() => $_has(1);
  @$pb.TagNumber(2)
  void clearExcluded() => $_clearField(2);
}

class SetRepoExcludedResponse extends $pb.GeneratedMessage {
  factory SetRepoExcludedResponse() => SetRepoExcludedResponse._();

  SetRepoExcludedResponse._();

  factory SetRepoExcludedResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetRepoExcludedResponse()..mergeFromBuffer(data, registry);
  factory SetRepoExcludedResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetRepoExcludedResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetRepoExcludedResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SetRepoExcludedResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetRepoExcludedResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetRepoExcludedResponse copyWith(
          void Function(SetRepoExcludedResponse) updates) =>
      super.copyWith((message) => updates(message as SetRepoExcludedResponse))
          as SetRepoExcludedResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetRepoExcludedResponse() / SetRepoExcludedResponse.new instead')
  static SetRepoExcludedResponse create() => SetRepoExcludedResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetRepoExcludedResponse._();
  @$core.override
  SetRepoExcludedResponse createEmptyInstance() => SetRepoExcludedResponse._();
  @$core.pragma('dart2js:noInline')
  static SetRepoExcludedResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetRepoExcludedResponse>(
          SetRepoExcludedResponse.$_createMessage);
  static SetRepoExcludedResponse? _defaultInstance;
}

class GithubOverviewRequest extends $pb.GeneratedMessage {
  factory GithubOverviewRequest({
    $core.bool? withRepos,
  }) {
    final result = GithubOverviewRequest._();
    if (withRepos != null) result.withRepos = withRepos;
    return result;
  }

  GithubOverviewRequest._();

  factory GithubOverviewRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GithubOverviewRequest()..mergeFromBuffer(data, registry);
  factory GithubOverviewRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GithubOverviewRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GithubOverviewRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: GithubOverviewRequest.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'withRepos')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GithubOverviewRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GithubOverviewRequest copyWith(
          void Function(GithubOverviewRequest) updates) =>
      super.copyWith((message) => updates(message as GithubOverviewRequest))
          as GithubOverviewRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GithubOverviewRequest() / GithubOverviewRequest.new instead')
  static GithubOverviewRequest create() => GithubOverviewRequest._();
  static $pb.GeneratedMessage $_createMessage() => GithubOverviewRequest._();
  @$core.override
  GithubOverviewRequest createEmptyInstance() => GithubOverviewRequest._();
  @$core.pragma('dart2js:noInline')
  static GithubOverviewRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GithubOverviewRequest>(
          GithubOverviewRequest.$_createMessage);
  static GithubOverviewRequest? _defaultInstance;

  /// False skips the repository list.
  @$pb.TagNumber(1)
  $core.bool get withRepos => $_getBF(0);
  @$pb.TagNumber(1)
  set withRepos($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWithRepos() => $_has(0);
  @$pb.TagNumber(1)
  void clearWithRepos() => $_clearField(1);
}

class GithubOverviewResponse_Repo extends $pb.GeneratedMessage {
  factory GithubOverviewResponse_Repo({
    $fixnum.Int64? repoId,
    $core.String? fullName,
    $core.bool? private,
    $core.String? kind,
    $core.bool? excluded,
    $core.String? harvestedAt,
  }) {
    final result = GithubOverviewResponse_Repo._();
    if (repoId != null) result.repoId = repoId;
    if (fullName != null) result.fullName = fullName;
    if (private != null) result.private = private;
    if (kind != null) result.kind = kind;
    if (excluded != null) result.excluded = excluded;
    if (harvestedAt != null) result.harvestedAt = harvestedAt;
    return result;
  }

  GithubOverviewResponse_Repo._();

  factory GithubOverviewResponse_Repo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GithubOverviewResponse_Repo()..mergeFromBuffer(data, registry);
  factory GithubOverviewResponse_Repo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GithubOverviewResponse_Repo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GithubOverviewResponse.Repo',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: GithubOverviewResponse_Repo.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'repoId')
    ..aOS(2, _omitFieldNames ? '' : 'fullName')
    ..aOB(3, _omitFieldNames ? '' : 'private')
    ..aOS(4, _omitFieldNames ? '' : 'kind')
    ..aOB(5, _omitFieldNames ? '' : 'excluded')
    ..aOS(6, _omitFieldNames ? '' : 'harvestedAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GithubOverviewResponse_Repo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GithubOverviewResponse_Repo copyWith(
          void Function(GithubOverviewResponse_Repo) updates) =>
      super.copyWith(
              (message) => updates(message as GithubOverviewResponse_Repo))
          as GithubOverviewResponse_Repo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GithubOverviewResponse_Repo() / GithubOverviewResponse_Repo.new instead')
  static GithubOverviewResponse_Repo create() =>
      GithubOverviewResponse_Repo._();
  static $pb.GeneratedMessage $_createMessage() =>
      GithubOverviewResponse_Repo._();
  @$core.override
  GithubOverviewResponse_Repo createEmptyInstance() =>
      GithubOverviewResponse_Repo._();
  @$core.pragma('dart2js:noInline')
  static GithubOverviewResponse_Repo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GithubOverviewResponse_Repo>(
          GithubOverviewResponse_Repo.$_createMessage);
  static GithubOverviewResponse_Repo? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get repoId => $_getI64(0);
  @$pb.TagNumber(1)
  set repoId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRepoId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRepoId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get fullName => $_getSZ(1);
  @$pb.TagNumber(2)
  set fullName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFullName() => $_has(1);
  @$pb.TagNumber(2)
  void clearFullName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get private => $_getBF(2);
  @$pb.TagNumber(3)
  set private($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPrivate() => $_has(2);
  @$pb.TagNumber(3)
  void clearPrivate() => $_clearField(3);

  /// owned | collaborator | fork | template; empty until classified.
  @$pb.TagNumber(4)
  $core.String get kind => $_getSZ(3);
  @$pb.TagNumber(4)
  set kind($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasKind() => $_has(3);
  @$pb.TagNumber(4)
  void clearKind() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get excluded => $_getBF(4);
  @$pb.TagNumber(5)
  set excluded($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasExcluded() => $_has(4);
  @$pb.TagNumber(5)
  void clearExcluded() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get harvestedAt => $_getSZ(5);
  @$pb.TagNumber(6)
  set harvestedAt($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasHarvestedAt() => $_has(5);
  @$pb.TagNumber(6)
  void clearHarvestedAt() => $_clearField(6);
}

class GithubOverviewResponse_Sync extends $pb.GeneratedMessage {
  factory GithubOverviewResponse_Sync({
    $core.String? status,
    $core.String? stage,
    $core.int? reposTotal,
    $core.int? reposDone,
    $core.int? commitsAnalysed,
    $core.int? skillsFound,
    $core.String? createdAt,
    $core.String? finishedAt,
  }) {
    final result = GithubOverviewResponse_Sync._();
    if (status != null) result.status = status;
    if (stage != null) result.stage = stage;
    if (reposTotal != null) result.reposTotal = reposTotal;
    if (reposDone != null) result.reposDone = reposDone;
    if (commitsAnalysed != null) result.commitsAnalysed = commitsAnalysed;
    if (skillsFound != null) result.skillsFound = skillsFound;
    if (createdAt != null) result.createdAt = createdAt;
    if (finishedAt != null) result.finishedAt = finishedAt;
    return result;
  }

  GithubOverviewResponse_Sync._();

  factory GithubOverviewResponse_Sync.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GithubOverviewResponse_Sync()..mergeFromBuffer(data, registry);
  factory GithubOverviewResponse_Sync.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GithubOverviewResponse_Sync()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GithubOverviewResponse.Sync',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: GithubOverviewResponse_Sync.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..aOS(2, _omitFieldNames ? '' : 'stage')
    ..aI(3, _omitFieldNames ? '' : 'reposTotal')
    ..aI(4, _omitFieldNames ? '' : 'reposDone')
    ..aI(5, _omitFieldNames ? '' : 'commitsAnalysed')
    ..aI(6, _omitFieldNames ? '' : 'skillsFound')
    ..aOS(7, _omitFieldNames ? '' : 'createdAt')
    ..aOS(8, _omitFieldNames ? '' : 'finishedAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GithubOverviewResponse_Sync clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GithubOverviewResponse_Sync copyWith(
          void Function(GithubOverviewResponse_Sync) updates) =>
      super.copyWith(
              (message) => updates(message as GithubOverviewResponse_Sync))
          as GithubOverviewResponse_Sync;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GithubOverviewResponse_Sync() / GithubOverviewResponse_Sync.new instead')
  static GithubOverviewResponse_Sync create() =>
      GithubOverviewResponse_Sync._();
  static $pb.GeneratedMessage $_createMessage() =>
      GithubOverviewResponse_Sync._();
  @$core.override
  GithubOverviewResponse_Sync createEmptyInstance() =>
      GithubOverviewResponse_Sync._();
  @$core.pragma('dart2js:noInline')
  static GithubOverviewResponse_Sync getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GithubOverviewResponse_Sync>(
          GithubOverviewResponse_Sync.$_createMessage);
  static GithubOverviewResponse_Sync? _defaultInstance;

  /// queued | running | done | failed | cancelled
  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get stage => $_getSZ(1);
  @$pb.TagNumber(2)
  set stage($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStage() => $_has(1);
  @$pb.TagNumber(2)
  void clearStage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get reposTotal => $_getIZ(2);
  @$pb.TagNumber(3)
  set reposTotal($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReposTotal() => $_has(2);
  @$pb.TagNumber(3)
  void clearReposTotal() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get reposDone => $_getIZ(3);
  @$pb.TagNumber(4)
  set reposDone($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasReposDone() => $_has(3);
  @$pb.TagNumber(4)
  void clearReposDone() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get commitsAnalysed => $_getIZ(4);
  @$pb.TagNumber(5)
  set commitsAnalysed($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCommitsAnalysed() => $_has(4);
  @$pb.TagNumber(5)
  void clearCommitsAnalysed() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get skillsFound => $_getIZ(5);
  @$pb.TagNumber(6)
  set skillsFound($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSkillsFound() => $_has(5);
  @$pb.TagNumber(6)
  void clearSkillsFound() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get createdAt => $_getSZ(6);
  @$pb.TagNumber(7)
  set createdAt($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCreatedAt() => $_has(6);
  @$pb.TagNumber(7)
  void clearCreatedAt() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get finishedAt => $_getSZ(7);
  @$pb.TagNumber(8)
  set finishedAt($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasFinishedAt() => $_has(7);
  @$pb.TagNumber(8)
  void clearFinishedAt() => $_clearField(8);
}

class GithubOverviewResponse extends $pb.GeneratedMessage {
  factory GithubOverviewResponse({
    $core.bool? connected,
    $core.String? login,
    $core.String? connectedAt,
    $core.String? revokedAt,
    GithubOverviewResponse_Sync? sync,
    $core.Iterable<GithubOverviewResponse_Repo>? repos,
  }) {
    final result = GithubOverviewResponse._();
    if (connected != null) result.connected = connected;
    if (login != null) result.login = login;
    if (connectedAt != null) result.connectedAt = connectedAt;
    if (revokedAt != null) result.revokedAt = revokedAt;
    if (sync != null) result.sync = sync;
    if (repos != null) result.repos.addAll(repos);
    return result;
  }

  GithubOverviewResponse._();

  factory GithubOverviewResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GithubOverviewResponse()..mergeFromBuffer(data, registry);
  factory GithubOverviewResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GithubOverviewResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GithubOverviewResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: GithubOverviewResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'connected')
    ..aOS(2, _omitFieldNames ? '' : 'login')
    ..aOS(3, _omitFieldNames ? '' : 'connectedAt')
    ..aOS(4, _omitFieldNames ? '' : 'revokedAt')
    ..aOM<GithubOverviewResponse_Sync>(5, _omitFieldNames ? '' : 'sync',
        subBuilder: GithubOverviewResponse_Sync.$_createMessage)
    ..pPM<GithubOverviewResponse_Repo>(6, _omitFieldNames ? '' : 'repos',
        subBuilder: GithubOverviewResponse_Repo.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GithubOverviewResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GithubOverviewResponse copyWith(
          void Function(GithubOverviewResponse) updates) =>
      super.copyWith((message) => updates(message as GithubOverviewResponse))
          as GithubOverviewResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GithubOverviewResponse() / GithubOverviewResponse.new instead')
  static GithubOverviewResponse create() => GithubOverviewResponse._();
  static $pb.GeneratedMessage $_createMessage() => GithubOverviewResponse._();
  @$core.override
  GithubOverviewResponse createEmptyInstance() => GithubOverviewResponse._();
  @$core.pragma('dart2js:noInline')
  static GithubOverviewResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GithubOverviewResponse>(
          GithubOverviewResponse.$_createMessage);
  static GithubOverviewResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get connected => $_getBF(0);
  @$pb.TagNumber(1)
  set connected($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasConnected() => $_has(0);
  @$pb.TagNumber(1)
  void clearConnected() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get login => $_getSZ(1);
  @$pb.TagNumber(2)
  set login($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLogin() => $_has(1);
  @$pb.TagNumber(2)
  void clearLogin() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get connectedAt => $_getSZ(2);
  @$pb.TagNumber(3)
  set connectedAt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasConnectedAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearConnectedAt() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get revokedAt => $_getSZ(3);
  @$pb.TagNumber(4)
  set revokedAt($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRevokedAt() => $_has(3);
  @$pb.TagNumber(4)
  void clearRevokedAt() => $_clearField(4);

  @$pb.TagNumber(5)
  GithubOverviewResponse_Sync get sync => $_getN(4);
  @$pb.TagNumber(5)
  set sync(GithubOverviewResponse_Sync value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasSync() => $_has(4);
  @$pb.TagNumber(5)
  void clearSync() => $_clearField(5);
  @$pb.TagNumber(5)
  GithubOverviewResponse_Sync ensureSync() => $_ensure(4);

  @$pb.TagNumber(6)
  $pb.PbList<GithubOverviewResponse_Repo> get repos => $_getList(5);
}

class OwnerReposRequest extends $pb.GeneratedMessage {
  factory OwnerReposRequest() => OwnerReposRequest._();

  OwnerReposRequest._();

  factory OwnerReposRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OwnerReposRequest()..mergeFromBuffer(data, registry);
  factory OwnerReposRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OwnerReposRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OwnerReposRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OwnerReposRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OwnerReposRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OwnerReposRequest copyWith(void Function(OwnerReposRequest) updates) =>
      super.copyWith((message) => updates(message as OwnerReposRequest))
          as OwnerReposRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OwnerReposRequest() / OwnerReposRequest.new instead')
  static OwnerReposRequest create() => OwnerReposRequest._();
  static $pb.GeneratedMessage $_createMessage() => OwnerReposRequest._();
  @$core.override
  OwnerReposRequest createEmptyInstance() => OwnerReposRequest._();
  @$core.pragma('dart2js:noInline')
  static OwnerReposRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OwnerReposRequest>(
          OwnerReposRequest.$_createMessage);
  static OwnerReposRequest? _defaultInstance;
}

class OwnerReposResponse_Repo extends $pb.GeneratedMessage {
  factory OwnerReposResponse_Repo({
    $fixnum.Int64? repoId,
    $core.String? fullName,
  }) {
    final result = OwnerReposResponse_Repo._();
    if (repoId != null) result.repoId = repoId;
    if (fullName != null) result.fullName = fullName;
    return result;
  }

  OwnerReposResponse_Repo._();

  factory OwnerReposResponse_Repo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OwnerReposResponse_Repo()..mergeFromBuffer(data, registry);
  factory OwnerReposResponse_Repo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OwnerReposResponse_Repo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OwnerReposResponse.Repo',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OwnerReposResponse_Repo.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'repoId')
    ..aOS(2, _omitFieldNames ? '' : 'fullName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OwnerReposResponse_Repo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OwnerReposResponse_Repo copyWith(
          void Function(OwnerReposResponse_Repo) updates) =>
      super.copyWith((message) => updates(message as OwnerReposResponse_Repo))
          as OwnerReposResponse_Repo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OwnerReposResponse_Repo() / OwnerReposResponse_Repo.new instead')
  static OwnerReposResponse_Repo create() => OwnerReposResponse_Repo._();
  static $pb.GeneratedMessage $_createMessage() => OwnerReposResponse_Repo._();
  @$core.override
  OwnerReposResponse_Repo createEmptyInstance() => OwnerReposResponse_Repo._();
  @$core.pragma('dart2js:noInline')
  static OwnerReposResponse_Repo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OwnerReposResponse_Repo>(
          OwnerReposResponse_Repo.$_createMessage);
  static OwnerReposResponse_Repo? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get repoId => $_getI64(0);
  @$pb.TagNumber(1)
  set repoId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRepoId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRepoId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get fullName => $_getSZ(1);
  @$pb.TagNumber(2)
  set fullName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFullName() => $_has(1);
  @$pb.TagNumber(2)
  void clearFullName() => $_clearField(2);
}

class OwnerReposResponse extends $pb.GeneratedMessage {
  factory OwnerReposResponse({
    $core.Iterable<OwnerReposResponse_Repo>? repos,
  }) {
    final result = OwnerReposResponse._();
    if (repos != null) result.repos.addAll(repos);
    return result;
  }

  OwnerReposResponse._();

  factory OwnerReposResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OwnerReposResponse()..mergeFromBuffer(data, registry);
  factory OwnerReposResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OwnerReposResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OwnerReposResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OwnerReposResponse.$_createMessage)
    ..pPM<OwnerReposResponse_Repo>(1, _omitFieldNames ? '' : 'repos',
        subBuilder: OwnerReposResponse_Repo.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OwnerReposResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OwnerReposResponse copyWith(void Function(OwnerReposResponse) updates) =>
      super.copyWith((message) => updates(message as OwnerReposResponse))
          as OwnerReposResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OwnerReposResponse() / OwnerReposResponse.new instead')
  static OwnerReposResponse create() => OwnerReposResponse._();
  static $pb.GeneratedMessage $_createMessage() => OwnerReposResponse._();
  @$core.override
  OwnerReposResponse createEmptyInstance() => OwnerReposResponse._();
  @$core.pragma('dart2js:noInline')
  static OwnerReposResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OwnerReposResponse>(
          OwnerReposResponse.$_createMessage);
  static OwnerReposResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<OwnerReposResponse_Repo> get repos => $_getList(0);
}

class LinkVentureRepoRequest extends $pb.GeneratedMessage {
  factory LinkVentureRepoRequest({
    $core.String? ventureId,
    $fixnum.Int64? repoId,
  }) {
    final result = LinkVentureRepoRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    if (repoId != null) result.repoId = repoId;
    return result;
  }

  LinkVentureRepoRequest._();

  factory LinkVentureRepoRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LinkVentureRepoRequest()..mergeFromBuffer(data, registry);
  factory LinkVentureRepoRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LinkVentureRepoRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LinkVentureRepoRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: LinkVentureRepoRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..aInt64(2, _omitFieldNames ? '' : 'repoId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LinkVentureRepoRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LinkVentureRepoRequest copyWith(
          void Function(LinkVentureRepoRequest) updates) =>
      super.copyWith((message) => updates(message as LinkVentureRepoRequest))
          as LinkVentureRepoRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LinkVentureRepoRequest() / LinkVentureRepoRequest.new instead')
  static LinkVentureRepoRequest create() => LinkVentureRepoRequest._();
  static $pb.GeneratedMessage $_createMessage() => LinkVentureRepoRequest._();
  @$core.override
  LinkVentureRepoRequest createEmptyInstance() => LinkVentureRepoRequest._();
  @$core.pragma('dart2js:noInline')
  static LinkVentureRepoRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LinkVentureRepoRequest>(
          LinkVentureRepoRequest.$_createMessage);
  static LinkVentureRepoRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get repoId => $_getI64(1);
  @$pb.TagNumber(2)
  set repoId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRepoId() => $_has(1);
  @$pb.TagNumber(2)
  void clearRepoId() => $_clearField(2);
}

class LinkVentureRepoResponse extends $pb.GeneratedMessage {
  factory LinkVentureRepoResponse() => LinkVentureRepoResponse._();

  LinkVentureRepoResponse._();

  factory LinkVentureRepoResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LinkVentureRepoResponse()..mergeFromBuffer(data, registry);
  factory LinkVentureRepoResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LinkVentureRepoResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LinkVentureRepoResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: LinkVentureRepoResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LinkVentureRepoResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LinkVentureRepoResponse copyWith(
          void Function(LinkVentureRepoResponse) updates) =>
      super.copyWith((message) => updates(message as LinkVentureRepoResponse))
          as LinkVentureRepoResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LinkVentureRepoResponse() / LinkVentureRepoResponse.new instead')
  static LinkVentureRepoResponse create() => LinkVentureRepoResponse._();
  static $pb.GeneratedMessage $_createMessage() => LinkVentureRepoResponse._();
  @$core.override
  LinkVentureRepoResponse createEmptyInstance() => LinkVentureRepoResponse._();
  @$core.pragma('dart2js:noInline')
  static LinkVentureRepoResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LinkVentureRepoResponse>(
          LinkVentureRepoResponse.$_createMessage);
  static LinkVentureRepoResponse? _defaultInstance;
}

class RecordGithubWebhookRequest extends $pb.GeneratedMessage {
  factory RecordGithubWebhookRequest({
    $core.String? deliveryId,
    $core.String? event,
    $core.String? action,
    $fixnum.Int64? installationId,
    $core.String? payloadJson,
  }) {
    final result = RecordGithubWebhookRequest._();
    if (deliveryId != null) result.deliveryId = deliveryId;
    if (event != null) result.event = event;
    if (action != null) result.action = action;
    if (installationId != null) result.installationId = installationId;
    if (payloadJson != null) result.payloadJson = payloadJson;
    return result;
  }

  RecordGithubWebhookRequest._();

  factory RecordGithubWebhookRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordGithubWebhookRequest()..mergeFromBuffer(data, registry);
  factory RecordGithubWebhookRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordGithubWebhookRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordGithubWebhookRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: RecordGithubWebhookRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'deliveryId')
    ..aOS(2, _omitFieldNames ? '' : 'event')
    ..aOS(3, _omitFieldNames ? '' : 'action')
    ..aInt64(4, _omitFieldNames ? '' : 'installationId')
    ..aOS(5, _omitFieldNames ? '' : 'payloadJson')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordGithubWebhookRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordGithubWebhookRequest copyWith(
          void Function(RecordGithubWebhookRequest) updates) =>
      super.copyWith(
              (message) => updates(message as RecordGithubWebhookRequest))
          as RecordGithubWebhookRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordGithubWebhookRequest() / RecordGithubWebhookRequest.new instead')
  static RecordGithubWebhookRequest create() => RecordGithubWebhookRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      RecordGithubWebhookRequest._();
  @$core.override
  RecordGithubWebhookRequest createEmptyInstance() =>
      RecordGithubWebhookRequest._();
  @$core.pragma('dart2js:noInline')
  static RecordGithubWebhookRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordGithubWebhookRequest>(
          RecordGithubWebhookRequest.$_createMessage);
  static RecordGithubWebhookRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get deliveryId => $_getSZ(0);
  @$pb.TagNumber(1)
  set deliveryId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeliveryId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeliveryId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get event => $_getSZ(1);
  @$pb.TagNumber(2)
  set event($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEvent() => $_has(1);
  @$pb.TagNumber(2)
  void clearEvent() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get action => $_getSZ(2);
  @$pb.TagNumber(3)
  set action($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAction() => $_has(2);
  @$pb.TagNumber(3)
  void clearAction() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get installationId => $_getI64(3);
  @$pb.TagNumber(4)
  set installationId($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasInstallationId() => $_has(3);
  @$pb.TagNumber(4)
  void clearInstallationId() => $_clearField(4);

  /// The delivery's JSON body as web received it (trimmed to what the stages read).
  @$pb.TagNumber(5)
  $core.String get payloadJson => $_getSZ(4);
  @$pb.TagNumber(5)
  set payloadJson($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPayloadJson() => $_has(4);
  @$pb.TagNumber(5)
  void clearPayloadJson() => $_clearField(5);
}

class RecordGithubWebhookResponse extends $pb.GeneratedMessage {
  factory RecordGithubWebhookResponse({
    $core.bool? recorded,
  }) {
    final result = RecordGithubWebhookResponse._();
    if (recorded != null) result.recorded = recorded;
    return result;
  }

  RecordGithubWebhookResponse._();

  factory RecordGithubWebhookResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordGithubWebhookResponse()..mergeFromBuffer(data, registry);
  factory RecordGithubWebhookResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordGithubWebhookResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordGithubWebhookResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: RecordGithubWebhookResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'recorded')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordGithubWebhookResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordGithubWebhookResponse copyWith(
          void Function(RecordGithubWebhookResponse) updates) =>
      super.copyWith(
              (message) => updates(message as RecordGithubWebhookResponse))
          as RecordGithubWebhookResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RecordGithubWebhookResponse() / RecordGithubWebhookResponse.new instead')
  static RecordGithubWebhookResponse create() =>
      RecordGithubWebhookResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RecordGithubWebhookResponse._();
  @$core.override
  RecordGithubWebhookResponse createEmptyInstance() =>
      RecordGithubWebhookResponse._();
  @$core.pragma('dart2js:noInline')
  static RecordGithubWebhookResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordGithubWebhookResponse>(
          RecordGithubWebhookResponse.$_createMessage);
  static RecordGithubWebhookResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get recorded => $_getBF(0);
  @$pb.TagNumber(1)
  set recorded($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRecorded() => $_has(0);
  @$pb.TagNumber(1)
  void clearRecorded() => $_clearField(1);
}

class MySkillsRequest extends $pb.GeneratedMessage {
  factory MySkillsRequest() => MySkillsRequest._();

  MySkillsRequest._();

  factory MySkillsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySkillsRequest()..mergeFromBuffer(data, registry);
  factory MySkillsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySkillsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MySkillsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: MySkillsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySkillsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySkillsRequest copyWith(void Function(MySkillsRequest) updates) =>
      super.copyWith((message) => updates(message as MySkillsRequest))
          as MySkillsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MySkillsRequest() / MySkillsRequest.new instead')
  static MySkillsRequest create() => MySkillsRequest._();
  static $pb.GeneratedMessage $_createMessage() => MySkillsRequest._();
  @$core.override
  MySkillsRequest createEmptyInstance() => MySkillsRequest._();
  @$core.pragma('dart2js:noInline')
  static MySkillsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MySkillsRequest>(
          MySkillsRequest.$_createMessage);
  static MySkillsRequest? _defaultInstance;
}

class SkillLevel extends $pb.GeneratedMessage {
  factory SkillLevel({
    $core.String? skillId,
    $core.int? level,
    $core.int? activeDays,
    $core.int? lines,
    $core.int? hits,
    $core.int? repos,
    $core.String? lastUsedAt,
    $core.int? aiLines,
    $core.bool? peerVerified,
  }) {
    final result = SkillLevel._();
    if (skillId != null) result.skillId = skillId;
    if (level != null) result.level = level;
    if (activeDays != null) result.activeDays = activeDays;
    if (lines != null) result.lines = lines;
    if (hits != null) result.hits = hits;
    if (repos != null) result.repos = repos;
    if (lastUsedAt != null) result.lastUsedAt = lastUsedAt;
    if (aiLines != null) result.aiLines = aiLines;
    if (peerVerified != null) result.peerVerified = peerVerified;
    return result;
  }

  SkillLevel._();

  factory SkillLevel.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillLevel()..mergeFromBuffer(data, registry);
  factory SkillLevel.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillLevel()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SkillLevel',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SkillLevel.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'skillId')
    ..aI(2, _omitFieldNames ? '' : 'level')
    ..aI(3, _omitFieldNames ? '' : 'activeDays')
    ..aI(4, _omitFieldNames ? '' : 'lines')
    ..aI(5, _omitFieldNames ? '' : 'hits')
    ..aI(6, _omitFieldNames ? '' : 'repos')
    ..aOS(7, _omitFieldNames ? '' : 'lastUsedAt')
    ..aI(8, _omitFieldNames ? '' : 'aiLines')
    ..aOB(10, _omitFieldNames ? '' : 'peerVerified')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillLevel clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillLevel copyWith(void Function(SkillLevel) updates) =>
      super.copyWith((message) => updates(message as SkillLevel)) as SkillLevel;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SkillLevel() / SkillLevel.new instead')
  static SkillLevel create() => SkillLevel._();
  static $pb.GeneratedMessage $_createMessage() => SkillLevel._();
  @$core.override
  SkillLevel createEmptyInstance() => SkillLevel._();
  @$core.pragma('dart2js:noInline')
  static SkillLevel getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SkillLevel>(SkillLevel.$_createMessage);
  static SkillLevel? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get skillId => $_getSZ(0);
  @$pb.TagNumber(1)
  set skillId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSkillId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSkillId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get level => $_getIZ(1);
  @$pb.TagNumber(2)
  set level($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLevel() => $_has(1);
  @$pb.TagNumber(2)
  void clearLevel() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get activeDays => $_getIZ(2);
  @$pb.TagNumber(3)
  set activeDays($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasActiveDays() => $_has(2);
  @$pb.TagNumber(3)
  void clearActiveDays() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get lines => $_getIZ(3);
  @$pb.TagNumber(4)
  set lines($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLines() => $_has(3);
  @$pb.TagNumber(4)
  void clearLines() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get hits => $_getIZ(4);
  @$pb.TagNumber(5)
  set hits($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasHits() => $_has(4);
  @$pb.TagNumber(5)
  void clearHits() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get repos => $_getIZ(5);
  @$pb.TagNumber(6)
  set repos($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasRepos() => $_has(5);
  @$pb.TagNumber(6)
  void clearRepos() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get lastUsedAt => $_getSZ(6);
  @$pb.TagNumber(7)
  set lastUsedAt($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasLastUsedAt() => $_has(6);
  @$pb.TagNumber(7)
  void clearLastUsedAt() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get aiLines => $_getIZ(7);
  @$pb.TagNumber(8)
  set aiLines($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasAiLines() => $_has(7);
  @$pb.TagNumber(8)
  void clearAiLines() => $_clearField(8);

  @$pb.TagNumber(10)
  $core.bool get peerVerified => $_getBF(8);
  @$pb.TagNumber(10)
  set peerVerified($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(10)
  $core.bool hasPeerVerified() => $_has(8);
  @$pb.TagNumber(10)
  void clearPeerVerified() => $_clearField(10);
}

class MySkillsResponse extends $pb.GeneratedMessage {
  factory MySkillsResponse({
    $core.Iterable<SkillLevel>? skills,
    $core.int? heldCommits,
    $core.String? githubLogin,
  }) {
    final result = MySkillsResponse._();
    if (skills != null) result.skills.addAll(skills);
    if (heldCommits != null) result.heldCommits = heldCommits;
    if (githubLogin != null) result.githubLogin = githubLogin;
    return result;
  }

  MySkillsResponse._();

  factory MySkillsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySkillsResponse()..mergeFromBuffer(data, registry);
  factory MySkillsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySkillsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MySkillsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: MySkillsResponse.$_createMessage)
    ..pPM<SkillLevel>(1, _omitFieldNames ? '' : 'skills',
        subBuilder: SkillLevel.$_createMessage)
    ..aI(2, _omitFieldNames ? '' : 'heldCommits')
    ..aOS(3, _omitFieldNames ? '' : 'githubLogin')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySkillsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySkillsResponse copyWith(void Function(MySkillsResponse) updates) =>
      super.copyWith((message) => updates(message as MySkillsResponse))
          as MySkillsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MySkillsResponse() / MySkillsResponse.new instead')
  static MySkillsResponse create() => MySkillsResponse._();
  static $pb.GeneratedMessage $_createMessage() => MySkillsResponse._();
  @$core.override
  MySkillsResponse createEmptyInstance() => MySkillsResponse._();
  @$core.pragma('dart2js:noInline')
  static MySkillsResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MySkillsResponse>(
          MySkillsResponse.$_createMessage);
  static MySkillsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SkillLevel> get skills => $_getList(0);

  /// Commits held back for a Trust review ("some activity is being reviewed").
  @$pb.TagNumber(2)
  $core.int get heldCommits => $_getIZ(1);
  @$pb.TagNumber(2)
  set heldCommits($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHeldCommits() => $_has(1);
  @$pb.TagNumber(2)
  void clearHeldCommits() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get githubLogin => $_getSZ(2);
  @$pb.TagNumber(3)
  set githubLogin($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasGithubLogin() => $_has(2);
  @$pb.TagNumber(3)
  void clearGithubLogin() => $_clearField(3);
}

class SkillEvidenceRequest extends $pb.GeneratedMessage {
  factory SkillEvidenceRequest({
    $core.String? skillId,
  }) {
    final result = SkillEvidenceRequest._();
    if (skillId != null) result.skillId = skillId;
    return result;
  }

  SkillEvidenceRequest._();

  factory SkillEvidenceRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillEvidenceRequest()..mergeFromBuffer(data, registry);
  factory SkillEvidenceRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillEvidenceRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SkillEvidenceRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SkillEvidenceRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'skillId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillEvidenceRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillEvidenceRequest copyWith(void Function(SkillEvidenceRequest) updates) =>
      super.copyWith((message) => updates(message as SkillEvidenceRequest))
          as SkillEvidenceRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SkillEvidenceRequest() / SkillEvidenceRequest.new instead')
  static SkillEvidenceRequest create() => SkillEvidenceRequest._();
  static $pb.GeneratedMessage $_createMessage() => SkillEvidenceRequest._();
  @$core.override
  SkillEvidenceRequest createEmptyInstance() => SkillEvidenceRequest._();
  @$core.pragma('dart2js:noInline')
  static SkillEvidenceRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SkillEvidenceRequest>(
          SkillEvidenceRequest.$_createMessage);
  static SkillEvidenceRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get skillId => $_getSZ(0);
  @$pb.TagNumber(1)
  set skillId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSkillId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSkillId() => $_clearField(1);
}

class SkillEvidenceResponse_Item extends $pb.GeneratedMessage {
  factory SkillEvidenceResponse_Item({
    $fixnum.Int64? repoId,
    $core.String? repoFullName,
    $core.String? sha,
    $core.Iterable<$core.String>? detectors,
    $core.Iterable<$core.String>? paths,
    $core.int? lines,
    $core.String? occurredAt,
    $core.String? status,
    $core.String? exclusion,
    $core.bool? signed,
    $core.String? aiAgent,
  }) {
    final result = SkillEvidenceResponse_Item._();
    if (repoId != null) result.repoId = repoId;
    if (repoFullName != null) result.repoFullName = repoFullName;
    if (sha != null) result.sha = sha;
    if (detectors != null) result.detectors.addAll(detectors);
    if (paths != null) result.paths.addAll(paths);
    if (lines != null) result.lines = lines;
    if (occurredAt != null) result.occurredAt = occurredAt;
    if (status != null) result.status = status;
    if (exclusion != null) result.exclusion = exclusion;
    if (signed != null) result.signed = signed;
    if (aiAgent != null) result.aiAgent = aiAgent;
    return result;
  }

  SkillEvidenceResponse_Item._();

  factory SkillEvidenceResponse_Item.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillEvidenceResponse_Item()..mergeFromBuffer(data, registry);
  factory SkillEvidenceResponse_Item.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillEvidenceResponse_Item()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SkillEvidenceResponse.Item',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SkillEvidenceResponse_Item.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'repoId')
    ..aOS(2, _omitFieldNames ? '' : 'repoFullName')
    ..aOS(3, _omitFieldNames ? '' : 'sha')
    ..pPS(4, _omitFieldNames ? '' : 'detectors')
    ..pPS(5, _omitFieldNames ? '' : 'paths')
    ..aI(6, _omitFieldNames ? '' : 'lines')
    ..aOS(7, _omitFieldNames ? '' : 'occurredAt')
    ..aOS(8, _omitFieldNames ? '' : 'status')
    ..aOS(9, _omitFieldNames ? '' : 'exclusion')
    ..aOB(10, _omitFieldNames ? '' : 'signed')
    ..aOS(11, _omitFieldNames ? '' : 'aiAgent')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillEvidenceResponse_Item clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillEvidenceResponse_Item copyWith(
          void Function(SkillEvidenceResponse_Item) updates) =>
      super.copyWith(
              (message) => updates(message as SkillEvidenceResponse_Item))
          as SkillEvidenceResponse_Item;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SkillEvidenceResponse_Item() / SkillEvidenceResponse_Item.new instead')
  static SkillEvidenceResponse_Item create() => SkillEvidenceResponse_Item._();
  static $pb.GeneratedMessage $_createMessage() =>
      SkillEvidenceResponse_Item._();
  @$core.override
  SkillEvidenceResponse_Item createEmptyInstance() =>
      SkillEvidenceResponse_Item._();
  @$core.pragma('dart2js:noInline')
  static SkillEvidenceResponse_Item getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SkillEvidenceResponse_Item>(
          SkillEvidenceResponse_Item.$_createMessage);
  static SkillEvidenceResponse_Item? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get repoId => $_getI64(0);
  @$pb.TagNumber(1)
  set repoId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRepoId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRepoId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get repoFullName => $_getSZ(1);
  @$pb.TagNumber(2)
  set repoFullName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRepoFullName() => $_has(1);
  @$pb.TagNumber(2)
  void clearRepoFullName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get sha => $_getSZ(2);
  @$pb.TagNumber(3)
  set sha($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSha() => $_has(2);
  @$pb.TagNumber(3)
  void clearSha() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get detectors => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get paths => $_getList(4);

  @$pb.TagNumber(6)
  $core.int get lines => $_getIZ(5);
  @$pb.TagNumber(6)
  set lines($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasLines() => $_has(5);
  @$pb.TagNumber(6)
  void clearLines() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get occurredAt => $_getSZ(6);
  @$pb.TagNumber(7)
  set occurredAt($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasOccurredAt() => $_has(6);
  @$pb.TagNumber(7)
  void clearOccurredAt() => $_clearField(7);

  /// counted | held | excluded | pending
  @$pb.TagNumber(8)
  $core.String get status => $_getSZ(7);
  @$pb.TagNumber(8)
  set status($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasStatus() => $_has(7);
  @$pb.TagNumber(8)
  void clearStatus() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get exclusion => $_getSZ(8);
  @$pb.TagNumber(9)
  set exclusion($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasExclusion() => $_has(8);
  @$pb.TagNumber(9)
  void clearExclusion() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get signed => $_getBF(9);
  @$pb.TagNumber(10)
  set signed($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasSigned() => $_has(9);
  @$pb.TagNumber(10)
  void clearSigned() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get aiAgent => $_getSZ(10);
  @$pb.TagNumber(11)
  set aiAgent($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasAiAgent() => $_has(10);
  @$pb.TagNumber(11)
  void clearAiAgent() => $_clearField(11);
}

class SkillEvidenceResponse_Proof extends $pb.GeneratedMessage {
  factory SkillEvidenceResponse_Proof({
    $core.String? kind,
    $core.int? level,
    $core.String? title,
    $core.String? detail,
    $core.String? url,
    $core.String? ventureId,
    $core.String? endorserId,
    $core.String? occurredAt,
  }) {
    final result = SkillEvidenceResponse_Proof._();
    if (kind != null) result.kind = kind;
    if (level != null) result.level = level;
    if (title != null) result.title = title;
    if (detail != null) result.detail = detail;
    if (url != null) result.url = url;
    if (ventureId != null) result.ventureId = ventureId;
    if (endorserId != null) result.endorserId = endorserId;
    if (occurredAt != null) result.occurredAt = occurredAt;
    return result;
  }

  SkillEvidenceResponse_Proof._();

  factory SkillEvidenceResponse_Proof.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillEvidenceResponse_Proof()..mergeFromBuffer(data, registry);
  factory SkillEvidenceResponse_Proof.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillEvidenceResponse_Proof()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SkillEvidenceResponse.Proof',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SkillEvidenceResponse_Proof.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'kind')
    ..aI(2, _omitFieldNames ? '' : 'level')
    ..aOS(3, _omitFieldNames ? '' : 'title')
    ..aOS(4, _omitFieldNames ? '' : 'detail')
    ..aOS(5, _omitFieldNames ? '' : 'url')
    ..aOS(6, _omitFieldNames ? '' : 'ventureId')
    ..aOS(7, _omitFieldNames ? '' : 'endorserId')
    ..aOS(8, _omitFieldNames ? '' : 'occurredAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillEvidenceResponse_Proof clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillEvidenceResponse_Proof copyWith(
          void Function(SkillEvidenceResponse_Proof) updates) =>
      super.copyWith(
              (message) => updates(message as SkillEvidenceResponse_Proof))
          as SkillEvidenceResponse_Proof;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SkillEvidenceResponse_Proof() / SkillEvidenceResponse_Proof.new instead')
  static SkillEvidenceResponse_Proof create() =>
      SkillEvidenceResponse_Proof._();
  static $pb.GeneratedMessage $_createMessage() =>
      SkillEvidenceResponse_Proof._();
  @$core.override
  SkillEvidenceResponse_Proof createEmptyInstance() =>
      SkillEvidenceResponse_Proof._();
  @$core.pragma('dart2js:noInline')
  static SkillEvidenceResponse_Proof getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SkillEvidenceResponse_Proof>(
          SkillEvidenceResponse_Proof.$_createMessage);
  static SkillEvidenceResponse_Proof? _defaultInstance;

  /// pull_request | contribution | endorsement | ai_pull_request | code_check (passed before checks were retired)
  @$pb.TagNumber(1)
  $core.String get kind => $_getSZ(0);
  @$pb.TagNumber(1)
  set kind($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get level => $_getIZ(1);
  @$pb.TagNumber(2)
  set level($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLevel() => $_has(1);
  @$pb.TagNumber(2)
  void clearLevel() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get title => $_getSZ(2);
  @$pb.TagNumber(3)
  set title($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTitle() => $_has(2);
  @$pb.TagNumber(3)
  void clearTitle() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get detail => $_getSZ(3);
  @$pb.TagNumber(4)
  set detail($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDetail() => $_has(3);
  @$pb.TagNumber(4)
  void clearDetail() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get url => $_getSZ(4);
  @$pb.TagNumber(5)
  set url($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasUrl() => $_has(4);
  @$pb.TagNumber(5)
  void clearUrl() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get ventureId => $_getSZ(5);
  @$pb.TagNumber(6)
  set ventureId($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasVentureId() => $_has(5);
  @$pb.TagNumber(6)
  void clearVentureId() => $_clearField(6);

  /// For an endorsement: who (names from people).
  @$pb.TagNumber(7)
  $core.String get endorserId => $_getSZ(6);
  @$pb.TagNumber(7)
  set endorserId($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasEndorserId() => $_has(6);
  @$pb.TagNumber(7)
  void clearEndorserId() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get occurredAt => $_getSZ(7);
  @$pb.TagNumber(8)
  set occurredAt($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasOccurredAt() => $_has(7);
  @$pb.TagNumber(8)
  void clearOccurredAt() => $_clearField(8);
}

class SkillEvidenceResponse extends $pb.GeneratedMessage {
  factory SkillEvidenceResponse({
    $core.Iterable<SkillEvidenceResponse_Item>? items,
    $core.int? total,
    $core.Iterable<SkillEvidenceResponse_Proof>? proofs,
  }) {
    final result = SkillEvidenceResponse._();
    if (items != null) result.items.addAll(items);
    if (total != null) result.total = total;
    if (proofs != null) result.proofs.addAll(proofs);
    return result;
  }

  SkillEvidenceResponse._();

  factory SkillEvidenceResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillEvidenceResponse()..mergeFromBuffer(data, registry);
  factory SkillEvidenceResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillEvidenceResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SkillEvidenceResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SkillEvidenceResponse.$_createMessage)
    ..pPM<SkillEvidenceResponse_Item>(1, _omitFieldNames ? '' : 'items',
        subBuilder: SkillEvidenceResponse_Item.$_createMessage)
    ..aI(2, _omitFieldNames ? '' : 'total')
    ..pPM<SkillEvidenceResponse_Proof>(3, _omitFieldNames ? '' : 'proofs',
        subBuilder: SkillEvidenceResponse_Proof.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillEvidenceResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillEvidenceResponse copyWith(
          void Function(SkillEvidenceResponse) updates) =>
      super.copyWith((message) => updates(message as SkillEvidenceResponse))
          as SkillEvidenceResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SkillEvidenceResponse() / SkillEvidenceResponse.new instead')
  static SkillEvidenceResponse create() => SkillEvidenceResponse._();
  static $pb.GeneratedMessage $_createMessage() => SkillEvidenceResponse._();
  @$core.override
  SkillEvidenceResponse createEmptyInstance() => SkillEvidenceResponse._();
  @$core.pragma('dart2js:noInline')
  static SkillEvidenceResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SkillEvidenceResponse>(
          SkillEvidenceResponse.$_createMessage);
  static SkillEvidenceResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SkillEvidenceResponse_Item> get items => $_getList(0);

  @$pb.TagNumber(2)
  $core.int get total => $_getIZ(1);
  @$pb.TagNumber(2)
  set total($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotal() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotal() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<SkillEvidenceResponse_Proof> get proofs => $_getList(2);
}

class SkillCatalogueRequest extends $pb.GeneratedMessage {
  factory SkillCatalogueRequest({
    $core.Iterable<$core.String>? skillIds,
  }) {
    final result = SkillCatalogueRequest._();
    if (skillIds != null) result.skillIds.addAll(skillIds);
    return result;
  }

  SkillCatalogueRequest._();

  factory SkillCatalogueRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillCatalogueRequest()..mergeFromBuffer(data, registry);
  factory SkillCatalogueRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillCatalogueRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SkillCatalogueRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SkillCatalogueRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'skillIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillCatalogueRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillCatalogueRequest copyWith(
          void Function(SkillCatalogueRequest) updates) =>
      super.copyWith((message) => updates(message as SkillCatalogueRequest))
          as SkillCatalogueRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SkillCatalogueRequest() / SkillCatalogueRequest.new instead')
  static SkillCatalogueRequest create() => SkillCatalogueRequest._();
  static $pb.GeneratedMessage $_createMessage() => SkillCatalogueRequest._();
  @$core.override
  SkillCatalogueRequest createEmptyInstance() => SkillCatalogueRequest._();
  @$core.pragma('dart2js:noInline')
  static SkillCatalogueRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SkillCatalogueRequest>(
          SkillCatalogueRequest.$_createMessage);
  static SkillCatalogueRequest? _defaultInstance;

  /// Empty lists every live skill.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get skillIds => $_getList(0);
}

class SkillCatalogueResponse_Skill extends $pb.GeneratedMessage {
  factory SkillCatalogueResponse_Skill({
    $core.String? id,
    $core.String? name,
    $core.String? category,
    $core.String? parentId,
  }) {
    final result = SkillCatalogueResponse_Skill._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (category != null) result.category = category;
    if (parentId != null) result.parentId = parentId;
    return result;
  }

  SkillCatalogueResponse_Skill._();

  factory SkillCatalogueResponse_Skill.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillCatalogueResponse_Skill()..mergeFromBuffer(data, registry);
  factory SkillCatalogueResponse_Skill.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillCatalogueResponse_Skill()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SkillCatalogueResponse.Skill',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SkillCatalogueResponse_Skill.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'category')
    ..aOS(4, _omitFieldNames ? '' : 'parentId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillCatalogueResponse_Skill clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillCatalogueResponse_Skill copyWith(
          void Function(SkillCatalogueResponse_Skill) updates) =>
      super.copyWith(
              (message) => updates(message as SkillCatalogueResponse_Skill))
          as SkillCatalogueResponse_Skill;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SkillCatalogueResponse_Skill() / SkillCatalogueResponse_Skill.new instead')
  static SkillCatalogueResponse_Skill create() =>
      SkillCatalogueResponse_Skill._();
  static $pb.GeneratedMessage $_createMessage() =>
      SkillCatalogueResponse_Skill._();
  @$core.override
  SkillCatalogueResponse_Skill createEmptyInstance() =>
      SkillCatalogueResponse_Skill._();
  @$core.pragma('dart2js:noInline')
  static SkillCatalogueResponse_Skill getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SkillCatalogueResponse_Skill>(
          SkillCatalogueResponse_Skill.$_createMessage);
  static SkillCatalogueResponse_Skill? _defaultInstance;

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

  /// language | framework | library | tool | platform | practice
  @$pb.TagNumber(3)
  $core.String get category => $_getSZ(2);
  @$pb.TagNumber(3)
  set category($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCategory() => $_has(2);
  @$pb.TagNumber(3)
  void clearCategory() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get parentId => $_getSZ(3);
  @$pb.TagNumber(4)
  set parentId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasParentId() => $_has(3);
  @$pb.TagNumber(4)
  void clearParentId() => $_clearField(4);
}

class SkillCatalogueResponse extends $pb.GeneratedMessage {
  factory SkillCatalogueResponse({
    $core.Iterable<SkillCatalogueResponse_Skill>? skills,
  }) {
    final result = SkillCatalogueResponse._();
    if (skills != null) result.skills.addAll(skills);
    return result;
  }

  SkillCatalogueResponse._();

  factory SkillCatalogueResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillCatalogueResponse()..mergeFromBuffer(data, registry);
  factory SkillCatalogueResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillCatalogueResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SkillCatalogueResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SkillCatalogueResponse.$_createMessage)
    ..pPM<SkillCatalogueResponse_Skill>(1, _omitFieldNames ? '' : 'skills',
        subBuilder: SkillCatalogueResponse_Skill.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillCatalogueResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillCatalogueResponse copyWith(
          void Function(SkillCatalogueResponse) updates) =>
      super.copyWith((message) => updates(message as SkillCatalogueResponse))
          as SkillCatalogueResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SkillCatalogueResponse() / SkillCatalogueResponse.new instead')
  static SkillCatalogueResponse create() => SkillCatalogueResponse._();
  static $pb.GeneratedMessage $_createMessage() => SkillCatalogueResponse._();
  @$core.override
  SkillCatalogueResponse createEmptyInstance() => SkillCatalogueResponse._();
  @$core.pragma('dart2js:noInline')
  static SkillCatalogueResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SkillCatalogueResponse>(
          SkillCatalogueResponse.$_createMessage);
  static SkillCatalogueResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SkillCatalogueResponse_Skill> get skills => $_getList(0);
}

class SkillsOfRequest extends $pb.GeneratedMessage {
  factory SkillsOfRequest({
    $core.Iterable<$core.String>? userIds,
  }) {
    final result = SkillsOfRequest._();
    if (userIds != null) result.userIds.addAll(userIds);
    return result;
  }

  SkillsOfRequest._();

  factory SkillsOfRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillsOfRequest()..mergeFromBuffer(data, registry);
  factory SkillsOfRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillsOfRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SkillsOfRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SkillsOfRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'userIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillsOfRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillsOfRequest copyWith(void Function(SkillsOfRequest) updates) =>
      super.copyWith((message) => updates(message as SkillsOfRequest))
          as SkillsOfRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SkillsOfRequest() / SkillsOfRequest.new instead')
  static SkillsOfRequest create() => SkillsOfRequest._();
  static $pb.GeneratedMessage $_createMessage() => SkillsOfRequest._();
  @$core.override
  SkillsOfRequest createEmptyInstance() => SkillsOfRequest._();
  @$core.pragma('dart2js:noInline')
  static SkillsOfRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SkillsOfRequest>(
          SkillsOfRequest.$_createMessage);
  static SkillsOfRequest? _defaultInstance;

  /// At most 500.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get userIds => $_getList(0);
}

class SkillsOfResponse_Entry extends $pb.GeneratedMessage {
  factory SkillsOfResponse_Entry({
    $core.String? userId,
    $core.String? skillId,
    $core.int? level,
    $core.bool? peerVerified,
  }) {
    final result = SkillsOfResponse_Entry._();
    if (userId != null) result.userId = userId;
    if (skillId != null) result.skillId = skillId;
    if (level != null) result.level = level;
    if (peerVerified != null) result.peerVerified = peerVerified;
    return result;
  }

  SkillsOfResponse_Entry._();

  factory SkillsOfResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillsOfResponse_Entry()..mergeFromBuffer(data, registry);
  factory SkillsOfResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillsOfResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SkillsOfResponse.Entry',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SkillsOfResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'skillId')
    ..aI(3, _omitFieldNames ? '' : 'level')
    ..aOB(4, _omitFieldNames ? '' : 'peerVerified')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillsOfResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillsOfResponse_Entry copyWith(
          void Function(SkillsOfResponse_Entry) updates) =>
      super.copyWith((message) => updates(message as SkillsOfResponse_Entry))
          as SkillsOfResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SkillsOfResponse_Entry() / SkillsOfResponse_Entry.new instead')
  static SkillsOfResponse_Entry create() => SkillsOfResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() => SkillsOfResponse_Entry._();
  @$core.override
  SkillsOfResponse_Entry createEmptyInstance() => SkillsOfResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static SkillsOfResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SkillsOfResponse_Entry>(
          SkillsOfResponse_Entry.$_createMessage);
  static SkillsOfResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get skillId => $_getSZ(1);
  @$pb.TagNumber(2)
  set skillId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSkillId() => $_has(1);
  @$pb.TagNumber(2)
  void clearSkillId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get level => $_getIZ(2);
  @$pb.TagNumber(3)
  set level($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLevel() => $_has(2);
  @$pb.TagNumber(3)
  void clearLevel() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get peerVerified => $_getBF(3);
  @$pb.TagNumber(4)
  set peerVerified($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPeerVerified() => $_has(3);
  @$pb.TagNumber(4)
  void clearPeerVerified() => $_clearField(4);
}

class SkillsOfResponse extends $pb.GeneratedMessage {
  factory SkillsOfResponse({
    $core.Iterable<SkillsOfResponse_Entry>? skills,
  }) {
    final result = SkillsOfResponse._();
    if (skills != null) result.skills.addAll(skills);
    return result;
  }

  SkillsOfResponse._();

  factory SkillsOfResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillsOfResponse()..mergeFromBuffer(data, registry);
  factory SkillsOfResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SkillsOfResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SkillsOfResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SkillsOfResponse.$_createMessage)
    ..pPM<SkillsOfResponse_Entry>(1, _omitFieldNames ? '' : 'skills',
        subBuilder: SkillsOfResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillsOfResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SkillsOfResponse copyWith(void Function(SkillsOfResponse) updates) =>
      super.copyWith((message) => updates(message as SkillsOfResponse))
          as SkillsOfResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SkillsOfResponse() / SkillsOfResponse.new instead')
  static SkillsOfResponse create() => SkillsOfResponse._();
  static $pb.GeneratedMessage $_createMessage() => SkillsOfResponse._();
  @$core.override
  SkillsOfResponse createEmptyInstance() => SkillsOfResponse._();
  @$core.pragma('dart2js:noInline')
  static SkillsOfResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SkillsOfResponse>(
          SkillsOfResponse.$_createMessage);
  static SkillsOfResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SkillsOfResponse_Entry> get skills => $_getList(0);
}

class EndorseRequest_Item extends $pb.GeneratedMessage {
  factory EndorseRequest_Item({
    $core.String? skillId,
    $core.String? evidenceId,
  }) {
    final result = EndorseRequest_Item._();
    if (skillId != null) result.skillId = skillId;
    if (evidenceId != null) result.evidenceId = evidenceId;
    return result;
  }

  EndorseRequest_Item._();

  factory EndorseRequest_Item.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorseRequest_Item()..mergeFromBuffer(data, registry);
  factory EndorseRequest_Item.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorseRequest_Item()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EndorseRequest.Item',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: EndorseRequest_Item.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'skillId')
    ..aOS(2, _omitFieldNames ? '' : 'evidenceId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorseRequest_Item clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorseRequest_Item copyWith(void Function(EndorseRequest_Item) updates) =>
      super.copyWith((message) => updates(message as EndorseRequest_Item))
          as EndorseRequest_Item;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use EndorseRequest_Item() / EndorseRequest_Item.new instead')
  static EndorseRequest_Item create() => EndorseRequest_Item._();
  static $pb.GeneratedMessage $_createMessage() => EndorseRequest_Item._();
  @$core.override
  EndorseRequest_Item createEmptyInstance() => EndorseRequest_Item._();
  @$core.pragma('dart2js:noInline')
  static EndorseRequest_Item getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EndorseRequest_Item>(
          EndorseRequest_Item.$_createMessage);
  static EndorseRequest_Item? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get skillId => $_getSZ(0);
  @$pb.TagNumber(1)
  set skillId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSkillId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSkillId() => $_clearField(1);

  /// One of the endorsee's entries in this venture that shows the skill; empty for none.
  @$pb.TagNumber(2)
  $core.String get evidenceId => $_getSZ(1);
  @$pb.TagNumber(2)
  set evidenceId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEvidenceId() => $_has(1);
  @$pb.TagNumber(2)
  void clearEvidenceId() => $_clearField(2);
}

class EndorseRequest extends $pb.GeneratedMessage {
  factory EndorseRequest({
    $core.String? endorseeId,
    $core.String? ventureId,
    $core.Iterable<EndorseRequest_Item>? items,
    $core.String? note,
  }) {
    final result = EndorseRequest._();
    if (endorseeId != null) result.endorseeId = endorseeId;
    if (ventureId != null) result.ventureId = ventureId;
    if (items != null) result.items.addAll(items);
    if (note != null) result.note = note;
    return result;
  }

  EndorseRequest._();

  factory EndorseRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorseRequest()..mergeFromBuffer(data, registry);
  factory EndorseRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorseRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EndorseRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: EndorseRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'endorseeId')
    ..aOS(2, _omitFieldNames ? '' : 'ventureId')
    ..pPM<EndorseRequest_Item>(3, _omitFieldNames ? '' : 'items',
        subBuilder: EndorseRequest_Item.$_createMessage)
    ..aOS(4, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorseRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorseRequest copyWith(void Function(EndorseRequest) updates) =>
      super.copyWith((message) => updates(message as EndorseRequest))
          as EndorseRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EndorseRequest() / EndorseRequest.new instead')
  static EndorseRequest create() => EndorseRequest._();
  static $pb.GeneratedMessage $_createMessage() => EndorseRequest._();
  @$core.override
  EndorseRequest createEmptyInstance() => EndorseRequest._();
  @$core.pragma('dart2js:noInline')
  static EndorseRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EndorseRequest>(
          EndorseRequest.$_createMessage);
  static EndorseRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get endorseeId => $_getSZ(0);
  @$pb.TagNumber(1)
  set endorseeId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEndorseeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEndorseeId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get ventureId => $_getSZ(1);
  @$pb.TagNumber(2)
  set ventureId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasVentureId() => $_has(1);
  @$pb.TagNumber(2)
  void clearVentureId() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<EndorseRequest_Item> get items => $_getList(2);

  @$pb.TagNumber(4)
  $core.String get note => $_getSZ(3);
  @$pb.TagNumber(4)
  set note($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasNote() => $_has(3);
  @$pb.TagNumber(4)
  void clearNote() => $_clearField(4);
}

class EndorseResponse extends $pb.GeneratedMessage {
  factory EndorseResponse({
    $core.int? given,
  }) {
    final result = EndorseResponse._();
    if (given != null) result.given = given;
    return result;
  }

  EndorseResponse._();

  factory EndorseResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorseResponse()..mergeFromBuffer(data, registry);
  factory EndorseResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorseResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EndorseResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: EndorseResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'given')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorseResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorseResponse copyWith(void Function(EndorseResponse) updates) =>
      super.copyWith((message) => updates(message as EndorseResponse))
          as EndorseResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EndorseResponse() / EndorseResponse.new instead')
  static EndorseResponse create() => EndorseResponse._();
  static $pb.GeneratedMessage $_createMessage() => EndorseResponse._();
  @$core.override
  EndorseResponse createEmptyInstance() => EndorseResponse._();
  @$core.pragma('dart2js:noInline')
  static EndorseResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EndorseResponse>(
          EndorseResponse.$_createMessage);
  static EndorseResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get given => $_getIZ(0);
  @$pb.TagNumber(1)
  set given($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasGiven() => $_has(0);
  @$pb.TagNumber(1)
  void clearGiven() => $_clearField(1);
}

class HideEndorsementRequest extends $pb.GeneratedMessage {
  factory HideEndorsementRequest({
    $core.String? endorsementId,
    $core.bool? hidden,
  }) {
    final result = HideEndorsementRequest._();
    if (endorsementId != null) result.endorsementId = endorsementId;
    if (hidden != null) result.hidden = hidden;
    return result;
  }

  HideEndorsementRequest._();

  factory HideEndorsementRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HideEndorsementRequest()..mergeFromBuffer(data, registry);
  factory HideEndorsementRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HideEndorsementRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HideEndorsementRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: HideEndorsementRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'endorsementId')
    ..aOB(2, _omitFieldNames ? '' : 'hidden')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HideEndorsementRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HideEndorsementRequest copyWith(
          void Function(HideEndorsementRequest) updates) =>
      super.copyWith((message) => updates(message as HideEndorsementRequest))
          as HideEndorsementRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use HideEndorsementRequest() / HideEndorsementRequest.new instead')
  static HideEndorsementRequest create() => HideEndorsementRequest._();
  static $pb.GeneratedMessage $_createMessage() => HideEndorsementRequest._();
  @$core.override
  HideEndorsementRequest createEmptyInstance() => HideEndorsementRequest._();
  @$core.pragma('dart2js:noInline')
  static HideEndorsementRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HideEndorsementRequest>(
          HideEndorsementRequest.$_createMessage);
  static HideEndorsementRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get endorsementId => $_getSZ(0);
  @$pb.TagNumber(1)
  set endorsementId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEndorsementId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEndorsementId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get hidden => $_getBF(1);
  @$pb.TagNumber(2)
  set hidden($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHidden() => $_has(1);
  @$pb.TagNumber(2)
  void clearHidden() => $_clearField(2);
}

class HideEndorsementResponse extends $pb.GeneratedMessage {
  factory HideEndorsementResponse({
    $core.bool? hidden,
  }) {
    final result = HideEndorsementResponse._();
    if (hidden != null) result.hidden = hidden;
    return result;
  }

  HideEndorsementResponse._();

  factory HideEndorsementResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HideEndorsementResponse()..mergeFromBuffer(data, registry);
  factory HideEndorsementResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HideEndorsementResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HideEndorsementResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: HideEndorsementResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'hidden')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HideEndorsementResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HideEndorsementResponse copyWith(
          void Function(HideEndorsementResponse) updates) =>
      super.copyWith((message) => updates(message as HideEndorsementResponse))
          as HideEndorsementResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use HideEndorsementResponse() / HideEndorsementResponse.new instead')
  static HideEndorsementResponse create() => HideEndorsementResponse._();
  static $pb.GeneratedMessage $_createMessage() => HideEndorsementResponse._();
  @$core.override
  HideEndorsementResponse createEmptyInstance() => HideEndorsementResponse._();
  @$core.pragma('dart2js:noInline')
  static HideEndorsementResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HideEndorsementResponse>(
          HideEndorsementResponse.$_createMessage);
  static HideEndorsementResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get hidden => $_getBF(0);
  @$pb.TagNumber(1)
  set hidden($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasHidden() => $_has(0);
  @$pb.TagNumber(1)
  void clearHidden() => $_clearField(1);
}

class EndorseOptionsRequest extends $pb.GeneratedMessage {
  factory EndorseOptionsRequest({
    $core.String? ventureId,
  }) {
    final result = EndorseOptionsRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    return result;
  }

  EndorseOptionsRequest._();

  factory EndorseOptionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorseOptionsRequest()..mergeFromBuffer(data, registry);
  factory EndorseOptionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorseOptionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EndorseOptionsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: EndorseOptionsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorseOptionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorseOptionsRequest copyWith(
          void Function(EndorseOptionsRequest) updates) =>
      super.copyWith((message) => updates(message as EndorseOptionsRequest))
          as EndorseOptionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use EndorseOptionsRequest() / EndorseOptionsRequest.new instead')
  static EndorseOptionsRequest create() => EndorseOptionsRequest._();
  static $pb.GeneratedMessage $_createMessage() => EndorseOptionsRequest._();
  @$core.override
  EndorseOptionsRequest createEmptyInstance() => EndorseOptionsRequest._();
  @$core.pragma('dart2js:noInline')
  static EndorseOptionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EndorseOptionsRequest>(
          EndorseOptionsRequest.$_createMessage);
  static EndorseOptionsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);
}

class EndorseOptionsResponse extends $pb.GeneratedMessage {
  factory EndorseOptionsResponse({
    $core.int? monthLeft,
    $core.String? teammatesJson,
  }) {
    final result = EndorseOptionsResponse._();
    if (monthLeft != null) result.monthLeft = monthLeft;
    if (teammatesJson != null) result.teammatesJson = teammatesJson;
    return result;
  }

  EndorseOptionsResponse._();

  factory EndorseOptionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorseOptionsResponse()..mergeFromBuffer(data, registry);
  factory EndorseOptionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorseOptionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EndorseOptionsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: EndorseOptionsResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'monthLeft')
    ..aOS(2, _omitFieldNames ? '' : 'teammatesJson')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorseOptionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorseOptionsResponse copyWith(
          void Function(EndorseOptionsResponse) updates) =>
      super.copyWith((message) => updates(message as EndorseOptionsResponse))
          as EndorseOptionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use EndorseOptionsResponse() / EndorseOptionsResponse.new instead')
  static EndorseOptionsResponse create() => EndorseOptionsResponse._();
  static $pb.GeneratedMessage $_createMessage() => EndorseOptionsResponse._();
  @$core.override
  EndorseOptionsResponse createEmptyInstance() => EndorseOptionsResponse._();
  @$core.pragma('dart2js:noInline')
  static EndorseOptionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EndorseOptionsResponse>(
          EndorseOptionsResponse.$_createMessage);
  static EndorseOptionsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get monthLeft => $_getIZ(0);
  @$pb.TagNumber(1)
  set monthLeft($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMonthLeft() => $_has(0);
  @$pb.TagNumber(1)
  void clearMonthLeft() => $_clearField(1);

  /// [{user_id, profile_visible, skills:[{id,name,from_venture}], given:[skill], evidence:[{id,description,kind,source,peer_verified,skills}]}]
  @$pb.TagNumber(2)
  $core.String get teammatesJson => $_getSZ(1);
  @$pb.TagNumber(2)
  set teammatesJson($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTeammatesJson() => $_has(1);
  @$pb.TagNumber(2)
  void clearTeammatesJson() => $_clearField(2);
}

class EndorsementsForRequest extends $pb.GeneratedMessage {
  factory EndorsementsForRequest({
    $core.String? userId,
  }) {
    final result = EndorsementsForRequest._();
    if (userId != null) result.userId = userId;
    return result;
  }

  EndorsementsForRequest._();

  factory EndorsementsForRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorsementsForRequest()..mergeFromBuffer(data, registry);
  factory EndorsementsForRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorsementsForRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EndorsementsForRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: EndorsementsForRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorsementsForRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorsementsForRequest copyWith(
          void Function(EndorsementsForRequest) updates) =>
      super.copyWith((message) => updates(message as EndorsementsForRequest))
          as EndorsementsForRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use EndorsementsForRequest() / EndorsementsForRequest.new instead')
  static EndorsementsForRequest create() => EndorsementsForRequest._();
  static $pb.GeneratedMessage $_createMessage() => EndorsementsForRequest._();
  @$core.override
  EndorsementsForRequest createEmptyInstance() => EndorsementsForRequest._();
  @$core.pragma('dart2js:noInline')
  static EndorsementsForRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EndorsementsForRequest>(
          EndorsementsForRequest.$_createMessage);
  static EndorsementsForRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class EndorsementsForResponse_Entry extends $pb.GeneratedMessage {
  factory EndorsementsForResponse_Entry({
    $core.String? id,
    $core.String? skillId,
    $core.String? skillName,
    $core.String? endorserId,
    $core.bool? endorserVisible,
    $core.String? ventureId,
    $core.String? ventureTitle,
    $core.String? note,
    $core.bool? hasEvidence,
    $core.bool? hidden,
    $core.String? createdAt,
    $core.String? endorserKind,
  }) {
    final result = EndorsementsForResponse_Entry._();
    if (id != null) result.id = id;
    if (skillId != null) result.skillId = skillId;
    if (skillName != null) result.skillName = skillName;
    if (endorserId != null) result.endorserId = endorserId;
    if (endorserVisible != null) result.endorserVisible = endorserVisible;
    if (ventureId != null) result.ventureId = ventureId;
    if (ventureTitle != null) result.ventureTitle = ventureTitle;
    if (note != null) result.note = note;
    if (hasEvidence != null) result.hasEvidence = hasEvidence;
    if (hidden != null) result.hidden = hidden;
    if (createdAt != null) result.createdAt = createdAt;
    if (endorserKind != null) result.endorserKind = endorserKind;
    return result;
  }

  EndorsementsForResponse_Entry._();

  factory EndorsementsForResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorsementsForResponse_Entry()..mergeFromBuffer(data, registry);
  factory EndorsementsForResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorsementsForResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EndorsementsForResponse.Entry',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: EndorsementsForResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'skillId')
    ..aOS(3, _omitFieldNames ? '' : 'skillName')
    ..aOS(4, _omitFieldNames ? '' : 'endorserId')
    ..aOB(5, _omitFieldNames ? '' : 'endorserVisible')
    ..aOS(6, _omitFieldNames ? '' : 'ventureId')
    ..aOS(7, _omitFieldNames ? '' : 'ventureTitle')
    ..aOS(8, _omitFieldNames ? '' : 'note')
    ..aOB(9, _omitFieldNames ? '' : 'hasEvidence')
    ..aOB(10, _omitFieldNames ? '' : 'hidden')
    ..aOS(11, _omitFieldNames ? '' : 'createdAt')
    ..aOS(12, _omitFieldNames ? '' : 'endorserKind')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorsementsForResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorsementsForResponse_Entry copyWith(
          void Function(EndorsementsForResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as EndorsementsForResponse_Entry))
          as EndorsementsForResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use EndorsementsForResponse_Entry() / EndorsementsForResponse_Entry.new instead')
  static EndorsementsForResponse_Entry create() =>
      EndorsementsForResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      EndorsementsForResponse_Entry._();
  @$core.override
  EndorsementsForResponse_Entry createEmptyInstance() =>
      EndorsementsForResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static EndorsementsForResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EndorsementsForResponse_Entry>(
          EndorsementsForResponse_Entry.$_createMessage);
  static EndorsementsForResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get skillId => $_getSZ(1);
  @$pb.TagNumber(2)
  set skillId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSkillId() => $_has(1);
  @$pb.TagNumber(2)
  void clearSkillId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get skillName => $_getSZ(2);
  @$pb.TagNumber(3)
  set skillName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSkillName() => $_has(2);
  @$pb.TagNumber(3)
  void clearSkillName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get endorserId => $_getSZ(3);
  @$pb.TagNumber(4)
  set endorserId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasEndorserId() => $_has(3);
  @$pb.TagNumber(4)
  void clearEndorserId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get endorserVisible => $_getBF(4);
  @$pb.TagNumber(5)
  set endorserVisible($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasEndorserVisible() => $_has(4);
  @$pb.TagNumber(5)
  void clearEndorserVisible() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get ventureId => $_getSZ(5);
  @$pb.TagNumber(6)
  set ventureId($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasVentureId() => $_has(5);
  @$pb.TagNumber(6)
  void clearVentureId() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get ventureTitle => $_getSZ(6);
  @$pb.TagNumber(7)
  set ventureTitle($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasVentureTitle() => $_has(6);
  @$pb.TagNumber(7)
  void clearVentureTitle() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get note => $_getSZ(7);
  @$pb.TagNumber(8)
  set note($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasNote() => $_has(7);
  @$pb.TagNumber(8)
  void clearNote() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.bool get hasEvidence => $_getBF(8);
  @$pb.TagNumber(9)
  set hasEvidence($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasHasEvidence() => $_has(8);
  @$pb.TagNumber(9)
  void clearHasEvidence() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get hidden => $_getBF(9);
  @$pb.TagNumber(10)
  set hidden($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasHidden() => $_has(9);
  @$pb.TagNumber(10)
  void clearHidden() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get createdAt => $_getSZ(10);
  @$pb.TagNumber(11)
  set createdAt($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasCreatedAt() => $_has(10);
  @$pb.TagNumber(11)
  void clearCreatedAt() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get endorserKind => $_getSZ(11);
  @$pb.TagNumber(12)
  set endorserKind($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasEndorserKind() => $_has(11);
  @$pb.TagNumber(12)
  void clearEndorserKind() => $_clearField(12);
}

class EndorsementsForResponse extends $pb.GeneratedMessage {
  factory EndorsementsForResponse({
    $core.Iterable<EndorsementsForResponse_Entry>? endorsements,
  }) {
    final result = EndorsementsForResponse._();
    if (endorsements != null) result.endorsements.addAll(endorsements);
    return result;
  }

  EndorsementsForResponse._();

  factory EndorsementsForResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorsementsForResponse()..mergeFromBuffer(data, registry);
  factory EndorsementsForResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorsementsForResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EndorsementsForResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: EndorsementsForResponse.$_createMessage)
    ..pPM<EndorsementsForResponse_Entry>(
        1, _omitFieldNames ? '' : 'endorsements',
        subBuilder: EndorsementsForResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorsementsForResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorsementsForResponse copyWith(
          void Function(EndorsementsForResponse) updates) =>
      super.copyWith((message) => updates(message as EndorsementsForResponse))
          as EndorsementsForResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use EndorsementsForResponse() / EndorsementsForResponse.new instead')
  static EndorsementsForResponse create() => EndorsementsForResponse._();
  static $pb.GeneratedMessage $_createMessage() => EndorsementsForResponse._();
  @$core.override
  EndorsementsForResponse createEmptyInstance() => EndorsementsForResponse._();
  @$core.pragma('dart2js:noInline')
  static EndorsementsForResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EndorsementsForResponse>(
          EndorsementsForResponse.$_createMessage);
  static EndorsementsForResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<EndorsementsForResponse_Entry> get endorsements => $_getList(0);
}

class SubmitCredentialRequest extends $pb.GeneratedMessage {
  factory SubmitCredentialRequest({
    $core.String? path,
    $core.String? title,
    $core.String? issuer,
    $core.String? issuedOn,
    $core.String? expiresOn,
    $core.String? verifyUrl,
  }) {
    final result = SubmitCredentialRequest._();
    if (path != null) result.path = path;
    if (title != null) result.title = title;
    if (issuer != null) result.issuer = issuer;
    if (issuedOn != null) result.issuedOn = issuedOn;
    if (expiresOn != null) result.expiresOn = expiresOn;
    if (verifyUrl != null) result.verifyUrl = verifyUrl;
    return result;
  }

  SubmitCredentialRequest._();

  factory SubmitCredentialRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitCredentialRequest()..mergeFromBuffer(data, registry);
  factory SubmitCredentialRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitCredentialRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubmitCredentialRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SubmitCredentialRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'issuer')
    ..aOS(4, _omitFieldNames ? '' : 'issuedOn')
    ..aOS(5, _omitFieldNames ? '' : 'expiresOn')
    ..aOS(6, _omitFieldNames ? '' : 'verifyUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitCredentialRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitCredentialRequest copyWith(
          void Function(SubmitCredentialRequest) updates) =>
      super.copyWith((message) => updates(message as SubmitCredentialRequest))
          as SubmitCredentialRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SubmitCredentialRequest() / SubmitCredentialRequest.new instead')
  static SubmitCredentialRequest create() => SubmitCredentialRequest._();
  static $pb.GeneratedMessage $_createMessage() => SubmitCredentialRequest._();
  @$core.override
  SubmitCredentialRequest createEmptyInstance() => SubmitCredentialRequest._();
  @$core.pragma('dart2js:noInline')
  static SubmitCredentialRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubmitCredentialRequest>(
          SubmitCredentialRequest.$_createMessage);
  static SubmitCredentialRequest? _defaultInstance;

  /// The uploaded file: {user}/{uuid}.pdf|webp in the credentials store (media, W9).
  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get issuer => $_getSZ(2);
  @$pb.TagNumber(3)
  set issuer($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasIssuer() => $_has(2);
  @$pb.TagNumber(3)
  void clearIssuer() => $_clearField(3);

  /// YYYY-MM-DD
  @$pb.TagNumber(4)
  $core.String get issuedOn => $_getSZ(3);
  @$pb.TagNumber(4)
  set issuedOn($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIssuedOn() => $_has(3);
  @$pb.TagNumber(4)
  void clearIssuedOn() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get expiresOn => $_getSZ(4);
  @$pb.TagNumber(5)
  set expiresOn($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasExpiresOn() => $_has(4);
  @$pb.TagNumber(5)
  void clearExpiresOn() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get verifyUrl => $_getSZ(5);
  @$pb.TagNumber(6)
  set verifyUrl($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasVerifyUrl() => $_has(5);
  @$pb.TagNumber(6)
  void clearVerifyUrl() => $_clearField(6);
}

class SubmitCredentialResponse extends $pb.GeneratedMessage {
  factory SubmitCredentialResponse({
    $core.String? credentialId,
  }) {
    final result = SubmitCredentialResponse._();
    if (credentialId != null) result.credentialId = credentialId;
    return result;
  }

  SubmitCredentialResponse._();

  factory SubmitCredentialResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitCredentialResponse()..mergeFromBuffer(data, registry);
  factory SubmitCredentialResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitCredentialResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubmitCredentialResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SubmitCredentialResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'credentialId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitCredentialResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitCredentialResponse copyWith(
          void Function(SubmitCredentialResponse) updates) =>
      super.copyWith((message) => updates(message as SubmitCredentialResponse))
          as SubmitCredentialResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SubmitCredentialResponse() / SubmitCredentialResponse.new instead')
  static SubmitCredentialResponse create() => SubmitCredentialResponse._();
  static $pb.GeneratedMessage $_createMessage() => SubmitCredentialResponse._();
  @$core.override
  SubmitCredentialResponse createEmptyInstance() =>
      SubmitCredentialResponse._();
  @$core.pragma('dart2js:noInline')
  static SubmitCredentialResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubmitCredentialResponse>(
          SubmitCredentialResponse.$_createMessage);
  static SubmitCredentialResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get credentialId => $_getSZ(0);
  @$pb.TagNumber(1)
  set credentialId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCredentialId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCredentialId() => $_clearField(1);
}

class DeleteCredentialRequest extends $pb.GeneratedMessage {
  factory DeleteCredentialRequest({
    $core.String? credentialId,
  }) {
    final result = DeleteCredentialRequest._();
    if (credentialId != null) result.credentialId = credentialId;
    return result;
  }

  DeleteCredentialRequest._();

  factory DeleteCredentialRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteCredentialRequest()..mergeFromBuffer(data, registry);
  factory DeleteCredentialRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteCredentialRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteCredentialRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: DeleteCredentialRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'credentialId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteCredentialRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteCredentialRequest copyWith(
          void Function(DeleteCredentialRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteCredentialRequest))
          as DeleteCredentialRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteCredentialRequest() / DeleteCredentialRequest.new instead')
  static DeleteCredentialRequest create() => DeleteCredentialRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteCredentialRequest._();
  @$core.override
  DeleteCredentialRequest createEmptyInstance() => DeleteCredentialRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteCredentialRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteCredentialRequest>(
          DeleteCredentialRequest.$_createMessage);
  static DeleteCredentialRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get credentialId => $_getSZ(0);
  @$pb.TagNumber(1)
  set credentialId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCredentialId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCredentialId() => $_clearField(1);
}

class DeleteCredentialResponse extends $pb.GeneratedMessage {
  factory DeleteCredentialResponse() => DeleteCredentialResponse._();

  DeleteCredentialResponse._();

  factory DeleteCredentialResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteCredentialResponse()..mergeFromBuffer(data, registry);
  factory DeleteCredentialResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteCredentialResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteCredentialResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: DeleteCredentialResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteCredentialResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteCredentialResponse copyWith(
          void Function(DeleteCredentialResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteCredentialResponse))
          as DeleteCredentialResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteCredentialResponse() / DeleteCredentialResponse.new instead')
  static DeleteCredentialResponse create() => DeleteCredentialResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteCredentialResponse._();
  @$core.override
  DeleteCredentialResponse createEmptyInstance() =>
      DeleteCredentialResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteCredentialResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteCredentialResponse>(
          DeleteCredentialResponse.$_createMessage);
  static DeleteCredentialResponse? _defaultInstance;
}

class MyCredentialsRequest extends $pb.GeneratedMessage {
  factory MyCredentialsRequest() => MyCredentialsRequest._();

  MyCredentialsRequest._();

  factory MyCredentialsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyCredentialsRequest()..mergeFromBuffer(data, registry);
  factory MyCredentialsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyCredentialsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyCredentialsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: MyCredentialsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyCredentialsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyCredentialsRequest copyWith(void Function(MyCredentialsRequest) updates) =>
      super.copyWith((message) => updates(message as MyCredentialsRequest))
          as MyCredentialsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyCredentialsRequest() / MyCredentialsRequest.new instead')
  static MyCredentialsRequest create() => MyCredentialsRequest._();
  static $pb.GeneratedMessage $_createMessage() => MyCredentialsRequest._();
  @$core.override
  MyCredentialsRequest createEmptyInstance() => MyCredentialsRequest._();
  @$core.pragma('dart2js:noInline')
  static MyCredentialsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyCredentialsRequest>(
          MyCredentialsRequest.$_createMessage);
  static MyCredentialsRequest? _defaultInstance;
}

class Credential extends $pb.GeneratedMessage {
  factory Credential({
    $core.String? id,
    $core.String? title,
    $core.String? issuer,
    $core.String? issuedOn,
    $core.String? expiresOn,
    $core.String? verifyUrl,
    $core.String? fileType,
    $core.String? status,
    $core.String? reviewReason,
    $core.bool? recognised,
    $core.String? createdAt,
  }) {
    final result = Credential._();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (issuer != null) result.issuer = issuer;
    if (issuedOn != null) result.issuedOn = issuedOn;
    if (expiresOn != null) result.expiresOn = expiresOn;
    if (verifyUrl != null) result.verifyUrl = verifyUrl;
    if (fileType != null) result.fileType = fileType;
    if (status != null) result.status = status;
    if (reviewReason != null) result.reviewReason = reviewReason;
    if (recognised != null) result.recognised = recognised;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  Credential._();

  factory Credential.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Credential()..mergeFromBuffer(data, registry);
  factory Credential.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Credential()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Credential',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: Credential.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'issuer')
    ..aOS(4, _omitFieldNames ? '' : 'issuedOn')
    ..aOS(5, _omitFieldNames ? '' : 'expiresOn')
    ..aOS(6, _omitFieldNames ? '' : 'verifyUrl')
    ..aOS(7, _omitFieldNames ? '' : 'fileType')
    ..aOS(8, _omitFieldNames ? '' : 'status')
    ..aOS(9, _omitFieldNames ? '' : 'reviewReason')
    ..aOB(10, _omitFieldNames ? '' : 'recognised')
    ..aOS(11, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Credential clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Credential copyWith(void Function(Credential) updates) =>
      super.copyWith((message) => updates(message as Credential)) as Credential;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Credential() / Credential.new instead')
  static Credential create() => Credential._();
  static $pb.GeneratedMessage $_createMessage() => Credential._();
  @$core.override
  Credential createEmptyInstance() => Credential._();
  @$core.pragma('dart2js:noInline')
  static Credential getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Credential>(Credential.$_createMessage);
  static Credential? _defaultInstance;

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
  $core.String get issuer => $_getSZ(2);
  @$pb.TagNumber(3)
  set issuer($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasIssuer() => $_has(2);
  @$pb.TagNumber(3)
  void clearIssuer() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get issuedOn => $_getSZ(3);
  @$pb.TagNumber(4)
  set issuedOn($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIssuedOn() => $_has(3);
  @$pb.TagNumber(4)
  void clearIssuedOn() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get expiresOn => $_getSZ(4);
  @$pb.TagNumber(5)
  set expiresOn($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasExpiresOn() => $_has(4);
  @$pb.TagNumber(5)
  void clearExpiresOn() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get verifyUrl => $_getSZ(5);
  @$pb.TagNumber(6)
  set verifyUrl($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasVerifyUrl() => $_has(5);
  @$pb.TagNumber(6)
  void clearVerifyUrl() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get fileType => $_getSZ(6);
  @$pb.TagNumber(7)
  set fileType($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasFileType() => $_has(6);
  @$pb.TagNumber(7)
  void clearFileType() => $_clearField(7);

  /// pending | approved | rejected | expired
  @$pb.TagNumber(8)
  $core.String get status => $_getSZ(7);
  @$pb.TagNumber(8)
  set status($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasStatus() => $_has(7);
  @$pb.TagNumber(8)
  void clearStatus() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get reviewReason => $_getSZ(8);
  @$pb.TagNumber(9)
  set reviewReason($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasReviewReason() => $_has(8);
  @$pb.TagNumber(9)
  void clearReviewReason() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get recognised => $_getBF(9);
  @$pb.TagNumber(10)
  set recognised($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasRecognised() => $_has(9);
  @$pb.TagNumber(10)
  void clearRecognised() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get createdAt => $_getSZ(10);
  @$pb.TagNumber(11)
  set createdAt($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasCreatedAt() => $_has(10);
  @$pb.TagNumber(11)
  void clearCreatedAt() => $_clearField(11);
}

class MyCredentialsResponse extends $pb.GeneratedMessage {
  factory MyCredentialsResponse({
    $core.Iterable<Credential>? credentials,
  }) {
    final result = MyCredentialsResponse._();
    if (credentials != null) result.credentials.addAll(credentials);
    return result;
  }

  MyCredentialsResponse._();

  factory MyCredentialsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyCredentialsResponse()..mergeFromBuffer(data, registry);
  factory MyCredentialsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyCredentialsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyCredentialsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: MyCredentialsResponse.$_createMessage)
    ..pPM<Credential>(1, _omitFieldNames ? '' : 'credentials',
        subBuilder: Credential.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyCredentialsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyCredentialsResponse copyWith(
          void Function(MyCredentialsResponse) updates) =>
      super.copyWith((message) => updates(message as MyCredentialsResponse))
          as MyCredentialsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyCredentialsResponse() / MyCredentialsResponse.new instead')
  static MyCredentialsResponse create() => MyCredentialsResponse._();
  static $pb.GeneratedMessage $_createMessage() => MyCredentialsResponse._();
  @$core.override
  MyCredentialsResponse createEmptyInstance() => MyCredentialsResponse._();
  @$core.pragma('dart2js:noInline')
  static MyCredentialsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyCredentialsResponse>(
          MyCredentialsResponse.$_createMessage);
  static MyCredentialsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Credential> get credentials => $_getList(0);
}

class CredentialsForRequest extends $pb.GeneratedMessage {
  factory CredentialsForRequest({
    $core.String? userId,
  }) {
    final result = CredentialsForRequest._();
    if (userId != null) result.userId = userId;
    return result;
  }

  CredentialsForRequest._();

  factory CredentialsForRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CredentialsForRequest()..mergeFromBuffer(data, registry);
  factory CredentialsForRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CredentialsForRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CredentialsForRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: CredentialsForRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CredentialsForRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CredentialsForRequest copyWith(
          void Function(CredentialsForRequest) updates) =>
      super.copyWith((message) => updates(message as CredentialsForRequest))
          as CredentialsForRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CredentialsForRequest() / CredentialsForRequest.new instead')
  static CredentialsForRequest create() => CredentialsForRequest._();
  static $pb.GeneratedMessage $_createMessage() => CredentialsForRequest._();
  @$core.override
  CredentialsForRequest createEmptyInstance() => CredentialsForRequest._();
  @$core.pragma('dart2js:noInline')
  static CredentialsForRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CredentialsForRequest>(
          CredentialsForRequest.$_createMessage);
  static CredentialsForRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class CredentialsForResponse extends $pb.GeneratedMessage {
  factory CredentialsForResponse({
    $core.Iterable<Credential>? credentials,
  }) {
    final result = CredentialsForResponse._();
    if (credentials != null) result.credentials.addAll(credentials);
    return result;
  }

  CredentialsForResponse._();

  factory CredentialsForResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CredentialsForResponse()..mergeFromBuffer(data, registry);
  factory CredentialsForResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CredentialsForResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CredentialsForResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: CredentialsForResponse.$_createMessage)
    ..pPM<Credential>(1, _omitFieldNames ? '' : 'credentials',
        subBuilder: Credential.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CredentialsForResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CredentialsForResponse copyWith(
          void Function(CredentialsForResponse) updates) =>
      super.copyWith((message) => updates(message as CredentialsForResponse))
          as CredentialsForResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CredentialsForResponse() / CredentialsForResponse.new instead')
  static CredentialsForResponse create() => CredentialsForResponse._();
  static $pb.GeneratedMessage $_createMessage() => CredentialsForResponse._();
  @$core.override
  CredentialsForResponse createEmptyInstance() => CredentialsForResponse._();
  @$core.pragma('dart2js:noInline')
  static CredentialsForResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CredentialsForResponse>(
          CredentialsForResponse.$_createMessage);
  static CredentialsForResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Credential> get credentials => $_getList(0);
}

class OpsReviewCredentialRequest extends $pb.GeneratedMessage {
  factory OpsReviewCredentialRequest({
    $core.String? credentialId,
    $core.bool? approve,
    $core.String? reason,
    $core.String? issuerId,
  }) {
    final result = OpsReviewCredentialRequest._();
    if (credentialId != null) result.credentialId = credentialId;
    if (approve != null) result.approve = approve;
    if (reason != null) result.reason = reason;
    if (issuerId != null) result.issuerId = issuerId;
    return result;
  }

  OpsReviewCredentialRequest._();

  factory OpsReviewCredentialRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsReviewCredentialRequest()..mergeFromBuffer(data, registry);
  factory OpsReviewCredentialRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsReviewCredentialRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsReviewCredentialRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsReviewCredentialRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'credentialId')
    ..aOB(2, _omitFieldNames ? '' : 'approve')
    ..aOS(3, _omitFieldNames ? '' : 'reason')
    ..aOS(4, _omitFieldNames ? '' : 'issuerId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsReviewCredentialRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsReviewCredentialRequest copyWith(
          void Function(OpsReviewCredentialRequest) updates) =>
      super.copyWith(
              (message) => updates(message as OpsReviewCredentialRequest))
          as OpsReviewCredentialRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsReviewCredentialRequest() / OpsReviewCredentialRequest.new instead')
  static OpsReviewCredentialRequest create() => OpsReviewCredentialRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsReviewCredentialRequest._();
  @$core.override
  OpsReviewCredentialRequest createEmptyInstance() =>
      OpsReviewCredentialRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsReviewCredentialRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsReviewCredentialRequest>(
          OpsReviewCredentialRequest.$_createMessage);
  static OpsReviewCredentialRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get credentialId => $_getSZ(0);
  @$pb.TagNumber(1)
  set credentialId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCredentialId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCredentialId() => $_clearField(1);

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

  /// A recognised issuer's id when approving; empty for none.
  @$pb.TagNumber(4)
  $core.String get issuerId => $_getSZ(3);
  @$pb.TagNumber(4)
  set issuerId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIssuerId() => $_has(3);
  @$pb.TagNumber(4)
  void clearIssuerId() => $_clearField(4);
}

class OpsResolveReviewFlagRequest extends $pb.GeneratedMessage {
  factory OpsResolveReviewFlagRequest({
    $core.String? flagId,
    $core.bool? upheld,
    $core.String? note,
  }) {
    final result = OpsResolveReviewFlagRequest._();
    if (flagId != null) result.flagId = flagId;
    if (upheld != null) result.upheld = upheld;
    if (note != null) result.note = note;
    return result;
  }

  OpsResolveReviewFlagRequest._();

  factory OpsResolveReviewFlagRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsResolveReviewFlagRequest()..mergeFromBuffer(data, registry);
  factory OpsResolveReviewFlagRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsResolveReviewFlagRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsResolveReviewFlagRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsResolveReviewFlagRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'flagId')
    ..aOB(2, _omitFieldNames ? '' : 'upheld')
    ..aOS(3, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsResolveReviewFlagRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsResolveReviewFlagRequest copyWith(
          void Function(OpsResolveReviewFlagRequest) updates) =>
      super.copyWith(
              (message) => updates(message as OpsResolveReviewFlagRequest))
          as OpsResolveReviewFlagRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsResolveReviewFlagRequest() / OpsResolveReviewFlagRequest.new instead')
  static OpsResolveReviewFlagRequest create() =>
      OpsResolveReviewFlagRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsResolveReviewFlagRequest._();
  @$core.override
  OpsResolveReviewFlagRequest createEmptyInstance() =>
      OpsResolveReviewFlagRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsResolveReviewFlagRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsResolveReviewFlagRequest>(
          OpsResolveReviewFlagRequest.$_createMessage);
  static OpsResolveReviewFlagRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get flagId => $_getSZ(0);
  @$pb.TagNumber(1)
  set flagId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFlagId() => $_has(0);
  @$pb.TagNumber(1)
  void clearFlagId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get upheld => $_getBF(1);
  @$pb.TagNumber(2)
  set upheld($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUpheld() => $_has(1);
  @$pb.TagNumber(2)
  void clearUpheld() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get note => $_getSZ(2);
  @$pb.TagNumber(3)
  set note($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNote() => $_has(2);
  @$pb.TagNumber(3)
  void clearNote() => $_clearField(3);
}

class SearchVenturesResponse extends $pb.GeneratedMessage {
  factory SearchVenturesResponse({
    $core.Iterable<VentureSummary>? ventures,
  }) {
    final result = SearchVenturesResponse._();
    if (ventures != null) result.ventures.addAll(ventures);
    return result;
  }

  SearchVenturesResponse._();

  factory SearchVenturesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchVenturesResponse()..mergeFromBuffer(data, registry);
  factory SearchVenturesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchVenturesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SearchVenturesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SearchVenturesResponse.$_createMessage)
    ..pPM<VentureSummary>(1, _omitFieldNames ? '' : 'ventures',
        subBuilder: VentureSummary.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchVenturesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchVenturesResponse copyWith(
          void Function(SearchVenturesResponse) updates) =>
      super.copyWith((message) => updates(message as SearchVenturesResponse))
          as SearchVenturesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SearchVenturesResponse() / SearchVenturesResponse.new instead')
  static SearchVenturesResponse create() => SearchVenturesResponse._();
  static $pb.GeneratedMessage $_createMessage() => SearchVenturesResponse._();
  @$core.override
  SearchVenturesResponse createEmptyInstance() => SearchVenturesResponse._();
  @$core.pragma('dart2js:noInline')
  static SearchVenturesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SearchVenturesResponse>(
          SearchVenturesResponse.$_createMessage);
  static SearchVenturesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<VentureSummary> get ventures => $_getList(0);
}

class FollowedVentureUpdatesResponse extends $pb.GeneratedMessage {
  factory FollowedVentureUpdatesResponse({
    $core.Iterable<VentureUpdate>? updates,
  }) {
    final result = FollowedVentureUpdatesResponse._();
    if (updates != null) result.updates.addAll(updates);
    return result;
  }

  FollowedVentureUpdatesResponse._();

  factory FollowedVentureUpdatesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FollowedVentureUpdatesResponse()..mergeFromBuffer(data, registry);
  factory FollowedVentureUpdatesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FollowedVentureUpdatesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FollowedVentureUpdatesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: FollowedVentureUpdatesResponse.$_createMessage)
    ..pPM<VentureUpdate>(1, _omitFieldNames ? '' : 'updates',
        subBuilder: VentureUpdate.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FollowedVentureUpdatesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FollowedVentureUpdatesResponse copyWith(
          void Function(FollowedVentureUpdatesResponse) updates) =>
      super.copyWith(
              (message) => updates(message as FollowedVentureUpdatesResponse))
          as FollowedVentureUpdatesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FollowedVentureUpdatesResponse() / FollowedVentureUpdatesResponse.new instead')
  static FollowedVentureUpdatesResponse create() =>
      FollowedVentureUpdatesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      FollowedVentureUpdatesResponse._();
  @$core.override
  FollowedVentureUpdatesResponse createEmptyInstance() =>
      FollowedVentureUpdatesResponse._();
  @$core.pragma('dart2js:noInline')
  static FollowedVentureUpdatesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FollowedVentureUpdatesResponse>(
          FollowedVentureUpdatesResponse.$_createMessage);
  static FollowedVentureUpdatesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<VentureUpdate> get updates => $_getList(0);
}

class CorrectContributionResponse extends $pb.GeneratedMessage {
  factory CorrectContributionResponse({
    $core.String? contributionId,
  }) {
    final result = CorrectContributionResponse._();
    if (contributionId != null) result.contributionId = contributionId;
    return result;
  }

  CorrectContributionResponse._();

  factory CorrectContributionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CorrectContributionResponse()..mergeFromBuffer(data, registry);
  factory CorrectContributionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CorrectContributionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CorrectContributionResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: CorrectContributionResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'contributionId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CorrectContributionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CorrectContributionResponse copyWith(
          void Function(CorrectContributionResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CorrectContributionResponse))
          as CorrectContributionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CorrectContributionResponse() / CorrectContributionResponse.new instead')
  static CorrectContributionResponse create() =>
      CorrectContributionResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CorrectContributionResponse._();
  @$core.override
  CorrectContributionResponse createEmptyInstance() =>
      CorrectContributionResponse._();
  @$core.pragma('dart2js:noInline')
  static CorrectContributionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CorrectContributionResponse>(
          CorrectContributionResponse.$_createMessage);
  static CorrectContributionResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get contributionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set contributionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasContributionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearContributionId() => $_clearField(1);
}

class OpsCredentialQueueRequest extends $pb.GeneratedMessage {
  factory OpsCredentialQueueRequest({
    $core.String? status,
  }) {
    final result = OpsCredentialQueueRequest._();
    if (status != null) result.status = status;
    return result;
  }

  OpsCredentialQueueRequest._();

  factory OpsCredentialQueueRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCredentialQueueRequest()..mergeFromBuffer(data, registry);
  factory OpsCredentialQueueRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCredentialQueueRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsCredentialQueueRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsCredentialQueueRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCredentialQueueRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCredentialQueueRequest copyWith(
          void Function(OpsCredentialQueueRequest) updates) =>
      super.copyWith((message) => updates(message as OpsCredentialQueueRequest))
          as OpsCredentialQueueRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsCredentialQueueRequest() / OpsCredentialQueueRequest.new instead')
  static OpsCredentialQueueRequest create() => OpsCredentialQueueRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsCredentialQueueRequest._();
  @$core.override
  OpsCredentialQueueRequest createEmptyInstance() =>
      OpsCredentialQueueRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsCredentialQueueRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsCredentialQueueRequest>(
          OpsCredentialQueueRequest.$_createMessage);
  static OpsCredentialQueueRequest? _defaultInstance;

  /// credentials: pending | reviewed; code checks: submitted | graded; review flags: open.
  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

class OpsCredentialQueueResponse extends $pb.GeneratedMessage {
  factory OpsCredentialQueueResponse({
    $core.String? json,
  }) {
    final result = OpsCredentialQueueResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsCredentialQueueResponse._();

  factory OpsCredentialQueueResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCredentialQueueResponse()..mergeFromBuffer(data, registry);
  factory OpsCredentialQueueResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCredentialQueueResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsCredentialQueueResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsCredentialQueueResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCredentialQueueResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCredentialQueueResponse copyWith(
          void Function(OpsCredentialQueueResponse) updates) =>
      super.copyWith(
              (message) => updates(message as OpsCredentialQueueResponse))
          as OpsCredentialQueueResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsCredentialQueueResponse() / OpsCredentialQueueResponse.new instead')
  static OpsCredentialQueueResponse create() => OpsCredentialQueueResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsCredentialQueueResponse._();
  @$core.override
  OpsCredentialQueueResponse createEmptyInstance() =>
      OpsCredentialQueueResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsCredentialQueueResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsCredentialQueueResponse>(
          OpsCredentialQueueResponse.$_createMessage);
  static OpsCredentialQueueResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsCredentialCaseRequest extends $pb.GeneratedMessage {
  factory OpsCredentialCaseRequest({
    $core.String? id,
  }) {
    final result = OpsCredentialCaseRequest._();
    if (id != null) result.id = id;
    return result;
  }

  OpsCredentialCaseRequest._();

  factory OpsCredentialCaseRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCredentialCaseRequest()..mergeFromBuffer(data, registry);
  factory OpsCredentialCaseRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCredentialCaseRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsCredentialCaseRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsCredentialCaseRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCredentialCaseRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCredentialCaseRequest copyWith(
          void Function(OpsCredentialCaseRequest) updates) =>
      super.copyWith((message) => updates(message as OpsCredentialCaseRequest))
          as OpsCredentialCaseRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsCredentialCaseRequest() / OpsCredentialCaseRequest.new instead')
  static OpsCredentialCaseRequest create() => OpsCredentialCaseRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsCredentialCaseRequest._();
  @$core.override
  OpsCredentialCaseRequest createEmptyInstance() =>
      OpsCredentialCaseRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsCredentialCaseRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsCredentialCaseRequest>(
          OpsCredentialCaseRequest.$_createMessage);
  static OpsCredentialCaseRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class OpsCredentialCaseResponse extends $pb.GeneratedMessage {
  factory OpsCredentialCaseResponse({
    $core.String? json,
  }) {
    final result = OpsCredentialCaseResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsCredentialCaseResponse._();

  factory OpsCredentialCaseResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCredentialCaseResponse()..mergeFromBuffer(data, registry);
  factory OpsCredentialCaseResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsCredentialCaseResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsCredentialCaseResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsCredentialCaseResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCredentialCaseResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsCredentialCaseResponse copyWith(
          void Function(OpsCredentialCaseResponse) updates) =>
      super.copyWith((message) => updates(message as OpsCredentialCaseResponse))
          as OpsCredentialCaseResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsCredentialCaseResponse() / OpsCredentialCaseResponse.new instead')
  static OpsCredentialCaseResponse create() => OpsCredentialCaseResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsCredentialCaseResponse._();
  @$core.override
  OpsCredentialCaseResponse createEmptyInstance() =>
      OpsCredentialCaseResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsCredentialCaseResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsCredentialCaseResponse>(
          OpsCredentialCaseResponse.$_createMessage);
  static OpsCredentialCaseResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsClaimCredentialRequest extends $pb.GeneratedMessage {
  factory OpsClaimCredentialRequest({
    $core.String? id,
    $core.bool? claim,
  }) {
    final result = OpsClaimCredentialRequest._();
    if (id != null) result.id = id;
    if (claim != null) result.claim = claim;
    return result;
  }

  OpsClaimCredentialRequest._();

  factory OpsClaimCredentialRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsClaimCredentialRequest()..mergeFromBuffer(data, registry);
  factory OpsClaimCredentialRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsClaimCredentialRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsClaimCredentialRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsClaimCredentialRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOB(2, _omitFieldNames ? '' : 'claim')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsClaimCredentialRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsClaimCredentialRequest copyWith(
          void Function(OpsClaimCredentialRequest) updates) =>
      super.copyWith((message) => updates(message as OpsClaimCredentialRequest))
          as OpsClaimCredentialRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsClaimCredentialRequest() / OpsClaimCredentialRequest.new instead')
  static OpsClaimCredentialRequest create() => OpsClaimCredentialRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsClaimCredentialRequest._();
  @$core.override
  OpsClaimCredentialRequest createEmptyInstance() =>
      OpsClaimCredentialRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsClaimCredentialRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsClaimCredentialRequest>(
          OpsClaimCredentialRequest.$_createMessage);
  static OpsClaimCredentialRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get claim => $_getBF(1);
  @$pb.TagNumber(2)
  set claim($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasClaim() => $_has(1);
  @$pb.TagNumber(2)
  void clearClaim() => $_clearField(2);
}

class OpsClaimCredentialResponse extends $pb.GeneratedMessage {
  factory OpsClaimCredentialResponse({
    $core.bool? ok,
  }) {
    final result = OpsClaimCredentialResponse._();
    if (ok != null) result.ok = ok;
    return result;
  }

  OpsClaimCredentialResponse._();

  factory OpsClaimCredentialResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsClaimCredentialResponse()..mergeFromBuffer(data, registry);
  factory OpsClaimCredentialResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsClaimCredentialResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsClaimCredentialResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsClaimCredentialResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'ok')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsClaimCredentialResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsClaimCredentialResponse copyWith(
          void Function(OpsClaimCredentialResponse) updates) =>
      super.copyWith(
              (message) => updates(message as OpsClaimCredentialResponse))
          as OpsClaimCredentialResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsClaimCredentialResponse() / OpsClaimCredentialResponse.new instead')
  static OpsClaimCredentialResponse create() => OpsClaimCredentialResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsClaimCredentialResponse._();
  @$core.override
  OpsClaimCredentialResponse createEmptyInstance() =>
      OpsClaimCredentialResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsClaimCredentialResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsClaimCredentialResponse>(
          OpsClaimCredentialResponse.$_createMessage);
  static OpsClaimCredentialResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get ok => $_getBF(0);
  @$pb.TagNumber(1)
  set ok($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOk() => $_has(0);
  @$pb.TagNumber(1)
  void clearOk() => $_clearField(1);
}

class OpsReviewCredentialResponse extends $pb.GeneratedMessage {
  factory OpsReviewCredentialResponse({
    $core.bool? ok,
  }) {
    final result = OpsReviewCredentialResponse._();
    if (ok != null) result.ok = ok;
    return result;
  }

  OpsReviewCredentialResponse._();

  factory OpsReviewCredentialResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsReviewCredentialResponse()..mergeFromBuffer(data, registry);
  factory OpsReviewCredentialResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsReviewCredentialResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsReviewCredentialResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsReviewCredentialResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'ok')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsReviewCredentialResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsReviewCredentialResponse copyWith(
          void Function(OpsReviewCredentialResponse) updates) =>
      super.copyWith(
              (message) => updates(message as OpsReviewCredentialResponse))
          as OpsReviewCredentialResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsReviewCredentialResponse() / OpsReviewCredentialResponse.new instead')
  static OpsReviewCredentialResponse create() =>
      OpsReviewCredentialResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsReviewCredentialResponse._();
  @$core.override
  OpsReviewCredentialResponse createEmptyInstance() =>
      OpsReviewCredentialResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsReviewCredentialResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsReviewCredentialResponse>(
          OpsReviewCredentialResponse.$_createMessage);
  static OpsReviewCredentialResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get ok => $_getBF(0);
  @$pb.TagNumber(1)
  set ok($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOk() => $_has(0);
  @$pb.TagNumber(1)
  void clearOk() => $_clearField(1);
}

class OpsReviewFlagQueueRequest extends $pb.GeneratedMessage {
  factory OpsReviewFlagQueueRequest({
    $core.String? status,
  }) {
    final result = OpsReviewFlagQueueRequest._();
    if (status != null) result.status = status;
    return result;
  }

  OpsReviewFlagQueueRequest._();

  factory OpsReviewFlagQueueRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsReviewFlagQueueRequest()..mergeFromBuffer(data, registry);
  factory OpsReviewFlagQueueRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsReviewFlagQueueRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsReviewFlagQueueRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsReviewFlagQueueRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsReviewFlagQueueRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsReviewFlagQueueRequest copyWith(
          void Function(OpsReviewFlagQueueRequest) updates) =>
      super.copyWith((message) => updates(message as OpsReviewFlagQueueRequest))
          as OpsReviewFlagQueueRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsReviewFlagQueueRequest() / OpsReviewFlagQueueRequest.new instead')
  static OpsReviewFlagQueueRequest create() => OpsReviewFlagQueueRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsReviewFlagQueueRequest._();
  @$core.override
  OpsReviewFlagQueueRequest createEmptyInstance() =>
      OpsReviewFlagQueueRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsReviewFlagQueueRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsReviewFlagQueueRequest>(
          OpsReviewFlagQueueRequest.$_createMessage);
  static OpsReviewFlagQueueRequest? _defaultInstance;

  /// credentials: pending | reviewed; code checks: submitted | graded; review flags: open.
  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

class OpsReviewFlagQueueResponse extends $pb.GeneratedMessage {
  factory OpsReviewFlagQueueResponse({
    $core.String? json,
  }) {
    final result = OpsReviewFlagQueueResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsReviewFlagQueueResponse._();

  factory OpsReviewFlagQueueResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsReviewFlagQueueResponse()..mergeFromBuffer(data, registry);
  factory OpsReviewFlagQueueResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsReviewFlagQueueResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsReviewFlagQueueResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsReviewFlagQueueResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsReviewFlagQueueResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsReviewFlagQueueResponse copyWith(
          void Function(OpsReviewFlagQueueResponse) updates) =>
      super.copyWith(
              (message) => updates(message as OpsReviewFlagQueueResponse))
          as OpsReviewFlagQueueResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsReviewFlagQueueResponse() / OpsReviewFlagQueueResponse.new instead')
  static OpsReviewFlagQueueResponse create() => OpsReviewFlagQueueResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsReviewFlagQueueResponse._();
  @$core.override
  OpsReviewFlagQueueResponse createEmptyInstance() =>
      OpsReviewFlagQueueResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsReviewFlagQueueResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsReviewFlagQueueResponse>(
          OpsReviewFlagQueueResponse.$_createMessage);
  static OpsReviewFlagQueueResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsReviewFlagCaseRequest extends $pb.GeneratedMessage {
  factory OpsReviewFlagCaseRequest({
    $core.String? id,
  }) {
    final result = OpsReviewFlagCaseRequest._();
    if (id != null) result.id = id;
    return result;
  }

  OpsReviewFlagCaseRequest._();

  factory OpsReviewFlagCaseRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsReviewFlagCaseRequest()..mergeFromBuffer(data, registry);
  factory OpsReviewFlagCaseRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsReviewFlagCaseRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsReviewFlagCaseRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsReviewFlagCaseRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsReviewFlagCaseRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsReviewFlagCaseRequest copyWith(
          void Function(OpsReviewFlagCaseRequest) updates) =>
      super.copyWith((message) => updates(message as OpsReviewFlagCaseRequest))
          as OpsReviewFlagCaseRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsReviewFlagCaseRequest() / OpsReviewFlagCaseRequest.new instead')
  static OpsReviewFlagCaseRequest create() => OpsReviewFlagCaseRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsReviewFlagCaseRequest._();
  @$core.override
  OpsReviewFlagCaseRequest createEmptyInstance() =>
      OpsReviewFlagCaseRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsReviewFlagCaseRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsReviewFlagCaseRequest>(
          OpsReviewFlagCaseRequest.$_createMessage);
  static OpsReviewFlagCaseRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class OpsReviewFlagCaseResponse extends $pb.GeneratedMessage {
  factory OpsReviewFlagCaseResponse({
    $core.String? json,
  }) {
    final result = OpsReviewFlagCaseResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsReviewFlagCaseResponse._();

  factory OpsReviewFlagCaseResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsReviewFlagCaseResponse()..mergeFromBuffer(data, registry);
  factory OpsReviewFlagCaseResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsReviewFlagCaseResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsReviewFlagCaseResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsReviewFlagCaseResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsReviewFlagCaseResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsReviewFlagCaseResponse copyWith(
          void Function(OpsReviewFlagCaseResponse) updates) =>
      super.copyWith((message) => updates(message as OpsReviewFlagCaseResponse))
          as OpsReviewFlagCaseResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsReviewFlagCaseResponse() / OpsReviewFlagCaseResponse.new instead')
  static OpsReviewFlagCaseResponse create() => OpsReviewFlagCaseResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsReviewFlagCaseResponse._();
  @$core.override
  OpsReviewFlagCaseResponse createEmptyInstance() =>
      OpsReviewFlagCaseResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsReviewFlagCaseResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsReviewFlagCaseResponse>(
          OpsReviewFlagCaseResponse.$_createMessage);
  static OpsReviewFlagCaseResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsClaimReviewFlagRequest extends $pb.GeneratedMessage {
  factory OpsClaimReviewFlagRequest({
    $core.String? id,
    $core.bool? claim,
  }) {
    final result = OpsClaimReviewFlagRequest._();
    if (id != null) result.id = id;
    if (claim != null) result.claim = claim;
    return result;
  }

  OpsClaimReviewFlagRequest._();

  factory OpsClaimReviewFlagRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsClaimReviewFlagRequest()..mergeFromBuffer(data, registry);
  factory OpsClaimReviewFlagRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsClaimReviewFlagRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsClaimReviewFlagRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsClaimReviewFlagRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOB(2, _omitFieldNames ? '' : 'claim')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsClaimReviewFlagRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsClaimReviewFlagRequest copyWith(
          void Function(OpsClaimReviewFlagRequest) updates) =>
      super.copyWith((message) => updates(message as OpsClaimReviewFlagRequest))
          as OpsClaimReviewFlagRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsClaimReviewFlagRequest() / OpsClaimReviewFlagRequest.new instead')
  static OpsClaimReviewFlagRequest create() => OpsClaimReviewFlagRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsClaimReviewFlagRequest._();
  @$core.override
  OpsClaimReviewFlagRequest createEmptyInstance() =>
      OpsClaimReviewFlagRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsClaimReviewFlagRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsClaimReviewFlagRequest>(
          OpsClaimReviewFlagRequest.$_createMessage);
  static OpsClaimReviewFlagRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get claim => $_getBF(1);
  @$pb.TagNumber(2)
  set claim($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasClaim() => $_has(1);
  @$pb.TagNumber(2)
  void clearClaim() => $_clearField(2);
}

class OpsClaimReviewFlagResponse extends $pb.GeneratedMessage {
  factory OpsClaimReviewFlagResponse({
    $core.bool? ok,
  }) {
    final result = OpsClaimReviewFlagResponse._();
    if (ok != null) result.ok = ok;
    return result;
  }

  OpsClaimReviewFlagResponse._();

  factory OpsClaimReviewFlagResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsClaimReviewFlagResponse()..mergeFromBuffer(data, registry);
  factory OpsClaimReviewFlagResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsClaimReviewFlagResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsClaimReviewFlagResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsClaimReviewFlagResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'ok')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsClaimReviewFlagResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsClaimReviewFlagResponse copyWith(
          void Function(OpsClaimReviewFlagResponse) updates) =>
      super.copyWith(
              (message) => updates(message as OpsClaimReviewFlagResponse))
          as OpsClaimReviewFlagResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsClaimReviewFlagResponse() / OpsClaimReviewFlagResponse.new instead')
  static OpsClaimReviewFlagResponse create() => OpsClaimReviewFlagResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsClaimReviewFlagResponse._();
  @$core.override
  OpsClaimReviewFlagResponse createEmptyInstance() =>
      OpsClaimReviewFlagResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsClaimReviewFlagResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsClaimReviewFlagResponse>(
          OpsClaimReviewFlagResponse.$_createMessage);
  static OpsClaimReviewFlagResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get ok => $_getBF(0);
  @$pb.TagNumber(1)
  set ok($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOk() => $_has(0);
  @$pb.TagNumber(1)
  void clearOk() => $_clearField(1);
}

class OpsResolveReviewFlagResponse extends $pb.GeneratedMessage {
  factory OpsResolveReviewFlagResponse({
    $core.bool? ok,
  }) {
    final result = OpsResolveReviewFlagResponse._();
    if (ok != null) result.ok = ok;
    return result;
  }

  OpsResolveReviewFlagResponse._();

  factory OpsResolveReviewFlagResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsResolveReviewFlagResponse()..mergeFromBuffer(data, registry);
  factory OpsResolveReviewFlagResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsResolveReviewFlagResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsResolveReviewFlagResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsResolveReviewFlagResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'ok')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsResolveReviewFlagResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsResolveReviewFlagResponse copyWith(
          void Function(OpsResolveReviewFlagResponse) updates) =>
      super.copyWith(
              (message) => updates(message as OpsResolveReviewFlagResponse))
          as OpsResolveReviewFlagResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsResolveReviewFlagResponse() / OpsResolveReviewFlagResponse.new instead')
  static OpsResolveReviewFlagResponse create() =>
      OpsResolveReviewFlagResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsResolveReviewFlagResponse._();
  @$core.override
  OpsResolveReviewFlagResponse createEmptyInstance() =>
      OpsResolveReviewFlagResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsResolveReviewFlagResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsResolveReviewFlagResponse>(
          OpsResolveReviewFlagResponse.$_createMessage);
  static OpsResolveReviewFlagResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get ok => $_getBF(0);
  @$pb.TagNumber(1)
  set ok($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOk() => $_has(0);
  @$pb.TagNumber(1)
  void clearOk() => $_clearField(1);
}

class CvFactsRequest extends $pb.GeneratedMessage {
  factory CvFactsRequest({
    $core.String? userId,
  }) {
    final result = CvFactsRequest._();
    if (userId != null) result.userId = userId;
    return result;
  }

  CvFactsRequest._();

  factory CvFactsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CvFactsRequest()..mergeFromBuffer(data, registry);
  factory CvFactsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CvFactsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CvFactsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: CvFactsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CvFactsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CvFactsRequest copyWith(void Function(CvFactsRequest) updates) =>
      super.copyWith((message) => updates(message as CvFactsRequest))
          as CvFactsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CvFactsRequest() / CvFactsRequest.new instead')
  static CvFactsRequest create() => CvFactsRequest._();
  static $pb.GeneratedMessage $_createMessage() => CvFactsRequest._();
  @$core.override
  CvFactsRequest createEmptyInstance() => CvFactsRequest._();
  @$core.pragma('dart2js:noInline')
  static CvFactsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CvFactsRequest>(
          CvFactsRequest.$_createMessage);
  static CvFactsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class CvFactsResponse extends $pb.GeneratedMessage {
  factory CvFactsResponse({
    $core.String? json,
  }) {
    final result = CvFactsResponse._();
    if (json != null) result.json = json;
    return result;
  }

  CvFactsResponse._();

  factory CvFactsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CvFactsResponse()..mergeFromBuffer(data, registry);
  factory CvFactsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CvFactsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CvFactsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: CvFactsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CvFactsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CvFactsResponse copyWith(void Function(CvFactsResponse) updates) =>
      super.copyWith((message) => updates(message as CvFactsResponse))
          as CvFactsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CvFactsResponse() / CvFactsResponse.new instead')
  static CvFactsResponse create() => CvFactsResponse._();
  static $pb.GeneratedMessage $_createMessage() => CvFactsResponse._();
  @$core.override
  CvFactsResponse createEmptyInstance() => CvFactsResponse._();
  @$core.pragma('dart2js:noInline')
  static CvFactsResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CvFactsResponse>(
          CvFactsResponse.$_createMessage);
  static CvFactsResponse? _defaultInstance;

  /// {skills, projects, open_source, endorsements, credentials, top_skills, projects_count, completed_count,
  /// pull_requests_count}, shaped as the stack's cv_snapshot_base built them.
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
    $core.Iterable<$core.String>? ventureIds,
    $core.Iterable<$core.String>? skillIds,
    $core.Iterable<$core.String>? credentialIds,
  }) {
    final result = NoticeFactsRequest._();
    if (ventureIds != null) result.ventureIds.addAll(ventureIds);
    if (skillIds != null) result.skillIds.addAll(skillIds);
    if (credentialIds != null) result.credentialIds.addAll(credentialIds);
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
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: NoticeFactsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'ventureIds')
    ..pPS(2, _omitFieldNames ? '' : 'skillIds')
    ..pPS(3, _omitFieldNames ? '' : 'credentialIds')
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
  $pb.PbList<$core.String> get ventureIds => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get skillIds => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get credentialIds => $_getList(2);
}

class NoticeFactsResponse_Named extends $pb.GeneratedMessage {
  factory NoticeFactsResponse_Named({
    $core.String? id,
    $core.String? name,
  }) {
    final result = NoticeFactsResponse_Named._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    return result;
  }

  NoticeFactsResponse_Named._();

  factory NoticeFactsResponse_Named.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Named()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse_Named.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Named()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse.Named',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: NoticeFactsResponse_Named.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Named clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Named copyWith(
          void Function(NoticeFactsResponse_Named) updates) =>
      super.copyWith((message) => updates(message as NoticeFactsResponse_Named))
          as NoticeFactsResponse_Named;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NoticeFactsResponse_Named() / NoticeFactsResponse_Named.new instead')
  static NoticeFactsResponse_Named create() => NoticeFactsResponse_Named._();
  static $pb.GeneratedMessage $_createMessage() =>
      NoticeFactsResponse_Named._();
  @$core.override
  NoticeFactsResponse_Named createEmptyInstance() =>
      NoticeFactsResponse_Named._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse_Named getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse_Named>(
          NoticeFactsResponse_Named.$_createMessage);
  static NoticeFactsResponse_Named? _defaultInstance;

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
}

class NoticeFactsResponse_Credential extends $pb.GeneratedMessage {
  factory NoticeFactsResponse_Credential({
    $core.String? id,
    $core.String? title,
    $core.String? reviewReason,
  }) {
    final result = NoticeFactsResponse_Credential._();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (reviewReason != null) result.reviewReason = reviewReason;
    return result;
  }

  NoticeFactsResponse_Credential._();

  factory NoticeFactsResponse_Credential.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Credential()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse_Credential.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Credential()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse.Credential',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: NoticeFactsResponse_Credential.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'reviewReason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Credential clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Credential copyWith(
          void Function(NoticeFactsResponse_Credential) updates) =>
      super.copyWith(
              (message) => updates(message as NoticeFactsResponse_Credential))
          as NoticeFactsResponse_Credential;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NoticeFactsResponse_Credential() / NoticeFactsResponse_Credential.new instead')
  static NoticeFactsResponse_Credential create() =>
      NoticeFactsResponse_Credential._();
  static $pb.GeneratedMessage $_createMessage() =>
      NoticeFactsResponse_Credential._();
  @$core.override
  NoticeFactsResponse_Credential createEmptyInstance() =>
      NoticeFactsResponse_Credential._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse_Credential getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse_Credential>(
          NoticeFactsResponse_Credential.$_createMessage);
  static NoticeFactsResponse_Credential? _defaultInstance;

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
  $core.String get reviewReason => $_getSZ(2);
  @$pb.TagNumber(3)
  set reviewReason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReviewReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearReviewReason() => $_clearField(3);
}

class NoticeFactsResponse_Venture extends $pb.GeneratedMessage {
  factory NoticeFactsResponse_Venture({
    $core.String? id,
    $core.String? title,
    $core.String? ownerId,
    $core.Iterable<$core.String>? memberIds,
  }) {
    final result = NoticeFactsResponse_Venture._();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (ownerId != null) result.ownerId = ownerId;
    if (memberIds != null) result.memberIds.addAll(memberIds);
    return result;
  }

  NoticeFactsResponse_Venture._();

  factory NoticeFactsResponse_Venture.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Venture()..mergeFromBuffer(data, registry);
  factory NoticeFactsResponse_Venture.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NoticeFactsResponse_Venture()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NoticeFactsResponse.Venture',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: NoticeFactsResponse_Venture.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'ownerId')
    ..pPS(4, _omitFieldNames ? '' : 'memberIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Venture clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NoticeFactsResponse_Venture copyWith(
          void Function(NoticeFactsResponse_Venture) updates) =>
      super.copyWith(
              (message) => updates(message as NoticeFactsResponse_Venture))
          as NoticeFactsResponse_Venture;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NoticeFactsResponse_Venture() / NoticeFactsResponse_Venture.new instead')
  static NoticeFactsResponse_Venture create() =>
      NoticeFactsResponse_Venture._();
  static $pb.GeneratedMessage $_createMessage() =>
      NoticeFactsResponse_Venture._();
  @$core.override
  NoticeFactsResponse_Venture createEmptyInstance() =>
      NoticeFactsResponse_Venture._();
  @$core.pragma('dart2js:noInline')
  static NoticeFactsResponse_Venture getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NoticeFactsResponse_Venture>(
          NoticeFactsResponse_Venture.$_createMessage);
  static NoticeFactsResponse_Venture? _defaultInstance;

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
  $core.String get ownerId => $_getSZ(2);
  @$pb.TagNumber(3)
  set ownerId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOwnerId() => $_has(2);
  @$pb.TagNumber(3)
  void clearOwnerId() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get memberIds => $_getList(3);
}

class NoticeFactsResponse extends $pb.GeneratedMessage {
  factory NoticeFactsResponse({
    $core.Iterable<NoticeFactsResponse_Venture>? ventures,
    $core.Iterable<NoticeFactsResponse_Named>? skills,
    $core.Iterable<NoticeFactsResponse_Credential>? credentials,
  }) {
    final result = NoticeFactsResponse._();
    if (ventures != null) result.ventures.addAll(ventures);
    if (skills != null) result.skills.addAll(skills);
    if (credentials != null) result.credentials.addAll(credentials);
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
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: NoticeFactsResponse.$_createMessage)
    ..pPM<NoticeFactsResponse_Venture>(1, _omitFieldNames ? '' : 'ventures',
        subBuilder: NoticeFactsResponse_Venture.$_createMessage)
    ..pPM<NoticeFactsResponse_Named>(2, _omitFieldNames ? '' : 'skills',
        subBuilder: NoticeFactsResponse_Named.$_createMessage)
    ..pPM<NoticeFactsResponse_Credential>(
        3, _omitFieldNames ? '' : 'credentials',
        subBuilder: NoticeFactsResponse_Credential.$_createMessage)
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
  $pb.PbList<NoticeFactsResponse_Venture> get ventures => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<NoticeFactsResponse_Named> get skills => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<NoticeFactsResponse_Credential> get credentials => $_getList(2);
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
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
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

  /// venture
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
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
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
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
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
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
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
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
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

  /// credential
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
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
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
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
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
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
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

class OpeningItemsRequest extends $pb.GeneratedMessage {
  factory OpeningItemsRequest({
    $core.String? userId,
    $core.Iterable<$core.String>? categories,
  }) {
    final result = OpeningItemsRequest._();
    if (userId != null) result.userId = userId;
    if (categories != null) result.categories.addAll(categories);
    return result;
  }

  OpeningItemsRequest._();

  factory OpeningItemsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpeningItemsRequest()..mergeFromBuffer(data, registry);
  factory OpeningItemsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpeningItemsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpeningItemsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpeningItemsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..pPS(2, _omitFieldNames ? '' : 'categories')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpeningItemsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpeningItemsRequest copyWith(void Function(OpeningItemsRequest) updates) =>
      super.copyWith((message) => updates(message as OpeningItemsRequest))
          as OpeningItemsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use OpeningItemsRequest() / OpeningItemsRequest.new instead')
  static OpeningItemsRequest create() => OpeningItemsRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpeningItemsRequest._();
  @$core.override
  OpeningItemsRequest createEmptyInstance() => OpeningItemsRequest._();
  @$core.pragma('dart2js:noInline')
  static OpeningItemsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpeningItemsRequest>(
          OpeningItemsRequest.$_createMessage);
  static OpeningItemsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  /// venture_roles | new_ventures (the last: the university's ventures of the past week, for "this week").
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get categories => $_getList(1);
}

class OpeningItemsResponse_Item extends $pb.GeneratedMessage {
  factory OpeningItemsResponse_Item({
    $core.String? category,
    $core.String? id,
    $core.String? kind,
    $core.String? title,
    $core.String? host,
    $core.String? detail,
    $core.String? href,
    $core.String? deadline,
    $core.String? createdAt,
    $core.bool? matched,
  }) {
    final result = OpeningItemsResponse_Item._();
    if (category != null) result.category = category;
    if (id != null) result.id = id;
    if (kind != null) result.kind = kind;
    if (title != null) result.title = title;
    if (host != null) result.host = host;
    if (detail != null) result.detail = detail;
    if (href != null) result.href = href;
    if (deadline != null) result.deadline = deadline;
    if (createdAt != null) result.createdAt = createdAt;
    if (matched != null) result.matched = matched;
    return result;
  }

  OpeningItemsResponse_Item._();

  factory OpeningItemsResponse_Item.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpeningItemsResponse_Item()..mergeFromBuffer(data, registry);
  factory OpeningItemsResponse_Item.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpeningItemsResponse_Item()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpeningItemsResponse.Item',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpeningItemsResponse_Item.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'category')
    ..aOS(2, _omitFieldNames ? '' : 'id')
    ..aOS(3, _omitFieldNames ? '' : 'kind')
    ..aOS(4, _omitFieldNames ? '' : 'title')
    ..aOS(5, _omitFieldNames ? '' : 'host')
    ..aOS(6, _omitFieldNames ? '' : 'detail')
    ..aOS(7, _omitFieldNames ? '' : 'href')
    ..aOS(8, _omitFieldNames ? '' : 'deadline')
    ..aOS(9, _omitFieldNames ? '' : 'createdAt')
    ..aOB(10, _omitFieldNames ? '' : 'matched')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpeningItemsResponse_Item clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpeningItemsResponse_Item copyWith(
          void Function(OpeningItemsResponse_Item) updates) =>
      super.copyWith((message) => updates(message as OpeningItemsResponse_Item))
          as OpeningItemsResponse_Item;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpeningItemsResponse_Item() / OpeningItemsResponse_Item.new instead')
  static OpeningItemsResponse_Item create() => OpeningItemsResponse_Item._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpeningItemsResponse_Item._();
  @$core.override
  OpeningItemsResponse_Item createEmptyInstance() =>
      OpeningItemsResponse_Item._();
  @$core.pragma('dart2js:noInline')
  static OpeningItemsResponse_Item getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpeningItemsResponse_Item>(
          OpeningItemsResponse_Item.$_createMessage);
  static OpeningItemsResponse_Item? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get category => $_getSZ(0);
  @$pb.TagNumber(1)
  set category($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCategory() => $_has(0);
  @$pb.TagNumber(1)
  void clearCategory() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get id => $_getSZ(1);
  @$pb.TagNumber(2)
  set id($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasId() => $_has(1);
  @$pb.TagNumber(2)
  void clearId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get kind => $_getSZ(2);
  @$pb.TagNumber(3)
  set kind($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasKind() => $_has(2);
  @$pb.TagNumber(3)
  void clearKind() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get title => $_getSZ(3);
  @$pb.TagNumber(4)
  set title($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTitle() => $_has(3);
  @$pb.TagNumber(4)
  void clearTitle() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get host => $_getSZ(4);
  @$pb.TagNumber(5)
  set host($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasHost() => $_has(4);
  @$pb.TagNumber(5)
  void clearHost() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get detail => $_getSZ(5);
  @$pb.TagNumber(6)
  set detail($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDetail() => $_has(5);
  @$pb.TagNumber(6)
  void clearDetail() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get href => $_getSZ(6);
  @$pb.TagNumber(7)
  set href($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasHref() => $_has(6);
  @$pb.TagNumber(7)
  void clearHref() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get deadline => $_getSZ(7);
  @$pb.TagNumber(8)
  set deadline($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDeadline() => $_has(7);
  @$pb.TagNumber(8)
  void clearDeadline() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get createdAt => $_getSZ(8);
  @$pb.TagNumber(9)
  set createdAt($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasCreatedAt() => $_has(8);
  @$pb.TagNumber(9)
  void clearCreatedAt() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get matched => $_getBF(9);
  @$pb.TagNumber(10)
  set matched($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasMatched() => $_has(9);
  @$pb.TagNumber(10)
  void clearMatched() => $_clearField(10);
}

class OpeningItemsResponse extends $pb.GeneratedMessage {
  factory OpeningItemsResponse({
    $core.Iterable<OpeningItemsResponse_Item>? items,
  }) {
    final result = OpeningItemsResponse._();
    if (items != null) result.items.addAll(items);
    return result;
  }

  OpeningItemsResponse._();

  factory OpeningItemsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpeningItemsResponse()..mergeFromBuffer(data, registry);
  factory OpeningItemsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpeningItemsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpeningItemsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpeningItemsResponse.$_createMessage)
    ..pPM<OpeningItemsResponse_Item>(1, _omitFieldNames ? '' : 'items',
        subBuilder: OpeningItemsResponse_Item.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpeningItemsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpeningItemsResponse copyWith(void Function(OpeningItemsResponse) updates) =>
      super.copyWith((message) => updates(message as OpeningItemsResponse))
          as OpeningItemsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpeningItemsResponse() / OpeningItemsResponse.new instead')
  static OpeningItemsResponse create() => OpeningItemsResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpeningItemsResponse._();
  @$core.override
  OpeningItemsResponse createEmptyInstance() => OpeningItemsResponse._();
  @$core.pragma('dart2js:noInline')
  static OpeningItemsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpeningItemsResponse>(
          OpeningItemsResponse.$_createMessage);
  static OpeningItemsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<OpeningItemsResponse_Item> get items => $_getList(0);
}

class GithubLoginOfRequest extends $pb.GeneratedMessage {
  factory GithubLoginOfRequest({
    $core.String? userId,
  }) {
    final result = GithubLoginOfRequest._();
    if (userId != null) result.userId = userId;
    return result;
  }

  GithubLoginOfRequest._();

  factory GithubLoginOfRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GithubLoginOfRequest()..mergeFromBuffer(data, registry);
  factory GithubLoginOfRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GithubLoginOfRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GithubLoginOfRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: GithubLoginOfRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GithubLoginOfRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GithubLoginOfRequest copyWith(void Function(GithubLoginOfRequest) updates) =>
      super.copyWith((message) => updates(message as GithubLoginOfRequest))
          as GithubLoginOfRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GithubLoginOfRequest() / GithubLoginOfRequest.new instead')
  static GithubLoginOfRequest create() => GithubLoginOfRequest._();
  static $pb.GeneratedMessage $_createMessage() => GithubLoginOfRequest._();
  @$core.override
  GithubLoginOfRequest createEmptyInstance() => GithubLoginOfRequest._();
  @$core.pragma('dart2js:noInline')
  static GithubLoginOfRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GithubLoginOfRequest>(
          GithubLoginOfRequest.$_createMessage);
  static GithubLoginOfRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class GithubLoginOfResponse extends $pb.GeneratedMessage {
  factory GithubLoginOfResponse({
    $core.String? login,
  }) {
    final result = GithubLoginOfResponse._();
    if (login != null) result.login = login;
    return result;
  }

  GithubLoginOfResponse._();

  factory GithubLoginOfResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GithubLoginOfResponse()..mergeFromBuffer(data, registry);
  factory GithubLoginOfResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GithubLoginOfResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GithubLoginOfResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: GithubLoginOfResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'login')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GithubLoginOfResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GithubLoginOfResponse copyWith(
          void Function(GithubLoginOfResponse) updates) =>
      super.copyWith((message) => updates(message as GithubLoginOfResponse))
          as GithubLoginOfResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GithubLoginOfResponse() / GithubLoginOfResponse.new instead')
  static GithubLoginOfResponse create() => GithubLoginOfResponse._();
  static $pb.GeneratedMessage $_createMessage() => GithubLoginOfResponse._();
  @$core.override
  GithubLoginOfResponse createEmptyInstance() => GithubLoginOfResponse._();
  @$core.pragma('dart2js:noInline')
  static GithubLoginOfResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GithubLoginOfResponse>(
          GithubLoginOfResponse.$_createMessage);
  static GithubLoginOfResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get login => $_getSZ(0);
  @$pb.TagNumber(1)
  set login($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLogin() => $_has(0);
  @$pb.TagNumber(1)
  void clearLogin() => $_clearField(1);
}

class ClaimedSkillsRequest extends $pb.GeneratedMessage {
  factory ClaimedSkillsRequest() => ClaimedSkillsRequest._();

  ClaimedSkillsRequest._();

  factory ClaimedSkillsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimedSkillsRequest()..mergeFromBuffer(data, registry);
  factory ClaimedSkillsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimedSkillsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClaimedSkillsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ClaimedSkillsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimedSkillsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimedSkillsRequest copyWith(void Function(ClaimedSkillsRequest) updates) =>
      super.copyWith((message) => updates(message as ClaimedSkillsRequest))
          as ClaimedSkillsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ClaimedSkillsRequest() / ClaimedSkillsRequest.new instead')
  static ClaimedSkillsRequest create() => ClaimedSkillsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ClaimedSkillsRequest._();
  @$core.override
  ClaimedSkillsRequest createEmptyInstance() => ClaimedSkillsRequest._();
  @$core.pragma('dart2js:noInline')
  static ClaimedSkillsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClaimedSkillsRequest>(
          ClaimedSkillsRequest.$_createMessage);
  static ClaimedSkillsRequest? _defaultInstance;
}

class ClaimedSkillsResponse extends $pb.GeneratedMessage {
  factory ClaimedSkillsResponse({
    $core.Iterable<$core.String>? skillIds,
  }) {
    final result = ClaimedSkillsResponse._();
    if (skillIds != null) result.skillIds.addAll(skillIds);
    return result;
  }

  ClaimedSkillsResponse._();

  factory ClaimedSkillsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimedSkillsResponse()..mergeFromBuffer(data, registry);
  factory ClaimedSkillsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimedSkillsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClaimedSkillsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ClaimedSkillsResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'skillIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimedSkillsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimedSkillsResponse copyWith(
          void Function(ClaimedSkillsResponse) updates) =>
      super.copyWith((message) => updates(message as ClaimedSkillsResponse))
          as ClaimedSkillsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ClaimedSkillsResponse() / ClaimedSkillsResponse.new instead')
  static ClaimedSkillsResponse create() => ClaimedSkillsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ClaimedSkillsResponse._();
  @$core.override
  ClaimedSkillsResponse createEmptyInstance() => ClaimedSkillsResponse._();
  @$core.pragma('dart2js:noInline')
  static ClaimedSkillsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClaimedSkillsResponse>(
          ClaimedSkillsResponse.$_createMessage);
  static ClaimedSkillsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get skillIds => $_getList(0);
}

class SetClaimedSkillsRequest extends $pb.GeneratedMessage {
  factory SetClaimedSkillsRequest({
    $core.Iterable<$core.String>? skillIds,
  }) {
    final result = SetClaimedSkillsRequest._();
    if (skillIds != null) result.skillIds.addAll(skillIds);
    return result;
  }

  SetClaimedSkillsRequest._();

  factory SetClaimedSkillsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetClaimedSkillsRequest()..mergeFromBuffer(data, registry);
  factory SetClaimedSkillsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetClaimedSkillsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetClaimedSkillsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SetClaimedSkillsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'skillIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetClaimedSkillsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetClaimedSkillsRequest copyWith(
          void Function(SetClaimedSkillsRequest) updates) =>
      super.copyWith((message) => updates(message as SetClaimedSkillsRequest))
          as SetClaimedSkillsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetClaimedSkillsRequest() / SetClaimedSkillsRequest.new instead')
  static SetClaimedSkillsRequest create() => SetClaimedSkillsRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetClaimedSkillsRequest._();
  @$core.override
  SetClaimedSkillsRequest createEmptyInstance() => SetClaimedSkillsRequest._();
  @$core.pragma('dart2js:noInline')
  static SetClaimedSkillsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetClaimedSkillsRequest>(
          SetClaimedSkillsRequest.$_createMessage);
  static SetClaimedSkillsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get skillIds => $_getList(0);
}

class SetClaimedSkillsResponse extends $pb.GeneratedMessage {
  factory SetClaimedSkillsResponse({
    $core.Iterable<$core.String>? skillIds,
  }) {
    final result = SetClaimedSkillsResponse._();
    if (skillIds != null) result.skillIds.addAll(skillIds);
    return result;
  }

  SetClaimedSkillsResponse._();

  factory SetClaimedSkillsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetClaimedSkillsResponse()..mergeFromBuffer(data, registry);
  factory SetClaimedSkillsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetClaimedSkillsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetClaimedSkillsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: SetClaimedSkillsResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'skillIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetClaimedSkillsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetClaimedSkillsResponse copyWith(
          void Function(SetClaimedSkillsResponse) updates) =>
      super.copyWith((message) => updates(message as SetClaimedSkillsResponse))
          as SetClaimedSkillsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetClaimedSkillsResponse() / SetClaimedSkillsResponse.new instead')
  static SetClaimedSkillsResponse create() => SetClaimedSkillsResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetClaimedSkillsResponse._();
  @$core.override
  SetClaimedSkillsResponse createEmptyInstance() =>
      SetClaimedSkillsResponse._();
  @$core.pragma('dart2js:noInline')
  static SetClaimedSkillsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetClaimedSkillsResponse>(
          SetClaimedSkillsResponse.$_createMessage);
  static SetClaimedSkillsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get skillIds => $_getList(0);
}

class MyContributionsRequest extends $pb.GeneratedMessage {
  factory MyContributionsRequest() => MyContributionsRequest._();

  MyContributionsRequest._();

  factory MyContributionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyContributionsRequest()..mergeFromBuffer(data, registry);
  factory MyContributionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyContributionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyContributionsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: MyContributionsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyContributionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyContributionsRequest copyWith(
          void Function(MyContributionsRequest) updates) =>
      super.copyWith((message) => updates(message as MyContributionsRequest))
          as MyContributionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyContributionsRequest() / MyContributionsRequest.new instead')
  static MyContributionsRequest create() => MyContributionsRequest._();
  static $pb.GeneratedMessage $_createMessage() => MyContributionsRequest._();
  @$core.override
  MyContributionsRequest createEmptyInstance() => MyContributionsRequest._();
  @$core.pragma('dart2js:noInline')
  static MyContributionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyContributionsRequest>(
          MyContributionsRequest.$_createMessage);
  static MyContributionsRequest? _defaultInstance;
}

class MyContributionsResponse extends $pb.GeneratedMessage {
  factory MyContributionsResponse({
    $core.Iterable<Contribution>? contributions,
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? ventureTitles,
  }) {
    final result = MyContributionsResponse._();
    if (contributions != null) result.contributions.addAll(contributions);
    if (ventureTitles != null) result.ventureTitles.addEntries(ventureTitles);
    return result;
  }

  MyContributionsResponse._();

  factory MyContributionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyContributionsResponse()..mergeFromBuffer(data, registry);
  factory MyContributionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyContributionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyContributionsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: MyContributionsResponse.$_createMessage)
    ..pPM<Contribution>(1, _omitFieldNames ? '' : 'contributions',
        subBuilder: Contribution.$_createMessage)
    ..m<$core.String, $core.String>(2, _omitFieldNames ? '' : 'ventureTitles',
        entryClassName: 'MyContributionsResponse.VentureTitlesEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('skilient.work.v1'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyContributionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyContributionsResponse copyWith(
          void Function(MyContributionsResponse) updates) =>
      super.copyWith((message) => updates(message as MyContributionsResponse))
          as MyContributionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyContributionsResponse() / MyContributionsResponse.new instead')
  static MyContributionsResponse create() => MyContributionsResponse._();
  static $pb.GeneratedMessage $_createMessage() => MyContributionsResponse._();
  @$core.override
  MyContributionsResponse createEmptyInstance() => MyContributionsResponse._();
  @$core.pragma('dart2js:noInline')
  static MyContributionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyContributionsResponse>(
          MyContributionsResponse.$_createMessage);
  static MyContributionsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Contribution> get contributions => $_getList(0);

  /// venture id -> title.
  @$pb.TagNumber(2)
  $pb.PbMap<$core.String, $core.String> get ventureTitles => $_getMap(1);
}

class EndorsementsGivenRequest extends $pb.GeneratedMessage {
  factory EndorsementsGivenRequest() => EndorsementsGivenRequest._();

  EndorsementsGivenRequest._();

  factory EndorsementsGivenRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorsementsGivenRequest()..mergeFromBuffer(data, registry);
  factory EndorsementsGivenRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorsementsGivenRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EndorsementsGivenRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: EndorsementsGivenRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorsementsGivenRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorsementsGivenRequest copyWith(
          void Function(EndorsementsGivenRequest) updates) =>
      super.copyWith((message) => updates(message as EndorsementsGivenRequest))
          as EndorsementsGivenRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use EndorsementsGivenRequest() / EndorsementsGivenRequest.new instead')
  static EndorsementsGivenRequest create() => EndorsementsGivenRequest._();
  static $pb.GeneratedMessage $_createMessage() => EndorsementsGivenRequest._();
  @$core.override
  EndorsementsGivenRequest createEmptyInstance() =>
      EndorsementsGivenRequest._();
  @$core.pragma('dart2js:noInline')
  static EndorsementsGivenRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EndorsementsGivenRequest>(
          EndorsementsGivenRequest.$_createMessage);
  static EndorsementsGivenRequest? _defaultInstance;
}

class EndorsementsGivenResponse_Entry extends $pb.GeneratedMessage {
  factory EndorsementsGivenResponse_Entry({
    $core.String? id,
    $core.String? endorseeId,
    $core.String? skillId,
    $core.String? ventureId,
    $core.String? createdAt,
  }) {
    final result = EndorsementsGivenResponse_Entry._();
    if (id != null) result.id = id;
    if (endorseeId != null) result.endorseeId = endorseeId;
    if (skillId != null) result.skillId = skillId;
    if (ventureId != null) result.ventureId = ventureId;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  EndorsementsGivenResponse_Entry._();

  factory EndorsementsGivenResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorsementsGivenResponse_Entry()..mergeFromBuffer(data, registry);
  factory EndorsementsGivenResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorsementsGivenResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EndorsementsGivenResponse.Entry',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: EndorsementsGivenResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'endorseeId')
    ..aOS(3, _omitFieldNames ? '' : 'skillId')
    ..aOS(4, _omitFieldNames ? '' : 'ventureId')
    ..aOS(5, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorsementsGivenResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorsementsGivenResponse_Entry copyWith(
          void Function(EndorsementsGivenResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as EndorsementsGivenResponse_Entry))
          as EndorsementsGivenResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use EndorsementsGivenResponse_Entry() / EndorsementsGivenResponse_Entry.new instead')
  static EndorsementsGivenResponse_Entry create() =>
      EndorsementsGivenResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      EndorsementsGivenResponse_Entry._();
  @$core.override
  EndorsementsGivenResponse_Entry createEmptyInstance() =>
      EndorsementsGivenResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static EndorsementsGivenResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EndorsementsGivenResponse_Entry>(
          EndorsementsGivenResponse_Entry.$_createMessage);
  static EndorsementsGivenResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get endorseeId => $_getSZ(1);
  @$pb.TagNumber(2)
  set endorseeId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEndorseeId() => $_has(1);
  @$pb.TagNumber(2)
  void clearEndorseeId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get skillId => $_getSZ(2);
  @$pb.TagNumber(3)
  set skillId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSkillId() => $_has(2);
  @$pb.TagNumber(3)
  void clearSkillId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get ventureId => $_getSZ(3);
  @$pb.TagNumber(4)
  set ventureId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVentureId() => $_has(3);
  @$pb.TagNumber(4)
  void clearVentureId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get createdAt => $_getSZ(4);
  @$pb.TagNumber(5)
  set createdAt($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCreatedAt() => $_has(4);
  @$pb.TagNumber(5)
  void clearCreatedAt() => $_clearField(5);
}

class EndorsementsGivenResponse extends $pb.GeneratedMessage {
  factory EndorsementsGivenResponse({
    $core.Iterable<EndorsementsGivenResponse_Entry>? endorsements,
  }) {
    final result = EndorsementsGivenResponse._();
    if (endorsements != null) result.endorsements.addAll(endorsements);
    return result;
  }

  EndorsementsGivenResponse._();

  factory EndorsementsGivenResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorsementsGivenResponse()..mergeFromBuffer(data, registry);
  factory EndorsementsGivenResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndorsementsGivenResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EndorsementsGivenResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: EndorsementsGivenResponse.$_createMessage)
    ..pPM<EndorsementsGivenResponse_Entry>(
        1, _omitFieldNames ? '' : 'endorsements',
        subBuilder: EndorsementsGivenResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorsementsGivenResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndorsementsGivenResponse copyWith(
          void Function(EndorsementsGivenResponse) updates) =>
      super.copyWith((message) => updates(message as EndorsementsGivenResponse))
          as EndorsementsGivenResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use EndorsementsGivenResponse() / EndorsementsGivenResponse.new instead')
  static EndorsementsGivenResponse create() => EndorsementsGivenResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      EndorsementsGivenResponse._();
  @$core.override
  EndorsementsGivenResponse createEmptyInstance() =>
      EndorsementsGivenResponse._();
  @$core.pragma('dart2js:noInline')
  static EndorsementsGivenResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EndorsementsGivenResponse>(
          EndorsementsGivenResponse.$_createMessage);
  static EndorsementsGivenResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<EndorsementsGivenResponse_Entry> get endorsements => $_getList(0);
}

class OpsSkillsRequest extends $pb.GeneratedMessage {
  factory OpsSkillsRequest() => OpsSkillsRequest._();

  OpsSkillsRequest._();

  factory OpsSkillsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSkillsRequest()..mergeFromBuffer(data, registry);
  factory OpsSkillsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSkillsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsSkillsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsSkillsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSkillsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSkillsRequest copyWith(void Function(OpsSkillsRequest) updates) =>
      super.copyWith((message) => updates(message as OpsSkillsRequest))
          as OpsSkillsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsSkillsRequest() / OpsSkillsRequest.new instead')
  static OpsSkillsRequest create() => OpsSkillsRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsSkillsRequest._();
  @$core.override
  OpsSkillsRequest createEmptyInstance() => OpsSkillsRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsSkillsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OpsSkillsRequest>(
          OpsSkillsRequest.$_createMessage);
  static OpsSkillsRequest? _defaultInstance;
}

class OpsSkillsResponse extends $pb.GeneratedMessage {
  factory OpsSkillsResponse({
    $core.String? json,
  }) {
    final result = OpsSkillsResponse._();
    if (json != null) result.json = json;
    return result;
  }

  OpsSkillsResponse._();

  factory OpsSkillsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSkillsResponse()..mergeFromBuffer(data, registry);
  factory OpsSkillsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSkillsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsSkillsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsSkillsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSkillsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSkillsResponse copyWith(void Function(OpsSkillsResponse) updates) =>
      super.copyWith((message) => updates(message as OpsSkillsResponse))
          as OpsSkillsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsSkillsResponse() / OpsSkillsResponse.new instead')
  static OpsSkillsResponse create() => OpsSkillsResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsSkillsResponse._();
  @$core.override
  OpsSkillsResponse createEmptyInstance() => OpsSkillsResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsSkillsResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OpsSkillsResponse>(
          OpsSkillsResponse.$_createMessage);
  static OpsSkillsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class OpsEditSkillRequest extends $pb.GeneratedMessage {
  factory OpsEditSkillRequest({
    $core.String? action,
    $core.String? id,
    $core.String? name,
    $core.String? category,
    $core.String? parent,
    $core.String? reason,
  }) {
    final result = OpsEditSkillRequest._();
    if (action != null) result.action = action;
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (category != null) result.category = category;
    if (parent != null) result.parent = parent;
    if (reason != null) result.reason = reason;
    return result;
  }

  OpsEditSkillRequest._();

  factory OpsEditSkillRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsEditSkillRequest()..mergeFromBuffer(data, registry);
  factory OpsEditSkillRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsEditSkillRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsEditSkillRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsEditSkillRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'action')
    ..aOS(2, _omitFieldNames ? '' : 'id')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..aOS(4, _omitFieldNames ? '' : 'category')
    ..aOS(5, _omitFieldNames ? '' : 'parent')
    ..aOS(6, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsEditSkillRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsEditSkillRequest copyWith(void Function(OpsEditSkillRequest) updates) =>
      super.copyWith((message) => updates(message as OpsEditSkillRequest))
          as OpsEditSkillRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use OpsEditSkillRequest() / OpsEditSkillRequest.new instead')
  static OpsEditSkillRequest create() => OpsEditSkillRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsEditSkillRequest._();
  @$core.override
  OpsEditSkillRequest createEmptyInstance() => OpsEditSkillRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsEditSkillRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsEditSkillRequest>(
          OpsEditSkillRequest.$_createMessage);
  static OpsEditSkillRequest? _defaultInstance;

  /// add, rename, retire or restore.
  @$pb.TagNumber(1)
  $core.String get action => $_getSZ(0);
  @$pb.TagNumber(1)
  set action($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAction() => $_has(0);
  @$pb.TagNumber(1)
  void clearAction() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get id => $_getSZ(1);
  @$pb.TagNumber(2)
  set id($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasId() => $_has(1);
  @$pb.TagNumber(2)
  void clearId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get category => $_getSZ(3);
  @$pb.TagNumber(4)
  set category($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCategory() => $_has(3);
  @$pb.TagNumber(4)
  void clearCategory() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get parent => $_getSZ(4);
  @$pb.TagNumber(5)
  set parent($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasParent() => $_has(4);
  @$pb.TagNumber(5)
  void clearParent() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get reason => $_getSZ(5);
  @$pb.TagNumber(6)
  set reason($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasReason() => $_has(5);
  @$pb.TagNumber(6)
  void clearReason() => $_clearField(6);
}

class OpsEditSkillResponse extends $pb.GeneratedMessage {
  factory OpsEditSkillResponse() => OpsEditSkillResponse._();

  OpsEditSkillResponse._();

  factory OpsEditSkillResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsEditSkillResponse()..mergeFromBuffer(data, registry);
  factory OpsEditSkillResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsEditSkillResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsEditSkillResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsEditSkillResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsEditSkillResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsEditSkillResponse copyWith(void Function(OpsEditSkillResponse) updates) =>
      super.copyWith((message) => updates(message as OpsEditSkillResponse))
          as OpsEditSkillResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsEditSkillResponse() / OpsEditSkillResponse.new instead')
  static OpsEditSkillResponse create() => OpsEditSkillResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsEditSkillResponse._();
  @$core.override
  OpsEditSkillResponse createEmptyInstance() => OpsEditSkillResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsEditSkillResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsEditSkillResponse>(
          OpsEditSkillResponse.$_createMessage);
  static OpsEditSkillResponse? _defaultInstance;
}

class OpsRecomputeSkillsRequest extends $pb.GeneratedMessage {
  factory OpsRecomputeSkillsRequest({
    $core.String? userId,
    $core.String? reason,
  }) {
    final result = OpsRecomputeSkillsRequest._();
    if (userId != null) result.userId = userId;
    if (reason != null) result.reason = reason;
    return result;
  }

  OpsRecomputeSkillsRequest._();

  factory OpsRecomputeSkillsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsRecomputeSkillsRequest()..mergeFromBuffer(data, registry);
  factory OpsRecomputeSkillsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsRecomputeSkillsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsRecomputeSkillsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsRecomputeSkillsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsRecomputeSkillsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsRecomputeSkillsRequest copyWith(
          void Function(OpsRecomputeSkillsRequest) updates) =>
      super.copyWith((message) => updates(message as OpsRecomputeSkillsRequest))
          as OpsRecomputeSkillsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsRecomputeSkillsRequest() / OpsRecomputeSkillsRequest.new instead')
  static OpsRecomputeSkillsRequest create() => OpsRecomputeSkillsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsRecomputeSkillsRequest._();
  @$core.override
  OpsRecomputeSkillsRequest createEmptyInstance() =>
      OpsRecomputeSkillsRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsRecomputeSkillsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsRecomputeSkillsRequest>(
          OpsRecomputeSkillsRequest.$_createMessage);
  static OpsRecomputeSkillsRequest? _defaultInstance;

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

class OpsRecomputeSkillsResponse extends $pb.GeneratedMessage {
  factory OpsRecomputeSkillsResponse() => OpsRecomputeSkillsResponse._();

  OpsRecomputeSkillsResponse._();

  factory OpsRecomputeSkillsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsRecomputeSkillsResponse()..mergeFromBuffer(data, registry);
  factory OpsRecomputeSkillsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsRecomputeSkillsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsRecomputeSkillsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsRecomputeSkillsResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsRecomputeSkillsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsRecomputeSkillsResponse copyWith(
          void Function(OpsRecomputeSkillsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as OpsRecomputeSkillsResponse))
          as OpsRecomputeSkillsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsRecomputeSkillsResponse() / OpsRecomputeSkillsResponse.new instead')
  static OpsRecomputeSkillsResponse create() => OpsRecomputeSkillsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsRecomputeSkillsResponse._();
  @$core.override
  OpsRecomputeSkillsResponse createEmptyInstance() =>
      OpsRecomputeSkillsResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsRecomputeSkillsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsRecomputeSkillsResponse>(
          OpsRecomputeSkillsResponse.$_createMessage);
  static OpsRecomputeSkillsResponse? _defaultInstance;
}

class OpsGithubResyncRequest extends $pb.GeneratedMessage {
  factory OpsGithubResyncRequest({
    $core.String? userId,
    $core.String? reason,
  }) {
    final result = OpsGithubResyncRequest._();
    if (userId != null) result.userId = userId;
    if (reason != null) result.reason = reason;
    return result;
  }

  OpsGithubResyncRequest._();

  factory OpsGithubResyncRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsGithubResyncRequest()..mergeFromBuffer(data, registry);
  factory OpsGithubResyncRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsGithubResyncRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsGithubResyncRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsGithubResyncRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsGithubResyncRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsGithubResyncRequest copyWith(
          void Function(OpsGithubResyncRequest) updates) =>
      super.copyWith((message) => updates(message as OpsGithubResyncRequest))
          as OpsGithubResyncRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsGithubResyncRequest() / OpsGithubResyncRequest.new instead')
  static OpsGithubResyncRequest create() => OpsGithubResyncRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsGithubResyncRequest._();
  @$core.override
  OpsGithubResyncRequest createEmptyInstance() => OpsGithubResyncRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsGithubResyncRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsGithubResyncRequest>(
          OpsGithubResyncRequest.$_createMessage);
  static OpsGithubResyncRequest? _defaultInstance;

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

class OpsGithubResyncResponse extends $pb.GeneratedMessage {
  factory OpsGithubResyncResponse({
    $fixnum.Int64? queued,
  }) {
    final result = OpsGithubResyncResponse._();
    if (queued != null) result.queued = queued;
    return result;
  }

  OpsGithubResyncResponse._();

  factory OpsGithubResyncResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsGithubResyncResponse()..mergeFromBuffer(data, registry);
  factory OpsGithubResyncResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsGithubResyncResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsGithubResyncResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: OpsGithubResyncResponse.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'queued')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsGithubResyncResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsGithubResyncResponse copyWith(
          void Function(OpsGithubResyncResponse) updates) =>
      super.copyWith((message) => updates(message as OpsGithubResyncResponse))
          as OpsGithubResyncResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsGithubResyncResponse() / OpsGithubResyncResponse.new instead')
  static OpsGithubResyncResponse create() => OpsGithubResyncResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsGithubResyncResponse._();
  @$core.override
  OpsGithubResyncResponse createEmptyInstance() => OpsGithubResyncResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsGithubResyncResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsGithubResyncResponse>(
          OpsGithubResyncResponse.$_createMessage);
  static OpsGithubResyncResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get queued => $_getI64(0);
  @$pb.TagNumber(1)
  set queued($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQueued() => $_has(0);
  @$pb.TagNumber(1)
  void clearQueued() => $_clearField(1);
}

class CreateIdeaRequest extends $pb.GeneratedMessage {
  factory CreateIdeaRequest({
    $core.String? title,
    $core.String? problem,
    $core.Iterable<$core.String>? skillIds,
    $core.int? teamSize,
    $core.String? link,
    $core.String? imagePath,
  }) {
    final result = CreateIdeaRequest._();
    if (title != null) result.title = title;
    if (problem != null) result.problem = problem;
    if (skillIds != null) result.skillIds.addAll(skillIds);
    if (teamSize != null) result.teamSize = teamSize;
    if (link != null) result.link = link;
    if (imagePath != null) result.imagePath = imagePath;
    return result;
  }

  CreateIdeaRequest._();

  factory CreateIdeaRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateIdeaRequest()..mergeFromBuffer(data, registry);
  factory CreateIdeaRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateIdeaRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateIdeaRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: CreateIdeaRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'title')
    ..aOS(2, _omitFieldNames ? '' : 'problem')
    ..pPS(3, _omitFieldNames ? '' : 'skillIds')
    ..aI(4, _omitFieldNames ? '' : 'teamSize')
    ..aOS(5, _omitFieldNames ? '' : 'link')
    ..aOS(6, _omitFieldNames ? '' : 'imagePath')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateIdeaRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateIdeaRequest copyWith(void Function(CreateIdeaRequest) updates) =>
      super.copyWith((message) => updates(message as CreateIdeaRequest))
          as CreateIdeaRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CreateIdeaRequest() / CreateIdeaRequest.new instead')
  static CreateIdeaRequest create() => CreateIdeaRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateIdeaRequest._();
  @$core.override
  CreateIdeaRequest createEmptyInstance() => CreateIdeaRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateIdeaRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CreateIdeaRequest>(
          CreateIdeaRequest.$_createMessage);
  static CreateIdeaRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get title => $_getSZ(0);
  @$pb.TagNumber(1)
  set title($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTitle() => $_has(0);
  @$pb.TagNumber(1)
  void clearTitle() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get problem => $_getSZ(1);
  @$pb.TagNumber(2)
  set problem($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasProblem() => $_has(1);
  @$pb.TagNumber(2)
  void clearProblem() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get skillIds => $_getList(2);

  @$pb.TagNumber(4)
  $core.int get teamSize => $_getIZ(3);
  @$pb.TagNumber(4)
  set teamSize($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTeamSize() => $_has(3);
  @$pb.TagNumber(4)
  void clearTeamSize() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get link => $_getSZ(4);
  @$pb.TagNumber(5)
  set link($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasLink() => $_has(4);
  @$pb.TagNumber(5)
  void clearLink() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get imagePath => $_getSZ(5);
  @$pb.TagNumber(6)
  set imagePath($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasImagePath() => $_has(5);
  @$pb.TagNumber(6)
  void clearImagePath() => $_clearField(6);
}

class CreateIdeaResponse extends $pb.GeneratedMessage {
  factory CreateIdeaResponse({
    $core.String? ideaId,
  }) {
    final result = CreateIdeaResponse._();
    if (ideaId != null) result.ideaId = ideaId;
    return result;
  }

  CreateIdeaResponse._();

  factory CreateIdeaResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateIdeaResponse()..mergeFromBuffer(data, registry);
  factory CreateIdeaResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateIdeaResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateIdeaResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: CreateIdeaResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ideaId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateIdeaResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateIdeaResponse copyWith(void Function(CreateIdeaResponse) updates) =>
      super.copyWith((message) => updates(message as CreateIdeaResponse))
          as CreateIdeaResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CreateIdeaResponse() / CreateIdeaResponse.new instead')
  static CreateIdeaResponse create() => CreateIdeaResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreateIdeaResponse._();
  @$core.override
  CreateIdeaResponse createEmptyInstance() => CreateIdeaResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateIdeaResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateIdeaResponse>(
          CreateIdeaResponse.$_createMessage);
  static CreateIdeaResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ideaId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ideaId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIdeaId() => $_has(0);
  @$pb.TagNumber(1)
  void clearIdeaId() => $_clearField(1);
}

class UpdateIdeaStatusRequest extends $pb.GeneratedMessage {
  factory UpdateIdeaStatusRequest({
    $core.String? ideaId,
    $core.String? status,
  }) {
    final result = UpdateIdeaStatusRequest._();
    if (ideaId != null) result.ideaId = ideaId;
    if (status != null) result.status = status;
    return result;
  }

  UpdateIdeaStatusRequest._();

  factory UpdateIdeaStatusRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateIdeaStatusRequest()..mergeFromBuffer(data, registry);
  factory UpdateIdeaStatusRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateIdeaStatusRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateIdeaStatusRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: UpdateIdeaStatusRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ideaId')
    ..aOS(2, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateIdeaStatusRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateIdeaStatusRequest copyWith(
          void Function(UpdateIdeaStatusRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateIdeaStatusRequest))
          as UpdateIdeaStatusRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateIdeaStatusRequest() / UpdateIdeaStatusRequest.new instead')
  static UpdateIdeaStatusRequest create() => UpdateIdeaStatusRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateIdeaStatusRequest._();
  @$core.override
  UpdateIdeaStatusRequest createEmptyInstance() => UpdateIdeaStatusRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateIdeaStatusRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateIdeaStatusRequest>(
          UpdateIdeaStatusRequest.$_createMessage);
  static UpdateIdeaStatusRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ideaId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ideaId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIdeaId() => $_has(0);
  @$pb.TagNumber(1)
  void clearIdeaId() => $_clearField(1);

  /// open | closed.
  @$pb.TagNumber(2)
  $core.String get status => $_getSZ(1);
  @$pb.TagNumber(2)
  set status($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatus() => $_clearField(2);
}

class UpdateIdeaStatusResponse extends $pb.GeneratedMessage {
  factory UpdateIdeaStatusResponse() => UpdateIdeaStatusResponse._();

  UpdateIdeaStatusResponse._();

  factory UpdateIdeaStatusResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateIdeaStatusResponse()..mergeFromBuffer(data, registry);
  factory UpdateIdeaStatusResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateIdeaStatusResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateIdeaStatusResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: UpdateIdeaStatusResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateIdeaStatusResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateIdeaStatusResponse copyWith(
          void Function(UpdateIdeaStatusResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateIdeaStatusResponse))
          as UpdateIdeaStatusResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateIdeaStatusResponse() / UpdateIdeaStatusResponse.new instead')
  static UpdateIdeaStatusResponse create() => UpdateIdeaStatusResponse._();
  static $pb.GeneratedMessage $_createMessage() => UpdateIdeaStatusResponse._();
  @$core.override
  UpdateIdeaStatusResponse createEmptyInstance() =>
      UpdateIdeaStatusResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateIdeaStatusResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateIdeaStatusResponse>(
          UpdateIdeaStatusResponse.$_createMessage);
  static UpdateIdeaStatusResponse? _defaultInstance;
}

class IdeaSummary extends $pb.GeneratedMessage {
  factory IdeaSummary({
    $core.String? id,
    $core.String? authorId,
    $core.String? universityId,
    $core.String? title,
    $core.String? problem,
    $core.Iterable<$core.String>? skillIds,
    $core.int? teamSize,
    $core.String? link,
    $core.String? imagePath,
    $core.String? status,
    $core.int? score,
    $core.int? myVote,
    $core.int? teamsCount,
    $core.int? commentsCount,
    $core.String? createdAt,
  }) {
    final result = IdeaSummary._();
    if (id != null) result.id = id;
    if (authorId != null) result.authorId = authorId;
    if (universityId != null) result.universityId = universityId;
    if (title != null) result.title = title;
    if (problem != null) result.problem = problem;
    if (skillIds != null) result.skillIds.addAll(skillIds);
    if (teamSize != null) result.teamSize = teamSize;
    if (link != null) result.link = link;
    if (imagePath != null) result.imagePath = imagePath;
    if (status != null) result.status = status;
    if (score != null) result.score = score;
    if (myVote != null) result.myVote = myVote;
    if (teamsCount != null) result.teamsCount = teamsCount;
    if (commentsCount != null) result.commentsCount = commentsCount;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  IdeaSummary._();

  factory IdeaSummary.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IdeaSummary()..mergeFromBuffer(data, registry);
  factory IdeaSummary.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IdeaSummary()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'IdeaSummary',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: IdeaSummary.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'authorId')
    ..aOS(3, _omitFieldNames ? '' : 'universityId')
    ..aOS(4, _omitFieldNames ? '' : 'title')
    ..aOS(5, _omitFieldNames ? '' : 'problem')
    ..pPS(6, _omitFieldNames ? '' : 'skillIds')
    ..aI(7, _omitFieldNames ? '' : 'teamSize')
    ..aOS(8, _omitFieldNames ? '' : 'link')
    ..aOS(9, _omitFieldNames ? '' : 'imagePath')
    ..aOS(10, _omitFieldNames ? '' : 'status')
    ..aI(11, _omitFieldNames ? '' : 'score')
    ..aI(12, _omitFieldNames ? '' : 'myVote')
    ..aI(13, _omitFieldNames ? '' : 'teamsCount')
    ..aI(14, _omitFieldNames ? '' : 'commentsCount')
    ..aOS(15, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IdeaSummary clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IdeaSummary copyWith(void Function(IdeaSummary) updates) =>
      super.copyWith((message) => updates(message as IdeaSummary))
          as IdeaSummary;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use IdeaSummary() / IdeaSummary.new instead')
  static IdeaSummary create() => IdeaSummary._();
  static $pb.GeneratedMessage $_createMessage() => IdeaSummary._();
  @$core.override
  IdeaSummary createEmptyInstance() => IdeaSummary._();
  @$core.pragma('dart2js:noInline')
  static IdeaSummary getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<IdeaSummary>(
          IdeaSummary.$_createMessage);
  static IdeaSummary? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get authorId => $_getSZ(1);
  @$pb.TagNumber(2)
  set authorId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAuthorId() => $_has(1);
  @$pb.TagNumber(2)
  void clearAuthorId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get universityId => $_getSZ(2);
  @$pb.TagNumber(3)
  set universityId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUniversityId() => $_has(2);
  @$pb.TagNumber(3)
  void clearUniversityId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get title => $_getSZ(3);
  @$pb.TagNumber(4)
  set title($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTitle() => $_has(3);
  @$pb.TagNumber(4)
  void clearTitle() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get problem => $_getSZ(4);
  @$pb.TagNumber(5)
  set problem($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasProblem() => $_has(4);
  @$pb.TagNumber(5)
  void clearProblem() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<$core.String> get skillIds => $_getList(5);

  @$pb.TagNumber(7)
  $core.int get teamSize => $_getIZ(6);
  @$pb.TagNumber(7)
  set teamSize($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasTeamSize() => $_has(6);
  @$pb.TagNumber(7)
  void clearTeamSize() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get link => $_getSZ(7);
  @$pb.TagNumber(8)
  set link($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasLink() => $_has(7);
  @$pb.TagNumber(8)
  void clearLink() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get imagePath => $_getSZ(8);
  @$pb.TagNumber(9)
  set imagePath($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasImagePath() => $_has(8);
  @$pb.TagNumber(9)
  void clearImagePath() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get status => $_getSZ(9);
  @$pb.TagNumber(10)
  set status($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasStatus() => $_has(9);
  @$pb.TagNumber(10)
  void clearStatus() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get score => $_getIZ(10);
  @$pb.TagNumber(11)
  set score($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasScore() => $_has(10);
  @$pb.TagNumber(11)
  void clearScore() => $_clearField(11);

  /// -1, 0, or 1 for the viewer.
  @$pb.TagNumber(12)
  $core.int get myVote => $_getIZ(11);
  @$pb.TagNumber(12)
  set myVote($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasMyVote() => $_has(11);
  @$pb.TagNumber(12)
  void clearMyVote() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.int get teamsCount => $_getIZ(12);
  @$pb.TagNumber(13)
  set teamsCount($core.int value) => $_setSignedInt32(12, value);
  @$pb.TagNumber(13)
  $core.bool hasTeamsCount() => $_has(12);
  @$pb.TagNumber(13)
  void clearTeamsCount() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.int get commentsCount => $_getIZ(13);
  @$pb.TagNumber(14)
  set commentsCount($core.int value) => $_setSignedInt32(13, value);
  @$pb.TagNumber(14)
  $core.bool hasCommentsCount() => $_has(13);
  @$pb.TagNumber(14)
  void clearCommentsCount() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get createdAt => $_getSZ(14);
  @$pb.TagNumber(15)
  set createdAt($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasCreatedAt() => $_has(14);
  @$pb.TagNumber(15)
  void clearCreatedAt() => $_clearField(15);
}

class ListIdeasRequest extends $pb.GeneratedMessage {
  factory ListIdeasRequest({
    $core.String? sort,
    $core.String? skillId,
    $core.String? q,
    $core.int? limit,
    $core.int? offset,
  }) {
    final result = ListIdeasRequest._();
    if (sort != null) result.sort = sort;
    if (skillId != null) result.skillId = skillId;
    if (q != null) result.q = q;
    if (limit != null) result.limit = limit;
    if (offset != null) result.offset = offset;
    return result;
  }

  ListIdeasRequest._();

  factory ListIdeasRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListIdeasRequest()..mergeFromBuffer(data, registry);
  factory ListIdeasRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListIdeasRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListIdeasRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ListIdeasRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'sort')
    ..aOS(2, _omitFieldNames ? '' : 'skillId')
    ..aOS(3, _omitFieldNames ? '' : 'q')
    ..aI(4, _omitFieldNames ? '' : 'limit')
    ..aI(5, _omitFieldNames ? '' : 'offset')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListIdeasRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListIdeasRequest copyWith(void Function(ListIdeasRequest) updates) =>
      super.copyWith((message) => updates(message as ListIdeasRequest))
          as ListIdeasRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListIdeasRequest() / ListIdeasRequest.new instead')
  static ListIdeasRequest create() => ListIdeasRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListIdeasRequest._();
  @$core.override
  ListIdeasRequest createEmptyInstance() => ListIdeasRequest._();
  @$core.pragma('dart2js:noInline')
  static ListIdeasRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListIdeasRequest>(
          ListIdeasRequest.$_createMessage);
  static ListIdeasRequest? _defaultInstance;

  /// top_week (default) | top_all | new.
  @$pb.TagNumber(1)
  $core.String get sort => $_getSZ(0);
  @$pb.TagNumber(1)
  set sort($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSort() => $_has(0);
  @$pb.TagNumber(1)
  void clearSort() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get skillId => $_getSZ(1);
  @$pb.TagNumber(2)
  set skillId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSkillId() => $_has(1);
  @$pb.TagNumber(2)
  void clearSkillId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get q => $_getSZ(2);
  @$pb.TagNumber(3)
  set q($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasQ() => $_has(2);
  @$pb.TagNumber(3)
  void clearQ() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get limit => $_getIZ(3);
  @$pb.TagNumber(4)
  set limit($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLimit() => $_has(3);
  @$pb.TagNumber(4)
  void clearLimit() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get offset => $_getIZ(4);
  @$pb.TagNumber(5)
  set offset($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasOffset() => $_has(4);
  @$pb.TagNumber(5)
  void clearOffset() => $_clearField(5);
}

class ListIdeasResponse extends $pb.GeneratedMessage {
  factory ListIdeasResponse({
    $core.Iterable<IdeaSummary>? ideas,
  }) {
    final result = ListIdeasResponse._();
    if (ideas != null) result.ideas.addAll(ideas);
    return result;
  }

  ListIdeasResponse._();

  factory ListIdeasResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListIdeasResponse()..mergeFromBuffer(data, registry);
  factory ListIdeasResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListIdeasResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListIdeasResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: ListIdeasResponse.$_createMessage)
    ..pPM<IdeaSummary>(1, _omitFieldNames ? '' : 'ideas',
        subBuilder: IdeaSummary.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListIdeasResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListIdeasResponse copyWith(void Function(ListIdeasResponse) updates) =>
      super.copyWith((message) => updates(message as ListIdeasResponse))
          as ListIdeasResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListIdeasResponse() / ListIdeasResponse.new instead')
  static ListIdeasResponse create() => ListIdeasResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListIdeasResponse._();
  @$core.override
  ListIdeasResponse createEmptyInstance() => ListIdeasResponse._();
  @$core.pragma('dart2js:noInline')
  static ListIdeasResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListIdeasResponse>(
          ListIdeasResponse.$_createMessage);
  static ListIdeasResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<IdeaSummary> get ideas => $_getList(0);
}

class IdeaComment extends $pb.GeneratedMessage {
  factory IdeaComment({
    $core.String? id,
    $core.String? ideaId,
    $core.String? authorId,
    $core.String? parentId,
    $core.String? body,
    $core.String? createdAt,
  }) {
    final result = IdeaComment._();
    if (id != null) result.id = id;
    if (ideaId != null) result.ideaId = ideaId;
    if (authorId != null) result.authorId = authorId;
    if (parentId != null) result.parentId = parentId;
    if (body != null) result.body = body;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  IdeaComment._();

  factory IdeaComment.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IdeaComment()..mergeFromBuffer(data, registry);
  factory IdeaComment.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IdeaComment()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'IdeaComment',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: IdeaComment.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'ideaId')
    ..aOS(3, _omitFieldNames ? '' : 'authorId')
    ..aOS(4, _omitFieldNames ? '' : 'parentId')
    ..aOS(5, _omitFieldNames ? '' : 'body')
    ..aOS(6, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IdeaComment clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IdeaComment copyWith(void Function(IdeaComment) updates) =>
      super.copyWith((message) => updates(message as IdeaComment))
          as IdeaComment;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use IdeaComment() / IdeaComment.new instead')
  static IdeaComment create() => IdeaComment._();
  static $pb.GeneratedMessage $_createMessage() => IdeaComment._();
  @$core.override
  IdeaComment createEmptyInstance() => IdeaComment._();
  @$core.pragma('dart2js:noInline')
  static IdeaComment getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<IdeaComment>(
          IdeaComment.$_createMessage);
  static IdeaComment? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get ideaId => $_getSZ(1);
  @$pb.TagNumber(2)
  set ideaId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIdeaId() => $_has(1);
  @$pb.TagNumber(2)
  void clearIdeaId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get authorId => $_getSZ(2);
  @$pb.TagNumber(3)
  set authorId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAuthorId() => $_has(2);
  @$pb.TagNumber(3)
  void clearAuthorId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get parentId => $_getSZ(3);
  @$pb.TagNumber(4)
  set parentId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasParentId() => $_has(3);
  @$pb.TagNumber(4)
  void clearParentId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get body => $_getSZ(4);
  @$pb.TagNumber(5)
  set body($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBody() => $_has(4);
  @$pb.TagNumber(5)
  void clearBody() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get createdAt => $_getSZ(5);
  @$pb.TagNumber(6)
  set createdAt($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCreatedAt() => $_has(5);
  @$pb.TagNumber(6)
  void clearCreatedAt() => $_clearField(6);
}

class IdeaTeam extends $pb.GeneratedMessage {
  factory IdeaTeam({
    $core.String? ventureId,
    $core.String? title,
    $core.String? status,
  }) {
    final result = IdeaTeam._();
    if (ventureId != null) result.ventureId = ventureId;
    if (title != null) result.title = title;
    if (status != null) result.status = status;
    return result;
  }

  IdeaTeam._();

  factory IdeaTeam.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IdeaTeam()..mergeFromBuffer(data, registry);
  factory IdeaTeam.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IdeaTeam()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'IdeaTeam',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: IdeaTeam.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IdeaTeam clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IdeaTeam copyWith(void Function(IdeaTeam) updates) =>
      super.copyWith((message) => updates(message as IdeaTeam)) as IdeaTeam;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use IdeaTeam() / IdeaTeam.new instead')
  static IdeaTeam create() => IdeaTeam._();
  static $pb.GeneratedMessage $_createMessage() => IdeaTeam._();
  @$core.override
  IdeaTeam createEmptyInstance() => IdeaTeam._();
  @$core.pragma('dart2js:noInline')
  static IdeaTeam getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<IdeaTeam>(IdeaTeam.$_createMessage);
  static IdeaTeam? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get status => $_getSZ(2);
  @$pb.TagNumber(3)
  set status($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStatus() => $_has(2);
  @$pb.TagNumber(3)
  void clearStatus() => $_clearField(3);
}

class GetIdeaRequest extends $pb.GeneratedMessage {
  factory GetIdeaRequest({
    $core.String? ideaId,
  }) {
    final result = GetIdeaRequest._();
    if (ideaId != null) result.ideaId = ideaId;
    return result;
  }

  GetIdeaRequest._();

  factory GetIdeaRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetIdeaRequest()..mergeFromBuffer(data, registry);
  factory GetIdeaRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetIdeaRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetIdeaRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: GetIdeaRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ideaId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetIdeaRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetIdeaRequest copyWith(void Function(GetIdeaRequest) updates) =>
      super.copyWith((message) => updates(message as GetIdeaRequest))
          as GetIdeaRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetIdeaRequest() / GetIdeaRequest.new instead')
  static GetIdeaRequest create() => GetIdeaRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetIdeaRequest._();
  @$core.override
  GetIdeaRequest createEmptyInstance() => GetIdeaRequest._();
  @$core.pragma('dart2js:noInline')
  static GetIdeaRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetIdeaRequest>(
          GetIdeaRequest.$_createMessage);
  static GetIdeaRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ideaId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ideaId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIdeaId() => $_has(0);
  @$pb.TagNumber(1)
  void clearIdeaId() => $_clearField(1);
}

class GetIdeaResponse extends $pb.GeneratedMessage {
  factory GetIdeaResponse({
    IdeaSummary? idea,
    $core.Iterable<IdeaComment>? comments,
    $core.Iterable<IdeaTeam>? teams,
  }) {
    final result = GetIdeaResponse._();
    if (idea != null) result.idea = idea;
    if (comments != null) result.comments.addAll(comments);
    if (teams != null) result.teams.addAll(teams);
    return result;
  }

  GetIdeaResponse._();

  factory GetIdeaResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetIdeaResponse()..mergeFromBuffer(data, registry);
  factory GetIdeaResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetIdeaResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetIdeaResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: GetIdeaResponse.$_createMessage)
    ..aOM<IdeaSummary>(1, _omitFieldNames ? '' : 'idea',
        subBuilder: IdeaSummary.$_createMessage)
    ..pPM<IdeaComment>(2, _omitFieldNames ? '' : 'comments',
        subBuilder: IdeaComment.$_createMessage)
    ..pPM<IdeaTeam>(3, _omitFieldNames ? '' : 'teams',
        subBuilder: IdeaTeam.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetIdeaResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetIdeaResponse copyWith(void Function(GetIdeaResponse) updates) =>
      super.copyWith((message) => updates(message as GetIdeaResponse))
          as GetIdeaResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetIdeaResponse() / GetIdeaResponse.new instead')
  static GetIdeaResponse create() => GetIdeaResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetIdeaResponse._();
  @$core.override
  GetIdeaResponse createEmptyInstance() => GetIdeaResponse._();
  @$core.pragma('dart2js:noInline')
  static GetIdeaResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetIdeaResponse>(
          GetIdeaResponse.$_createMessage);
  static GetIdeaResponse? _defaultInstance;

  @$pb.TagNumber(1)
  IdeaSummary get idea => $_getN(0);
  @$pb.TagNumber(1)
  set idea(IdeaSummary value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasIdea() => $_has(0);
  @$pb.TagNumber(1)
  void clearIdea() => $_clearField(1);
  @$pb.TagNumber(1)
  IdeaSummary ensureIdea() => $_ensure(0);

  @$pb.TagNumber(2)
  $pb.PbList<IdeaComment> get comments => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<IdeaTeam> get teams => $_getList(2);
}

class VoteIdeaRequest extends $pb.GeneratedMessage {
  factory VoteIdeaRequest({
    $core.String? ideaId,
    $core.int? value,
  }) {
    final result = VoteIdeaRequest._();
    if (ideaId != null) result.ideaId = ideaId;
    if (value != null) result.value = value;
    return result;
  }

  VoteIdeaRequest._();

  factory VoteIdeaRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VoteIdeaRequest()..mergeFromBuffer(data, registry);
  factory VoteIdeaRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VoteIdeaRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VoteIdeaRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VoteIdeaRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ideaId')
    ..aI(2, _omitFieldNames ? '' : 'value')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VoteIdeaRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VoteIdeaRequest copyWith(void Function(VoteIdeaRequest) updates) =>
      super.copyWith((message) => updates(message as VoteIdeaRequest))
          as VoteIdeaRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VoteIdeaRequest() / VoteIdeaRequest.new instead')
  static VoteIdeaRequest create() => VoteIdeaRequest._();
  static $pb.GeneratedMessage $_createMessage() => VoteIdeaRequest._();
  @$core.override
  VoteIdeaRequest createEmptyInstance() => VoteIdeaRequest._();
  @$core.pragma('dart2js:noInline')
  static VoteIdeaRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VoteIdeaRequest>(
          VoteIdeaRequest.$_createMessage);
  static VoteIdeaRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ideaId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ideaId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIdeaId() => $_has(0);
  @$pb.TagNumber(1)
  void clearIdeaId() => $_clearField(1);

  /// -1 (down), 0 (clear), or 1 (up).
  @$pb.TagNumber(2)
  $core.int get value => $_getIZ(1);
  @$pb.TagNumber(2)
  set value($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasValue() => $_has(1);
  @$pb.TagNumber(2)
  void clearValue() => $_clearField(2);
}

class VoteIdeaResponse extends $pb.GeneratedMessage {
  factory VoteIdeaResponse({
    $core.int? score,
    $core.int? myVote,
  }) {
    final result = VoteIdeaResponse._();
    if (score != null) result.score = score;
    if (myVote != null) result.myVote = myVote;
    return result;
  }

  VoteIdeaResponse._();

  factory VoteIdeaResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VoteIdeaResponse()..mergeFromBuffer(data, registry);
  factory VoteIdeaResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VoteIdeaResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VoteIdeaResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: VoteIdeaResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'score')
    ..aI(2, _omitFieldNames ? '' : 'myVote')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VoteIdeaResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VoteIdeaResponse copyWith(void Function(VoteIdeaResponse) updates) =>
      super.copyWith((message) => updates(message as VoteIdeaResponse))
          as VoteIdeaResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VoteIdeaResponse() / VoteIdeaResponse.new instead')
  static VoteIdeaResponse create() => VoteIdeaResponse._();
  static $pb.GeneratedMessage $_createMessage() => VoteIdeaResponse._();
  @$core.override
  VoteIdeaResponse createEmptyInstance() => VoteIdeaResponse._();
  @$core.pragma('dart2js:noInline')
  static VoteIdeaResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VoteIdeaResponse>(
          VoteIdeaResponse.$_createMessage);
  static VoteIdeaResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get score => $_getIZ(0);
  @$pb.TagNumber(1)
  set score($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasScore() => $_has(0);
  @$pb.TagNumber(1)
  void clearScore() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get myVote => $_getIZ(1);
  @$pb.TagNumber(2)
  set myVote($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMyVote() => $_has(1);
  @$pb.TagNumber(2)
  void clearMyVote() => $_clearField(2);
}

class AddIdeaCommentRequest extends $pb.GeneratedMessage {
  factory AddIdeaCommentRequest({
    $core.String? ideaId,
    $core.String? parentId,
    $core.String? body,
  }) {
    final result = AddIdeaCommentRequest._();
    if (ideaId != null) result.ideaId = ideaId;
    if (parentId != null) result.parentId = parentId;
    if (body != null) result.body = body;
    return result;
  }

  AddIdeaCommentRequest._();

  factory AddIdeaCommentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddIdeaCommentRequest()..mergeFromBuffer(data, registry);
  factory AddIdeaCommentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddIdeaCommentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddIdeaCommentRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: AddIdeaCommentRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ideaId')
    ..aOS(2, _omitFieldNames ? '' : 'parentId')
    ..aOS(3, _omitFieldNames ? '' : 'body')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddIdeaCommentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddIdeaCommentRequest copyWith(
          void Function(AddIdeaCommentRequest) updates) =>
      super.copyWith((message) => updates(message as AddIdeaCommentRequest))
          as AddIdeaCommentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AddIdeaCommentRequest() / AddIdeaCommentRequest.new instead')
  static AddIdeaCommentRequest create() => AddIdeaCommentRequest._();
  static $pb.GeneratedMessage $_createMessage() => AddIdeaCommentRequest._();
  @$core.override
  AddIdeaCommentRequest createEmptyInstance() => AddIdeaCommentRequest._();
  @$core.pragma('dart2js:noInline')
  static AddIdeaCommentRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddIdeaCommentRequest>(
          AddIdeaCommentRequest.$_createMessage);
  static AddIdeaCommentRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ideaId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ideaId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIdeaId() => $_has(0);
  @$pb.TagNumber(1)
  void clearIdeaId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get parentId => $_getSZ(1);
  @$pb.TagNumber(2)
  set parentId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasParentId() => $_has(1);
  @$pb.TagNumber(2)
  void clearParentId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get body => $_getSZ(2);
  @$pb.TagNumber(3)
  set body($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBody() => $_has(2);
  @$pb.TagNumber(3)
  void clearBody() => $_clearField(3);
}

class AddIdeaCommentResponse extends $pb.GeneratedMessage {
  factory AddIdeaCommentResponse({
    $core.String? commentId,
  }) {
    final result = AddIdeaCommentResponse._();
    if (commentId != null) result.commentId = commentId;
    return result;
  }

  AddIdeaCommentResponse._();

  factory AddIdeaCommentResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddIdeaCommentResponse()..mergeFromBuffer(data, registry);
  factory AddIdeaCommentResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddIdeaCommentResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddIdeaCommentResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: AddIdeaCommentResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'commentId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddIdeaCommentResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddIdeaCommentResponse copyWith(
          void Function(AddIdeaCommentResponse) updates) =>
      super.copyWith((message) => updates(message as AddIdeaCommentResponse))
          as AddIdeaCommentResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AddIdeaCommentResponse() / AddIdeaCommentResponse.new instead')
  static AddIdeaCommentResponse create() => AddIdeaCommentResponse._();
  static $pb.GeneratedMessage $_createMessage() => AddIdeaCommentResponse._();
  @$core.override
  AddIdeaCommentResponse createEmptyInstance() => AddIdeaCommentResponse._();
  @$core.pragma('dart2js:noInline')
  static AddIdeaCommentResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddIdeaCommentResponse>(
          AddIdeaCommentResponse.$_createMessage);
  static AddIdeaCommentResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get commentId => $_getSZ(0);
  @$pb.TagNumber(1)
  set commentId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCommentId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCommentId() => $_clearField(1);
}

class DeleteIdeaCommentRequest extends $pb.GeneratedMessage {
  factory DeleteIdeaCommentRequest({
    $core.String? commentId,
  }) {
    final result = DeleteIdeaCommentRequest._();
    if (commentId != null) result.commentId = commentId;
    return result;
  }

  DeleteIdeaCommentRequest._();

  factory DeleteIdeaCommentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteIdeaCommentRequest()..mergeFromBuffer(data, registry);
  factory DeleteIdeaCommentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteIdeaCommentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteIdeaCommentRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: DeleteIdeaCommentRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'commentId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteIdeaCommentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteIdeaCommentRequest copyWith(
          void Function(DeleteIdeaCommentRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteIdeaCommentRequest))
          as DeleteIdeaCommentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteIdeaCommentRequest() / DeleteIdeaCommentRequest.new instead')
  static DeleteIdeaCommentRequest create() => DeleteIdeaCommentRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteIdeaCommentRequest._();
  @$core.override
  DeleteIdeaCommentRequest createEmptyInstance() =>
      DeleteIdeaCommentRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteIdeaCommentRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteIdeaCommentRequest>(
          DeleteIdeaCommentRequest.$_createMessage);
  static DeleteIdeaCommentRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get commentId => $_getSZ(0);
  @$pb.TagNumber(1)
  set commentId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCommentId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCommentId() => $_clearField(1);
}

class DeleteIdeaCommentResponse extends $pb.GeneratedMessage {
  factory DeleteIdeaCommentResponse() => DeleteIdeaCommentResponse._();

  DeleteIdeaCommentResponse._();

  factory DeleteIdeaCommentResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteIdeaCommentResponse()..mergeFromBuffer(data, registry);
  factory DeleteIdeaCommentResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteIdeaCommentResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteIdeaCommentResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.work.v1'),
      createEmptyInstance: DeleteIdeaCommentResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteIdeaCommentResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteIdeaCommentResponse copyWith(
          void Function(DeleteIdeaCommentResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteIdeaCommentResponse))
          as DeleteIdeaCommentResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteIdeaCommentResponse() / DeleteIdeaCommentResponse.new instead')
  static DeleteIdeaCommentResponse create() => DeleteIdeaCommentResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeleteIdeaCommentResponse._();
  @$core.override
  DeleteIdeaCommentResponse createEmptyInstance() =>
      DeleteIdeaCommentResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteIdeaCommentResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteIdeaCommentResponse>(
          DeleteIdeaCommentResponse.$_createMessage);
  static DeleteIdeaCommentResponse? _defaultInstance;
}

/// work: ventures (roles, questions, members, applications, invites, follows, updates, deliverables,
/// completions), the contribution log, the GitHub connection and its evidence, skills and levels,
/// endorsements and credentials (docs/azure/prd.md, service
/// catalogue; docs/azure/work-function-bins.md maps every ported SQL function to a method here).
///
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/work/src/refusals.ts lists each
/// with today's wording for web). Times are RFC 3339 strings; an empty string means none. Names, usernames and
/// avatars are people's: methods return user ids, and web asks people's ProfileCards for the faces, except
/// where a method says it returns names.
/// Venture types: project | startup. Statuses: recruiting | in_progress | completed | abandoned.
/// Visibility: public | university | unlisted. Stages: idea | prototype | launched | revenue.
/// Team roles: lead | developer | designer | researcher | other.
class WorkServiceApi {
  final $pb.RpcClient _client;

  WorkServiceApi(this._client);

  /// CreateVenture creates a venture with its roles and questions; the creator is its owner and lead.
  $async.Future<CreateVentureResponse> createVenture(
          $pb.ClientContext? ctx, CreateVentureRequest request) =>
      _client.invoke<CreateVentureResponse>(ctx, 'WorkService', 'CreateVenture',
          request, CreateVentureResponse());

  /// UpdateVenture changes the owner's venture; only the fields present change.
  $async.Future<UpdateVentureResponse> updateVenture(
          $pb.ClientContext? ctx, UpdateVentureRequest request) =>
      _client.invoke<UpdateVentureResponse>(ctx, 'WorkService', 'UpdateVenture',
          request, UpdateVentureResponse());

  /// TransitionVenture moves the owner's venture on: recruiting → in_progress | abandoned, in_progress →
  /// completed | abandoned. Completing needs 2 members, a deliverable and 2 verified contributors.
  $async.Future<TransitionVentureResponse> transitionVenture(
          $pb.ClientContext? ctx, TransitionVentureRequest request) =>
      _client.invoke<TransitionVentureResponse>(ctx, 'WorkService',
          'TransitionVenture', request, TransitionVentureResponse());

  /// GetVenture is the venture page: the venture, its team, roles, questions, counts and the reader's state.
  $async.Future<GetVentureResponse> getVenture(
          $pb.ClientContext? ctx, GetVentureRequest request) =>
      _client.invoke<GetVentureResponse>(
          ctx, 'WorkService', 'GetVenture', request, GetVentureResponse());

  /// BrowseVentures lists ventures the reader can see, newest first.
  $async.Future<BrowseVenturesResponse> browseVentures(
          $pb.ClientContext? ctx, BrowseVenturesRequest request) =>
      _client.invoke<BrowseVenturesResponse>(ctx, 'WorkService',
          'BrowseVentures', request, BrowseVenturesResponse());

  /// SearchVentures is Explore's Ventures tab (60 searches a minute).
  $async.Future<SearchVenturesResponse> searchVentures(
          $pb.ClientContext? ctx, SearchVenturesRequest request) =>
      _client.invoke<SearchVenturesResponse>(ctx, 'WorkService',
          'SearchVentures', request, SearchVenturesResponse());

  /// ProfileVentures lists a person's ventures as the reader may see them.
  $async.Future<ProfileVenturesResponse> profileVentures(
          $pb.ClientContext? ctx, ProfileVenturesRequest request) =>
      _client.invoke<ProfileVenturesResponse>(ctx, 'WorkService',
          'ProfileVentures', request, ProfileVenturesResponse());

  /// VentureUpdates lists a venture's updates, newest first, with their images.
  $async.Future<VentureUpdatesResponse> ventureUpdates(
          $pb.ClientContext? ctx, VentureUpdatesRequest request) =>
      _client.invoke<VentureUpdatesResponse>(ctx, 'WorkService',
          'VentureUpdates', request, VentureUpdatesResponse());

  /// FollowedVentureUpdates is the feed's strip: recent updates from ventures the reader follows.
  $async.Future<FollowedVentureUpdatesResponse> followedVentureUpdates(
          $pb.ClientContext? ctx, FollowedVentureUpdatesRequest request) =>
      _client.invoke<FollowedVentureUpdatesResponse>(ctx, 'WorkService',
          'FollowedVentureUpdates', request, FollowedVentureUpdatesResponse());

  /// Deliverables lists a venture's deliverable links (members only).
  $async.Future<DeliverablesResponse> deliverables(
          $pb.ClientContext? ctx, DeliverablesRequest request) =>
      _client.invoke<DeliverablesResponse>(
          ctx, 'WorkService', 'Deliverables', request, DeliverablesResponse());

  /// OwnerInvites lists the owner's pending invites for a venture.
  $async.Future<OwnerInvitesResponse> ownerInvites(
          $pb.ClientContext? ctx, OwnerInvitesRequest request) =>
      _client.invoke<OwnerInvitesResponse>(
          ctx, 'WorkService', 'OwnerInvites', request, OwnerInvitesResponse());

  /// MyRequests lists the reader's applications (sent and received) with their messages, and invites.
  $async.Future<MyRequestsResponse> myRequests(
          $pb.ClientContext? ctx, MyRequestsRequest request) =>
      _client.invoke<MyRequestsResponse>(
          ctx, 'WorkService', 'MyRequests', request, MyRequestsResponse());
  $async.Future<ApplyToVentureResponse> applyToVenture(
          $pb.ClientContext? ctx, ApplyToVentureRequest request) =>
      _client.invoke<ApplyToVentureResponse>(ctx, 'WorkService',
          'ApplyToVenture', request, ApplyToVentureResponse());
  $async.Future<DecideApplicationResponse> decideApplication(
          $pb.ClientContext? ctx, DecideApplicationRequest request) =>
      _client.invoke<DecideApplicationResponse>(ctx, 'WorkService',
          'DecideApplication', request, DecideApplicationResponse());
  $async.Future<WithdrawApplicationResponse> withdrawApplication(
          $pb.ClientContext? ctx, WithdrawApplicationRequest request) =>
      _client.invoke<WithdrawApplicationResponse>(ctx, 'WorkService',
          'WithdrawApplication', request, WithdrawApplicationResponse());
  $async.Future<AddApplicationMessageResponse> addApplicationMessage(
          $pb.ClientContext? ctx, AddApplicationMessageRequest request) =>
      _client.invoke<AddApplicationMessageResponse>(ctx, 'WorkService',
          'AddApplicationMessage', request, AddApplicationMessageResponse());
  $async.Future<InviteToVentureResponse> inviteToVenture(
          $pb.ClientContext? ctx, InviteToVentureRequest request) =>
      _client.invoke<InviteToVentureResponse>(ctx, 'WorkService',
          'InviteToVenture', request, InviteToVentureResponse());
  $async.Future<RespondInviteResponse> respondInvite(
          $pb.ClientContext? ctx, RespondInviteRequest request) =>
      _client.invoke<RespondInviteResponse>(ctx, 'WorkService', 'RespondInvite',
          request, RespondInviteResponse());
  $async.Future<RevokeInviteResponse> revokeInvite(
          $pb.ClientContext? ctx, RevokeInviteRequest request) =>
      _client.invoke<RevokeInviteResponse>(
          ctx, 'WorkService', 'RevokeInvite', request, RevokeInviteResponse());

  /// MarkRequestsSeen clears the Ventures badge: pending applications and invites stay to answer, and only newer ones count again.
  $async.Future<MarkRequestsSeenResponse> markRequestsSeen(
          $pb.ClientContext? ctx, MarkRequestsSeenRequest request) =>
      _client.invoke<MarkRequestsSeenResponse>(ctx, 'WorkService',
          'MarkRequestsSeen', request, MarkRequestsSeenResponse());
  $async.Future<LeaveVentureResponse> leaveVenture(
          $pb.ClientContext? ctx, LeaveVentureRequest request) =>
      _client.invoke<LeaveVentureResponse>(
          ctx, 'WorkService', 'LeaveVenture', request, LeaveVentureResponse());
  $async.Future<RemoveVentureMemberResponse> removeVentureMember(
          $pb.ClientContext? ctx, RemoveVentureMemberRequest request) =>
      _client.invoke<RemoveVentureMemberResponse>(ctx, 'WorkService',
          'RemoveVentureMember', request, RemoveVentureMemberResponse());
  $async.Future<SetMemberRoleResponse> setMemberRole(
          $pb.ClientContext? ctx, SetMemberRoleRequest request) =>
      _client.invoke<SetMemberRoleResponse>(ctx, 'WorkService', 'SetMemberRole',
          request, SetMemberRoleResponse());
  $async.Future<TransferVentureOwnershipResponse> transferVentureOwnership(
          $pb.ClientContext? ctx, TransferVentureOwnershipRequest request) =>
      _client.invoke<TransferVentureOwnershipResponse>(
          ctx,
          'WorkService',
          'TransferVentureOwnership',
          request,
          TransferVentureOwnershipResponse());
  $async.Future<SaveVentureRoleResponse> saveVentureRole(
          $pb.ClientContext? ctx, SaveVentureRoleRequest request) =>
      _client.invoke<SaveVentureRoleResponse>(ctx, 'WorkService',
          'SaveVentureRole', request, SaveVentureRoleResponse());
  $async.Future<DeleteVentureRoleResponse> deleteVentureRole(
          $pb.ClientContext? ctx, DeleteVentureRoleRequest request) =>
      _client.invoke<DeleteVentureRoleResponse>(ctx, 'WorkService',
          'DeleteVentureRole', request, DeleteVentureRoleResponse());
  $async.Future<SetVentureQuestionsResponse> setVentureQuestions(
          $pb.ClientContext? ctx, SetVentureQuestionsRequest request) =>
      _client.invoke<SetVentureQuestionsResponse>(ctx, 'WorkService',
          'SetVentureQuestions', request, SetVentureQuestionsResponse());
  $async.Future<AddVentureDeliverableResponse> addVentureDeliverable(
          $pb.ClientContext? ctx, AddVentureDeliverableRequest request) =>
      _client.invoke<AddVentureDeliverableResponse>(ctx, 'WorkService',
          'AddVentureDeliverable', request, AddVentureDeliverableResponse());
  $async.Future<RemoveVentureDeliverableResponse> removeVentureDeliverable(
          $pb.ClientContext? ctx, RemoveVentureDeliverableRequest request) =>
      _client.invoke<RemoveVentureDeliverableResponse>(
          ctx,
          'WorkService',
          'RemoveVentureDeliverable',
          request,
          RemoveVentureDeliverableResponse());
  $async.Future<FollowVentureResponse> followVenture(
          $pb.ClientContext? ctx, FollowVentureRequest request) =>
      _client.invoke<FollowVentureResponse>(ctx, 'WorkService', 'FollowVenture',
          request, FollowVentureResponse());

  /// PostVentureUpdate posts a member's update with up to 4 images.
  $async.Future<PostVentureUpdateResponse> postVentureUpdate(
          $pb.ClientContext? ctx, PostVentureUpdateRequest request) =>
      _client.invoke<PostVentureUpdateResponse>(ctx, 'WorkService',
          'PostVentureUpdate', request, PostVentureUpdateResponse());
  $async.Future<DeleteVentureUpdateResponse> deleteVentureUpdate(
          $pb.ClientContext? ctx, DeleteVentureUpdateRequest request) =>
      _client.invoke<DeleteVentureUpdateResponse>(ctx, 'WorkService',
          'DeleteVentureUpdate', request, DeleteVentureUpdateResponse());
  $async.Future<LogContributionResponse> logContribution(
          $pb.ClientContext? ctx, LogContributionRequest request) =>
      _client.invoke<LogContributionResponse>(ctx, 'WorkService',
          'LogContribution', request, LogContributionResponse());

  /// CorrectContribution adds a correction of the author's own manual entry (within 24 hours).
  $async.Future<CorrectContributionResponse> correctContribution(
          $pb.ClientContext? ctx, CorrectContributionRequest request) =>
      _client.invoke<CorrectContributionResponse>(ctx, 'WorkService',
          'CorrectContribution', request, CorrectContributionResponse());

  /// ConfirmContribution is a teammate's confirmation; it makes the entry peer-verified.
  $async.Future<ConfirmContributionResponse> confirmContribution(
          $pb.ClientContext? ctx, ConfirmContributionRequest request) =>
      _client.invoke<ConfirmContributionResponse>(ctx, 'WorkService',
          'ConfirmContribution', request, ConfirmContributionResponse());

  /// Contributions lists a venture's log with each entry's current text and status.
  $async.Future<ContributionsResponse> contributions(
          $pb.ClientContext? ctx, ContributionsRequest request) =>
      _client.invoke<ContributionsResponse>(ctx, 'WorkService', 'Contributions',
          request, ContributionsResponse());
  $async.Future<VerifiedContributorsResponse> verifiedContributors(
          $pb.ClientContext? ctx, VerifiedContributorsRequest request) =>
      _client.invoke<VerifiedContributorsResponse>(ctx, 'WorkService',
          'VerifiedContributors', request, VerifiedContributorsResponse());

  /// ContributionSummary counts a person's entries and verified entries per venture.
  $async.Future<ContributionSummaryResponse> contributionSummary(
          $pb.ClientContext? ctx, ContributionSummaryRequest request) =>
      _client.invoke<ContributionSummaryResponse>(ctx, 'WorkService',
          'ContributionSummary', request, ContributionSummaryResponse());

  /// ConnectGithub binds the signed-in student to the GitHub account behind an OAuth code from the App's
  /// install-and-authorise flow (web's callback passes the code and installation id; 10 an hour), then starts
  /// the first sync. Statuses: linked | clash | other_account | failed.
  $async.Future<ConnectGithubResponse> connectGithub(
          $pb.ClientContext? ctx, ConnectGithubRequest request) =>
      _client.invoke<ConnectGithubResponse>(ctx, 'WorkService', 'ConnectGithub',
          request, ConnectGithubResponse());
  $async.Future<DisconnectGithubResponse> disconnectGithub(
          $pb.ClientContext? ctx, DisconnectGithubRequest request) =>
      _client.invoke<DisconnectGithubResponse>(ctx, 'WorkService',
          'DisconnectGithub', request, DisconnectGithubResponse());

  /// RequestGithubResync starts a sync (5 an hour); false when not connected.
  $async.Future<RequestGithubResyncResponse> requestGithubResync(
          $pb.ClientContext? ctx, RequestGithubResyncRequest request) =>
      _client.invoke<RequestGithubResyncResponse>(ctx, 'WorkService',
          'RequestGithubResync', request, RequestGithubResyncResponse());

  /// SetRepoExcluded keeps a shared repository out of (or back in) the evidence.
  $async.Future<SetRepoExcludedResponse> setRepoExcluded(
          $pb.ClientContext? ctx, SetRepoExcludedRequest request) =>
      _client.invoke<SetRepoExcludedResponse>(ctx, 'WorkService',
          'SetRepoExcluded', request, SetRepoExcludedResponse());

  /// GithubOverview is the GitHub settings card: the account, the latest sync, the shared repositories.
  $async.Future<GithubOverviewResponse> githubOverview(
          $pb.ClientContext? ctx, GithubOverviewRequest request) =>
      _client.invoke<GithubOverviewResponse>(ctx, 'WorkService',
          'GithubOverview', request, GithubOverviewResponse());

  /// OwnerRepos lists the reader's shared repositories a venture can link.
  $async.Future<OwnerReposResponse> ownerRepos(
          $pb.ClientContext? ctx, OwnerReposRequest request) =>
      _client.invoke<OwnerReposResponse>(
          ctx, 'WorkService', 'OwnerRepos', request, OwnerReposResponse());

  /// LinkVentureRepo links one of the owner's shared repositories to the venture (0 unlinks).
  $async.Future<LinkVentureRepoResponse> linkVentureRepo(
          $pb.ClientContext? ctx, LinkVentureRepoRequest request) =>
      _client.invoke<LinkVentureRepoResponse>(ctx, 'WorkService',
          'LinkVentureRepo', request, LinkVentureRepoResponse());

  /// RecordGithubWebhook stores a delivery web verified (signature checked there), once, and queues it.
  $async.Future<RecordGithubWebhookResponse> recordGithubWebhook(
          $pb.ClientContext? ctx, RecordGithubWebhookRequest request) =>
      _client.invoke<RecordGithubWebhookResponse>(ctx, 'WorkService',
          'RecordGithubWebhook', request, RecordGithubWebhookResponse());

  /// MySkills lists the reader's skills at L1 or above, with the held-commit count.
  $async.Future<MySkillsResponse> mySkills(
          $pb.ClientContext? ctx, MySkillsRequest request) =>
      _client.invoke<MySkillsResponse>(
          ctx, 'WorkService', 'MySkills', request, MySkillsResponse());

  /// SkillEvidence is the skill drawer: the reader's newest evidence for one skill and the proofs behind L2-L4.
  $async.Future<SkillEvidenceResponse> skillEvidence(
          $pb.ClientContext? ctx, SkillEvidenceRequest request) =>
      _client.invoke<SkillEvidenceResponse>(ctx, 'WorkService', 'SkillEvidence',
          request, SkillEvidenceResponse());

  /// SkillCatalogue lists the taxonomy (all live skills, or the ids asked).
  $async.Future<SkillCatalogueResponse> skillCatalogue(
          $pb.ClientContext? ctx, SkillCatalogueRequest request) =>
      _client.invoke<SkillCatalogueResponse>(ctx, 'WorkService',
          'SkillCatalogue', request, SkillCatalogueResponse());

  /// SkillsOf lists other people's skills at L1 or above (profiles; people and market as callers).
  $async.Future<SkillsOfResponse> skillsOf(
          $pb.ClientContext? ctx, SkillsOfRequest request) =>
      _client.invoke<SkillsOfResponse>(
          ctx, 'WorkService', 'SkillsOf', request, SkillsOfResponse());

  /// Endorse a teammate for up to 5 skills per venture (20 a month), each optionally on one of their entries.
  $async.Future<EndorseResponse> endorse(
          $pb.ClientContext? ctx, EndorseRequest request) =>
      _client.invoke<EndorseResponse>(
          ctx, 'WorkService', 'Endorse', request, EndorseResponse());
  $async.Future<HideEndorsementResponse> hideEndorsement(
          $pb.ClientContext? ctx, HideEndorsementRequest request) =>
      _client.invoke<HideEndorsementResponse>(ctx, 'WorkService',
          'HideEndorsement', request, HideEndorsementResponse());

  /// EndorseOptions is the endorse sheet on a venture's Team tab.
  $async.Future<EndorseOptionsResponse> endorseOptions(
          $pb.ClientContext? ctx, EndorseOptionsRequest request) =>
      _client.invoke<EndorseOptionsResponse>(ctx, 'WorkService',
          'EndorseOptions', request, EndorseOptionsResponse());

  /// EndorsementsFor lists a profile's endorsements as the reader may see them.
  $async.Future<EndorsementsForResponse> endorsementsFor(
          $pb.ClientContext? ctx, EndorsementsForRequest request) =>
      _client.invoke<EndorsementsForResponse>(ctx, 'WorkService',
          'EndorsementsFor', request, EndorsementsForResponse());
  $async.Future<SubmitCredentialResponse> submitCredential(
          $pb.ClientContext? ctx, SubmitCredentialRequest request) =>
      _client.invoke<SubmitCredentialResponse>(ctx, 'WorkService',
          'SubmitCredential', request, SubmitCredentialResponse());
  $async.Future<DeleteCredentialResponse> deleteCredential(
          $pb.ClientContext? ctx, DeleteCredentialRequest request) =>
      _client.invoke<DeleteCredentialResponse>(ctx, 'WorkService',
          'DeleteCredential', request, DeleteCredentialResponse());
  $async.Future<MyCredentialsResponse> myCredentials(
          $pb.ClientContext? ctx, MyCredentialsRequest request) =>
      _client.invoke<MyCredentialsResponse>(ctx, 'WorkService', 'MyCredentials',
          request, MyCredentialsResponse());
  $async.Future<CredentialsForResponse> credentialsFor(
          $pb.ClientContext? ctx, CredentialsForRequest request) =>
      _client.invoke<CredentialsForResponse>(ctx, 'WorkService',
          'CredentialsFor', request, CredentialsForResponse());

  /// GithubLoginOf is the login shown on a profile, where the reader may see the full profile ("" otherwise).
  $async.Future<GithubLoginOfResponse> githubLoginOf(
          $pb.ClientContext? ctx, GithubLoginOfRequest request) =>
      _client.invoke<GithubLoginOfResponse>(ctx, 'WorkService', 'GithubLoginOf',
          request, GithubLoginOfResponse());

  /// ClaimedSkills lists the reader's own L0 skills (named, no points).
  $async.Future<ClaimedSkillsResponse> claimedSkills(
          $pb.ClientContext? ctx, ClaimedSkillsRequest request) =>
      _client.invoke<ClaimedSkillsResponse>(ctx, 'WorkService', 'ClaimedSkills',
          request, ClaimedSkillsResponse());

  /// SetClaimedSkills replaces the reader's own L0 claimed skills without affecting verified L1+ skills.
  $async.Future<SetClaimedSkillsResponse> setClaimedSkills(
          $pb.ClientContext? ctx, SetClaimedSkillsRequest request) =>
      _client.invoke<SetClaimedSkillsResponse>(ctx, 'WorkService',
          'SetClaimedSkills', request, SetClaimedSkillsResponse());

  /// MyContributions lists the reader's own entries across their ventures, newest 50, with the ventures' titles.
  $async.Future<MyContributionsResponse> myContributions(
          $pb.ClientContext? ctx, MyContributionsRequest request) =>
      _client.invoke<MyContributionsResponse>(ctx, 'WorkService',
          'MyContributions', request, MyContributionsResponse());

  /// EndorsementsGiven lists the endorsements the reader gave, newest 50.
  $async.Future<EndorsementsGivenResponse> endorsementsGiven(
          $pb.ClientContext? ctx, EndorsementsGivenRequest request) =>
      _client.invoke<EndorsementsGivenResponse>(ctx, 'WorkService',
          'EndorsementsGiven', request, EndorsementsGivenResponse());

  /// OpsSkills lists the skill taxonomy with each skill's holders (/ops/config/skills; staff).
  $async.Future<OpsSkillsResponse> opsSkills(
          $pb.ClientContext? ctx, OpsSkillsRequest request) =>
      _client.invoke<OpsSkillsResponse>(
          ctx, 'WorkService', 'OpsSkills', request, OpsSkillsResponse());

  /// OpsEditSkill adds, renames, retires or restores a skill (trust reviewers, audited).
  $async.Future<OpsEditSkillResponse> opsEditSkill(
          $pb.ClientContext? ctx, OpsEditSkillRequest request) =>
      _client.invoke<OpsEditSkillResponse>(
          ctx, 'WorkService', 'OpsEditSkill', request, OpsEditSkillResponse());

  /// OpsRecomputeSkills recomputes one account's skill levels (trust reviewers, audited).
  $async.Future<OpsRecomputeSkillsResponse> opsRecomputeSkills(
          $pb.ClientContext? ctx, OpsRecomputeSkillsRequest request) =>
      _client.invoke<OpsRecomputeSkillsResponse>(ctx, 'WorkService',
          'OpsRecomputeSkills', request, OpsRecomputeSkillsResponse());

  /// OpsGithubResync starts a GitHub sync for one account (trust reviewers, audited); the job id.
  $async.Future<OpsGithubResyncResponse> opsGithubResync(
          $pb.ClientContext? ctx, OpsGithubResyncRequest request) =>
      _client.invoke<OpsGithubResyncResponse>(ctx, 'WorkService',
          'OpsGithubResync', request, OpsGithubResyncResponse());
  $async.Future<OpsCredentialQueueResponse> opsCredentialQueue(
          $pb.ClientContext? ctx, OpsCredentialQueueRequest request) =>
      _client.invoke<OpsCredentialQueueResponse>(ctx, 'WorkService',
          'OpsCredentialQueue', request, OpsCredentialQueueResponse());
  $async.Future<OpsCredentialCaseResponse> opsCredentialCase(
          $pb.ClientContext? ctx, OpsCredentialCaseRequest request) =>
      _client.invoke<OpsCredentialCaseResponse>(ctx, 'WorkService',
          'OpsCredentialCase', request, OpsCredentialCaseResponse());
  $async.Future<OpsClaimCredentialResponse> opsClaimCredential(
          $pb.ClientContext? ctx, OpsClaimCredentialRequest request) =>
      _client.invoke<OpsClaimCredentialResponse>(ctx, 'WorkService',
          'OpsClaimCredential', request, OpsClaimCredentialResponse());
  $async.Future<OpsReviewCredentialResponse> opsReviewCredential(
          $pb.ClientContext? ctx, OpsReviewCredentialRequest request) =>
      _client.invoke<OpsReviewCredentialResponse>(ctx, 'WorkService',
          'OpsReviewCredential', request, OpsReviewCredentialResponse());
  $async.Future<OpsReviewFlagQueueResponse> opsReviewFlagQueue(
          $pb.ClientContext? ctx, OpsReviewFlagQueueRequest request) =>
      _client.invoke<OpsReviewFlagQueueResponse>(ctx, 'WorkService',
          'OpsReviewFlagQueue', request, OpsReviewFlagQueueResponse());
  $async.Future<OpsReviewFlagCaseResponse> opsReviewFlagCase(
          $pb.ClientContext? ctx, OpsReviewFlagCaseRequest request) =>
      _client.invoke<OpsReviewFlagCaseResponse>(ctx, 'WorkService',
          'OpsReviewFlagCase', request, OpsReviewFlagCaseResponse());
  $async.Future<OpsClaimReviewFlagResponse> opsClaimReviewFlag(
          $pb.ClientContext? ctx, OpsClaimReviewFlagRequest request) =>
      _client.invoke<OpsClaimReviewFlagResponse>(ctx, 'WorkService',
          'OpsClaimReviewFlag', request, OpsClaimReviewFlagResponse());
  $async.Future<OpsResolveReviewFlagResponse> opsResolveReviewFlag(
          $pb.ClientContext? ctx, OpsResolveReviewFlagRequest request) =>
      _client.invoke<OpsResolveReviewFlagResponse>(ctx, 'WorkService',
          'OpsResolveReviewFlag', request, OpsResolveReviewFlagResponse());

  /// VentureCards is the venture block on content's invite and Shipped cards, as viewer_id sees it (content).
  $async.Future<VentureCardsResponse> ventureCards(
          $pb.ClientContext? ctx, VentureCardsRequest request) =>
      _client.invoke<VentureCardsResponse>(
          ctx, 'WorkService', 'VentureCards', request, VentureCardsResponse());

  /// VentureTitles names team chats (messaging) and venture Record entries (credentials).
  $async.Future<VentureTitlesResponse> ventureTitles(
          $pb.ClientContext? ctx, VentureTitlesRequest request) =>
      _client.invoke<VentureTitlesResponse>(ctx, 'WorkService', 'VentureTitles',
          request, VentureTitlesResponse());

  /// CvFacts is a student's verified work as the CV shows it (credentials): skills (L2 and above), projects,
  /// open-source pull requests, endorsements tied to evidence (endorsers as `$name:<id>` placeholders) and approved
  /// credentials, with the counts the CV's summary uses. One database trip.
  $async.Future<CvFactsResponse> cvFacts(
          $pb.ClientContext? ctx, CvFactsRequest request) =>
      _client.invoke<CvFactsResponse>(
          ctx, 'WorkService', 'CvFacts', request, CvFactsResponse());

  /// NoticeFacts: the titles and catalogue names notify's notices snapshot (W9): ventures, skills and credentials
  /// (title, review reason). At most 200 of each.
  $async.Future<NoticeFactsResponse> noticeFacts(
          $pb.ClientContext? ctx, NoticeFactsRequest request) =>
      _client.invoke<NoticeFactsResponse>(
          ctx, 'WorkService', 'NoticeFacts', request, NoticeFactsResponse());

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  $async.Future<ReportTargetsResponse> reportTargets(
          $pb.ClientContext? ctx, ReportTargetsRequest request) =>
      _client.invoke<ReportTargetsResponse>(ctx, 'WorkService', 'ReportTargets',
          request, ReportTargetsResponse());

  /// AppealSubjects: decisions a user may appeal, with who decided and when (trust's appeals). One database trip.
  $async.Future<AppealSubjectsResponse> appealSubjects(
          $pb.ClientContext? ctx, AppealSubjectsRequest request) =>
      _client.invoke<AppealSubjectsResponse>(ctx, 'WorkService',
          'AppealSubjects', request, AppealSubjectsResponse());

  /// OpeningItems: a student's Openings items work owns (venture_roles, new_ventures, ideas). Market only.
  $async.Future<OpeningItemsResponse> openingItems(
          $pb.ClientContext? ctx, OpeningItemsRequest request) =>
      _client.invoke<OpeningItemsResponse>(
          ctx, 'WorkService', 'OpeningItems', request, OpeningItemsResponse());

  /// CreateIdea: any onboarded student posts a global project idea (up to 3/week).
  $async.Future<CreateIdeaResponse> createIdea(
          $pb.ClientContext? ctx, CreateIdeaRequest request) =>
      _client.invoke<CreateIdeaResponse>(
          ctx, 'WorkService', 'CreateIdea', request, CreateIdeaResponse());

  /// UpdateIdeaStatus: the author switches an idea between open and closed.
  $async.Future<UpdateIdeaStatusResponse> updateIdeaStatus(
          $pb.ClientContext? ctx, UpdateIdeaStatusRequest request) =>
      _client.invoke<UpdateIdeaStatusResponse>(ctx, 'WorkService',
          'UpdateIdeaStatus', request, UpdateIdeaStatusResponse());

  /// ListIdeas: global list of project ideas across every university (top_week | top_all | new).
  $async.Future<ListIdeasResponse> listIdeas(
          $pb.ClientContext? ctx, ListIdeasRequest request) =>
      _client.invoke<ListIdeasResponse>(
          ctx, 'WorkService', 'ListIdeas', request, ListIdeasResponse());

  /// GetIdea: one idea with its comments (one level of replies) and ventures started from it.
  $async.Future<GetIdeaResponse> getIdea(
          $pb.ClientContext? ctx, GetIdeaRequest request) =>
      _client.invoke<GetIdeaResponse>(
          ctx, 'WorkService', 'GetIdea', request, GetIdeaResponse());

  /// VoteIdea: Reddit-style up (+1), down (-1), or clear (0) vote; never on own idea; never feeds rank or feed.
  $async.Future<VoteIdeaResponse> voteIdea(
          $pb.ClientContext? ctx, VoteIdeaRequest request) =>
      _client.invoke<VoteIdeaResponse>(
          ctx, 'WorkService', 'VoteIdea', request, VoteIdeaResponse());

  /// AddIdeaComment: post a question or 1-level reply on an idea.
  $async.Future<AddIdeaCommentResponse> addIdeaComment(
          $pb.ClientContext? ctx, AddIdeaCommentRequest request) =>
      _client.invoke<AddIdeaCommentResponse>(ctx, 'WorkService',
          'AddIdeaComment', request, AddIdeaCommentResponse());

  /// DeleteIdeaComment: comment author or idea author deletes a comment.
  $async.Future<DeleteIdeaCommentResponse> deleteIdeaComment(
          $pb.ClientContext? ctx, DeleteIdeaCommentRequest request) =>
      _client.invoke<DeleteIdeaCommentResponse>(ctx, 'WorkService',
          'DeleteIdeaComment', request, DeleteIdeaCommentResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
