// This is a generated file - do not edit.
//
// Generated from skilient/people/v1/people.proto.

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

/// A person as other people see them in lists (friends, requests, search, suggestions).
class PersonCard extends $pb.GeneratedMessage {
  factory PersonCard({
    $core.String? userId,
    $core.String? username,
    $core.String? fullName,
    $core.String? avatarPath,
    $core.String? department,
    $core.int? graduationYear,
  }) {
    final result = PersonCard._();
    if (userId != null) result.userId = userId;
    if (username != null) result.username = username;
    if (fullName != null) result.fullName = fullName;
    if (avatarPath != null) result.avatarPath = avatarPath;
    if (department != null) result.department = department;
    if (graduationYear != null) result.graduationYear = graduationYear;
    return result;
  }

  PersonCard._();

  factory PersonCard.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PersonCard()..mergeFromBuffer(data, registry);
  factory PersonCard.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PersonCard()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PersonCard',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: PersonCard.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'username')
    ..aOS(3, _omitFieldNames ? '' : 'fullName')
    ..aOS(4, _omitFieldNames ? '' : 'avatarPath')
    ..aOS(5, _omitFieldNames ? '' : 'department')
    ..aI(6, _omitFieldNames ? '' : 'graduationYear')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PersonCard clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PersonCard copyWith(void Function(PersonCard) updates) =>
      super.copyWith((message) => updates(message as PersonCard)) as PersonCard;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PersonCard() / PersonCard.new instead')
  static PersonCard create() => PersonCard._();
  static $pb.GeneratedMessage $_createMessage() => PersonCard._();
  @$core.override
  PersonCard createEmptyInstance() => PersonCard._();
  @$core.pragma('dart2js:noInline')
  static PersonCard getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PersonCard>(PersonCard.$_createMessage);
  static PersonCard? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get username => $_getSZ(1);
  @$pb.TagNumber(2)
  set username($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUsername() => $_has(1);
  @$pb.TagNumber(2)
  void clearUsername() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get fullName => $_getSZ(2);
  @$pb.TagNumber(3)
  set fullName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFullName() => $_has(2);
  @$pb.TagNumber(3)
  void clearFullName() => $_clearField(3);

  /// Empty unless the viewer may see the full profile.
  @$pb.TagNumber(4)
  $core.String get avatarPath => $_getSZ(3);
  @$pb.TagNumber(4)
  set avatarPath($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAvatarPath() => $_has(3);
  @$pb.TagNumber(4)
  void clearAvatarPath() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get department => $_getSZ(4);
  @$pb.TagNumber(5)
  set department($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDepartment() => $_has(4);
  @$pb.TagNumber(5)
  void clearDepartment() => $_clearField(5);

  /// 0 when not set.
  @$pb.TagNumber(6)
  $core.int get graduationYear => $_getIZ(5);
  @$pb.TagNumber(6)
  set graduationYear($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasGraduationYear() => $_has(5);
  @$pb.TagNumber(6)
  void clearGraduationYear() => $_clearField(6);
}

class TourProgress extends $pb.GeneratedMessage {
  factory TourProgress({
    $core.bool? started,
    $core.int? step,
    $core.bool? completed,
    $core.bool? skipped,
  }) {
    final result = TourProgress._();
    if (started != null) result.started = started;
    if (step != null) result.step = step;
    if (completed != null) result.completed = completed;
    if (skipped != null) result.skipped = skipped;
    return result;
  }

  TourProgress._();

  factory TourProgress.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TourProgress()..mergeFromBuffer(data, registry);
  factory TourProgress.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TourProgress()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TourProgress',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: TourProgress.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'started')
    ..aI(2, _omitFieldNames ? '' : 'step')
    ..aOB(3, _omitFieldNames ? '' : 'completed')
    ..aOB(4, _omitFieldNames ? '' : 'skipped')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TourProgress clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TourProgress copyWith(void Function(TourProgress) updates) =>
      super.copyWith((message) => updates(message as TourProgress))
          as TourProgress;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TourProgress() / TourProgress.new instead')
  static TourProgress create() => TourProgress._();
  static $pb.GeneratedMessage $_createMessage() => TourProgress._();
  @$core.override
  TourProgress createEmptyInstance() => TourProgress._();
  @$core.pragma('dart2js:noInline')
  static TourProgress getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TourProgress>(
          TourProgress.$_createMessage);
  static TourProgress? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get started => $_getBF(0);
  @$pb.TagNumber(1)
  set started($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStarted() => $_has(0);
  @$pb.TagNumber(1)
  void clearStarted() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get step => $_getIZ(1);
  @$pb.TagNumber(2)
  set step($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStep() => $_has(1);
  @$pb.TagNumber(2)
  void clearStep() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get completed => $_getBF(2);
  @$pb.TagNumber(3)
  set completed($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCompleted() => $_has(2);
  @$pb.TagNumber(3)
  void clearCompleted() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get skipped => $_getBF(3);
  @$pb.TagNumber(4)
  set skipped($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSkipped() => $_has(3);
  @$pb.TagNumber(4)
  void clearSkipped() => $_clearField(4);
}

class Department extends $pb.GeneratedMessage {
  factory Department({
    $core.String? id,
    $core.String? name,
    $core.Iterable<$core.String>? programmes,
  }) {
    final result = Department._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (programmes != null) result.programmes.addAll(programmes);
    return result;
  }

  Department._();

  factory Department.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Department()..mergeFromBuffer(data, registry);
  factory Department.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Department()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Department',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: Department.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..pPS(3, _omitFieldNames ? '' : 'programmes')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Department clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Department copyWith(void Function(Department) updates) =>
      super.copyWith((message) => updates(message as Department)) as Department;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Department() / Department.new instead')
  static Department create() => Department._();
  static $pb.GeneratedMessage $_createMessage() => Department._();
  @$core.override
  Department createEmptyInstance() => Department._();
  @$core.pragma('dart2js:noInline')
  static Department getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Department>(Department.$_createMessage);
  static Department? _defaultInstance;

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
  $pb.PbList<$core.String> get programmes => $_getList(2);
}

class University extends $pb.GeneratedMessage {
  factory University({
    $core.String? id,
    $core.String? name,
    $core.String? slug,
    $core.bool? live,
  }) {
    final result = University._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (slug != null) result.slug = slug;
    if (live != null) result.live = live;
    return result;
  }

  University._();

  factory University.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      University()..mergeFromBuffer(data, registry);
  factory University.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      University()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'University',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: University.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'slug')
    ..aOB(4, _omitFieldNames ? '' : 'live')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  University clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  University copyWith(void Function(University) updates) =>
      super.copyWith((message) => updates(message as University)) as University;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use University() / University.new instead')
  static University create() => University._();
  static $pb.GeneratedMessage $_createMessage() => University._();
  @$core.override
  University createEmptyInstance() => University._();
  @$core.pragma('dart2js:noInline')
  static University getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<University>(University.$_createMessage);
  static University? _defaultInstance;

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
  $core.bool get live => $_getBF(3);
  @$pb.TagNumber(4)
  set live($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLive() => $_has(3);
  @$pb.TagNumber(4)
  void clearLive() => $_clearField(4);
}

class GetShellRequest extends $pb.GeneratedMessage {
  factory GetShellRequest() => GetShellRequest._();

  GetShellRequest._();

  factory GetShellRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetShellRequest()..mergeFromBuffer(data, registry);
  factory GetShellRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetShellRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetShellRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: GetShellRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetShellRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetShellRequest copyWith(void Function(GetShellRequest) updates) =>
      super.copyWith((message) => updates(message as GetShellRequest))
          as GetShellRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetShellRequest() / GetShellRequest.new instead')
  static GetShellRequest create() => GetShellRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetShellRequest._();
  @$core.override
  GetShellRequest createEmptyInstance() => GetShellRequest._();
  @$core.pragma('dart2js:noInline')
  static GetShellRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetShellRequest>(
          GetShellRequest.$_createMessage);
  static GetShellRequest? _defaultInstance;
}

class GetShellResponse_Me extends $pb.GeneratedMessage {
  factory GetShellResponse_Me({
    $core.String? userId,
    $core.String? fullName,
    $core.String? username,
    $core.String? avatarPath,
    $core.String? universityId,
    $core.String? universityName,
    $core.String? role,
    $core.String? status,
    $core.bool? onboardingComplete,
  }) {
    final result = GetShellResponse_Me._();
    if (userId != null) result.userId = userId;
    if (fullName != null) result.fullName = fullName;
    if (username != null) result.username = username;
    if (avatarPath != null) result.avatarPath = avatarPath;
    if (universityId != null) result.universityId = universityId;
    if (universityName != null) result.universityName = universityName;
    if (role != null) result.role = role;
    if (status != null) result.status = status;
    if (onboardingComplete != null)
      result.onboardingComplete = onboardingComplete;
    return result;
  }

  GetShellResponse_Me._();

  factory GetShellResponse_Me.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetShellResponse_Me()..mergeFromBuffer(data, registry);
  factory GetShellResponse_Me.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetShellResponse_Me()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetShellResponse.Me',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: GetShellResponse_Me.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'fullName')
    ..aOS(3, _omitFieldNames ? '' : 'username')
    ..aOS(4, _omitFieldNames ? '' : 'avatarPath')
    ..aOS(5, _omitFieldNames ? '' : 'universityId')
    ..aOS(6, _omitFieldNames ? '' : 'universityName')
    ..aOS(7, _omitFieldNames ? '' : 'role')
    ..aOS(8, _omitFieldNames ? '' : 'status')
    ..aOB(9, _omitFieldNames ? '' : 'onboardingComplete')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetShellResponse_Me clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetShellResponse_Me copyWith(void Function(GetShellResponse_Me) updates) =>
      super.copyWith((message) => updates(message as GetShellResponse_Me))
          as GetShellResponse_Me;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use GetShellResponse_Me() / GetShellResponse_Me.new instead')
  static GetShellResponse_Me create() => GetShellResponse_Me._();
  static $pb.GeneratedMessage $_createMessage() => GetShellResponse_Me._();
  @$core.override
  GetShellResponse_Me createEmptyInstance() => GetShellResponse_Me._();
  @$core.pragma('dart2js:noInline')
  static GetShellResponse_Me getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetShellResponse_Me>(
          GetShellResponse_Me.$_createMessage);
  static GetShellResponse_Me? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get fullName => $_getSZ(1);
  @$pb.TagNumber(2)
  set fullName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFullName() => $_has(1);
  @$pb.TagNumber(2)
  void clearFullName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get username => $_getSZ(2);
  @$pb.TagNumber(3)
  set username($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUsername() => $_has(2);
  @$pb.TagNumber(3)
  void clearUsername() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get avatarPath => $_getSZ(3);
  @$pb.TagNumber(4)
  set avatarPath($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAvatarPath() => $_has(3);
  @$pb.TagNumber(4)
  void clearAvatarPath() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get universityId => $_getSZ(4);
  @$pb.TagNumber(5)
  set universityId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasUniversityId() => $_has(4);
  @$pb.TagNumber(5)
  void clearUniversityId() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get universityName => $_getSZ(5);
  @$pb.TagNumber(6)
  set universityName($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasUniversityName() => $_has(5);
  @$pb.TagNumber(6)
  void clearUniversityName() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get role => $_getSZ(6);
  @$pb.TagNumber(7)
  set role($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasRole() => $_has(6);
  @$pb.TagNumber(7)
  void clearRole() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get status => $_getSZ(7);
  @$pb.TagNumber(8)
  set status($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasStatus() => $_has(7);
  @$pb.TagNumber(8)
  void clearStatus() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.bool get onboardingComplete => $_getBF(8);
  @$pb.TagNumber(9)
  set onboardingComplete($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasOnboardingComplete() => $_has(8);
  @$pb.TagNumber(9)
  void clearOnboardingComplete() => $_clearField(9);
}

class GetShellResponse_Badges extends $pb.GeneratedMessage {
  factory GetShellResponse_Badges({
    $core.int? chat,
    $core.int? notifications,
    $core.int? friends,
    $core.int? ventures,
    $core.int? openings,
  }) {
    final result = GetShellResponse_Badges._();
    if (chat != null) result.chat = chat;
    if (notifications != null) result.notifications = notifications;
    if (friends != null) result.friends = friends;
    if (ventures != null) result.ventures = ventures;
    if (openings != null) result.openings = openings;
    return result;
  }

  GetShellResponse_Badges._();

  factory GetShellResponse_Badges.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetShellResponse_Badges()..mergeFromBuffer(data, registry);
  factory GetShellResponse_Badges.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetShellResponse_Badges()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetShellResponse.Badges',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: GetShellResponse_Badges.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'chat')
    ..aI(2, _omitFieldNames ? '' : 'notifications')
    ..aI(3, _omitFieldNames ? '' : 'friends')
    ..aI(4, _omitFieldNames ? '' : 'ventures')
    ..aI(5, _omitFieldNames ? '' : 'openings')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetShellResponse_Badges clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetShellResponse_Badges copyWith(
          void Function(GetShellResponse_Badges) updates) =>
      super.copyWith((message) => updates(message as GetShellResponse_Badges))
          as GetShellResponse_Badges;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetShellResponse_Badges() / GetShellResponse_Badges.new instead')
  static GetShellResponse_Badges create() => GetShellResponse_Badges._();
  static $pb.GeneratedMessage $_createMessage() => GetShellResponse_Badges._();
  @$core.override
  GetShellResponse_Badges createEmptyInstance() => GetShellResponse_Badges._();
  @$core.pragma('dart2js:noInline')
  static GetShellResponse_Badges getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetShellResponse_Badges>(
          GetShellResponse_Badges.$_createMessage);
  static GetShellResponse_Badges? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get chat => $_getIZ(0);
  @$pb.TagNumber(1)
  set chat($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasChat() => $_has(0);
  @$pb.TagNumber(1)
  void clearChat() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get notifications => $_getIZ(1);
  @$pb.TagNumber(2)
  set notifications($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNotifications() => $_has(1);
  @$pb.TagNumber(2)
  void clearNotifications() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get friends => $_getIZ(2);
  @$pb.TagNumber(3)
  set friends($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFriends() => $_has(2);
  @$pb.TagNumber(3)
  void clearFriends() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get ventures => $_getIZ(3);
  @$pb.TagNumber(4)
  set ventures($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVentures() => $_has(3);
  @$pb.TagNumber(4)
  void clearVentures() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get openings => $_getIZ(4);
  @$pb.TagNumber(5)
  set openings($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasOpenings() => $_has(4);
  @$pb.TagNumber(5)
  void clearOpenings() => $_clearField(5);
}

class GetShellResponse extends $pb.GeneratedMessage {
  factory GetShellResponse({
    GetShellResponse_Me? me,
    TourProgress? tour,
    GetShellResponse_Badges? badges,
  }) {
    final result = GetShellResponse._();
    if (me != null) result.me = me;
    if (tour != null) result.tour = tour;
    if (badges != null) result.badges = badges;
    return result;
  }

  GetShellResponse._();

  factory GetShellResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetShellResponse()..mergeFromBuffer(data, registry);
  factory GetShellResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetShellResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetShellResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: GetShellResponse.$_createMessage)
    ..aOM<GetShellResponse_Me>(1, _omitFieldNames ? '' : 'me',
        subBuilder: GetShellResponse_Me.$_createMessage)
    ..aOM<TourProgress>(2, _omitFieldNames ? '' : 'tour',
        subBuilder: TourProgress.$_createMessage)
    ..aOM<GetShellResponse_Badges>(3, _omitFieldNames ? '' : 'badges',
        subBuilder: GetShellResponse_Badges.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetShellResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetShellResponse copyWith(void Function(GetShellResponse) updates) =>
      super.copyWith((message) => updates(message as GetShellResponse))
          as GetShellResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetShellResponse() / GetShellResponse.new instead')
  static GetShellResponse create() => GetShellResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetShellResponse._();
  @$core.override
  GetShellResponse createEmptyInstance() => GetShellResponse._();
  @$core.pragma('dart2js:noInline')
  static GetShellResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetShellResponse>(
          GetShellResponse.$_createMessage);
  static GetShellResponse? _defaultInstance;

  @$pb.TagNumber(1)
  GetShellResponse_Me get me => $_getN(0);
  @$pb.TagNumber(1)
  set me(GetShellResponse_Me value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMe() => $_has(0);
  @$pb.TagNumber(1)
  void clearMe() => $_clearField(1);
  @$pb.TagNumber(1)
  GetShellResponse_Me ensureMe() => $_ensure(0);

  /// The student tour, for onboarded students only.
  @$pb.TagNumber(2)
  TourProgress get tour => $_getN(1);
  @$pb.TagNumber(2)
  set tour(TourProgress value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasTour() => $_has(1);
  @$pb.TagNumber(2)
  void clearTour() => $_clearField(2);
  @$pb.TagNumber(2)
  TourProgress ensureTour() => $_ensure(1);

  /// Absent until onboarding is complete.
  @$pb.TagNumber(3)
  GetShellResponse_Badges get badges => $_getN(2);
  @$pb.TagNumber(3)
  set badges(GetShellResponse_Badges value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasBadges() => $_has(2);
  @$pb.TagNumber(3)
  void clearBadges() => $_clearField(3);
  @$pb.TagNumber(3)
  GetShellResponse_Badges ensureBadges() => $_ensure(2);
}

class TodoCountsRequest extends $pb.GeneratedMessage {
  factory TodoCountsRequest() => TodoCountsRequest._();

  TodoCountsRequest._();

  factory TodoCountsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TodoCountsRequest()..mergeFromBuffer(data, registry);
  factory TodoCountsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TodoCountsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TodoCountsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: TodoCountsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TodoCountsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TodoCountsRequest copyWith(void Function(TodoCountsRequest) updates) =>
      super.copyWith((message) => updates(message as TodoCountsRequest))
          as TodoCountsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TodoCountsRequest() / TodoCountsRequest.new instead')
  static TodoCountsRequest create() => TodoCountsRequest._();
  static $pb.GeneratedMessage $_createMessage() => TodoCountsRequest._();
  @$core.override
  TodoCountsRequest createEmptyInstance() => TodoCountsRequest._();
  @$core.pragma('dart2js:noInline')
  static TodoCountsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TodoCountsRequest>(
          TodoCountsRequest.$_createMessage);
  static TodoCountsRequest? _defaultInstance;
}

class TodoCountsResponse extends $pb.GeneratedMessage {
  factory TodoCountsResponse({
    $core.int? total,
    $core.int? requests,
    $core.int? applications,
    $core.int? invites,
    $core.int? confirm,
    $core.int? endorse,
  }) {
    final result = TodoCountsResponse._();
    if (total != null) result.total = total;
    if (requests != null) result.requests = requests;
    if (applications != null) result.applications = applications;
    if (invites != null) result.invites = invites;
    if (confirm != null) result.confirm = confirm;
    if (endorse != null) result.endorse = endorse;
    return result;
  }

  TodoCountsResponse._();

  factory TodoCountsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TodoCountsResponse()..mergeFromBuffer(data, registry);
  factory TodoCountsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TodoCountsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TodoCountsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: TodoCountsResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'total')
    ..aI(2, _omitFieldNames ? '' : 'requests')
    ..aI(3, _omitFieldNames ? '' : 'applications')
    ..aI(4, _omitFieldNames ? '' : 'invites')
    ..aI(5, _omitFieldNames ? '' : 'confirm')
    ..aI(6, _omitFieldNames ? '' : 'endorse')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TodoCountsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TodoCountsResponse copyWith(void Function(TodoCountsResponse) updates) =>
      super.copyWith((message) => updates(message as TodoCountsResponse))
          as TodoCountsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TodoCountsResponse() / TodoCountsResponse.new instead')
  static TodoCountsResponse create() => TodoCountsResponse._();
  static $pb.GeneratedMessage $_createMessage() => TodoCountsResponse._();
  @$core.override
  TodoCountsResponse createEmptyInstance() => TodoCountsResponse._();
  @$core.pragma('dart2js:noInline')
  static TodoCountsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TodoCountsResponse>(
          TodoCountsResponse.$_createMessage);
  static TodoCountsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get total => $_getIZ(0);
  @$pb.TagNumber(1)
  set total($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTotal() => $_has(0);
  @$pb.TagNumber(1)
  void clearTotal() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get requests => $_getIZ(1);
  @$pb.TagNumber(2)
  set requests($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRequests() => $_has(1);
  @$pb.TagNumber(2)
  void clearRequests() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get applications => $_getIZ(2);
  @$pb.TagNumber(3)
  set applications($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasApplications() => $_has(2);
  @$pb.TagNumber(3)
  void clearApplications() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get invites => $_getIZ(3);
  @$pb.TagNumber(4)
  set invites($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasInvites() => $_has(3);
  @$pb.TagNumber(4)
  void clearInvites() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get confirm => $_getIZ(4);
  @$pb.TagNumber(5)
  set confirm($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasConfirm() => $_has(4);
  @$pb.TagNumber(5)
  void clearConfirm() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get endorse => $_getIZ(5);
  @$pb.TagNumber(6)
  set endorse($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasEndorse() => $_has(5);
  @$pb.TagNumber(6)
  void clearEndorse() => $_clearField(6);
}

class NextBestActionRequest extends $pb.GeneratedMessage {
  factory NextBestActionRequest() => NextBestActionRequest._();

  NextBestActionRequest._();

  factory NextBestActionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NextBestActionRequest()..mergeFromBuffer(data, registry);
  factory NextBestActionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NextBestActionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NextBestActionRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: NextBestActionRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NextBestActionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NextBestActionRequest copyWith(
          void Function(NextBestActionRequest) updates) =>
      super.copyWith((message) => updates(message as NextBestActionRequest))
          as NextBestActionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NextBestActionRequest() / NextBestActionRequest.new instead')
  static NextBestActionRequest create() => NextBestActionRequest._();
  static $pb.GeneratedMessage $_createMessage() => NextBestActionRequest._();
  @$core.override
  NextBestActionRequest createEmptyInstance() => NextBestActionRequest._();
  @$core.pragma('dart2js:noInline')
  static NextBestActionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NextBestActionRequest>(
          NextBestActionRequest.$_createMessage);
  static NextBestActionRequest? _defaultInstance;
}

class NextBestActionResponse extends $pb.GeneratedMessage {
  factory NextBestActionResponse({
    $core.String? key,
    $core.String? title,
    $core.String? body,
    $core.String? href,
  }) {
    final result = NextBestActionResponse._();
    if (key != null) result.key = key;
    if (title != null) result.title = title;
    if (body != null) result.body = body;
    if (href != null) result.href = href;
    return result;
  }

  NextBestActionResponse._();

  factory NextBestActionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NextBestActionResponse()..mergeFromBuffer(data, registry);
  factory NextBestActionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NextBestActionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NextBestActionResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: NextBestActionResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'key')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'body')
    ..aOS(4, _omitFieldNames ? '' : 'href')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NextBestActionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NextBestActionResponse copyWith(
          void Function(NextBestActionResponse) updates) =>
      super.copyWith((message) => updates(message as NextBestActionResponse))
          as NextBestActionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use NextBestActionResponse() / NextBestActionResponse.new instead')
  static NextBestActionResponse create() => NextBestActionResponse._();
  static $pb.GeneratedMessage $_createMessage() => NextBestActionResponse._();
  @$core.override
  NextBestActionResponse createEmptyInstance() => NextBestActionResponse._();
  @$core.pragma('dart2js:noInline')
  static NextBestActionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NextBestActionResponse>(
          NextBestActionResponse.$_createMessage);
  static NextBestActionResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get key => $_getSZ(0);
  @$pb.TagNumber(1)
  set key($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearKey() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get body => $_getSZ(2);
  @$pb.TagNumber(3)
  set body($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBody() => $_has(2);
  @$pb.TagNumber(3)
  void clearBody() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get href => $_getSZ(3);
  @$pb.TagNumber(4)
  set href($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasHref() => $_has(3);
  @$pb.TagNumber(4)
  void clearHref() => $_clearField(4);
}

class GettingStartedRequest extends $pb.GeneratedMessage {
  factory GettingStartedRequest() => GettingStartedRequest._();

  GettingStartedRequest._();

  factory GettingStartedRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GettingStartedRequest()..mergeFromBuffer(data, registry);
  factory GettingStartedRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GettingStartedRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GettingStartedRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: GettingStartedRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GettingStartedRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GettingStartedRequest copyWith(
          void Function(GettingStartedRequest) updates) =>
      super.copyWith((message) => updates(message as GettingStartedRequest))
          as GettingStartedRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GettingStartedRequest() / GettingStartedRequest.new instead')
  static GettingStartedRequest create() => GettingStartedRequest._();
  static $pb.GeneratedMessage $_createMessage() => GettingStartedRequest._();
  @$core.override
  GettingStartedRequest createEmptyInstance() => GettingStartedRequest._();
  @$core.pragma('dart2js:noInline')
  static GettingStartedRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GettingStartedRequest>(
          GettingStartedRequest.$_createMessage);
  static GettingStartedRequest? _defaultInstance;
}

class GettingStartedResponse_Item extends $pb.GeneratedMessage {
  factory GettingStartedResponse_Item({
    $core.String? key,
    $core.String? label,
    $core.String? href,
    $core.double? points,
    $core.bool? hasPoints_5,
    $core.String? note,
    $core.bool? done,
  }) {
    final result = GettingStartedResponse_Item._();
    if (key != null) result.key = key;
    if (label != null) result.label = label;
    if (href != null) result.href = href;
    if (points != null) result.points = points;
    if (hasPoints_5 != null) result.hasPoints_5 = hasPoints_5;
    if (note != null) result.note = note;
    if (done != null) result.done = done;
    return result;
  }

  GettingStartedResponse_Item._();

  factory GettingStartedResponse_Item.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GettingStartedResponse_Item()..mergeFromBuffer(data, registry);
  factory GettingStartedResponse_Item.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GettingStartedResponse_Item()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GettingStartedResponse.Item',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: GettingStartedResponse_Item.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'key')
    ..aOS(2, _omitFieldNames ? '' : 'label')
    ..aOS(3, _omitFieldNames ? '' : 'href')
    ..aD(4, _omitFieldNames ? '' : 'points')
    ..aOB(5, _omitFieldNames ? '' : 'hasPoints')
    ..aOS(6, _omitFieldNames ? '' : 'note')
    ..aOB(7, _omitFieldNames ? '' : 'done')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GettingStartedResponse_Item clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GettingStartedResponse_Item copyWith(
          void Function(GettingStartedResponse_Item) updates) =>
      super.copyWith(
              (message) => updates(message as GettingStartedResponse_Item))
          as GettingStartedResponse_Item;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GettingStartedResponse_Item() / GettingStartedResponse_Item.new instead')
  static GettingStartedResponse_Item create() =>
      GettingStartedResponse_Item._();
  static $pb.GeneratedMessage $_createMessage() =>
      GettingStartedResponse_Item._();
  @$core.override
  GettingStartedResponse_Item createEmptyInstance() =>
      GettingStartedResponse_Item._();
  @$core.pragma('dart2js:noInline')
  static GettingStartedResponse_Item getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GettingStartedResponse_Item>(
          GettingStartedResponse_Item.$_createMessage);
  static GettingStartedResponse_Item? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get key => $_getSZ(0);
  @$pb.TagNumber(1)
  set key($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearKey() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get label => $_getSZ(1);
  @$pb.TagNumber(2)
  set label($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLabel() => $_has(1);
  @$pb.TagNumber(2)
  void clearLabel() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get href => $_getSZ(2);
  @$pb.TagNumber(3)
  set href($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHref() => $_has(2);
  @$pb.TagNumber(3)
  void clearHref() => $_clearField(3);

  /// 0 with has_points false when the item earns no points.
  @$pb.TagNumber(4)
  $core.double get points => $_getN(3);
  @$pb.TagNumber(4)
  set points($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPoints() => $_has(3);
  @$pb.TagNumber(4)
  void clearPoints() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get hasPoints_5 => $_getBF(4);
  @$pb.TagNumber(5)
  set hasPoints_5($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasHasPoints_5() => $_has(4);
  @$pb.TagNumber(5)
  void clearHasPoints_5() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get note => $_getSZ(5);
  @$pb.TagNumber(6)
  set note($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasNote() => $_has(5);
  @$pb.TagNumber(6)
  void clearNote() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get done => $_getBF(6);
  @$pb.TagNumber(7)
  set done($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasDone() => $_has(6);
  @$pb.TagNumber(7)
  void clearDone() => $_clearField(7);
}

class GettingStartedResponse extends $pb.GeneratedMessage {
  factory GettingStartedResponse({
    $core.Iterable<GettingStartedResponse_Item>? items,
    $core.int? done,
    $core.int? total,
  }) {
    final result = GettingStartedResponse._();
    if (items != null) result.items.addAll(items);
    if (done != null) result.done = done;
    if (total != null) result.total = total;
    return result;
  }

  GettingStartedResponse._();

  factory GettingStartedResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GettingStartedResponse()..mergeFromBuffer(data, registry);
  factory GettingStartedResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GettingStartedResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GettingStartedResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: GettingStartedResponse.$_createMessage)
    ..pPM<GettingStartedResponse_Item>(1, _omitFieldNames ? '' : 'items',
        subBuilder: GettingStartedResponse_Item.$_createMessage)
    ..aI(2, _omitFieldNames ? '' : 'done')
    ..aI(3, _omitFieldNames ? '' : 'total')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GettingStartedResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GettingStartedResponse copyWith(
          void Function(GettingStartedResponse) updates) =>
      super.copyWith((message) => updates(message as GettingStartedResponse))
          as GettingStartedResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GettingStartedResponse() / GettingStartedResponse.new instead')
  static GettingStartedResponse create() => GettingStartedResponse._();
  static $pb.GeneratedMessage $_createMessage() => GettingStartedResponse._();
  @$core.override
  GettingStartedResponse createEmptyInstance() => GettingStartedResponse._();
  @$core.pragma('dart2js:noInline')
  static GettingStartedResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GettingStartedResponse>(
          GettingStartedResponse.$_createMessage);
  static GettingStartedResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<GettingStartedResponse_Item> get items => $_getList(0);

  @$pb.TagNumber(2)
  $core.int get done => $_getIZ(1);
  @$pb.TagNumber(2)
  set done($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDone() => $_has(1);
  @$pb.TagNumber(2)
  void clearDone() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get total => $_getIZ(2);
  @$pb.TagNumber(3)
  set total($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotal() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotal() => $_clearField(3);
}

class LearnStateRequest extends $pb.GeneratedMessage {
  factory LearnStateRequest({
    $core.String? tour,
  }) {
    final result = LearnStateRequest._();
    if (tour != null) result.tour = tour;
    return result;
  }

  LearnStateRequest._();

  factory LearnStateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LearnStateRequest()..mergeFromBuffer(data, registry);
  factory LearnStateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LearnStateRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LearnStateRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: LearnStateRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'tour')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LearnStateRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LearnStateRequest copyWith(void Function(LearnStateRequest) updates) =>
      super.copyWith((message) => updates(message as LearnStateRequest))
          as LearnStateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LearnStateRequest() / LearnStateRequest.new instead')
  static LearnStateRequest create() => LearnStateRequest._();
  static $pb.GeneratedMessage $_createMessage() => LearnStateRequest._();
  @$core.override
  LearnStateRequest createEmptyInstance() => LearnStateRequest._();
  @$core.pragma('dart2js:noInline')
  static LearnStateRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<LearnStateRequest>(
          LearnStateRequest.$_createMessage);
  static LearnStateRequest? _defaultInstance;

  /// student, faculty, recruiter or uni_admin.
  @$pb.TagNumber(1)
  $core.String get tour => $_getSZ(0);
  @$pb.TagNumber(1)
  set tour($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTour() => $_has(0);
  @$pb.TagNumber(1)
  void clearTour() => $_clearField(1);
}

class LearnStateResponse_UiValue extends $pb.GeneratedMessage {
  factory LearnStateResponse_UiValue({
    $core.String? key,
    $core.String? valueJson,
  }) {
    final result = LearnStateResponse_UiValue._();
    if (key != null) result.key = key;
    if (valueJson != null) result.valueJson = valueJson;
    return result;
  }

  LearnStateResponse_UiValue._();

  factory LearnStateResponse_UiValue.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LearnStateResponse_UiValue()..mergeFromBuffer(data, registry);
  factory LearnStateResponse_UiValue.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LearnStateResponse_UiValue()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LearnStateResponse.UiValue',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: LearnStateResponse_UiValue.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'key')
    ..aOS(2, _omitFieldNames ? '' : 'valueJson')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LearnStateResponse_UiValue clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LearnStateResponse_UiValue copyWith(
          void Function(LearnStateResponse_UiValue) updates) =>
      super.copyWith(
              (message) => updates(message as LearnStateResponse_UiValue))
          as LearnStateResponse_UiValue;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LearnStateResponse_UiValue() / LearnStateResponse_UiValue.new instead')
  static LearnStateResponse_UiValue create() => LearnStateResponse_UiValue._();
  static $pb.GeneratedMessage $_createMessage() =>
      LearnStateResponse_UiValue._();
  @$core.override
  LearnStateResponse_UiValue createEmptyInstance() =>
      LearnStateResponse_UiValue._();
  @$core.pragma('dart2js:noInline')
  static LearnStateResponse_UiValue getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LearnStateResponse_UiValue>(
          LearnStateResponse_UiValue.$_createMessage);
  static LearnStateResponse_UiValue? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get key => $_getSZ(0);
  @$pb.TagNumber(1)
  set key($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearKey() => $_clearField(1);

  /// The stored JSON value.
  @$pb.TagNumber(2)
  $core.String get valueJson => $_getSZ(1);
  @$pb.TagNumber(2)
  set valueJson($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasValueJson() => $_has(1);
  @$pb.TagNumber(2)
  void clearValueJson() => $_clearField(2);
}

class LearnStateResponse extends $pb.GeneratedMessage {
  factory LearnStateResponse({
    $core.Iterable<LearnStateResponse_UiValue>? ui,
    $core.Iterable<$core.String>? tipsSeen,
    TourProgress? tour,
  }) {
    final result = LearnStateResponse._();
    if (ui != null) result.ui.addAll(ui);
    if (tipsSeen != null) result.tipsSeen.addAll(tipsSeen);
    if (tour != null) result.tour = tour;
    return result;
  }

  LearnStateResponse._();

  factory LearnStateResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LearnStateResponse()..mergeFromBuffer(data, registry);
  factory LearnStateResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LearnStateResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LearnStateResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: LearnStateResponse.$_createMessage)
    ..pPM<LearnStateResponse_UiValue>(1, _omitFieldNames ? '' : 'ui',
        subBuilder: LearnStateResponse_UiValue.$_createMessage)
    ..pPS(2, _omitFieldNames ? '' : 'tipsSeen')
    ..aOM<TourProgress>(3, _omitFieldNames ? '' : 'tour',
        subBuilder: TourProgress.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LearnStateResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LearnStateResponse copyWith(void Function(LearnStateResponse) updates) =>
      super.copyWith((message) => updates(message as LearnStateResponse))
          as LearnStateResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LearnStateResponse() / LearnStateResponse.new instead')
  static LearnStateResponse create() => LearnStateResponse._();
  static $pb.GeneratedMessage $_createMessage() => LearnStateResponse._();
  @$core.override
  LearnStateResponse createEmptyInstance() => LearnStateResponse._();
  @$core.pragma('dart2js:noInline')
  static LearnStateResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LearnStateResponse>(
          LearnStateResponse.$_createMessage);
  static LearnStateResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<LearnStateResponse_UiValue> get ui => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get tipsSeen => $_getList(1);

  @$pb.TagNumber(3)
  TourProgress get tour => $_getN(2);
  @$pb.TagNumber(3)
  set tour(TourProgress value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasTour() => $_has(2);
  @$pb.TagNumber(3)
  void clearTour() => $_clearField(3);
  @$pb.TagNumber(3)
  TourProgress ensureTour() => $_ensure(2);
}

class GetMyProfileRequest extends $pb.GeneratedMessage {
  factory GetMyProfileRequest() => GetMyProfileRequest._();

  GetMyProfileRequest._();

  factory GetMyProfileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMyProfileRequest()..mergeFromBuffer(data, registry);
  factory GetMyProfileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMyProfileRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMyProfileRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: GetMyProfileRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMyProfileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMyProfileRequest copyWith(void Function(GetMyProfileRequest) updates) =>
      super.copyWith((message) => updates(message as GetMyProfileRequest))
          as GetMyProfileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use GetMyProfileRequest() / GetMyProfileRequest.new instead')
  static GetMyProfileRequest create() => GetMyProfileRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetMyProfileRequest._();
  @$core.override
  GetMyProfileRequest createEmptyInstance() => GetMyProfileRequest._();
  @$core.pragma('dart2js:noInline')
  static GetMyProfileRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMyProfileRequest>(
          GetMyProfileRequest.$_createMessage);
  static GetMyProfileRequest? _defaultInstance;
}

class GetMyProfileResponse extends $pb.GeneratedMessage {
  factory GetMyProfileResponse({
    $core.String? userId,
    $core.String? role,
    $core.String? universityId,
    $core.String? universityName,
    $core.String? fullName,
    $core.String? username,
    $core.String? department,
    $core.String? departmentId,
    $core.String? programme,
    $core.int? graduationYear,
    $core.String? campus,
    $core.String? bio,
    $core.String? avatarPath,
    $core.String? coverPath,
    $core.String? visibility,
    $core.bool? recruiterVisible,
    $core.Iterable<$core.String>? lookingFor,
    $core.bool? onboardingComplete,
    $core.bool? readReceipts,
    $core.bool? leaderboardOptOut,
    $core.String? status,
    $core.String? deleteAfter,
    $core.String? dmPolicy,
    $core.bool? showActive,
  }) {
    final result = GetMyProfileResponse._();
    if (userId != null) result.userId = userId;
    if (role != null) result.role = role;
    if (universityId != null) result.universityId = universityId;
    if (universityName != null) result.universityName = universityName;
    if (fullName != null) result.fullName = fullName;
    if (username != null) result.username = username;
    if (department != null) result.department = department;
    if (departmentId != null) result.departmentId = departmentId;
    if (programme != null) result.programme = programme;
    if (graduationYear != null) result.graduationYear = graduationYear;
    if (campus != null) result.campus = campus;
    if (bio != null) result.bio = bio;
    if (avatarPath != null) result.avatarPath = avatarPath;
    if (coverPath != null) result.coverPath = coverPath;
    if (visibility != null) result.visibility = visibility;
    if (recruiterVisible != null) result.recruiterVisible = recruiterVisible;
    if (lookingFor != null) result.lookingFor.addAll(lookingFor);
    if (onboardingComplete != null)
      result.onboardingComplete = onboardingComplete;
    if (readReceipts != null) result.readReceipts = readReceipts;
    if (leaderboardOptOut != null) result.leaderboardOptOut = leaderboardOptOut;
    if (status != null) result.status = status;
    if (deleteAfter != null) result.deleteAfter = deleteAfter;
    if (dmPolicy != null) result.dmPolicy = dmPolicy;
    if (showActive != null) result.showActive = showActive;
    return result;
  }

  GetMyProfileResponse._();

  factory GetMyProfileResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMyProfileResponse()..mergeFromBuffer(data, registry);
  factory GetMyProfileResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetMyProfileResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMyProfileResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: GetMyProfileResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'role')
    ..aOS(3, _omitFieldNames ? '' : 'universityId')
    ..aOS(4, _omitFieldNames ? '' : 'universityName')
    ..aOS(5, _omitFieldNames ? '' : 'fullName')
    ..aOS(6, _omitFieldNames ? '' : 'username')
    ..aOS(7, _omitFieldNames ? '' : 'department')
    ..aOS(8, _omitFieldNames ? '' : 'departmentId')
    ..aOS(9, _omitFieldNames ? '' : 'programme')
    ..aI(10, _omitFieldNames ? '' : 'graduationYear')
    ..aOS(11, _omitFieldNames ? '' : 'campus')
    ..aOS(12, _omitFieldNames ? '' : 'bio')
    ..aOS(13, _omitFieldNames ? '' : 'avatarPath')
    ..aOS(14, _omitFieldNames ? '' : 'coverPath')
    ..aOS(15, _omitFieldNames ? '' : 'visibility')
    ..aOB(16, _omitFieldNames ? '' : 'recruiterVisible')
    ..pPS(17, _omitFieldNames ? '' : 'lookingFor')
    ..aOB(18, _omitFieldNames ? '' : 'onboardingComplete')
    ..aOB(19, _omitFieldNames ? '' : 'readReceipts')
    ..aOB(20, _omitFieldNames ? '' : 'leaderboardOptOut')
    ..aOS(21, _omitFieldNames ? '' : 'status')
    ..aOS(22, _omitFieldNames ? '' : 'deleteAfter')
    ..aOS(23, _omitFieldNames ? '' : 'dmPolicy')
    ..aOB(24, _omitFieldNames ? '' : 'showActive')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMyProfileResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMyProfileResponse copyWith(void Function(GetMyProfileResponse) updates) =>
      super.copyWith((message) => updates(message as GetMyProfileResponse))
          as GetMyProfileResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetMyProfileResponse() / GetMyProfileResponse.new instead')
  static GetMyProfileResponse create() => GetMyProfileResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetMyProfileResponse._();
  @$core.override
  GetMyProfileResponse createEmptyInstance() => GetMyProfileResponse._();
  @$core.pragma('dart2js:noInline')
  static GetMyProfileResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMyProfileResponse>(
          GetMyProfileResponse.$_createMessage);
  static GetMyProfileResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get role => $_getSZ(1);
  @$pb.TagNumber(2)
  set role($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRole() => $_has(1);
  @$pb.TagNumber(2)
  void clearRole() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get universityId => $_getSZ(2);
  @$pb.TagNumber(3)
  set universityId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUniversityId() => $_has(2);
  @$pb.TagNumber(3)
  void clearUniversityId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get universityName => $_getSZ(3);
  @$pb.TagNumber(4)
  set universityName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUniversityName() => $_has(3);
  @$pb.TagNumber(4)
  void clearUniversityName() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get fullName => $_getSZ(4);
  @$pb.TagNumber(5)
  set fullName($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasFullName() => $_has(4);
  @$pb.TagNumber(5)
  void clearFullName() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get username => $_getSZ(5);
  @$pb.TagNumber(6)
  set username($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasUsername() => $_has(5);
  @$pb.TagNumber(6)
  void clearUsername() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get department => $_getSZ(6);
  @$pb.TagNumber(7)
  set department($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasDepartment() => $_has(6);
  @$pb.TagNumber(7)
  void clearDepartment() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get departmentId => $_getSZ(7);
  @$pb.TagNumber(8)
  set departmentId($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDepartmentId() => $_has(7);
  @$pb.TagNumber(8)
  void clearDepartmentId() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get programme => $_getSZ(8);
  @$pb.TagNumber(9)
  set programme($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasProgramme() => $_has(8);
  @$pb.TagNumber(9)
  void clearProgramme() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get graduationYear => $_getIZ(9);
  @$pb.TagNumber(10)
  set graduationYear($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasGraduationYear() => $_has(9);
  @$pb.TagNumber(10)
  void clearGraduationYear() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get campus => $_getSZ(10);
  @$pb.TagNumber(11)
  set campus($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasCampus() => $_has(10);
  @$pb.TagNumber(11)
  void clearCampus() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get bio => $_getSZ(11);
  @$pb.TagNumber(12)
  set bio($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasBio() => $_has(11);
  @$pb.TagNumber(12)
  void clearBio() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get avatarPath => $_getSZ(12);
  @$pb.TagNumber(13)
  set avatarPath($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasAvatarPath() => $_has(12);
  @$pb.TagNumber(13)
  void clearAvatarPath() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get coverPath => $_getSZ(13);
  @$pb.TagNumber(14)
  set coverPath($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasCoverPath() => $_has(13);
  @$pb.TagNumber(14)
  void clearCoverPath() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get visibility => $_getSZ(14);
  @$pb.TagNumber(15)
  set visibility($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasVisibility() => $_has(14);
  @$pb.TagNumber(15)
  void clearVisibility() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.bool get recruiterVisible => $_getBF(15);
  @$pb.TagNumber(16)
  set recruiterVisible($core.bool value) => $_setBool(15, value);
  @$pb.TagNumber(16)
  $core.bool hasRecruiterVisible() => $_has(15);
  @$pb.TagNumber(16)
  void clearRecruiterVisible() => $_clearField(16);

  @$pb.TagNumber(17)
  $pb.PbList<$core.String> get lookingFor => $_getList(16);

  @$pb.TagNumber(18)
  $core.bool get onboardingComplete => $_getBF(17);
  @$pb.TagNumber(18)
  set onboardingComplete($core.bool value) => $_setBool(17, value);
  @$pb.TagNumber(18)
  $core.bool hasOnboardingComplete() => $_has(17);
  @$pb.TagNumber(18)
  void clearOnboardingComplete() => $_clearField(18);

  @$pb.TagNumber(19)
  $core.bool get readReceipts => $_getBF(18);
  @$pb.TagNumber(19)
  set readReceipts($core.bool value) => $_setBool(18, value);
  @$pb.TagNumber(19)
  $core.bool hasReadReceipts() => $_has(18);
  @$pb.TagNumber(19)
  void clearReadReceipts() => $_clearField(19);

  @$pb.TagNumber(20)
  $core.bool get leaderboardOptOut => $_getBF(19);
  @$pb.TagNumber(20)
  set leaderboardOptOut($core.bool value) => $_setBool(19, value);
  @$pb.TagNumber(20)
  $core.bool hasLeaderboardOptOut() => $_has(19);
  @$pb.TagNumber(20)
  void clearLeaderboardOptOut() => $_clearField(20);

  @$pb.TagNumber(21)
  $core.String get status => $_getSZ(20);
  @$pb.TagNumber(21)
  set status($core.String value) => $_setString(20, value);
  @$pb.TagNumber(21)
  $core.bool hasStatus() => $_has(20);
  @$pb.TagNumber(21)
  void clearStatus() => $_clearField(21);

  @$pb.TagNumber(22)
  $core.String get deleteAfter => $_getSZ(21);
  @$pb.TagNumber(22)
  set deleteAfter($core.String value) => $_setString(21, value);
  @$pb.TagNumber(22)
  $core.bool hasDeleteAfter() => $_has(21);
  @$pb.TagNumber(22)
  void clearDeleteAfter() => $_clearField(22);

  /// Who may send a DM request: everyone | university | friends (default university; part 5, Ahmed Q33).
  @$pb.TagNumber(23)
  $core.String get dmPolicy => $_getSZ(22);
  @$pb.TagNumber(23)
  set dmPolicy($core.String value) => $_setString(22, value);
  @$pb.TagNumber(23)
  $core.bool hasDmPolicy() => $_has(22);
  @$pb.TagNumber(23)
  void clearDmPolicy() => $_clearField(23);

  /// Whether to show online / "active N min ago" presence (default true; part 5).
  @$pb.TagNumber(24)
  $core.bool get showActive => $_getBF(23);
  @$pb.TagNumber(24)
  set showActive($core.bool value) => $_setBool(23, value);
  @$pb.TagNumber(24)
  $core.bool hasShowActive() => $_has(23);
  @$pb.TagNumber(24)
  void clearShowActive() => $_clearField(24);
}

class GetProfileRequest extends $pb.GeneratedMessage {
  factory GetProfileRequest({
    $core.String? username,
  }) {
    final result = GetProfileRequest._();
    if (username != null) result.username = username;
    return result;
  }

  GetProfileRequest._();

  factory GetProfileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetProfileRequest()..mergeFromBuffer(data, registry);
  factory GetProfileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetProfileRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetProfileRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: GetProfileRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetProfileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetProfileRequest copyWith(void Function(GetProfileRequest) updates) =>
      super.copyWith((message) => updates(message as GetProfileRequest))
          as GetProfileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetProfileRequest() / GetProfileRequest.new instead')
  static GetProfileRequest create() => GetProfileRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetProfileRequest._();
  @$core.override
  GetProfileRequest createEmptyInstance() => GetProfileRequest._();
  @$core.pragma('dart2js:noInline')
  static GetProfileRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetProfileRequest>(
          GetProfileRequest.$_createMessage);
  static GetProfileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);
}

class GetProfileResponse_Full extends $pb.GeneratedMessage {
  factory GetProfileResponse_Full({
    $core.String? userId,
    $core.String? username,
    $core.String? fullName,
    $core.String? universityName,
    $core.String? department,
    $core.String? programme,
    $core.int? graduationYear,
    $core.String? campus,
    $core.String? bio,
    $core.String? avatarPath,
    $core.String? coverPath,
    $core.String? visibility,
    $core.Iterable<$core.String>? lookingFor,
    $core.bool? isOwner,
  }) {
    final result = GetProfileResponse_Full._();
    if (userId != null) result.userId = userId;
    if (username != null) result.username = username;
    if (fullName != null) result.fullName = fullName;
    if (universityName != null) result.universityName = universityName;
    if (department != null) result.department = department;
    if (programme != null) result.programme = programme;
    if (graduationYear != null) result.graduationYear = graduationYear;
    if (campus != null) result.campus = campus;
    if (bio != null) result.bio = bio;
    if (avatarPath != null) result.avatarPath = avatarPath;
    if (coverPath != null) result.coverPath = coverPath;
    if (visibility != null) result.visibility = visibility;
    if (lookingFor != null) result.lookingFor.addAll(lookingFor);
    if (isOwner != null) result.isOwner = isOwner;
    return result;
  }

  GetProfileResponse_Full._();

  factory GetProfileResponse_Full.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetProfileResponse_Full()..mergeFromBuffer(data, registry);
  factory GetProfileResponse_Full.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetProfileResponse_Full()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetProfileResponse.Full',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: GetProfileResponse_Full.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'username')
    ..aOS(3, _omitFieldNames ? '' : 'fullName')
    ..aOS(4, _omitFieldNames ? '' : 'universityName')
    ..aOS(5, _omitFieldNames ? '' : 'department')
    ..aOS(6, _omitFieldNames ? '' : 'programme')
    ..aI(7, _omitFieldNames ? '' : 'graduationYear')
    ..aOS(8, _omitFieldNames ? '' : 'campus')
    ..aOS(9, _omitFieldNames ? '' : 'bio')
    ..aOS(10, _omitFieldNames ? '' : 'avatarPath')
    ..aOS(11, _omitFieldNames ? '' : 'coverPath')
    ..aOS(12, _omitFieldNames ? '' : 'visibility')
    ..pPS(13, _omitFieldNames ? '' : 'lookingFor')
    ..aOB(14, _omitFieldNames ? '' : 'isOwner')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetProfileResponse_Full clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetProfileResponse_Full copyWith(
          void Function(GetProfileResponse_Full) updates) =>
      super.copyWith((message) => updates(message as GetProfileResponse_Full))
          as GetProfileResponse_Full;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetProfileResponse_Full() / GetProfileResponse_Full.new instead')
  static GetProfileResponse_Full create() => GetProfileResponse_Full._();
  static $pb.GeneratedMessage $_createMessage() => GetProfileResponse_Full._();
  @$core.override
  GetProfileResponse_Full createEmptyInstance() => GetProfileResponse_Full._();
  @$core.pragma('dart2js:noInline')
  static GetProfileResponse_Full getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetProfileResponse_Full>(
          GetProfileResponse_Full.$_createMessage);
  static GetProfileResponse_Full? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get username => $_getSZ(1);
  @$pb.TagNumber(2)
  set username($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUsername() => $_has(1);
  @$pb.TagNumber(2)
  void clearUsername() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get fullName => $_getSZ(2);
  @$pb.TagNumber(3)
  set fullName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFullName() => $_has(2);
  @$pb.TagNumber(3)
  void clearFullName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get universityName => $_getSZ(3);
  @$pb.TagNumber(4)
  set universityName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUniversityName() => $_has(3);
  @$pb.TagNumber(4)
  void clearUniversityName() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get department => $_getSZ(4);
  @$pb.TagNumber(5)
  set department($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDepartment() => $_has(4);
  @$pb.TagNumber(5)
  void clearDepartment() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get programme => $_getSZ(5);
  @$pb.TagNumber(6)
  set programme($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasProgramme() => $_has(5);
  @$pb.TagNumber(6)
  void clearProgramme() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get graduationYear => $_getIZ(6);
  @$pb.TagNumber(7)
  set graduationYear($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasGraduationYear() => $_has(6);
  @$pb.TagNumber(7)
  void clearGraduationYear() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get campus => $_getSZ(7);
  @$pb.TagNumber(8)
  set campus($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCampus() => $_has(7);
  @$pb.TagNumber(8)
  void clearCampus() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get bio => $_getSZ(8);
  @$pb.TagNumber(9)
  set bio($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasBio() => $_has(8);
  @$pb.TagNumber(9)
  void clearBio() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get avatarPath => $_getSZ(9);
  @$pb.TagNumber(10)
  set avatarPath($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasAvatarPath() => $_has(9);
  @$pb.TagNumber(10)
  void clearAvatarPath() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get coverPath => $_getSZ(10);
  @$pb.TagNumber(11)
  set coverPath($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasCoverPath() => $_has(10);
  @$pb.TagNumber(11)
  void clearCoverPath() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get visibility => $_getSZ(11);
  @$pb.TagNumber(12)
  set visibility($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasVisibility() => $_has(11);
  @$pb.TagNumber(12)
  void clearVisibility() => $_clearField(12);

  @$pb.TagNumber(13)
  $pb.PbList<$core.String> get lookingFor => $_getList(12);

  @$pb.TagNumber(14)
  $core.bool get isOwner => $_getBF(13);
  @$pb.TagNumber(14)
  set isOwner($core.bool value) => $_setBool(13, value);
  @$pb.TagNumber(14)
  $core.bool hasIsOwner() => $_has(13);
  @$pb.TagNumber(14)
  void clearIsOwner() => $_clearField(14);
}

class GetProfileResponse_Card extends $pb.GeneratedMessage {
  factory GetProfileResponse_Card({
    $core.String? userId,
    $core.String? username,
    $core.String? fullName,
    $core.String? department,
    $core.int? graduationYear,
    $core.String? visibility,
  }) {
    final result = GetProfileResponse_Card._();
    if (userId != null) result.userId = userId;
    if (username != null) result.username = username;
    if (fullName != null) result.fullName = fullName;
    if (department != null) result.department = department;
    if (graduationYear != null) result.graduationYear = graduationYear;
    if (visibility != null) result.visibility = visibility;
    return result;
  }

  GetProfileResponse_Card._();

  factory GetProfileResponse_Card.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetProfileResponse_Card()..mergeFromBuffer(data, registry);
  factory GetProfileResponse_Card.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetProfileResponse_Card()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetProfileResponse.Card',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: GetProfileResponse_Card.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'username')
    ..aOS(3, _omitFieldNames ? '' : 'fullName')
    ..aOS(4, _omitFieldNames ? '' : 'department')
    ..aI(5, _omitFieldNames ? '' : 'graduationYear')
    ..aOS(6, _omitFieldNames ? '' : 'visibility')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetProfileResponse_Card clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetProfileResponse_Card copyWith(
          void Function(GetProfileResponse_Card) updates) =>
      super.copyWith((message) => updates(message as GetProfileResponse_Card))
          as GetProfileResponse_Card;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetProfileResponse_Card() / GetProfileResponse_Card.new instead')
  static GetProfileResponse_Card create() => GetProfileResponse_Card._();
  static $pb.GeneratedMessage $_createMessage() => GetProfileResponse_Card._();
  @$core.override
  GetProfileResponse_Card createEmptyInstance() => GetProfileResponse_Card._();
  @$core.pragma('dart2js:noInline')
  static GetProfileResponse_Card getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetProfileResponse_Card>(
          GetProfileResponse_Card.$_createMessage);
  static GetProfileResponse_Card? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get username => $_getSZ(1);
  @$pb.TagNumber(2)
  set username($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUsername() => $_has(1);
  @$pb.TagNumber(2)
  void clearUsername() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get fullName => $_getSZ(2);
  @$pb.TagNumber(3)
  set fullName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFullName() => $_has(2);
  @$pb.TagNumber(3)
  void clearFullName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get department => $_getSZ(3);
  @$pb.TagNumber(4)
  set department($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDepartment() => $_has(3);
  @$pb.TagNumber(4)
  void clearDepartment() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get graduationYear => $_getIZ(4);
  @$pb.TagNumber(5)
  set graduationYear($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasGraduationYear() => $_has(4);
  @$pb.TagNumber(5)
  void clearGraduationYear() => $_clearField(5);

  /// The profile's visibility setting ("friends" or "university") so the restricted card explains why it is hidden (UX-052).
  @$pb.TagNumber(6)
  $core.String get visibility => $_getSZ(5);
  @$pb.TagNumber(6)
  set visibility($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasVisibility() => $_has(5);
  @$pb.TagNumber(6)
  void clearVisibility() => $_clearField(6);
}

enum GetProfileResponse_Result { full, card, notFound, notSet }

class GetProfileResponse extends $pb.GeneratedMessage {
  factory GetProfileResponse({
    GetProfileResponse_Full? full,
    GetProfileResponse_Card? card,
    $core.bool? notFound,
  }) {
    final result = GetProfileResponse._();
    if (full != null) result.full = full;
    if (card != null) result.card = card;
    if (notFound != null) result.notFound = notFound;
    return result;
  }

  GetProfileResponse._();

  factory GetProfileResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetProfileResponse()..mergeFromBuffer(data, registry);
  factory GetProfileResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetProfileResponse()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, GetProfileResponse_Result>
      _GetProfileResponse_ResultByTag = {
    1: GetProfileResponse_Result.full,
    2: GetProfileResponse_Result.card,
    3: GetProfileResponse_Result.notFound,
    0: GetProfileResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetProfileResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: GetProfileResponse.$_createMessage)
    ..oo(0, [1, 2, 3])
    ..aOM<GetProfileResponse_Full>(1, _omitFieldNames ? '' : 'full',
        subBuilder: GetProfileResponse_Full.$_createMessage)
    ..aOM<GetProfileResponse_Card>(2, _omitFieldNames ? '' : 'card',
        subBuilder: GetProfileResponse_Card.$_createMessage)
    ..aOB(3, _omitFieldNames ? '' : 'notFound')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetProfileResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetProfileResponse copyWith(void Function(GetProfileResponse) updates) =>
      super.copyWith((message) => updates(message as GetProfileResponse))
          as GetProfileResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetProfileResponse() / GetProfileResponse.new instead')
  static GetProfileResponse create() => GetProfileResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetProfileResponse._();
  @$core.override
  GetProfileResponse createEmptyInstance() => GetProfileResponse._();
  @$core.pragma('dart2js:noInline')
  static GetProfileResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetProfileResponse>(
          GetProfileResponse.$_createMessage);
  static GetProfileResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  GetProfileResponse_Result whichResult() =>
      _GetProfileResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  GetProfileResponse_Full get full => $_getN(0);
  @$pb.TagNumber(1)
  set full(GetProfileResponse_Full value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasFull() => $_has(0);
  @$pb.TagNumber(1)
  void clearFull() => $_clearField(1);
  @$pb.TagNumber(1)
  GetProfileResponse_Full ensureFull() => $_ensure(0);

  @$pb.TagNumber(2)
  GetProfileResponse_Card get card => $_getN(1);
  @$pb.TagNumber(2)
  set card(GetProfileResponse_Card value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasCard() => $_has(1);
  @$pb.TagNumber(2)
  void clearCard() => $_clearField(2);
  @$pb.TagNumber(2)
  GetProfileResponse_Card ensureCard() => $_ensure(1);

  /// No such person, or a block either way.
  @$pb.TagNumber(3)
  $core.bool get notFound => $_getBF(2);
  @$pb.TagNumber(3)
  set notFound($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNotFound() => $_has(2);
  @$pb.TagNumber(3)
  void clearNotFound() => $_clearField(3);
}

class ProfileCardsRequest extends $pb.GeneratedMessage {
  factory ProfileCardsRequest({
    $core.Iterable<$core.String>? userIds,
  }) {
    final result = ProfileCardsRequest._();
    if (userIds != null) result.userIds.addAll(userIds);
    return result;
  }

  ProfileCardsRequest._();

  factory ProfileCardsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileCardsRequest()..mergeFromBuffer(data, registry);
  factory ProfileCardsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileCardsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProfileCardsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ProfileCardsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'userIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileCardsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileCardsRequest copyWith(void Function(ProfileCardsRequest) updates) =>
      super.copyWith((message) => updates(message as ProfileCardsRequest))
          as ProfileCardsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ProfileCardsRequest() / ProfileCardsRequest.new instead')
  static ProfileCardsRequest create() => ProfileCardsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ProfileCardsRequest._();
  @$core.override
  ProfileCardsRequest createEmptyInstance() => ProfileCardsRequest._();
  @$core.pragma('dart2js:noInline')
  static ProfileCardsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProfileCardsRequest>(
          ProfileCardsRequest.$_createMessage);
  static ProfileCardsRequest? _defaultInstance;

  /// At most 500.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get userIds => $_getList(0);
}

class ProfileCardsResponse_Entry extends $pb.GeneratedMessage {
  factory ProfileCardsResponse_Entry({
    $core.String? userId,
    $core.String? username,
    $core.String? fullName,
    $core.String? avatarPath,
    $core.String? department,
    $core.int? graduationYear,
    $core.String? universityId,
    $core.String? universityName,
    $core.String? role,
    $core.String? status,
    $core.String? visibility,
    $core.bool? onboardingComplete,
    $core.bool? leaderboardOptOut,
  }) {
    final result = ProfileCardsResponse_Entry._();
    if (userId != null) result.userId = userId;
    if (username != null) result.username = username;
    if (fullName != null) result.fullName = fullName;
    if (avatarPath != null) result.avatarPath = avatarPath;
    if (department != null) result.department = department;
    if (graduationYear != null) result.graduationYear = graduationYear;
    if (universityId != null) result.universityId = universityId;
    if (universityName != null) result.universityName = universityName;
    if (role != null) result.role = role;
    if (status != null) result.status = status;
    if (visibility != null) result.visibility = visibility;
    if (onboardingComplete != null)
      result.onboardingComplete = onboardingComplete;
    if (leaderboardOptOut != null) result.leaderboardOptOut = leaderboardOptOut;
    return result;
  }

  ProfileCardsResponse_Entry._();

  factory ProfileCardsResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileCardsResponse_Entry()..mergeFromBuffer(data, registry);
  factory ProfileCardsResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileCardsResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProfileCardsResponse.Entry',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ProfileCardsResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'username')
    ..aOS(3, _omitFieldNames ? '' : 'fullName')
    ..aOS(4, _omitFieldNames ? '' : 'avatarPath')
    ..aOS(5, _omitFieldNames ? '' : 'department')
    ..aI(6, _omitFieldNames ? '' : 'graduationYear')
    ..aOS(7, _omitFieldNames ? '' : 'universityId')
    ..aOS(8, _omitFieldNames ? '' : 'universityName')
    ..aOS(9, _omitFieldNames ? '' : 'role')
    ..aOS(10, _omitFieldNames ? '' : 'status')
    ..aOS(11, _omitFieldNames ? '' : 'visibility')
    ..aOB(12, _omitFieldNames ? '' : 'onboardingComplete')
    ..aOB(13, _omitFieldNames ? '' : 'leaderboardOptOut')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileCardsResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileCardsResponse_Entry copyWith(
          void Function(ProfileCardsResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as ProfileCardsResponse_Entry))
          as ProfileCardsResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ProfileCardsResponse_Entry() / ProfileCardsResponse_Entry.new instead')
  static ProfileCardsResponse_Entry create() => ProfileCardsResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      ProfileCardsResponse_Entry._();
  @$core.override
  ProfileCardsResponse_Entry createEmptyInstance() =>
      ProfileCardsResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static ProfileCardsResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProfileCardsResponse_Entry>(
          ProfileCardsResponse_Entry.$_createMessage);
  static ProfileCardsResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get username => $_getSZ(1);
  @$pb.TagNumber(2)
  set username($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUsername() => $_has(1);
  @$pb.TagNumber(2)
  void clearUsername() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get fullName => $_getSZ(2);
  @$pb.TagNumber(3)
  set fullName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFullName() => $_has(2);
  @$pb.TagNumber(3)
  void clearFullName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get avatarPath => $_getSZ(3);
  @$pb.TagNumber(4)
  set avatarPath($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAvatarPath() => $_has(3);
  @$pb.TagNumber(4)
  void clearAvatarPath() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get department => $_getSZ(4);
  @$pb.TagNumber(5)
  set department($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDepartment() => $_has(4);
  @$pb.TagNumber(5)
  void clearDepartment() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get graduationYear => $_getIZ(5);
  @$pb.TagNumber(6)
  set graduationYear($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasGraduationYear() => $_has(5);
  @$pb.TagNumber(6)
  void clearGraduationYear() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get universityId => $_getSZ(6);
  @$pb.TagNumber(7)
  set universityId($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasUniversityId() => $_has(6);
  @$pb.TagNumber(7)
  void clearUniversityId() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get universityName => $_getSZ(7);
  @$pb.TagNumber(8)
  set universityName($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasUniversityName() => $_has(7);
  @$pb.TagNumber(8)
  void clearUniversityName() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get role => $_getSZ(8);
  @$pb.TagNumber(9)
  set role($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasRole() => $_has(8);
  @$pb.TagNumber(9)
  void clearRole() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get status => $_getSZ(9);
  @$pb.TagNumber(10)
  set status($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasStatus() => $_has(9);
  @$pb.TagNumber(10)
  void clearStatus() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get visibility => $_getSZ(10);
  @$pb.TagNumber(11)
  set visibility($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasVisibility() => $_has(10);
  @$pb.TagNumber(11)
  void clearVisibility() => $_clearField(11);

  /// Whether onboarding is complete, and the leaderboard choice (the CV's eligibility and percentile, credentials).
  @$pb.TagNumber(12)
  $core.bool get onboardingComplete => $_getBF(11);
  @$pb.TagNumber(12)
  set onboardingComplete($core.bool value) => $_setBool(11, value);
  @$pb.TagNumber(12)
  $core.bool hasOnboardingComplete() => $_has(11);
  @$pb.TagNumber(12)
  void clearOnboardingComplete() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.bool get leaderboardOptOut => $_getBF(12);
  @$pb.TagNumber(13)
  set leaderboardOptOut($core.bool value) => $_setBool(12, value);
  @$pb.TagNumber(13)
  $core.bool hasLeaderboardOptOut() => $_has(12);
  @$pb.TagNumber(13)
  void clearLeaderboardOptOut() => $_clearField(13);
}

class ProfileCardsResponse extends $pb.GeneratedMessage {
  factory ProfileCardsResponse({
    $core.Iterable<ProfileCardsResponse_Entry>? users,
  }) {
    final result = ProfileCardsResponse._();
    if (users != null) result.users.addAll(users);
    return result;
  }

  ProfileCardsResponse._();

  factory ProfileCardsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileCardsResponse()..mergeFromBuffer(data, registry);
  factory ProfileCardsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileCardsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProfileCardsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ProfileCardsResponse.$_createMessage)
    ..pPM<ProfileCardsResponse_Entry>(1, _omitFieldNames ? '' : 'users',
        subBuilder: ProfileCardsResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileCardsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileCardsResponse copyWith(void Function(ProfileCardsResponse) updates) =>
      super.copyWith((message) => updates(message as ProfileCardsResponse))
          as ProfileCardsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ProfileCardsResponse() / ProfileCardsResponse.new instead')
  static ProfileCardsResponse create() => ProfileCardsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ProfileCardsResponse._();
  @$core.override
  ProfileCardsResponse createEmptyInstance() => ProfileCardsResponse._();
  @$core.pragma('dart2js:noInline')
  static ProfileCardsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProfileCardsResponse>(
          ProfileCardsResponse.$_createMessage);
  static ProfileCardsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ProfileCardsResponse_Entry> get users => $_getList(0);
}

class FilterByNameRequest extends $pb.GeneratedMessage {
  factory FilterByNameRequest({
    $core.Iterable<$core.String>? userIds,
    $core.String? query,
    $core.int? limit,
  }) {
    final result = FilterByNameRequest._();
    if (userIds != null) result.userIds.addAll(userIds);
    if (query != null) result.query = query;
    if (limit != null) result.limit = limit;
    return result;
  }

  FilterByNameRequest._();

  factory FilterByNameRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FilterByNameRequest()..mergeFromBuffer(data, registry);
  factory FilterByNameRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FilterByNameRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FilterByNameRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: FilterByNameRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'userIds')
    ..aOS(2, _omitFieldNames ? '' : 'query')
    ..aI(3, _omitFieldNames ? '' : 'limit')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FilterByNameRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FilterByNameRequest copyWith(void Function(FilterByNameRequest) updates) =>
      super.copyWith((message) => updates(message as FilterByNameRequest))
          as FilterByNameRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use FilterByNameRequest() / FilterByNameRequest.new instead')
  static FilterByNameRequest create() => FilterByNameRequest._();
  static $pb.GeneratedMessage $_createMessage() => FilterByNameRequest._();
  @$core.override
  FilterByNameRequest createEmptyInstance() => FilterByNameRequest._();
  @$core.pragma('dart2js:noInline')
  static FilterByNameRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FilterByNameRequest>(
          FilterByNameRequest.$_createMessage);
  static FilterByNameRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get userIds => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get query => $_getSZ(1);
  @$pb.TagNumber(2)
  set query($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQuery() => $_has(1);
  @$pb.TagNumber(2)
  void clearQuery() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get limit => $_getIZ(2);
  @$pb.TagNumber(3)
  set limit($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLimit() => $_has(2);
  @$pb.TagNumber(3)
  void clearLimit() => $_clearField(3);
}

class FilterByNameResponse extends $pb.GeneratedMessage {
  factory FilterByNameResponse({
    $core.Iterable<$core.String>? userIds,
  }) {
    final result = FilterByNameResponse._();
    if (userIds != null) result.userIds.addAll(userIds);
    return result;
  }

  FilterByNameResponse._();

  factory FilterByNameResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FilterByNameResponse()..mergeFromBuffer(data, registry);
  factory FilterByNameResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FilterByNameResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FilterByNameResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: FilterByNameResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'userIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FilterByNameResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FilterByNameResponse copyWith(void Function(FilterByNameResponse) updates) =>
      super.copyWith((message) => updates(message as FilterByNameResponse))
          as FilterByNameResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FilterByNameResponse() / FilterByNameResponse.new instead')
  static FilterByNameResponse create() => FilterByNameResponse._();
  static $pb.GeneratedMessage $_createMessage() => FilterByNameResponse._();
  @$core.override
  FilterByNameResponse createEmptyInstance() => FilterByNameResponse._();
  @$core.pragma('dart2js:noInline')
  static FilterByNameResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FilterByNameResponse>(
          FilterByNameResponse.$_createMessage);
  static FilterByNameResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get userIds => $_getList(0);
}

class ResolveUsernamesRequest extends $pb.GeneratedMessage {
  factory ResolveUsernamesRequest({
    $core.Iterable<$core.String>? usernames,
  }) {
    final result = ResolveUsernamesRequest._();
    if (usernames != null) result.usernames.addAll(usernames);
    return result;
  }

  ResolveUsernamesRequest._();

  factory ResolveUsernamesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveUsernamesRequest()..mergeFromBuffer(data, registry);
  factory ResolveUsernamesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveUsernamesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResolveUsernamesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ResolveUsernamesRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'usernames')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveUsernamesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveUsernamesRequest copyWith(
          void Function(ResolveUsernamesRequest) updates) =>
      super.copyWith((message) => updates(message as ResolveUsernamesRequest))
          as ResolveUsernamesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResolveUsernamesRequest() / ResolveUsernamesRequest.new instead')
  static ResolveUsernamesRequest create() => ResolveUsernamesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ResolveUsernamesRequest._();
  @$core.override
  ResolveUsernamesRequest createEmptyInstance() => ResolveUsernamesRequest._();
  @$core.pragma('dart2js:noInline')
  static ResolveUsernamesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResolveUsernamesRequest>(
          ResolveUsernamesRequest.$_createMessage);
  static ResolveUsernamesRequest? _defaultInstance;

  /// At most 500.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get usernames => $_getList(0);
}

class ResolveUsernamesResponse_Entry extends $pb.GeneratedMessage {
  factory ResolveUsernamesResponse_Entry({
    $core.String? username,
    $core.String? userId,
  }) {
    final result = ResolveUsernamesResponse_Entry._();
    if (username != null) result.username = username;
    if (userId != null) result.userId = userId;
    return result;
  }

  ResolveUsernamesResponse_Entry._();

  factory ResolveUsernamesResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveUsernamesResponse_Entry()..mergeFromBuffer(data, registry);
  factory ResolveUsernamesResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveUsernamesResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResolveUsernamesResponse.Entry',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ResolveUsernamesResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..aOS(2, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveUsernamesResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveUsernamesResponse_Entry copyWith(
          void Function(ResolveUsernamesResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as ResolveUsernamesResponse_Entry))
          as ResolveUsernamesResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResolveUsernamesResponse_Entry() / ResolveUsernamesResponse_Entry.new instead')
  static ResolveUsernamesResponse_Entry create() =>
      ResolveUsernamesResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      ResolveUsernamesResponse_Entry._();
  @$core.override
  ResolveUsernamesResponse_Entry createEmptyInstance() =>
      ResolveUsernamesResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static ResolveUsernamesResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResolveUsernamesResponse_Entry>(
          ResolveUsernamesResponse_Entry.$_createMessage);
  static ResolveUsernamesResponse_Entry? _defaultInstance;

  /// As asked.
  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get userId => $_getSZ(1);
  @$pb.TagNumber(2)
  set userId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUserId() => $_has(1);
  @$pb.TagNumber(2)
  void clearUserId() => $_clearField(2);
}

class ResolveUsernamesResponse extends $pb.GeneratedMessage {
  factory ResolveUsernamesResponse({
    $core.Iterable<ResolveUsernamesResponse_Entry>? users,
  }) {
    final result = ResolveUsernamesResponse._();
    if (users != null) result.users.addAll(users);
    return result;
  }

  ResolveUsernamesResponse._();

  factory ResolveUsernamesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveUsernamesResponse()..mergeFromBuffer(data, registry);
  factory ResolveUsernamesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveUsernamesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResolveUsernamesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ResolveUsernamesResponse.$_createMessage)
    ..pPM<ResolveUsernamesResponse_Entry>(1, _omitFieldNames ? '' : 'users',
        subBuilder: ResolveUsernamesResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveUsernamesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveUsernamesResponse copyWith(
          void Function(ResolveUsernamesResponse) updates) =>
      super.copyWith((message) => updates(message as ResolveUsernamesResponse))
          as ResolveUsernamesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResolveUsernamesResponse() / ResolveUsernamesResponse.new instead')
  static ResolveUsernamesResponse create() => ResolveUsernamesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ResolveUsernamesResponse._();
  @$core.override
  ResolveUsernamesResponse createEmptyInstance() =>
      ResolveUsernamesResponse._();
  @$core.pragma('dart2js:noInline')
  static ResolveUsernamesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResolveUsernamesResponse>(
          ResolveUsernamesResponse.$_createMessage);
  static ResolveUsernamesResponse? _defaultInstance;

  /// Only the usernames that exist.
  @$pb.TagNumber(1)
  $pb.PbList<ResolveUsernamesResponse_Entry> get users => $_getList(0);
}

class RelationsRequest extends $pb.GeneratedMessage {
  factory RelationsRequest({
    $core.String? userId,
    $core.Iterable<$core.String>? otherIds,
  }) {
    final result = RelationsRequest._();
    if (userId != null) result.userId = userId;
    if (otherIds != null) result.otherIds.addAll(otherIds);
    return result;
  }

  RelationsRequest._();

  factory RelationsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RelationsRequest()..mergeFromBuffer(data, registry);
  factory RelationsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RelationsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RelationsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: RelationsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..pPS(2, _omitFieldNames ? '' : 'otherIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RelationsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RelationsRequest copyWith(void Function(RelationsRequest) updates) =>
      super.copyWith((message) => updates(message as RelationsRequest))
          as RelationsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RelationsRequest() / RelationsRequest.new instead')
  static RelationsRequest create() => RelationsRequest._();
  static $pb.GeneratedMessage $_createMessage() => RelationsRequest._();
  @$core.override
  RelationsRequest createEmptyInstance() => RelationsRequest._();
  @$core.pragma('dart2js:noInline')
  static RelationsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RelationsRequest>(
          RelationsRequest.$_createMessage);
  static RelationsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  /// At most 500.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get otherIds => $_getList(1);
}

class RelationsResponse_Entry extends $pb.GeneratedMessage {
  factory RelationsResponse_Entry({
    $core.String? otherId,
    $core.bool? friends,
    $core.bool? blocked,
    $core.bool? muted,
  }) {
    final result = RelationsResponse_Entry._();
    if (otherId != null) result.otherId = otherId;
    if (friends != null) result.friends = friends;
    if (blocked != null) result.blocked = blocked;
    if (muted != null) result.muted = muted;
    return result;
  }

  RelationsResponse_Entry._();

  factory RelationsResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RelationsResponse_Entry()..mergeFromBuffer(data, registry);
  factory RelationsResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RelationsResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RelationsResponse.Entry',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: RelationsResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'otherId')
    ..aOB(2, _omitFieldNames ? '' : 'friends')
    ..aOB(3, _omitFieldNames ? '' : 'blocked')
    ..aOB(4, _omitFieldNames ? '' : 'muted')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RelationsResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RelationsResponse_Entry copyWith(
          void Function(RelationsResponse_Entry) updates) =>
      super.copyWith((message) => updates(message as RelationsResponse_Entry))
          as RelationsResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RelationsResponse_Entry() / RelationsResponse_Entry.new instead')
  static RelationsResponse_Entry create() => RelationsResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() => RelationsResponse_Entry._();
  @$core.override
  RelationsResponse_Entry createEmptyInstance() => RelationsResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static RelationsResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RelationsResponse_Entry>(
          RelationsResponse_Entry.$_createMessage);
  static RelationsResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get otherId => $_getSZ(0);
  @$pb.TagNumber(1)
  set otherId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOtherId() => $_has(0);
  @$pb.TagNumber(1)
  void clearOtherId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get friends => $_getBF(1);
  @$pb.TagNumber(2)
  set friends($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFriends() => $_has(1);
  @$pb.TagNumber(2)
  void clearFriends() => $_clearField(2);

  /// A block in either direction.
  @$pb.TagNumber(3)
  $core.bool get blocked => $_getBF(2);
  @$pb.TagNumber(3)
  set blocked($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBlocked() => $_has(2);
  @$pb.TagNumber(3)
  void clearBlocked() => $_clearField(3);

  /// user_id has muted other_id.
  @$pb.TagNumber(4)
  $core.bool get muted => $_getBF(3);
  @$pb.TagNumber(4)
  set muted($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMuted() => $_has(3);
  @$pb.TagNumber(4)
  void clearMuted() => $_clearField(4);
}

class RelationsResponse extends $pb.GeneratedMessage {
  factory RelationsResponse({
    $core.Iterable<RelationsResponse_Entry>? others,
  }) {
    final result = RelationsResponse._();
    if (others != null) result.others.addAll(others);
    return result;
  }

  RelationsResponse._();

  factory RelationsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RelationsResponse()..mergeFromBuffer(data, registry);
  factory RelationsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RelationsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RelationsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: RelationsResponse.$_createMessage)
    ..pPM<RelationsResponse_Entry>(1, _omitFieldNames ? '' : 'others',
        subBuilder: RelationsResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RelationsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RelationsResponse copyWith(void Function(RelationsResponse) updates) =>
      super.copyWith((message) => updates(message as RelationsResponse))
          as RelationsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RelationsResponse() / RelationsResponse.new instead')
  static RelationsResponse create() => RelationsResponse._();
  static $pb.GeneratedMessage $_createMessage() => RelationsResponse._();
  @$core.override
  RelationsResponse createEmptyInstance() => RelationsResponse._();
  @$core.pragma('dart2js:noInline')
  static RelationsResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RelationsResponse>(
          RelationsResponse.$_createMessage);
  static RelationsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<RelationsResponse_Entry> get others => $_getList(0);
}

class UsernameAvailableRequest extends $pb.GeneratedMessage {
  factory UsernameAvailableRequest({
    $core.String? username,
  }) {
    final result = UsernameAvailableRequest._();
    if (username != null) result.username = username;
    return result;
  }

  UsernameAvailableRequest._();

  factory UsernameAvailableRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UsernameAvailableRequest()..mergeFromBuffer(data, registry);
  factory UsernameAvailableRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UsernameAvailableRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UsernameAvailableRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: UsernameAvailableRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UsernameAvailableRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UsernameAvailableRequest copyWith(
          void Function(UsernameAvailableRequest) updates) =>
      super.copyWith((message) => updates(message as UsernameAvailableRequest))
          as UsernameAvailableRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UsernameAvailableRequest() / UsernameAvailableRequest.new instead')
  static UsernameAvailableRequest create() => UsernameAvailableRequest._();
  static $pb.GeneratedMessage $_createMessage() => UsernameAvailableRequest._();
  @$core.override
  UsernameAvailableRequest createEmptyInstance() =>
      UsernameAvailableRequest._();
  @$core.pragma('dart2js:noInline')
  static UsernameAvailableRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UsernameAvailableRequest>(
          UsernameAvailableRequest.$_createMessage);
  static UsernameAvailableRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);
}

class UsernameAvailableResponse extends $pb.GeneratedMessage {
  factory UsernameAvailableResponse({
    $core.bool? available,
  }) {
    final result = UsernameAvailableResponse._();
    if (available != null) result.available = available;
    return result;
  }

  UsernameAvailableResponse._();

  factory UsernameAvailableResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UsernameAvailableResponse()..mergeFromBuffer(data, registry);
  factory UsernameAvailableResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UsernameAvailableResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UsernameAvailableResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: UsernameAvailableResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'available')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UsernameAvailableResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UsernameAvailableResponse copyWith(
          void Function(UsernameAvailableResponse) updates) =>
      super.copyWith((message) => updates(message as UsernameAvailableResponse))
          as UsernameAvailableResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UsernameAvailableResponse() / UsernameAvailableResponse.new instead')
  static UsernameAvailableResponse create() => UsernameAvailableResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UsernameAvailableResponse._();
  @$core.override
  UsernameAvailableResponse createEmptyInstance() =>
      UsernameAvailableResponse._();
  @$core.pragma('dart2js:noInline')
  static UsernameAvailableResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UsernameAvailableResponse>(
          UsernameAvailableResponse.$_createMessage);
  static UsernameAvailableResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get available => $_getBF(0);
  @$pb.TagNumber(1)
  set available($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAvailable() => $_has(0);
  @$pb.TagNumber(1)
  void clearAvailable() => $_clearField(1);
}

class UpdateProfileRequest extends $pb.GeneratedMessage {
  factory UpdateProfileRequest({
    $core.String? fullName,
    $core.String? username,
    $core.String? bio,
    $core.String? campus,
    $core.String? programme,
    $core.String? department,
    $core.int? graduationYear,
    $core.String? visibility,
    $core.Iterable<$core.String>? lookingFor,
    $core.bool? lookingForSet,
    $core.bool? recruiterVisible,
  }) {
    final result = UpdateProfileRequest._();
    if (fullName != null) result.fullName = fullName;
    if (username != null) result.username = username;
    if (bio != null) result.bio = bio;
    if (campus != null) result.campus = campus;
    if (programme != null) result.programme = programme;
    if (department != null) result.department = department;
    if (graduationYear != null) result.graduationYear = graduationYear;
    if (visibility != null) result.visibility = visibility;
    if (lookingFor != null) result.lookingFor.addAll(lookingFor);
    if (lookingForSet != null) result.lookingForSet = lookingForSet;
    if (recruiterVisible != null) result.recruiterVisible = recruiterVisible;
    return result;
  }

  UpdateProfileRequest._();

  factory UpdateProfileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateProfileRequest()..mergeFromBuffer(data, registry);
  factory UpdateProfileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateProfileRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateProfileRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: UpdateProfileRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'fullName')
    ..aOS(2, _omitFieldNames ? '' : 'username')
    ..aOS(3, _omitFieldNames ? '' : 'bio')
    ..aOS(4, _omitFieldNames ? '' : 'campus')
    ..aOS(5, _omitFieldNames ? '' : 'programme')
    ..aOS(6, _omitFieldNames ? '' : 'department')
    ..aI(7, _omitFieldNames ? '' : 'graduationYear')
    ..aOS(8, _omitFieldNames ? '' : 'visibility')
    ..pPS(9, _omitFieldNames ? '' : 'lookingFor')
    ..aOB(10, _omitFieldNames ? '' : 'lookingForSet')
    ..aOB(11, _omitFieldNames ? '' : 'recruiterVisible')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateProfileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateProfileRequest copyWith(void Function(UpdateProfileRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateProfileRequest))
          as UpdateProfileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateProfileRequest() / UpdateProfileRequest.new instead')
  static UpdateProfileRequest create() => UpdateProfileRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateProfileRequest._();
  @$core.override
  UpdateProfileRequest createEmptyInstance() => UpdateProfileRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateProfileRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateProfileRequest>(
          UpdateProfileRequest.$_createMessage);
  static UpdateProfileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get fullName => $_getSZ(0);
  @$pb.TagNumber(1)
  set fullName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFullName() => $_has(0);
  @$pb.TagNumber(1)
  void clearFullName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get username => $_getSZ(1);
  @$pb.TagNumber(2)
  set username($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUsername() => $_has(1);
  @$pb.TagNumber(2)
  void clearUsername() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get bio => $_getSZ(2);
  @$pb.TagNumber(3)
  set bio($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBio() => $_has(2);
  @$pb.TagNumber(3)
  void clearBio() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get campus => $_getSZ(3);
  @$pb.TagNumber(4)
  set campus($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCampus() => $_has(3);
  @$pb.TagNumber(4)
  void clearCampus() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get programme => $_getSZ(4);
  @$pb.TagNumber(5)
  set programme($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasProgramme() => $_has(4);
  @$pb.TagNumber(5)
  void clearProgramme() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get department => $_getSZ(5);
  @$pb.TagNumber(6)
  set department($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDepartment() => $_has(5);
  @$pb.TagNumber(6)
  void clearDepartment() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get graduationYear => $_getIZ(6);
  @$pb.TagNumber(7)
  set graduationYear($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasGraduationYear() => $_has(6);
  @$pb.TagNumber(7)
  void clearGraduationYear() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get visibility => $_getSZ(7);
  @$pb.TagNumber(8)
  set visibility($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasVisibility() => $_has(7);
  @$pb.TagNumber(8)
  void clearVisibility() => $_clearField(8);

  /// Set together with looking_for_set (an empty list clears it).
  @$pb.TagNumber(9)
  $pb.PbList<$core.String> get lookingFor => $_getList(8);

  @$pb.TagNumber(10)
  $core.bool get lookingForSet => $_getBF(9);
  @$pb.TagNumber(10)
  set lookingForSet($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasLookingForSet() => $_has(9);
  @$pb.TagNumber(10)
  void clearLookingForSet() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.bool get recruiterVisible => $_getBF(10);
  @$pb.TagNumber(11)
  set recruiterVisible($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasRecruiterVisible() => $_has(10);
  @$pb.TagNumber(11)
  void clearRecruiterVisible() => $_clearField(11);
}

class UpdateProfileResponse extends $pb.GeneratedMessage {
  factory UpdateProfileResponse() => UpdateProfileResponse._();

  UpdateProfileResponse._();

  factory UpdateProfileResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateProfileResponse()..mergeFromBuffer(data, registry);
  factory UpdateProfileResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateProfileResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateProfileResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: UpdateProfileResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateProfileResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateProfileResponse copyWith(
          void Function(UpdateProfileResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateProfileResponse))
          as UpdateProfileResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateProfileResponse() / UpdateProfileResponse.new instead')
  static UpdateProfileResponse create() => UpdateProfileResponse._();
  static $pb.GeneratedMessage $_createMessage() => UpdateProfileResponse._();
  @$core.override
  UpdateProfileResponse createEmptyInstance() => UpdateProfileResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateProfileResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateProfileResponse>(
          UpdateProfileResponse.$_createMessage);
  static UpdateProfileResponse? _defaultInstance;
}

class SetProfileImageRequest extends $pb.GeneratedMessage {
  factory SetProfileImageRequest({
    $core.String? kind,
    $core.String? path,
  }) {
    final result = SetProfileImageRequest._();
    if (kind != null) result.kind = kind;
    if (path != null) result.path = path;
    return result;
  }

  SetProfileImageRequest._();

  factory SetProfileImageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetProfileImageRequest()..mergeFromBuffer(data, registry);
  factory SetProfileImageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetProfileImageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetProfileImageRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SetProfileImageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'kind')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetProfileImageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetProfileImageRequest copyWith(
          void Function(SetProfileImageRequest) updates) =>
      super.copyWith((message) => updates(message as SetProfileImageRequest))
          as SetProfileImageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetProfileImageRequest() / SetProfileImageRequest.new instead')
  static SetProfileImageRequest create() => SetProfileImageRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetProfileImageRequest._();
  @$core.override
  SetProfileImageRequest createEmptyInstance() => SetProfileImageRequest._();
  @$core.pragma('dart2js:noInline')
  static SetProfileImageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetProfileImageRequest>(
          SetProfileImageRequest.$_createMessage);
  static SetProfileImageRequest? _defaultInstance;

  /// avatar or cover.
  @$pb.TagNumber(1)
  $core.String get kind => $_getSZ(0);
  @$pb.TagNumber(1)
  set kind($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);

  /// The stored file's path ("<user id>/<uuid>.webp"); empty removes the image.
  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);
}

class SetProfileImageResponse extends $pb.GeneratedMessage {
  factory SetProfileImageResponse() => SetProfileImageResponse._();

  SetProfileImageResponse._();

  factory SetProfileImageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetProfileImageResponse()..mergeFromBuffer(data, registry);
  factory SetProfileImageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetProfileImageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetProfileImageResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SetProfileImageResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetProfileImageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetProfileImageResponse copyWith(
          void Function(SetProfileImageResponse) updates) =>
      super.copyWith((message) => updates(message as SetProfileImageResponse))
          as SetProfileImageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetProfileImageResponse() / SetProfileImageResponse.new instead')
  static SetProfileImageResponse create() => SetProfileImageResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetProfileImageResponse._();
  @$core.override
  SetProfileImageResponse createEmptyInstance() => SetProfileImageResponse._();
  @$core.pragma('dart2js:noInline')
  static SetProfileImageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetProfileImageResponse>(
          SetProfileImageResponse.$_createMessage);
  static SetProfileImageResponse? _defaultInstance;
}

class SetReadReceiptsRequest extends $pb.GeneratedMessage {
  factory SetReadReceiptsRequest({
    $core.bool? on,
  }) {
    final result = SetReadReceiptsRequest._();
    if (on != null) result.on = on;
    return result;
  }

  SetReadReceiptsRequest._();

  factory SetReadReceiptsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetReadReceiptsRequest()..mergeFromBuffer(data, registry);
  factory SetReadReceiptsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetReadReceiptsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetReadReceiptsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SetReadReceiptsRequest.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'on')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetReadReceiptsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetReadReceiptsRequest copyWith(
          void Function(SetReadReceiptsRequest) updates) =>
      super.copyWith((message) => updates(message as SetReadReceiptsRequest))
          as SetReadReceiptsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetReadReceiptsRequest() / SetReadReceiptsRequest.new instead')
  static SetReadReceiptsRequest create() => SetReadReceiptsRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetReadReceiptsRequest._();
  @$core.override
  SetReadReceiptsRequest createEmptyInstance() => SetReadReceiptsRequest._();
  @$core.pragma('dart2js:noInline')
  static SetReadReceiptsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetReadReceiptsRequest>(
          SetReadReceiptsRequest.$_createMessage);
  static SetReadReceiptsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get on => $_getBF(0);
  @$pb.TagNumber(1)
  set on($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOn() => $_has(0);
  @$pb.TagNumber(1)
  void clearOn() => $_clearField(1);
}

class SetReadReceiptsResponse extends $pb.GeneratedMessage {
  factory SetReadReceiptsResponse() => SetReadReceiptsResponse._();

  SetReadReceiptsResponse._();

  factory SetReadReceiptsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetReadReceiptsResponse()..mergeFromBuffer(data, registry);
  factory SetReadReceiptsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetReadReceiptsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetReadReceiptsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SetReadReceiptsResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetReadReceiptsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetReadReceiptsResponse copyWith(
          void Function(SetReadReceiptsResponse) updates) =>
      super.copyWith((message) => updates(message as SetReadReceiptsResponse))
          as SetReadReceiptsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetReadReceiptsResponse() / SetReadReceiptsResponse.new instead')
  static SetReadReceiptsResponse create() => SetReadReceiptsResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetReadReceiptsResponse._();
  @$core.override
  SetReadReceiptsResponse createEmptyInstance() => SetReadReceiptsResponse._();
  @$core.pragma('dart2js:noInline')
  static SetReadReceiptsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetReadReceiptsResponse>(
          SetReadReceiptsResponse.$_createMessage);
  static SetReadReceiptsResponse? _defaultInstance;
}

class SetChatPrefsRequest extends $pb.GeneratedMessage {
  factory SetChatPrefsRequest({
    $core.String? dmPolicy,
    $core.bool? showActive,
    $core.bool? readReceipts,
  }) {
    final result = SetChatPrefsRequest._();
    if (dmPolicy != null) result.dmPolicy = dmPolicy;
    if (showActive != null) result.showActive = showActive;
    if (readReceipts != null) result.readReceipts = readReceipts;
    return result;
  }

  SetChatPrefsRequest._();

  factory SetChatPrefsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetChatPrefsRequest()..mergeFromBuffer(data, registry);
  factory SetChatPrefsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetChatPrefsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetChatPrefsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SetChatPrefsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'dmPolicy')
    ..aOB(2, _omitFieldNames ? '' : 'showActive')
    ..aOB(3, _omitFieldNames ? '' : 'readReceipts')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetChatPrefsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetChatPrefsRequest copyWith(void Function(SetChatPrefsRequest) updates) =>
      super.copyWith((message) => updates(message as SetChatPrefsRequest))
          as SetChatPrefsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SetChatPrefsRequest() / SetChatPrefsRequest.new instead')
  static SetChatPrefsRequest create() => SetChatPrefsRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetChatPrefsRequest._();
  @$core.override
  SetChatPrefsRequest createEmptyInstance() => SetChatPrefsRequest._();
  @$core.pragma('dart2js:noInline')
  static SetChatPrefsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetChatPrefsRequest>(
          SetChatPrefsRequest.$_createMessage);
  static SetChatPrefsRequest? _defaultInstance;

  /// everyone | university | friends (empty leaves unchanged).
  @$pb.TagNumber(1)
  $core.String get dmPolicy => $_getSZ(0);
  @$pb.TagNumber(1)
  set dmPolicy($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDmPolicy() => $_has(0);
  @$pb.TagNumber(1)
  void clearDmPolicy() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get showActive => $_getBF(1);
  @$pb.TagNumber(2)
  set showActive($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasShowActive() => $_has(1);
  @$pb.TagNumber(2)
  void clearShowActive() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get readReceipts => $_getBF(2);
  @$pb.TagNumber(3)
  set readReceipts($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReadReceipts() => $_has(2);
  @$pb.TagNumber(3)
  void clearReadReceipts() => $_clearField(3);
}

class SetChatPrefsResponse extends $pb.GeneratedMessage {
  factory SetChatPrefsResponse() => SetChatPrefsResponse._();

  SetChatPrefsResponse._();

  factory SetChatPrefsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetChatPrefsResponse()..mergeFromBuffer(data, registry);
  factory SetChatPrefsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetChatPrefsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetChatPrefsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SetChatPrefsResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetChatPrefsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetChatPrefsResponse copyWith(void Function(SetChatPrefsResponse) updates) =>
      super.copyWith((message) => updates(message as SetChatPrefsResponse))
          as SetChatPrefsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetChatPrefsResponse() / SetChatPrefsResponse.new instead')
  static SetChatPrefsResponse create() => SetChatPrefsResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetChatPrefsResponse._();
  @$core.override
  SetChatPrefsResponse createEmptyInstance() => SetChatPrefsResponse._();
  @$core.pragma('dart2js:noInline')
  static SetChatPrefsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetChatPrefsResponse>(
          SetChatPrefsResponse.$_createMessage);
  static SetChatPrefsResponse? _defaultInstance;
}

class SetLeaderboardOptOutRequest extends $pb.GeneratedMessage {
  factory SetLeaderboardOptOutRequest({
    $core.bool? out,
  }) {
    final result = SetLeaderboardOptOutRequest._();
    if (out != null) result.out = out;
    return result;
  }

  SetLeaderboardOptOutRequest._();

  factory SetLeaderboardOptOutRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetLeaderboardOptOutRequest()..mergeFromBuffer(data, registry);
  factory SetLeaderboardOptOutRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetLeaderboardOptOutRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetLeaderboardOptOutRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SetLeaderboardOptOutRequest.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'out')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetLeaderboardOptOutRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetLeaderboardOptOutRequest copyWith(
          void Function(SetLeaderboardOptOutRequest) updates) =>
      super.copyWith(
              (message) => updates(message as SetLeaderboardOptOutRequest))
          as SetLeaderboardOptOutRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetLeaderboardOptOutRequest() / SetLeaderboardOptOutRequest.new instead')
  static SetLeaderboardOptOutRequest create() =>
      SetLeaderboardOptOutRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SetLeaderboardOptOutRequest._();
  @$core.override
  SetLeaderboardOptOutRequest createEmptyInstance() =>
      SetLeaderboardOptOutRequest._();
  @$core.pragma('dart2js:noInline')
  static SetLeaderboardOptOutRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetLeaderboardOptOutRequest>(
          SetLeaderboardOptOutRequest.$_createMessage);
  static SetLeaderboardOptOutRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get out => $_getBF(0);
  @$pb.TagNumber(1)
  set out($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOut() => $_has(0);
  @$pb.TagNumber(1)
  void clearOut() => $_clearField(1);
}

class SetLeaderboardOptOutResponse extends $pb.GeneratedMessage {
  factory SetLeaderboardOptOutResponse({
    $core.bool? out,
  }) {
    final result = SetLeaderboardOptOutResponse._();
    if (out != null) result.out = out;
    return result;
  }

  SetLeaderboardOptOutResponse._();

  factory SetLeaderboardOptOutResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetLeaderboardOptOutResponse()..mergeFromBuffer(data, registry);
  factory SetLeaderboardOptOutResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetLeaderboardOptOutResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetLeaderboardOptOutResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SetLeaderboardOptOutResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'out')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetLeaderboardOptOutResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetLeaderboardOptOutResponse copyWith(
          void Function(SetLeaderboardOptOutResponse) updates) =>
      super.copyWith(
              (message) => updates(message as SetLeaderboardOptOutResponse))
          as SetLeaderboardOptOutResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetLeaderboardOptOutResponse() / SetLeaderboardOptOutResponse.new instead')
  static SetLeaderboardOptOutResponse create() =>
      SetLeaderboardOptOutResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SetLeaderboardOptOutResponse._();
  @$core.override
  SetLeaderboardOptOutResponse createEmptyInstance() =>
      SetLeaderboardOptOutResponse._();
  @$core.pragma('dart2js:noInline')
  static SetLeaderboardOptOutResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetLeaderboardOptOutResponse>(
          SetLeaderboardOptOutResponse.$_createMessage);
  static SetLeaderboardOptOutResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get out => $_getBF(0);
  @$pb.TagNumber(1)
  set out($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOut() => $_has(0);
  @$pb.TagNumber(1)
  void clearOut() => $_clearField(1);
}

class GetOnboardingRequest extends $pb.GeneratedMessage {
  factory GetOnboardingRequest() => GetOnboardingRequest._();

  GetOnboardingRequest._();

  factory GetOnboardingRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetOnboardingRequest()..mergeFromBuffer(data, registry);
  factory GetOnboardingRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetOnboardingRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetOnboardingRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: GetOnboardingRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetOnboardingRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetOnboardingRequest copyWith(void Function(GetOnboardingRequest) updates) =>
      super.copyWith((message) => updates(message as GetOnboardingRequest))
          as GetOnboardingRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetOnboardingRequest() / GetOnboardingRequest.new instead')
  static GetOnboardingRequest create() => GetOnboardingRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetOnboardingRequest._();
  @$core.override
  GetOnboardingRequest createEmptyInstance() => GetOnboardingRequest._();
  @$core.pragma('dart2js:noInline')
  static GetOnboardingRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetOnboardingRequest>(
          GetOnboardingRequest.$_createMessage);
  static GetOnboardingRequest? _defaultInstance;
}

class GetOnboardingResponse extends $pb.GeneratedMessage {
  factory GetOnboardingResponse({
    $core.int? step,
    $core.String? dataJson,
    $core.bool? completed,
    GetMyProfileResponse? profile,
    $core.Iterable<University>? universities,
    $core.bool? ownList,
    $core.Iterable<Department>? departments,
  }) {
    final result = GetOnboardingResponse._();
    if (step != null) result.step = step;
    if (dataJson != null) result.dataJson = dataJson;
    if (completed != null) result.completed = completed;
    if (profile != null) result.profile = profile;
    if (universities != null) result.universities.addAll(universities);
    if (ownList != null) result.ownList = ownList;
    if (departments != null) result.departments.addAll(departments);
    return result;
  }

  GetOnboardingResponse._();

  factory GetOnboardingResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetOnboardingResponse()..mergeFromBuffer(data, registry);
  factory GetOnboardingResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetOnboardingResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetOnboardingResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: GetOnboardingResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'step')
    ..aOS(2, _omitFieldNames ? '' : 'dataJson')
    ..aOB(3, _omitFieldNames ? '' : 'completed')
    ..aOM<GetMyProfileResponse>(4, _omitFieldNames ? '' : 'profile',
        subBuilder: GetMyProfileResponse.$_createMessage)
    ..pPM<University>(5, _omitFieldNames ? '' : 'universities',
        subBuilder: University.$_createMessage)
    ..aOB(6, _omitFieldNames ? '' : 'ownList')
    ..pPM<Department>(7, _omitFieldNames ? '' : 'departments',
        subBuilder: Department.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetOnboardingResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetOnboardingResponse copyWith(
          void Function(GetOnboardingResponse) updates) =>
      super.copyWith((message) => updates(message as GetOnboardingResponse))
          as GetOnboardingResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetOnboardingResponse() / GetOnboardingResponse.new instead')
  static GetOnboardingResponse create() => GetOnboardingResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetOnboardingResponse._();
  @$core.override
  GetOnboardingResponse createEmptyInstance() => GetOnboardingResponse._();
  @$core.pragma('dart2js:noInline')
  static GetOnboardingResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetOnboardingResponse>(
          GetOnboardingResponse.$_createMessage);
  static GetOnboardingResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get step => $_getIZ(0);
  @$pb.TagNumber(1)
  set step($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStep() => $_has(0);
  @$pb.TagNumber(1)
  void clearStep() => $_clearField(1);

  /// The wizard's notes (github choice, skills seen), as JSON.
  @$pb.TagNumber(2)
  $core.String get dataJson => $_getSZ(1);
  @$pb.TagNumber(2)
  set dataJson($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDataJson() => $_has(1);
  @$pb.TagNumber(2)
  void clearDataJson() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get completed => $_getBF(2);
  @$pb.TagNumber(3)
  set completed($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCompleted() => $_has(2);
  @$pb.TagNumber(3)
  void clearCompleted() => $_clearField(3);

  @$pb.TagNumber(4)
  GetMyProfileResponse get profile => $_getN(3);
  @$pb.TagNumber(4)
  set profile(GetMyProfileResponse value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasProfile() => $_has(3);
  @$pb.TagNumber(4)
  void clearProfile() => $_clearField(4);
  @$pb.TagNumber(4)
  GetMyProfileResponse ensureProfile() => $_ensure(3);

  /// The universities that own the student's email domain.
  @$pb.TagNumber(5)
  $pb.PbList<University> get universities => $_getList(4);

  @$pb.TagNumber(6)
  $core.bool get ownList => $_getBF(5);
  @$pb.TagNumber(6)
  set ownList($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasOwnList() => $_has(5);
  @$pb.TagNumber(6)
  void clearOwnList() => $_clearField(6);

  @$pb.TagNumber(7)
  $pb.PbList<Department> get departments => $_getList(6);
}

class DepartmentOptionsRequest extends $pb.GeneratedMessage {
  factory DepartmentOptionsRequest() => DepartmentOptionsRequest._();

  DepartmentOptionsRequest._();

  factory DepartmentOptionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DepartmentOptionsRequest()..mergeFromBuffer(data, registry);
  factory DepartmentOptionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DepartmentOptionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DepartmentOptionsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: DepartmentOptionsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DepartmentOptionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DepartmentOptionsRequest copyWith(
          void Function(DepartmentOptionsRequest) updates) =>
      super.copyWith((message) => updates(message as DepartmentOptionsRequest))
          as DepartmentOptionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DepartmentOptionsRequest() / DepartmentOptionsRequest.new instead')
  static DepartmentOptionsRequest create() => DepartmentOptionsRequest._();
  static $pb.GeneratedMessage $_createMessage() => DepartmentOptionsRequest._();
  @$core.override
  DepartmentOptionsRequest createEmptyInstance() =>
      DepartmentOptionsRequest._();
  @$core.pragma('dart2js:noInline')
  static DepartmentOptionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DepartmentOptionsRequest>(
          DepartmentOptionsRequest.$_createMessage);
  static DepartmentOptionsRequest? _defaultInstance;
}

class DepartmentOptionsResponse extends $pb.GeneratedMessage {
  factory DepartmentOptionsResponse({
    $core.bool? ownList,
    $core.String? departmentId,
    $core.Iterable<Department>? departments,
    $core.Iterable<$core.String>? usedDepartments,
  }) {
    final result = DepartmentOptionsResponse._();
    if (ownList != null) result.ownList = ownList;
    if (departmentId != null) result.departmentId = departmentId;
    if (departments != null) result.departments.addAll(departments);
    if (usedDepartments != null) result.usedDepartments.addAll(usedDepartments);
    return result;
  }

  DepartmentOptionsResponse._();

  factory DepartmentOptionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DepartmentOptionsResponse()..mergeFromBuffer(data, registry);
  factory DepartmentOptionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DepartmentOptionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DepartmentOptionsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: DepartmentOptionsResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'ownList')
    ..aOS(2, _omitFieldNames ? '' : 'departmentId')
    ..pPM<Department>(3, _omitFieldNames ? '' : 'departments',
        subBuilder: Department.$_createMessage)
    ..pPS(4, _omitFieldNames ? '' : 'usedDepartments')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DepartmentOptionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DepartmentOptionsResponse copyWith(
          void Function(DepartmentOptionsResponse) updates) =>
      super.copyWith((message) => updates(message as DepartmentOptionsResponse))
          as DepartmentOptionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DepartmentOptionsResponse() / DepartmentOptionsResponse.new instead')
  static DepartmentOptionsResponse create() => DepartmentOptionsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      DepartmentOptionsResponse._();
  @$core.override
  DepartmentOptionsResponse createEmptyInstance() =>
      DepartmentOptionsResponse._();
  @$core.pragma('dart2js:noInline')
  static DepartmentOptionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DepartmentOptionsResponse>(
          DepartmentOptionsResponse.$_createMessage);
  static DepartmentOptionsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get ownList => $_getBF(0);
  @$pb.TagNumber(1)
  set ownList($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOwnList() => $_has(0);
  @$pb.TagNumber(1)
  void clearOwnList() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get departmentId => $_getSZ(1);
  @$pb.TagNumber(2)
  set departmentId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDepartmentId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDepartmentId() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<Department> get departments => $_getList(2);

  /// Distinct non-empty department names used by students at the viewer's university (leaderboard filter names).
  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get usedDepartments => $_getList(3);
}

class ClassmatesRequest extends $pb.GeneratedMessage {
  factory ClassmatesRequest({
    $core.int? limit,
  }) {
    final result = ClassmatesRequest._();
    if (limit != null) result.limit = limit;
    return result;
  }

  ClassmatesRequest._();

  factory ClassmatesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClassmatesRequest()..mergeFromBuffer(data, registry);
  factory ClassmatesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClassmatesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClassmatesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ClassmatesRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'limit')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClassmatesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClassmatesRequest copyWith(void Function(ClassmatesRequest) updates) =>
      super.copyWith((message) => updates(message as ClassmatesRequest))
          as ClassmatesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ClassmatesRequest() / ClassmatesRequest.new instead')
  static ClassmatesRequest create() => ClassmatesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ClassmatesRequest._();
  @$core.override
  ClassmatesRequest createEmptyInstance() => ClassmatesRequest._();
  @$core.pragma('dart2js:noInline')
  static ClassmatesRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ClassmatesRequest>(
          ClassmatesRequest.$_createMessage);
  static ClassmatesRequest? _defaultInstance;

  /// At most 30; 12 when 0.
  @$pb.TagNumber(1)
  $core.int get limit => $_getIZ(0);
  @$pb.TagNumber(1)
  set limit($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLimit() => $_has(0);
  @$pb.TagNumber(1)
  void clearLimit() => $_clearField(1);
}

class ClassmatesResponse extends $pb.GeneratedMessage {
  factory ClassmatesResponse({
    $core.Iterable<PersonCard>? people,
  }) {
    final result = ClassmatesResponse._();
    if (people != null) result.people.addAll(people);
    return result;
  }

  ClassmatesResponse._();

  factory ClassmatesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClassmatesResponse()..mergeFromBuffer(data, registry);
  factory ClassmatesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClassmatesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClassmatesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ClassmatesResponse.$_createMessage)
    ..pPM<PersonCard>(1, _omitFieldNames ? '' : 'people',
        subBuilder: PersonCard.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClassmatesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClassmatesResponse copyWith(void Function(ClassmatesResponse) updates) =>
      super.copyWith((message) => updates(message as ClassmatesResponse))
          as ClassmatesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ClassmatesResponse() / ClassmatesResponse.new instead')
  static ClassmatesResponse create() => ClassmatesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ClassmatesResponse._();
  @$core.override
  ClassmatesResponse createEmptyInstance() => ClassmatesResponse._();
  @$core.pragma('dart2js:noInline')
  static ClassmatesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClassmatesResponse>(
          ClassmatesResponse.$_createMessage);
  static ClassmatesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<PersonCard> get people => $_getList(0);
}

class SetMyUniversityRequest extends $pb.GeneratedMessage {
  factory SetMyUniversityRequest({
    $core.String? universityId,
  }) {
    final result = SetMyUniversityRequest._();
    if (universityId != null) result.universityId = universityId;
    return result;
  }

  SetMyUniversityRequest._();

  factory SetMyUniversityRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetMyUniversityRequest()..mergeFromBuffer(data, registry);
  factory SetMyUniversityRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetMyUniversityRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetMyUniversityRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SetMyUniversityRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetMyUniversityRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetMyUniversityRequest copyWith(
          void Function(SetMyUniversityRequest) updates) =>
      super.copyWith((message) => updates(message as SetMyUniversityRequest))
          as SetMyUniversityRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetMyUniversityRequest() / SetMyUniversityRequest.new instead')
  static SetMyUniversityRequest create() => SetMyUniversityRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetMyUniversityRequest._();
  @$core.override
  SetMyUniversityRequest createEmptyInstance() => SetMyUniversityRequest._();
  @$core.pragma('dart2js:noInline')
  static SetMyUniversityRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetMyUniversityRequest>(
          SetMyUniversityRequest.$_createMessage);
  static SetMyUniversityRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get universityId => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityId() => $_clearField(1);
}

class SetMyUniversityResponse extends $pb.GeneratedMessage {
  factory SetMyUniversityResponse({
    $core.bool? set,
  }) {
    final result = SetMyUniversityResponse._();
    if (set != null) result.set = set;
    return result;
  }

  SetMyUniversityResponse._();

  factory SetMyUniversityResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetMyUniversityResponse()..mergeFromBuffer(data, registry);
  factory SetMyUniversityResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetMyUniversityResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetMyUniversityResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SetMyUniversityResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'set')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetMyUniversityResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetMyUniversityResponse copyWith(
          void Function(SetMyUniversityResponse) updates) =>
      super.copyWith((message) => updates(message as SetMyUniversityResponse))
          as SetMyUniversityResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetMyUniversityResponse() / SetMyUniversityResponse.new instead')
  static SetMyUniversityResponse create() => SetMyUniversityResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetMyUniversityResponse._();
  @$core.override
  SetMyUniversityResponse createEmptyInstance() => SetMyUniversityResponse._();
  @$core.pragma('dart2js:noInline')
  static SetMyUniversityResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetMyUniversityResponse>(
          SetMyUniversityResponse.$_createMessage);
  static SetMyUniversityResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get set => $_getBF(0);
  @$pb.TagNumber(1)
  set set($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSet() => $_has(0);
  @$pb.TagNumber(1)
  void clearSet() => $_clearField(1);
}

class SaveUniversityStepRequest extends $pb.GeneratedMessage {
  factory SaveUniversityStepRequest({
    $core.String? universityId,
    $core.String? department,
    $core.String? programme,
    $core.int? graduationYear,
    $core.String? campus,
  }) {
    final result = SaveUniversityStepRequest._();
    if (universityId != null) result.universityId = universityId;
    if (department != null) result.department = department;
    if (programme != null) result.programme = programme;
    if (graduationYear != null) result.graduationYear = graduationYear;
    if (campus != null) result.campus = campus;
    return result;
  }

  SaveUniversityStepRequest._();

  factory SaveUniversityStepRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveUniversityStepRequest()..mergeFromBuffer(data, registry);
  factory SaveUniversityStepRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveUniversityStepRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveUniversityStepRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SaveUniversityStepRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..aOS(2, _omitFieldNames ? '' : 'department')
    ..aOS(3, _omitFieldNames ? '' : 'programme')
    ..aI(4, _omitFieldNames ? '' : 'graduationYear')
    ..aOS(5, _omitFieldNames ? '' : 'campus')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveUniversityStepRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveUniversityStepRequest copyWith(
          void Function(SaveUniversityStepRequest) updates) =>
      super.copyWith((message) => updates(message as SaveUniversityStepRequest))
          as SaveUniversityStepRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveUniversityStepRequest() / SaveUniversityStepRequest.new instead')
  static SaveUniversityStepRequest create() => SaveUniversityStepRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SaveUniversityStepRequest._();
  @$core.override
  SaveUniversityStepRequest createEmptyInstance() =>
      SaveUniversityStepRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveUniversityStepRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveUniversityStepRequest>(
          SaveUniversityStepRequest.$_createMessage);
  static SaveUniversityStepRequest? _defaultInstance;

  /// Empty keeps the university already set.
  @$pb.TagNumber(1)
  $core.String get universityId => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get department => $_getSZ(1);
  @$pb.TagNumber(2)
  set department($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDepartment() => $_has(1);
  @$pb.TagNumber(2)
  void clearDepartment() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get programme => $_getSZ(2);
  @$pb.TagNumber(3)
  set programme($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasProgramme() => $_has(2);
  @$pb.TagNumber(3)
  void clearProgramme() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get graduationYear => $_getIZ(3);
  @$pb.TagNumber(4)
  set graduationYear($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasGraduationYear() => $_has(3);
  @$pb.TagNumber(4)
  void clearGraduationYear() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get campus => $_getSZ(4);
  @$pb.TagNumber(5)
  set campus($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCampus() => $_has(4);
  @$pb.TagNumber(5)
  void clearCampus() => $_clearField(5);
}

class SaveProfileStepRequest extends $pb.GeneratedMessage {
  factory SaveProfileStepRequest({
    $core.String? username,
    $core.String? bio,
  }) {
    final result = SaveProfileStepRequest._();
    if (username != null) result.username = username;
    if (bio != null) result.bio = bio;
    return result;
  }

  SaveProfileStepRequest._();

  factory SaveProfileStepRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveProfileStepRequest()..mergeFromBuffer(data, registry);
  factory SaveProfileStepRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveProfileStepRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveProfileStepRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SaveProfileStepRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..aOS(2, _omitFieldNames ? '' : 'bio')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveProfileStepRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveProfileStepRequest copyWith(
          void Function(SaveProfileStepRequest) updates) =>
      super.copyWith((message) => updates(message as SaveProfileStepRequest))
          as SaveProfileStepRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveProfileStepRequest() / SaveProfileStepRequest.new instead')
  static SaveProfileStepRequest create() => SaveProfileStepRequest._();
  static $pb.GeneratedMessage $_createMessage() => SaveProfileStepRequest._();
  @$core.override
  SaveProfileStepRequest createEmptyInstance() => SaveProfileStepRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveProfileStepRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveProfileStepRequest>(
          SaveProfileStepRequest.$_createMessage);
  static SaveProfileStepRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get bio => $_getSZ(1);
  @$pb.TagNumber(2)
  set bio($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBio() => $_has(1);
  @$pb.TagNumber(2)
  void clearBio() => $_clearField(2);
}

class SaveGithubStepRequest extends $pb.GeneratedMessage {
  factory SaveGithubStepRequest({
    $core.String? choice,
  }) {
    final result = SaveGithubStepRequest._();
    if (choice != null) result.choice = choice;
    return result;
  }

  SaveGithubStepRequest._();

  factory SaveGithubStepRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveGithubStepRequest()..mergeFromBuffer(data, registry);
  factory SaveGithubStepRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveGithubStepRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveGithubStepRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SaveGithubStepRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'choice')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveGithubStepRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveGithubStepRequest copyWith(
          void Function(SaveGithubStepRequest) updates) =>
      super.copyWith((message) => updates(message as SaveGithubStepRequest))
          as SaveGithubStepRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveGithubStepRequest() / SaveGithubStepRequest.new instead')
  static SaveGithubStepRequest create() => SaveGithubStepRequest._();
  static $pb.GeneratedMessage $_createMessage() => SaveGithubStepRequest._();
  @$core.override
  SaveGithubStepRequest createEmptyInstance() => SaveGithubStepRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveGithubStepRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveGithubStepRequest>(
          SaveGithubStepRequest.$_createMessage);
  static SaveGithubStepRequest? _defaultInstance;

  /// connected, later or skipped.
  @$pb.TagNumber(1)
  $core.String get choice => $_getSZ(0);
  @$pb.TagNumber(1)
  set choice($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasChoice() => $_has(0);
  @$pb.TagNumber(1)
  void clearChoice() => $_clearField(1);
}

class SaveSkillsStepRequest extends $pb.GeneratedMessage {
  factory SaveSkillsStepRequest() => SaveSkillsStepRequest._();

  SaveSkillsStepRequest._();

  factory SaveSkillsStepRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveSkillsStepRequest()..mergeFromBuffer(data, registry);
  factory SaveSkillsStepRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveSkillsStepRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveSkillsStepRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SaveSkillsStepRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveSkillsStepRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveSkillsStepRequest copyWith(
          void Function(SaveSkillsStepRequest) updates) =>
      super.copyWith((message) => updates(message as SaveSkillsStepRequest))
          as SaveSkillsStepRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveSkillsStepRequest() / SaveSkillsStepRequest.new instead')
  static SaveSkillsStepRequest create() => SaveSkillsStepRequest._();
  static $pb.GeneratedMessage $_createMessage() => SaveSkillsStepRequest._();
  @$core.override
  SaveSkillsStepRequest createEmptyInstance() => SaveSkillsStepRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveSkillsStepRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveSkillsStepRequest>(
          SaveSkillsStepRequest.$_createMessage);
  static SaveSkillsStepRequest? _defaultInstance;
}

class SaveLookingForStepRequest extends $pb.GeneratedMessage {
  factory SaveLookingForStepRequest({
    $core.Iterable<$core.String>? lookingFor,
    $core.bool? recruiterVisible,
  }) {
    final result = SaveLookingForStepRequest._();
    if (lookingFor != null) result.lookingFor.addAll(lookingFor);
    if (recruiterVisible != null) result.recruiterVisible = recruiterVisible;
    return result;
  }

  SaveLookingForStepRequest._();

  factory SaveLookingForStepRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveLookingForStepRequest()..mergeFromBuffer(data, registry);
  factory SaveLookingForStepRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveLookingForStepRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveLookingForStepRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SaveLookingForStepRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'lookingFor')
    ..aOB(2, _omitFieldNames ? '' : 'recruiterVisible')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveLookingForStepRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveLookingForStepRequest copyWith(
          void Function(SaveLookingForStepRequest) updates) =>
      super.copyWith((message) => updates(message as SaveLookingForStepRequest))
          as SaveLookingForStepRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveLookingForStepRequest() / SaveLookingForStepRequest.new instead')
  static SaveLookingForStepRequest create() => SaveLookingForStepRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SaveLookingForStepRequest._();
  @$core.override
  SaveLookingForStepRequest createEmptyInstance() =>
      SaveLookingForStepRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveLookingForStepRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveLookingForStepRequest>(
          SaveLookingForStepRequest.$_createMessage);
  static SaveLookingForStepRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get lookingFor => $_getList(0);

  @$pb.TagNumber(2)
  $core.bool get recruiterVisible => $_getBF(1);
  @$pb.TagNumber(2)
  set recruiterVisible($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRecruiterVisible() => $_has(1);
  @$pb.TagNumber(2)
  void clearRecruiterVisible() => $_clearField(2);
}

class SaveUniversityStepResponse extends $pb.GeneratedMessage {
  factory SaveUniversityStepResponse({
    $core.int? nextStep,
  }) {
    final result = SaveUniversityStepResponse._();
    if (nextStep != null) result.nextStep = nextStep;
    return result;
  }

  SaveUniversityStepResponse._();

  factory SaveUniversityStepResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveUniversityStepResponse()..mergeFromBuffer(data, registry);
  factory SaveUniversityStepResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveUniversityStepResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveUniversityStepResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SaveUniversityStepResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'nextStep')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveUniversityStepResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveUniversityStepResponse copyWith(
          void Function(SaveUniversityStepResponse) updates) =>
      super.copyWith(
              (message) => updates(message as SaveUniversityStepResponse))
          as SaveUniversityStepResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveUniversityStepResponse() / SaveUniversityStepResponse.new instead')
  static SaveUniversityStepResponse create() => SaveUniversityStepResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SaveUniversityStepResponse._();
  @$core.override
  SaveUniversityStepResponse createEmptyInstance() =>
      SaveUniversityStepResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveUniversityStepResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveUniversityStepResponse>(
          SaveUniversityStepResponse.$_createMessage);
  static SaveUniversityStepResponse? _defaultInstance;

  /// The step to show next (1-6).
  @$pb.TagNumber(1)
  $core.int get nextStep => $_getIZ(0);
  @$pb.TagNumber(1)
  set nextStep($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNextStep() => $_has(0);
  @$pb.TagNumber(1)
  void clearNextStep() => $_clearField(1);
}

class SaveProfileStepResponse extends $pb.GeneratedMessage {
  factory SaveProfileStepResponse({
    $core.int? nextStep,
  }) {
    final result = SaveProfileStepResponse._();
    if (nextStep != null) result.nextStep = nextStep;
    return result;
  }

  SaveProfileStepResponse._();

  factory SaveProfileStepResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveProfileStepResponse()..mergeFromBuffer(data, registry);
  factory SaveProfileStepResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveProfileStepResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveProfileStepResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SaveProfileStepResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'nextStep')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveProfileStepResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveProfileStepResponse copyWith(
          void Function(SaveProfileStepResponse) updates) =>
      super.copyWith((message) => updates(message as SaveProfileStepResponse))
          as SaveProfileStepResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveProfileStepResponse() / SaveProfileStepResponse.new instead')
  static SaveProfileStepResponse create() => SaveProfileStepResponse._();
  static $pb.GeneratedMessage $_createMessage() => SaveProfileStepResponse._();
  @$core.override
  SaveProfileStepResponse createEmptyInstance() => SaveProfileStepResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveProfileStepResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveProfileStepResponse>(
          SaveProfileStepResponse.$_createMessage);
  static SaveProfileStepResponse? _defaultInstance;

  /// The step to show next (1-6).
  @$pb.TagNumber(1)
  $core.int get nextStep => $_getIZ(0);
  @$pb.TagNumber(1)
  set nextStep($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNextStep() => $_has(0);
  @$pb.TagNumber(1)
  void clearNextStep() => $_clearField(1);
}

class SaveGithubStepResponse extends $pb.GeneratedMessage {
  factory SaveGithubStepResponse({
    $core.int? nextStep,
  }) {
    final result = SaveGithubStepResponse._();
    if (nextStep != null) result.nextStep = nextStep;
    return result;
  }

  SaveGithubStepResponse._();

  factory SaveGithubStepResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveGithubStepResponse()..mergeFromBuffer(data, registry);
  factory SaveGithubStepResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveGithubStepResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveGithubStepResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SaveGithubStepResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'nextStep')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveGithubStepResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveGithubStepResponse copyWith(
          void Function(SaveGithubStepResponse) updates) =>
      super.copyWith((message) => updates(message as SaveGithubStepResponse))
          as SaveGithubStepResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveGithubStepResponse() / SaveGithubStepResponse.new instead')
  static SaveGithubStepResponse create() => SaveGithubStepResponse._();
  static $pb.GeneratedMessage $_createMessage() => SaveGithubStepResponse._();
  @$core.override
  SaveGithubStepResponse createEmptyInstance() => SaveGithubStepResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveGithubStepResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveGithubStepResponse>(
          SaveGithubStepResponse.$_createMessage);
  static SaveGithubStepResponse? _defaultInstance;

  /// The step to show next (1-6).
  @$pb.TagNumber(1)
  $core.int get nextStep => $_getIZ(0);
  @$pb.TagNumber(1)
  set nextStep($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNextStep() => $_has(0);
  @$pb.TagNumber(1)
  void clearNextStep() => $_clearField(1);
}

class SaveSkillsStepResponse extends $pb.GeneratedMessage {
  factory SaveSkillsStepResponse({
    $core.int? nextStep,
  }) {
    final result = SaveSkillsStepResponse._();
    if (nextStep != null) result.nextStep = nextStep;
    return result;
  }

  SaveSkillsStepResponse._();

  factory SaveSkillsStepResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveSkillsStepResponse()..mergeFromBuffer(data, registry);
  factory SaveSkillsStepResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveSkillsStepResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveSkillsStepResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SaveSkillsStepResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'nextStep')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveSkillsStepResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveSkillsStepResponse copyWith(
          void Function(SaveSkillsStepResponse) updates) =>
      super.copyWith((message) => updates(message as SaveSkillsStepResponse))
          as SaveSkillsStepResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveSkillsStepResponse() / SaveSkillsStepResponse.new instead')
  static SaveSkillsStepResponse create() => SaveSkillsStepResponse._();
  static $pb.GeneratedMessage $_createMessage() => SaveSkillsStepResponse._();
  @$core.override
  SaveSkillsStepResponse createEmptyInstance() => SaveSkillsStepResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveSkillsStepResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveSkillsStepResponse>(
          SaveSkillsStepResponse.$_createMessage);
  static SaveSkillsStepResponse? _defaultInstance;

  /// The step to show next (1-6).
  @$pb.TagNumber(1)
  $core.int get nextStep => $_getIZ(0);
  @$pb.TagNumber(1)
  set nextStep($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNextStep() => $_has(0);
  @$pb.TagNumber(1)
  void clearNextStep() => $_clearField(1);
}

class SaveLookingForStepResponse extends $pb.GeneratedMessage {
  factory SaveLookingForStepResponse({
    $core.int? nextStep,
  }) {
    final result = SaveLookingForStepResponse._();
    if (nextStep != null) result.nextStep = nextStep;
    return result;
  }

  SaveLookingForStepResponse._();

  factory SaveLookingForStepResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveLookingForStepResponse()..mergeFromBuffer(data, registry);
  factory SaveLookingForStepResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveLookingForStepResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveLookingForStepResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SaveLookingForStepResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'nextStep')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveLookingForStepResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveLookingForStepResponse copyWith(
          void Function(SaveLookingForStepResponse) updates) =>
      super.copyWith(
              (message) => updates(message as SaveLookingForStepResponse))
          as SaveLookingForStepResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveLookingForStepResponse() / SaveLookingForStepResponse.new instead')
  static SaveLookingForStepResponse create() => SaveLookingForStepResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SaveLookingForStepResponse._();
  @$core.override
  SaveLookingForStepResponse createEmptyInstance() =>
      SaveLookingForStepResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveLookingForStepResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveLookingForStepResponse>(
          SaveLookingForStepResponse.$_createMessage);
  static SaveLookingForStepResponse? _defaultInstance;

  /// The step to show next (1-6).
  @$pb.TagNumber(1)
  $core.int get nextStep => $_getIZ(0);
  @$pb.TagNumber(1)
  set nextStep($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNextStep() => $_has(0);
  @$pb.TagNumber(1)
  void clearNextStep() => $_clearField(1);
}

class CompleteOnboardingRequest extends $pb.GeneratedMessage {
  factory CompleteOnboardingRequest() => CompleteOnboardingRequest._();

  CompleteOnboardingRequest._();

  factory CompleteOnboardingRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompleteOnboardingRequest()..mergeFromBuffer(data, registry);
  factory CompleteOnboardingRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompleteOnboardingRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CompleteOnboardingRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: CompleteOnboardingRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompleteOnboardingRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompleteOnboardingRequest copyWith(
          void Function(CompleteOnboardingRequest) updates) =>
      super.copyWith((message) => updates(message as CompleteOnboardingRequest))
          as CompleteOnboardingRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CompleteOnboardingRequest() / CompleteOnboardingRequest.new instead')
  static CompleteOnboardingRequest create() => CompleteOnboardingRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CompleteOnboardingRequest._();
  @$core.override
  CompleteOnboardingRequest createEmptyInstance() =>
      CompleteOnboardingRequest._();
  @$core.pragma('dart2js:noInline')
  static CompleteOnboardingRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CompleteOnboardingRequest>(
          CompleteOnboardingRequest.$_createMessage);
  static CompleteOnboardingRequest? _defaultInstance;
}

class CompleteOnboardingResponse extends $pb.GeneratedMessage {
  factory CompleteOnboardingResponse({
    $core.bool? completed,
  }) {
    final result = CompleteOnboardingResponse._();
    if (completed != null) result.completed = completed;
    return result;
  }

  CompleteOnboardingResponse._();

  factory CompleteOnboardingResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompleteOnboardingResponse()..mergeFromBuffer(data, registry);
  factory CompleteOnboardingResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompleteOnboardingResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CompleteOnboardingResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: CompleteOnboardingResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'completed')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompleteOnboardingResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompleteOnboardingResponse copyWith(
          void Function(CompleteOnboardingResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CompleteOnboardingResponse))
          as CompleteOnboardingResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CompleteOnboardingResponse() / CompleteOnboardingResponse.new instead')
  static CompleteOnboardingResponse create() => CompleteOnboardingResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CompleteOnboardingResponse._();
  @$core.override
  CompleteOnboardingResponse createEmptyInstance() =>
      CompleteOnboardingResponse._();
  @$core.pragma('dart2js:noInline')
  static CompleteOnboardingResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CompleteOnboardingResponse>(
          CompleteOnboardingResponse.$_createMessage);
  static CompleteOnboardingResponse? _defaultInstance;

  /// False while username, university, department or batch is missing.
  @$pb.TagNumber(1)
  $core.bool get completed => $_getBF(0);
  @$pb.TagNumber(1)
  set completed($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCompleted() => $_has(0);
  @$pb.TagNumber(1)
  void clearCompleted() => $_clearField(1);
}

class ListFriendsRequest extends $pb.GeneratedMessage {
  factory ListFriendsRequest() => ListFriendsRequest._();

  ListFriendsRequest._();

  factory ListFriendsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListFriendsRequest()..mergeFromBuffer(data, registry);
  factory ListFriendsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListFriendsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListFriendsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ListFriendsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListFriendsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListFriendsRequest copyWith(void Function(ListFriendsRequest) updates) =>
      super.copyWith((message) => updates(message as ListFriendsRequest))
          as ListFriendsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListFriendsRequest() / ListFriendsRequest.new instead')
  static ListFriendsRequest create() => ListFriendsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListFriendsRequest._();
  @$core.override
  ListFriendsRequest createEmptyInstance() => ListFriendsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListFriendsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListFriendsRequest>(
          ListFriendsRequest.$_createMessage);
  static ListFriendsRequest? _defaultInstance;
}

class ListFriendsResponse_Friend extends $pb.GeneratedMessage {
  factory ListFriendsResponse_Friend({
    PersonCard? person,
    $core.String? since,
  }) {
    final result = ListFriendsResponse_Friend._();
    if (person != null) result.person = person;
    if (since != null) result.since = since;
    return result;
  }

  ListFriendsResponse_Friend._();

  factory ListFriendsResponse_Friend.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListFriendsResponse_Friend()..mergeFromBuffer(data, registry);
  factory ListFriendsResponse_Friend.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListFriendsResponse_Friend()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListFriendsResponse.Friend',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ListFriendsResponse_Friend.$_createMessage)
    ..aOM<PersonCard>(1, _omitFieldNames ? '' : 'person',
        subBuilder: PersonCard.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'since')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListFriendsResponse_Friend clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListFriendsResponse_Friend copyWith(
          void Function(ListFriendsResponse_Friend) updates) =>
      super.copyWith(
              (message) => updates(message as ListFriendsResponse_Friend))
          as ListFriendsResponse_Friend;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListFriendsResponse_Friend() / ListFriendsResponse_Friend.new instead')
  static ListFriendsResponse_Friend create() => ListFriendsResponse_Friend._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListFriendsResponse_Friend._();
  @$core.override
  ListFriendsResponse_Friend createEmptyInstance() =>
      ListFriendsResponse_Friend._();
  @$core.pragma('dart2js:noInline')
  static ListFriendsResponse_Friend getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListFriendsResponse_Friend>(
          ListFriendsResponse_Friend.$_createMessage);
  static ListFriendsResponse_Friend? _defaultInstance;

  @$pb.TagNumber(1)
  PersonCard get person => $_getN(0);
  @$pb.TagNumber(1)
  set person(PersonCard value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPerson() => $_has(0);
  @$pb.TagNumber(1)
  void clearPerson() => $_clearField(1);
  @$pb.TagNumber(1)
  PersonCard ensurePerson() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get since => $_getSZ(1);
  @$pb.TagNumber(2)
  set since($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSince() => $_has(1);
  @$pb.TagNumber(2)
  void clearSince() => $_clearField(2);
}

class ListFriendsResponse extends $pb.GeneratedMessage {
  factory ListFriendsResponse({
    $core.Iterable<ListFriendsResponse_Friend>? friends,
  }) {
    final result = ListFriendsResponse._();
    if (friends != null) result.friends.addAll(friends);
    return result;
  }

  ListFriendsResponse._();

  factory ListFriendsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListFriendsResponse()..mergeFromBuffer(data, registry);
  factory ListFriendsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListFriendsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListFriendsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ListFriendsResponse.$_createMessage)
    ..pPM<ListFriendsResponse_Friend>(1, _omitFieldNames ? '' : 'friends',
        subBuilder: ListFriendsResponse_Friend.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListFriendsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListFriendsResponse copyWith(void Function(ListFriendsResponse) updates) =>
      super.copyWith((message) => updates(message as ListFriendsResponse))
          as ListFriendsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListFriendsResponse() / ListFriendsResponse.new instead')
  static ListFriendsResponse create() => ListFriendsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListFriendsResponse._();
  @$core.override
  ListFriendsResponse createEmptyInstance() => ListFriendsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListFriendsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListFriendsResponse>(
          ListFriendsResponse.$_createMessage);
  static ListFriendsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ListFriendsResponse_Friend> get friends => $_getList(0);
}

class ListFriendRequestsRequest extends $pb.GeneratedMessage {
  factory ListFriendRequestsRequest() => ListFriendRequestsRequest._();

  ListFriendRequestsRequest._();

  factory ListFriendRequestsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListFriendRequestsRequest()..mergeFromBuffer(data, registry);
  factory ListFriendRequestsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListFriendRequestsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListFriendRequestsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ListFriendRequestsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListFriendRequestsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListFriendRequestsRequest copyWith(
          void Function(ListFriendRequestsRequest) updates) =>
      super.copyWith((message) => updates(message as ListFriendRequestsRequest))
          as ListFriendRequestsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListFriendRequestsRequest() / ListFriendRequestsRequest.new instead')
  static ListFriendRequestsRequest create() => ListFriendRequestsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListFriendRequestsRequest._();
  @$core.override
  ListFriendRequestsRequest createEmptyInstance() =>
      ListFriendRequestsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListFriendRequestsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListFriendRequestsRequest>(
          ListFriendRequestsRequest.$_createMessage);
  static ListFriendRequestsRequest? _defaultInstance;
}

class ListFriendRequestsResponse_Request extends $pb.GeneratedMessage {
  factory ListFriendRequestsResponse_Request({
    $core.String? id,
    $core.String? direction,
    PersonCard? person,
    $core.String? createdAt,
  }) {
    final result = ListFriendRequestsResponse_Request._();
    if (id != null) result.id = id;
    if (direction != null) result.direction = direction;
    if (person != null) result.person = person;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  ListFriendRequestsResponse_Request._();

  factory ListFriendRequestsResponse_Request.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListFriendRequestsResponse_Request()..mergeFromBuffer(data, registry);
  factory ListFriendRequestsResponse_Request.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListFriendRequestsResponse_Request()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListFriendRequestsResponse.Request',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ListFriendRequestsResponse_Request.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'direction')
    ..aOM<PersonCard>(3, _omitFieldNames ? '' : 'person',
        subBuilder: PersonCard.$_createMessage)
    ..aOS(4, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListFriendRequestsResponse_Request clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListFriendRequestsResponse_Request copyWith(
          void Function(ListFriendRequestsResponse_Request) updates) =>
      super.copyWith((message) =>
              updates(message as ListFriendRequestsResponse_Request))
          as ListFriendRequestsResponse_Request;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListFriendRequestsResponse_Request() / ListFriendRequestsResponse_Request.new instead')
  static ListFriendRequestsResponse_Request create() =>
      ListFriendRequestsResponse_Request._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListFriendRequestsResponse_Request._();
  @$core.override
  ListFriendRequestsResponse_Request createEmptyInstance() =>
      ListFriendRequestsResponse_Request._();
  @$core.pragma('dart2js:noInline')
  static ListFriendRequestsResponse_Request getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListFriendRequestsResponse_Request>(
          ListFriendRequestsResponse_Request.$_createMessage);
  static ListFriendRequestsResponse_Request? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// received or sent.
  @$pb.TagNumber(2)
  $core.String get direction => $_getSZ(1);
  @$pb.TagNumber(2)
  set direction($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDirection() => $_has(1);
  @$pb.TagNumber(2)
  void clearDirection() => $_clearField(2);

  @$pb.TagNumber(3)
  PersonCard get person => $_getN(2);
  @$pb.TagNumber(3)
  set person(PersonCard value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasPerson() => $_has(2);
  @$pb.TagNumber(3)
  void clearPerson() => $_clearField(3);
  @$pb.TagNumber(3)
  PersonCard ensurePerson() => $_ensure(2);

  @$pb.TagNumber(4)
  $core.String get createdAt => $_getSZ(3);
  @$pb.TagNumber(4)
  set createdAt($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCreatedAt() => $_has(3);
  @$pb.TagNumber(4)
  void clearCreatedAt() => $_clearField(4);
}

class ListFriendRequestsResponse extends $pb.GeneratedMessage {
  factory ListFriendRequestsResponse({
    $core.Iterable<ListFriendRequestsResponse_Request>? requests,
  }) {
    final result = ListFriendRequestsResponse._();
    if (requests != null) result.requests.addAll(requests);
    return result;
  }

  ListFriendRequestsResponse._();

  factory ListFriendRequestsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListFriendRequestsResponse()..mergeFromBuffer(data, registry);
  factory ListFriendRequestsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListFriendRequestsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListFriendRequestsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ListFriendRequestsResponse.$_createMessage)
    ..pPM<ListFriendRequestsResponse_Request>(
        1, _omitFieldNames ? '' : 'requests',
        subBuilder: ListFriendRequestsResponse_Request.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListFriendRequestsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListFriendRequestsResponse copyWith(
          void Function(ListFriendRequestsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListFriendRequestsResponse))
          as ListFriendRequestsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListFriendRequestsResponse() / ListFriendRequestsResponse.new instead')
  static ListFriendRequestsResponse create() => ListFriendRequestsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListFriendRequestsResponse._();
  @$core.override
  ListFriendRequestsResponse createEmptyInstance() =>
      ListFriendRequestsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListFriendRequestsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListFriendRequestsResponse>(
          ListFriendRequestsResponse.$_createMessage);
  static ListFriendRequestsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ListFriendRequestsResponse_Request> get requests => $_getList(0);
}

class ListBlocksRequest extends $pb.GeneratedMessage {
  factory ListBlocksRequest() => ListBlocksRequest._();

  ListBlocksRequest._();

  factory ListBlocksRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBlocksRequest()..mergeFromBuffer(data, registry);
  factory ListBlocksRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBlocksRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListBlocksRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ListBlocksRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBlocksRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBlocksRequest copyWith(void Function(ListBlocksRequest) updates) =>
      super.copyWith((message) => updates(message as ListBlocksRequest))
          as ListBlocksRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListBlocksRequest() / ListBlocksRequest.new instead')
  static ListBlocksRequest create() => ListBlocksRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListBlocksRequest._();
  @$core.override
  ListBlocksRequest createEmptyInstance() => ListBlocksRequest._();
  @$core.pragma('dart2js:noInline')
  static ListBlocksRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListBlocksRequest>(
          ListBlocksRequest.$_createMessage);
  static ListBlocksRequest? _defaultInstance;
}

class ListBlocksResponse_Blocked extends $pb.GeneratedMessage {
  factory ListBlocksResponse_Blocked({
    $core.String? username,
    $core.String? fullName,
    $core.String? createdAt,
  }) {
    final result = ListBlocksResponse_Blocked._();
    if (username != null) result.username = username;
    if (fullName != null) result.fullName = fullName;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  ListBlocksResponse_Blocked._();

  factory ListBlocksResponse_Blocked.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBlocksResponse_Blocked()..mergeFromBuffer(data, registry);
  factory ListBlocksResponse_Blocked.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBlocksResponse_Blocked()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListBlocksResponse.Blocked',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ListBlocksResponse_Blocked.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..aOS(2, _omitFieldNames ? '' : 'fullName')
    ..aOS(3, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBlocksResponse_Blocked clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBlocksResponse_Blocked copyWith(
          void Function(ListBlocksResponse_Blocked) updates) =>
      super.copyWith(
              (message) => updates(message as ListBlocksResponse_Blocked))
          as ListBlocksResponse_Blocked;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListBlocksResponse_Blocked() / ListBlocksResponse_Blocked.new instead')
  static ListBlocksResponse_Blocked create() => ListBlocksResponse_Blocked._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListBlocksResponse_Blocked._();
  @$core.override
  ListBlocksResponse_Blocked createEmptyInstance() =>
      ListBlocksResponse_Blocked._();
  @$core.pragma('dart2js:noInline')
  static ListBlocksResponse_Blocked getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListBlocksResponse_Blocked>(
          ListBlocksResponse_Blocked.$_createMessage);
  static ListBlocksResponse_Blocked? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get fullName => $_getSZ(1);
  @$pb.TagNumber(2)
  set fullName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFullName() => $_has(1);
  @$pb.TagNumber(2)
  void clearFullName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get createdAt => $_getSZ(2);
  @$pb.TagNumber(3)
  set createdAt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCreatedAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearCreatedAt() => $_clearField(3);
}

class ListBlocksResponse extends $pb.GeneratedMessage {
  factory ListBlocksResponse({
    $core.Iterable<ListBlocksResponse_Blocked>? blocked,
  }) {
    final result = ListBlocksResponse._();
    if (blocked != null) result.blocked.addAll(blocked);
    return result;
  }

  ListBlocksResponse._();

  factory ListBlocksResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBlocksResponse()..mergeFromBuffer(data, registry);
  factory ListBlocksResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListBlocksResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListBlocksResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ListBlocksResponse.$_createMessage)
    ..pPM<ListBlocksResponse_Blocked>(1, _omitFieldNames ? '' : 'blocked',
        subBuilder: ListBlocksResponse_Blocked.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBlocksResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBlocksResponse copyWith(void Function(ListBlocksResponse) updates) =>
      super.copyWith((message) => updates(message as ListBlocksResponse))
          as ListBlocksResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListBlocksResponse() / ListBlocksResponse.new instead')
  static ListBlocksResponse create() => ListBlocksResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListBlocksResponse._();
  @$core.override
  ListBlocksResponse createEmptyInstance() => ListBlocksResponse._();
  @$core.pragma('dart2js:noInline')
  static ListBlocksResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListBlocksResponse>(
          ListBlocksResponse.$_createMessage);
  static ListBlocksResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ListBlocksResponse_Blocked> get blocked => $_getList(0);
}

class ListMutesRequest extends $pb.GeneratedMessage {
  factory ListMutesRequest() => ListMutesRequest._();

  ListMutesRequest._();

  factory ListMutesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListMutesRequest()..mergeFromBuffer(data, registry);
  factory ListMutesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListMutesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListMutesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ListMutesRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMutesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMutesRequest copyWith(void Function(ListMutesRequest) updates) =>
      super.copyWith((message) => updates(message as ListMutesRequest))
          as ListMutesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListMutesRequest() / ListMutesRequest.new instead')
  static ListMutesRequest create() => ListMutesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListMutesRequest._();
  @$core.override
  ListMutesRequest createEmptyInstance() => ListMutesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListMutesRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListMutesRequest>(
          ListMutesRequest.$_createMessage);
  static ListMutesRequest? _defaultInstance;
}

class ListMutesResponse_Muted extends $pb.GeneratedMessage {
  factory ListMutesResponse_Muted({
    $core.String? username,
    $core.String? fullName,
    $core.String? createdAt,
  }) {
    final result = ListMutesResponse_Muted._();
    if (username != null) result.username = username;
    if (fullName != null) result.fullName = fullName;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  ListMutesResponse_Muted._();

  factory ListMutesResponse_Muted.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListMutesResponse_Muted()..mergeFromBuffer(data, registry);
  factory ListMutesResponse_Muted.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListMutesResponse_Muted()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListMutesResponse.Muted',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ListMutesResponse_Muted.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..aOS(2, _omitFieldNames ? '' : 'fullName')
    ..aOS(3, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMutesResponse_Muted clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMutesResponse_Muted copyWith(
          void Function(ListMutesResponse_Muted) updates) =>
      super.copyWith((message) => updates(message as ListMutesResponse_Muted))
          as ListMutesResponse_Muted;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListMutesResponse_Muted() / ListMutesResponse_Muted.new instead')
  static ListMutesResponse_Muted create() => ListMutesResponse_Muted._();
  static $pb.GeneratedMessage $_createMessage() => ListMutesResponse_Muted._();
  @$core.override
  ListMutesResponse_Muted createEmptyInstance() => ListMutesResponse_Muted._();
  @$core.pragma('dart2js:noInline')
  static ListMutesResponse_Muted getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListMutesResponse_Muted>(
          ListMutesResponse_Muted.$_createMessage);
  static ListMutesResponse_Muted? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get fullName => $_getSZ(1);
  @$pb.TagNumber(2)
  set fullName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFullName() => $_has(1);
  @$pb.TagNumber(2)
  void clearFullName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get createdAt => $_getSZ(2);
  @$pb.TagNumber(3)
  set createdAt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCreatedAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearCreatedAt() => $_clearField(3);
}

class ListMutesResponse extends $pb.GeneratedMessage {
  factory ListMutesResponse({
    $core.Iterable<ListMutesResponse_Muted>? muted,
  }) {
    final result = ListMutesResponse._();
    if (muted != null) result.muted.addAll(muted);
    return result;
  }

  ListMutesResponse._();

  factory ListMutesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListMutesResponse()..mergeFromBuffer(data, registry);
  factory ListMutesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListMutesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListMutesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ListMutesResponse.$_createMessage)
    ..pPM<ListMutesResponse_Muted>(1, _omitFieldNames ? '' : 'muted',
        subBuilder: ListMutesResponse_Muted.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMutesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMutesResponse copyWith(void Function(ListMutesResponse) updates) =>
      super.copyWith((message) => updates(message as ListMutesResponse))
          as ListMutesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListMutesResponse() / ListMutesResponse.new instead')
  static ListMutesResponse create() => ListMutesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListMutesResponse._();
  @$core.override
  ListMutesResponse createEmptyInstance() => ListMutesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListMutesResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListMutesResponse>(
          ListMutesResponse.$_createMessage);
  static ListMutesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ListMutesResponse_Muted> get muted => $_getList(0);
}

class FriendshipStateRequest extends $pb.GeneratedMessage {
  factory FriendshipStateRequest({
    $core.String? username,
  }) {
    final result = FriendshipStateRequest._();
    if (username != null) result.username = username;
    return result;
  }

  FriendshipStateRequest._();

  factory FriendshipStateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FriendshipStateRequest()..mergeFromBuffer(data, registry);
  factory FriendshipStateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FriendshipStateRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FriendshipStateRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: FriendshipStateRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FriendshipStateRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FriendshipStateRequest copyWith(
          void Function(FriendshipStateRequest) updates) =>
      super.copyWith((message) => updates(message as FriendshipStateRequest))
          as FriendshipStateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FriendshipStateRequest() / FriendshipStateRequest.new instead')
  static FriendshipStateRequest create() => FriendshipStateRequest._();
  static $pb.GeneratedMessage $_createMessage() => FriendshipStateRequest._();
  @$core.override
  FriendshipStateRequest createEmptyInstance() => FriendshipStateRequest._();
  @$core.pragma('dart2js:noInline')
  static FriendshipStateRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FriendshipStateRequest>(
          FriendshipStateRequest.$_createMessage);
  static FriendshipStateRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);
}

class FriendshipStateResponse extends $pb.GeneratedMessage {
  factory FriendshipStateResponse({
    $core.String? state,
    $core.String? requestId,
  }) {
    final result = FriendshipStateResponse._();
    if (state != null) result.state = state;
    if (requestId != null) result.requestId = requestId;
    return result;
  }

  FriendshipStateResponse._();

  factory FriendshipStateResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FriendshipStateResponse()..mergeFromBuffer(data, registry);
  factory FriendshipStateResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FriendshipStateResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FriendshipStateResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: FriendshipStateResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'state')
    ..aOS(2, _omitFieldNames ? '' : 'requestId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FriendshipStateResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FriendshipStateResponse copyWith(
          void Function(FriendshipStateResponse) updates) =>
      super.copyWith((message) => updates(message as FriendshipStateResponse))
          as FriendshipStateResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FriendshipStateResponse() / FriendshipStateResponse.new instead')
  static FriendshipStateResponse create() => FriendshipStateResponse._();
  static $pb.GeneratedMessage $_createMessage() => FriendshipStateResponse._();
  @$core.override
  FriendshipStateResponse createEmptyInstance() => FriendshipStateResponse._();
  @$core.pragma('dart2js:noInline')
  static FriendshipStateResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FriendshipStateResponse>(
          FriendshipStateResponse.$_createMessage);
  static FriendshipStateResponse? _defaultInstance;

  /// self, friends, sent, received, blocked or none; empty when not found (or they blocked the viewer).
  @$pb.TagNumber(1)
  $core.String get state => $_getSZ(0);
  @$pb.TagNumber(1)
  set state($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasState() => $_has(0);
  @$pb.TagNumber(1)
  void clearState() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get requestId => $_getSZ(1);
  @$pb.TagNumber(2)
  set requestId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRequestId() => $_has(1);
  @$pb.TagNumber(2)
  void clearRequestId() => $_clearField(2);
}

class PendingFriendRequestCountRequest extends $pb.GeneratedMessage {
  factory PendingFriendRequestCountRequest() =>
      PendingFriendRequestCountRequest._();

  PendingFriendRequestCountRequest._();

  factory PendingFriendRequestCountRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PendingFriendRequestCountRequest()..mergeFromBuffer(data, registry);
  factory PendingFriendRequestCountRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PendingFriendRequestCountRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PendingFriendRequestCountRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: PendingFriendRequestCountRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PendingFriendRequestCountRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PendingFriendRequestCountRequest copyWith(
          void Function(PendingFriendRequestCountRequest) updates) =>
      super.copyWith(
              (message) => updates(message as PendingFriendRequestCountRequest))
          as PendingFriendRequestCountRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PendingFriendRequestCountRequest() / PendingFriendRequestCountRequest.new instead')
  static PendingFriendRequestCountRequest create() =>
      PendingFriendRequestCountRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      PendingFriendRequestCountRequest._();
  @$core.override
  PendingFriendRequestCountRequest createEmptyInstance() =>
      PendingFriendRequestCountRequest._();
  @$core.pragma('dart2js:noInline')
  static PendingFriendRequestCountRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PendingFriendRequestCountRequest>(
          PendingFriendRequestCountRequest.$_createMessage);
  static PendingFriendRequestCountRequest? _defaultInstance;
}

class PendingFriendRequestCountResponse extends $pb.GeneratedMessage {
  factory PendingFriendRequestCountResponse({
    $core.int? count,
  }) {
    final result = PendingFriendRequestCountResponse._();
    if (count != null) result.count = count;
    return result;
  }

  PendingFriendRequestCountResponse._();

  factory PendingFriendRequestCountResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PendingFriendRequestCountResponse()..mergeFromBuffer(data, registry);
  factory PendingFriendRequestCountResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PendingFriendRequestCountResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PendingFriendRequestCountResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: PendingFriendRequestCountResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'count')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PendingFriendRequestCountResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PendingFriendRequestCountResponse copyWith(
          void Function(PendingFriendRequestCountResponse) updates) =>
      super.copyWith((message) =>
              updates(message as PendingFriendRequestCountResponse))
          as PendingFriendRequestCountResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PendingFriendRequestCountResponse() / PendingFriendRequestCountResponse.new instead')
  static PendingFriendRequestCountResponse create() =>
      PendingFriendRequestCountResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      PendingFriendRequestCountResponse._();
  @$core.override
  PendingFriendRequestCountResponse createEmptyInstance() =>
      PendingFriendRequestCountResponse._();
  @$core.pragma('dart2js:noInline')
  static PendingFriendRequestCountResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PendingFriendRequestCountResponse>(
          PendingFriendRequestCountResponse.$_createMessage);
  static PendingFriendRequestCountResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get count => $_getIZ(0);
  @$pb.TagNumber(1)
  set count($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCount() => $_has(0);
  @$pb.TagNumber(1)
  void clearCount() => $_clearField(1);
}

class SendFriendRequestRequest extends $pb.GeneratedMessage {
  factory SendFriendRequestRequest({
    $core.String? username,
  }) {
    final result = SendFriendRequestRequest._();
    if (username != null) result.username = username;
    return result;
  }

  SendFriendRequestRequest._();

  factory SendFriendRequestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendFriendRequestRequest()..mergeFromBuffer(data, registry);
  factory SendFriendRequestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendFriendRequestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendFriendRequestRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SendFriendRequestRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendFriendRequestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendFriendRequestRequest copyWith(
          void Function(SendFriendRequestRequest) updates) =>
      super.copyWith((message) => updates(message as SendFriendRequestRequest))
          as SendFriendRequestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SendFriendRequestRequest() / SendFriendRequestRequest.new instead')
  static SendFriendRequestRequest create() => SendFriendRequestRequest._();
  static $pb.GeneratedMessage $_createMessage() => SendFriendRequestRequest._();
  @$core.override
  SendFriendRequestRequest createEmptyInstance() =>
      SendFriendRequestRequest._();
  @$core.pragma('dart2js:noInline')
  static SendFriendRequestRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SendFriendRequestRequest>(
          SendFriendRequestRequest.$_createMessage);
  static SendFriendRequestRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);
}

class SendFriendRequestResponse extends $pb.GeneratedMessage {
  factory SendFriendRequestResponse({
    $core.String? requestId,
    $core.String? status,
  }) {
    final result = SendFriendRequestResponse._();
    if (requestId != null) result.requestId = requestId;
    if (status != null) result.status = status;
    return result;
  }

  SendFriendRequestResponse._();

  factory SendFriendRequestResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendFriendRequestResponse()..mergeFromBuffer(data, registry);
  factory SendFriendRequestResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendFriendRequestResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendFriendRequestResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SendFriendRequestResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'requestId')
    ..aOS(2, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendFriendRequestResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendFriendRequestResponse copyWith(
          void Function(SendFriendRequestResponse) updates) =>
      super.copyWith((message) => updates(message as SendFriendRequestResponse))
          as SendFriendRequestResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SendFriendRequestResponse() / SendFriendRequestResponse.new instead')
  static SendFriendRequestResponse create() => SendFriendRequestResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SendFriendRequestResponse._();
  @$core.override
  SendFriendRequestResponse createEmptyInstance() =>
      SendFriendRequestResponse._();
  @$core.pragma('dart2js:noInline')
  static SendFriendRequestResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SendFriendRequestResponse>(
          SendFriendRequestResponse.$_createMessage);
  static SendFriendRequestResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get requestId => $_getSZ(0);
  @$pb.TagNumber(1)
  set requestId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRequestId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRequestId() => $_clearField(1);

  /// pending, or accepted when they had already asked.
  @$pb.TagNumber(2)
  $core.String get status => $_getSZ(1);
  @$pb.TagNumber(2)
  set status($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatus() => $_clearField(2);
}

class RespondFriendRequestRequest extends $pb.GeneratedMessage {
  factory RespondFriendRequestRequest({
    $core.String? requestId,
    $core.bool? accept,
  }) {
    final result = RespondFriendRequestRequest._();
    if (requestId != null) result.requestId = requestId;
    if (accept != null) result.accept = accept;
    return result;
  }

  RespondFriendRequestRequest._();

  factory RespondFriendRequestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondFriendRequestRequest()..mergeFromBuffer(data, registry);
  factory RespondFriendRequestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondFriendRequestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RespondFriendRequestRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: RespondFriendRequestRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'requestId')
    ..aOB(2, _omitFieldNames ? '' : 'accept')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondFriendRequestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondFriendRequestRequest copyWith(
          void Function(RespondFriendRequestRequest) updates) =>
      super.copyWith(
              (message) => updates(message as RespondFriendRequestRequest))
          as RespondFriendRequestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RespondFriendRequestRequest() / RespondFriendRequestRequest.new instead')
  static RespondFriendRequestRequest create() =>
      RespondFriendRequestRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      RespondFriendRequestRequest._();
  @$core.override
  RespondFriendRequestRequest createEmptyInstance() =>
      RespondFriendRequestRequest._();
  @$core.pragma('dart2js:noInline')
  static RespondFriendRequestRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RespondFriendRequestRequest>(
          RespondFriendRequestRequest.$_createMessage);
  static RespondFriendRequestRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get requestId => $_getSZ(0);
  @$pb.TagNumber(1)
  set requestId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRequestId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRequestId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get accept => $_getBF(1);
  @$pb.TagNumber(2)
  set accept($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAccept() => $_has(1);
  @$pb.TagNumber(2)
  void clearAccept() => $_clearField(2);
}

class RespondFriendRequestResponse extends $pb.GeneratedMessage {
  factory RespondFriendRequestResponse() => RespondFriendRequestResponse._();

  RespondFriendRequestResponse._();

  factory RespondFriendRequestResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondFriendRequestResponse()..mergeFromBuffer(data, registry);
  factory RespondFriendRequestResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondFriendRequestResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RespondFriendRequestResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: RespondFriendRequestResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondFriendRequestResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondFriendRequestResponse copyWith(
          void Function(RespondFriendRequestResponse) updates) =>
      super.copyWith(
              (message) => updates(message as RespondFriendRequestResponse))
          as RespondFriendRequestResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RespondFriendRequestResponse() / RespondFriendRequestResponse.new instead')
  static RespondFriendRequestResponse create() =>
      RespondFriendRequestResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RespondFriendRequestResponse._();
  @$core.override
  RespondFriendRequestResponse createEmptyInstance() =>
      RespondFriendRequestResponse._();
  @$core.pragma('dart2js:noInline')
  static RespondFriendRequestResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RespondFriendRequestResponse>(
          RespondFriendRequestResponse.$_createMessage);
  static RespondFriendRequestResponse? _defaultInstance;
}

class CancelFriendRequestRequest extends $pb.GeneratedMessage {
  factory CancelFriendRequestRequest({
    $core.String? requestId,
  }) {
    final result = CancelFriendRequestRequest._();
    if (requestId != null) result.requestId = requestId;
    return result;
  }

  CancelFriendRequestRequest._();

  factory CancelFriendRequestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelFriendRequestRequest()..mergeFromBuffer(data, registry);
  factory CancelFriendRequestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelFriendRequestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelFriendRequestRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: CancelFriendRequestRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'requestId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelFriendRequestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelFriendRequestRequest copyWith(
          void Function(CancelFriendRequestRequest) updates) =>
      super.copyWith(
              (message) => updates(message as CancelFriendRequestRequest))
          as CancelFriendRequestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CancelFriendRequestRequest() / CancelFriendRequestRequest.new instead')
  static CancelFriendRequestRequest create() => CancelFriendRequestRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CancelFriendRequestRequest._();
  @$core.override
  CancelFriendRequestRequest createEmptyInstance() =>
      CancelFriendRequestRequest._();
  @$core.pragma('dart2js:noInline')
  static CancelFriendRequestRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelFriendRequestRequest>(
          CancelFriendRequestRequest.$_createMessage);
  static CancelFriendRequestRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get requestId => $_getSZ(0);
  @$pb.TagNumber(1)
  set requestId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRequestId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRequestId() => $_clearField(1);
}

class CancelFriendRequestResponse extends $pb.GeneratedMessage {
  factory CancelFriendRequestResponse() => CancelFriendRequestResponse._();

  CancelFriendRequestResponse._();

  factory CancelFriendRequestResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelFriendRequestResponse()..mergeFromBuffer(data, registry);
  factory CancelFriendRequestResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelFriendRequestResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelFriendRequestResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: CancelFriendRequestResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelFriendRequestResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelFriendRequestResponse copyWith(
          void Function(CancelFriendRequestResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CancelFriendRequestResponse))
          as CancelFriendRequestResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CancelFriendRequestResponse() / CancelFriendRequestResponse.new instead')
  static CancelFriendRequestResponse create() =>
      CancelFriendRequestResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CancelFriendRequestResponse._();
  @$core.override
  CancelFriendRequestResponse createEmptyInstance() =>
      CancelFriendRequestResponse._();
  @$core.pragma('dart2js:noInline')
  static CancelFriendRequestResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelFriendRequestResponse>(
          CancelFriendRequestResponse.$_createMessage);
  static CancelFriendRequestResponse? _defaultInstance;
}

class MarkFriendRequestsSeenRequest extends $pb.GeneratedMessage {
  factory MarkFriendRequestsSeenRequest() => MarkFriendRequestsSeenRequest._();

  MarkFriendRequestsSeenRequest._();

  factory MarkFriendRequestsSeenRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkFriendRequestsSeenRequest()..mergeFromBuffer(data, registry);
  factory MarkFriendRequestsSeenRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkFriendRequestsSeenRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkFriendRequestsSeenRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: MarkFriendRequestsSeenRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkFriendRequestsSeenRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkFriendRequestsSeenRequest copyWith(
          void Function(MarkFriendRequestsSeenRequest) updates) =>
      super.copyWith(
              (message) => updates(message as MarkFriendRequestsSeenRequest))
          as MarkFriendRequestsSeenRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MarkFriendRequestsSeenRequest() / MarkFriendRequestsSeenRequest.new instead')
  static MarkFriendRequestsSeenRequest create() =>
      MarkFriendRequestsSeenRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      MarkFriendRequestsSeenRequest._();
  @$core.override
  MarkFriendRequestsSeenRequest createEmptyInstance() =>
      MarkFriendRequestsSeenRequest._();
  @$core.pragma('dart2js:noInline')
  static MarkFriendRequestsSeenRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MarkFriendRequestsSeenRequest>(
          MarkFriendRequestsSeenRequest.$_createMessage);
  static MarkFriendRequestsSeenRequest? _defaultInstance;
}

class MarkFriendRequestsSeenResponse extends $pb.GeneratedMessage {
  factory MarkFriendRequestsSeenResponse() =>
      MarkFriendRequestsSeenResponse._();

  MarkFriendRequestsSeenResponse._();

  factory MarkFriendRequestsSeenResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkFriendRequestsSeenResponse()..mergeFromBuffer(data, registry);
  factory MarkFriendRequestsSeenResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkFriendRequestsSeenResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkFriendRequestsSeenResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: MarkFriendRequestsSeenResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkFriendRequestsSeenResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkFriendRequestsSeenResponse copyWith(
          void Function(MarkFriendRequestsSeenResponse) updates) =>
      super.copyWith(
              (message) => updates(message as MarkFriendRequestsSeenResponse))
          as MarkFriendRequestsSeenResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MarkFriendRequestsSeenResponse() / MarkFriendRequestsSeenResponse.new instead')
  static MarkFriendRequestsSeenResponse create() =>
      MarkFriendRequestsSeenResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      MarkFriendRequestsSeenResponse._();
  @$core.override
  MarkFriendRequestsSeenResponse createEmptyInstance() =>
      MarkFriendRequestsSeenResponse._();
  @$core.pragma('dart2js:noInline')
  static MarkFriendRequestsSeenResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MarkFriendRequestsSeenResponse>(
          MarkFriendRequestsSeenResponse.$_createMessage);
  static MarkFriendRequestsSeenResponse? _defaultInstance;
}

class UnfriendRequest extends $pb.GeneratedMessage {
  factory UnfriendRequest({
    $core.String? username,
  }) {
    final result = UnfriendRequest._();
    if (username != null) result.username = username;
    return result;
  }

  UnfriendRequest._();

  factory UnfriendRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnfriendRequest()..mergeFromBuffer(data, registry);
  factory UnfriendRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnfriendRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UnfriendRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: UnfriendRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnfriendRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnfriendRequest copyWith(void Function(UnfriendRequest) updates) =>
      super.copyWith((message) => updates(message as UnfriendRequest))
          as UnfriendRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UnfriendRequest() / UnfriendRequest.new instead')
  static UnfriendRequest create() => UnfriendRequest._();
  static $pb.GeneratedMessage $_createMessage() => UnfriendRequest._();
  @$core.override
  UnfriendRequest createEmptyInstance() => UnfriendRequest._();
  @$core.pragma('dart2js:noInline')
  static UnfriendRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UnfriendRequest>(
          UnfriendRequest.$_createMessage);
  static UnfriendRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);
}

class UnfriendResponse extends $pb.GeneratedMessage {
  factory UnfriendResponse() => UnfriendResponse._();

  UnfriendResponse._();

  factory UnfriendResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnfriendResponse()..mergeFromBuffer(data, registry);
  factory UnfriendResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnfriendResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UnfriendResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: UnfriendResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnfriendResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnfriendResponse copyWith(void Function(UnfriendResponse) updates) =>
      super.copyWith((message) => updates(message as UnfriendResponse))
          as UnfriendResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UnfriendResponse() / UnfriendResponse.new instead')
  static UnfriendResponse create() => UnfriendResponse._();
  static $pb.GeneratedMessage $_createMessage() => UnfriendResponse._();
  @$core.override
  UnfriendResponse createEmptyInstance() => UnfriendResponse._();
  @$core.pragma('dart2js:noInline')
  static UnfriendResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UnfriendResponse>(
          UnfriendResponse.$_createMessage);
  static UnfriendResponse? _defaultInstance;
}

class BlockUserRequest extends $pb.GeneratedMessage {
  factory BlockUserRequest({
    $core.String? username,
  }) {
    final result = BlockUserRequest._();
    if (username != null) result.username = username;
    return result;
  }

  BlockUserRequest._();

  factory BlockUserRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BlockUserRequest()..mergeFromBuffer(data, registry);
  factory BlockUserRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BlockUserRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BlockUserRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: BlockUserRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BlockUserRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BlockUserRequest copyWith(void Function(BlockUserRequest) updates) =>
      super.copyWith((message) => updates(message as BlockUserRequest))
          as BlockUserRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BlockUserRequest() / BlockUserRequest.new instead')
  static BlockUserRequest create() => BlockUserRequest._();
  static $pb.GeneratedMessage $_createMessage() => BlockUserRequest._();
  @$core.override
  BlockUserRequest createEmptyInstance() => BlockUserRequest._();
  @$core.pragma('dart2js:noInline')
  static BlockUserRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BlockUserRequest>(
          BlockUserRequest.$_createMessage);
  static BlockUserRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);
}

class BlockUserResponse extends $pb.GeneratedMessage {
  factory BlockUserResponse() => BlockUserResponse._();

  BlockUserResponse._();

  factory BlockUserResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BlockUserResponse()..mergeFromBuffer(data, registry);
  factory BlockUserResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BlockUserResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BlockUserResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: BlockUserResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BlockUserResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BlockUserResponse copyWith(void Function(BlockUserResponse) updates) =>
      super.copyWith((message) => updates(message as BlockUserResponse))
          as BlockUserResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BlockUserResponse() / BlockUserResponse.new instead')
  static BlockUserResponse create() => BlockUserResponse._();
  static $pb.GeneratedMessage $_createMessage() => BlockUserResponse._();
  @$core.override
  BlockUserResponse createEmptyInstance() => BlockUserResponse._();
  @$core.pragma('dart2js:noInline')
  static BlockUserResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BlockUserResponse>(
          BlockUserResponse.$_createMessage);
  static BlockUserResponse? _defaultInstance;
}

class UnblockUserRequest extends $pb.GeneratedMessage {
  factory UnblockUserRequest({
    $core.String? username,
  }) {
    final result = UnblockUserRequest._();
    if (username != null) result.username = username;
    return result;
  }

  UnblockUserRequest._();

  factory UnblockUserRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnblockUserRequest()..mergeFromBuffer(data, registry);
  factory UnblockUserRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnblockUserRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UnblockUserRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: UnblockUserRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnblockUserRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnblockUserRequest copyWith(void Function(UnblockUserRequest) updates) =>
      super.copyWith((message) => updates(message as UnblockUserRequest))
          as UnblockUserRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UnblockUserRequest() / UnblockUserRequest.new instead')
  static UnblockUserRequest create() => UnblockUserRequest._();
  static $pb.GeneratedMessage $_createMessage() => UnblockUserRequest._();
  @$core.override
  UnblockUserRequest createEmptyInstance() => UnblockUserRequest._();
  @$core.pragma('dart2js:noInline')
  static UnblockUserRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UnblockUserRequest>(
          UnblockUserRequest.$_createMessage);
  static UnblockUserRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);
}

class UnblockUserResponse extends $pb.GeneratedMessage {
  factory UnblockUserResponse() => UnblockUserResponse._();

  UnblockUserResponse._();

  factory UnblockUserResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnblockUserResponse()..mergeFromBuffer(data, registry);
  factory UnblockUserResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnblockUserResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UnblockUserResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: UnblockUserResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnblockUserResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnblockUserResponse copyWith(void Function(UnblockUserResponse) updates) =>
      super.copyWith((message) => updates(message as UnblockUserResponse))
          as UnblockUserResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use UnblockUserResponse() / UnblockUserResponse.new instead')
  static UnblockUserResponse create() => UnblockUserResponse._();
  static $pb.GeneratedMessage $_createMessage() => UnblockUserResponse._();
  @$core.override
  UnblockUserResponse createEmptyInstance() => UnblockUserResponse._();
  @$core.pragma('dart2js:noInline')
  static UnblockUserResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UnblockUserResponse>(
          UnblockUserResponse.$_createMessage);
  static UnblockUserResponse? _defaultInstance;
}

class MuteUserRequest extends $pb.GeneratedMessage {
  factory MuteUserRequest({
    $core.String? username,
    $core.bool? mute,
  }) {
    final result = MuteUserRequest._();
    if (username != null) result.username = username;
    if (mute != null) result.mute = mute;
    return result;
  }

  MuteUserRequest._();

  factory MuteUserRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MuteUserRequest()..mergeFromBuffer(data, registry);
  factory MuteUserRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MuteUserRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MuteUserRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: MuteUserRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..aOB(2, _omitFieldNames ? '' : 'mute')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MuteUserRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MuteUserRequest copyWith(void Function(MuteUserRequest) updates) =>
      super.copyWith((message) => updates(message as MuteUserRequest))
          as MuteUserRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MuteUserRequest() / MuteUserRequest.new instead')
  static MuteUserRequest create() => MuteUserRequest._();
  static $pb.GeneratedMessage $_createMessage() => MuteUserRequest._();
  @$core.override
  MuteUserRequest createEmptyInstance() => MuteUserRequest._();
  @$core.pragma('dart2js:noInline')
  static MuteUserRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MuteUserRequest>(
          MuteUserRequest.$_createMessage);
  static MuteUserRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);

  /// False unmutes.
  @$pb.TagNumber(2)
  $core.bool get mute => $_getBF(1);
  @$pb.TagNumber(2)
  set mute($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMute() => $_has(1);
  @$pb.TagNumber(2)
  void clearMute() => $_clearField(2);
}

class MuteUserResponse extends $pb.GeneratedMessage {
  factory MuteUserResponse() => MuteUserResponse._();

  MuteUserResponse._();

  factory MuteUserResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MuteUserResponse()..mergeFromBuffer(data, registry);
  factory MuteUserResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MuteUserResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MuteUserResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: MuteUserResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MuteUserResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MuteUserResponse copyWith(void Function(MuteUserResponse) updates) =>
      super.copyWith((message) => updates(message as MuteUserResponse))
          as MuteUserResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MuteUserResponse() / MuteUserResponse.new instead')
  static MuteUserResponse create() => MuteUserResponse._();
  static $pb.GeneratedMessage $_createMessage() => MuteUserResponse._();
  @$core.override
  MuteUserResponse createEmptyInstance() => MuteUserResponse._();
  @$core.pragma('dart2js:noInline')
  static MuteUserResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MuteUserResponse>(
          MuteUserResponse.$_createMessage);
  static MuteUserResponse? _defaultInstance;
}

class SearchPeopleRequest extends $pb.GeneratedMessage {
  factory SearchPeopleRequest({
    $core.String? q,
    $core.String? department,
    $core.String? skill,
    $core.String? university,
    $core.int? offset,
    $core.int? batch,
  }) {
    final result = SearchPeopleRequest._();
    if (q != null) result.q = q;
    if (department != null) result.department = department;
    if (skill != null) result.skill = skill;
    if (university != null) result.university = university;
    if (offset != null) result.offset = offset;
    if (batch != null) result.batch = batch;
    return result;
  }

  SearchPeopleRequest._();

  factory SearchPeopleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchPeopleRequest()..mergeFromBuffer(data, registry);
  factory SearchPeopleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchPeopleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SearchPeopleRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SearchPeopleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'q')
    ..aOS(2, _omitFieldNames ? '' : 'department')
    ..aOS(3, _omitFieldNames ? '' : 'skill')
    ..aOS(4, _omitFieldNames ? '' : 'university')
    ..aI(5, _omitFieldNames ? '' : 'offset')
    ..aI(6, _omitFieldNames ? '' : 'batch')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchPeopleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchPeopleRequest copyWith(void Function(SearchPeopleRequest) updates) =>
      super.copyWith((message) => updates(message as SearchPeopleRequest))
          as SearchPeopleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SearchPeopleRequest() / SearchPeopleRequest.new instead')
  static SearchPeopleRequest create() => SearchPeopleRequest._();
  static $pb.GeneratedMessage $_createMessage() => SearchPeopleRequest._();
  @$core.override
  SearchPeopleRequest createEmptyInstance() => SearchPeopleRequest._();
  @$core.pragma('dart2js:noInline')
  static SearchPeopleRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SearchPeopleRequest>(
          SearchPeopleRequest.$_createMessage);
  static SearchPeopleRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get q => $_getSZ(0);
  @$pb.TagNumber(1)
  set q($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQ() => $_has(0);
  @$pb.TagNumber(1)
  void clearQ() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get department => $_getSZ(1);
  @$pb.TagNumber(2)
  set department($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDepartment() => $_has(1);
  @$pb.TagNumber(2)
  void clearDepartment() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get skill => $_getSZ(2);
  @$pb.TagNumber(3)
  set skill($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSkill() => $_has(2);
  @$pb.TagNumber(3)
  void clearSkill() => $_clearField(3);

  /// A university slug.
  @$pb.TagNumber(4)
  $core.String get university => $_getSZ(3);
  @$pb.TagNumber(4)
  set university($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUniversity() => $_has(3);
  @$pb.TagNumber(4)
  void clearUniversity() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get offset => $_getIZ(4);
  @$pb.TagNumber(5)
  set offset($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasOffset() => $_has(4);
  @$pb.TagNumber(5)
  void clearOffset() => $_clearField(5);

  /// A graduation year; 0 for any.
  @$pb.TagNumber(6)
  $core.int get batch => $_getIZ(5);
  @$pb.TagNumber(6)
  set batch($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasBatch() => $_has(5);
  @$pb.TagNumber(6)
  void clearBatch() => $_clearField(6);
}

class SearchPeopleResponse_Result extends $pb.GeneratedMessage {
  factory SearchPeopleResponse_Result({
    PersonCard? person,
    $core.String? university,
    $core.Iterable<$core.String>? skills,
    $core.String? friendship,
  }) {
    final result = SearchPeopleResponse_Result._();
    if (person != null) result.person = person;
    if (university != null) result.university = university;
    if (skills != null) result.skills.addAll(skills);
    if (friendship != null) result.friendship = friendship;
    return result;
  }

  SearchPeopleResponse_Result._();

  factory SearchPeopleResponse_Result.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchPeopleResponse_Result()..mergeFromBuffer(data, registry);
  factory SearchPeopleResponse_Result.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchPeopleResponse_Result()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SearchPeopleResponse.Result',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SearchPeopleResponse_Result.$_createMessage)
    ..aOM<PersonCard>(1, _omitFieldNames ? '' : 'person',
        subBuilder: PersonCard.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'university')
    ..pPS(3, _omitFieldNames ? '' : 'skills')
    ..aOS(4, _omitFieldNames ? '' : 'friendship')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchPeopleResponse_Result clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchPeopleResponse_Result copyWith(
          void Function(SearchPeopleResponse_Result) updates) =>
      super.copyWith(
              (message) => updates(message as SearchPeopleResponse_Result))
          as SearchPeopleResponse_Result;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SearchPeopleResponse_Result() / SearchPeopleResponse_Result.new instead')
  static SearchPeopleResponse_Result create() =>
      SearchPeopleResponse_Result._();
  static $pb.GeneratedMessage $_createMessage() =>
      SearchPeopleResponse_Result._();
  @$core.override
  SearchPeopleResponse_Result createEmptyInstance() =>
      SearchPeopleResponse_Result._();
  @$core.pragma('dart2js:noInline')
  static SearchPeopleResponse_Result getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SearchPeopleResponse_Result>(
          SearchPeopleResponse_Result.$_createMessage);
  static SearchPeopleResponse_Result? _defaultInstance;

  @$pb.TagNumber(1)
  PersonCard get person => $_getN(0);
  @$pb.TagNumber(1)
  set person(PersonCard value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPerson() => $_has(0);
  @$pb.TagNumber(1)
  void clearPerson() => $_clearField(1);
  @$pb.TagNumber(1)
  PersonCard ensurePerson() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get university => $_getSZ(1);
  @$pb.TagNumber(2)
  set university($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUniversity() => $_has(1);
  @$pb.TagNumber(2)
  void clearUniversity() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get skills => $_getList(2);

  /// friends, request_sent, request_received or none.
  @$pb.TagNumber(4)
  $core.String get friendship => $_getSZ(3);
  @$pb.TagNumber(4)
  set friendship($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasFriendship() => $_has(3);
  @$pb.TagNumber(4)
  void clearFriendship() => $_clearField(4);
}

class SearchPeopleResponse extends $pb.GeneratedMessage {
  factory SearchPeopleResponse({
    $core.Iterable<SearchPeopleResponse_Result>? results,
  }) {
    final result = SearchPeopleResponse._();
    if (results != null) result.results.addAll(results);
    return result;
  }

  SearchPeopleResponse._();

  factory SearchPeopleResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchPeopleResponse()..mergeFromBuffer(data, registry);
  factory SearchPeopleResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchPeopleResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SearchPeopleResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SearchPeopleResponse.$_createMessage)
    ..pPM<SearchPeopleResponse_Result>(1, _omitFieldNames ? '' : 'results',
        subBuilder: SearchPeopleResponse_Result.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchPeopleResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchPeopleResponse copyWith(void Function(SearchPeopleResponse) updates) =>
      super.copyWith((message) => updates(message as SearchPeopleResponse))
          as SearchPeopleResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SearchPeopleResponse() / SearchPeopleResponse.new instead')
  static SearchPeopleResponse create() => SearchPeopleResponse._();
  static $pb.GeneratedMessage $_createMessage() => SearchPeopleResponse._();
  @$core.override
  SearchPeopleResponse createEmptyInstance() => SearchPeopleResponse._();
  @$core.pragma('dart2js:noInline')
  static SearchPeopleResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SearchPeopleResponse>(
          SearchPeopleResponse.$_createMessage);
  static SearchPeopleResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SearchPeopleResponse_Result> get results => $_getList(0);
}

class PeopleYouMayKnowRequest extends $pb.GeneratedMessage {
  factory PeopleYouMayKnowRequest({
    $core.int? limit,
  }) {
    final result = PeopleYouMayKnowRequest._();
    if (limit != null) result.limit = limit;
    return result;
  }

  PeopleYouMayKnowRequest._();

  factory PeopleYouMayKnowRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PeopleYouMayKnowRequest()..mergeFromBuffer(data, registry);
  factory PeopleYouMayKnowRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PeopleYouMayKnowRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PeopleYouMayKnowRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: PeopleYouMayKnowRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'limit')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PeopleYouMayKnowRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PeopleYouMayKnowRequest copyWith(
          void Function(PeopleYouMayKnowRequest) updates) =>
      super.copyWith((message) => updates(message as PeopleYouMayKnowRequest))
          as PeopleYouMayKnowRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PeopleYouMayKnowRequest() / PeopleYouMayKnowRequest.new instead')
  static PeopleYouMayKnowRequest create() => PeopleYouMayKnowRequest._();
  static $pb.GeneratedMessage $_createMessage() => PeopleYouMayKnowRequest._();
  @$core.override
  PeopleYouMayKnowRequest createEmptyInstance() => PeopleYouMayKnowRequest._();
  @$core.pragma('dart2js:noInline')
  static PeopleYouMayKnowRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PeopleYouMayKnowRequest>(
          PeopleYouMayKnowRequest.$_createMessage);
  static PeopleYouMayKnowRequest? _defaultInstance;

  /// 1-30; 8 when 0.
  @$pb.TagNumber(1)
  $core.int get limit => $_getIZ(0);
  @$pb.TagNumber(1)
  set limit($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLimit() => $_has(0);
  @$pb.TagNumber(1)
  void clearLimit() => $_clearField(1);
}

class PeopleYouMayKnowResponse_Suggestion extends $pb.GeneratedMessage {
  factory PeopleYouMayKnowResponse_Suggestion({
    $core.String? username,
    $core.String? fullName,
    $core.String? avatarPath,
    $core.String? department,
    $core.int? graduationYear,
    $core.String? reason,
  }) {
    final result = PeopleYouMayKnowResponse_Suggestion._();
    if (username != null) result.username = username;
    if (fullName != null) result.fullName = fullName;
    if (avatarPath != null) result.avatarPath = avatarPath;
    if (department != null) result.department = department;
    if (graduationYear != null) result.graduationYear = graduationYear;
    if (reason != null) result.reason = reason;
    return result;
  }

  PeopleYouMayKnowResponse_Suggestion._();

  factory PeopleYouMayKnowResponse_Suggestion.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PeopleYouMayKnowResponse_Suggestion()..mergeFromBuffer(data, registry);
  factory PeopleYouMayKnowResponse_Suggestion.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PeopleYouMayKnowResponse_Suggestion()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PeopleYouMayKnowResponse.Suggestion',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: PeopleYouMayKnowResponse_Suggestion.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..aOS(2, _omitFieldNames ? '' : 'fullName')
    ..aOS(3, _omitFieldNames ? '' : 'avatarPath')
    ..aOS(4, _omitFieldNames ? '' : 'department')
    ..aI(5, _omitFieldNames ? '' : 'graduationYear')
    ..aOS(6, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PeopleYouMayKnowResponse_Suggestion clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PeopleYouMayKnowResponse_Suggestion copyWith(
          void Function(PeopleYouMayKnowResponse_Suggestion) updates) =>
      super.copyWith((message) =>
              updates(message as PeopleYouMayKnowResponse_Suggestion))
          as PeopleYouMayKnowResponse_Suggestion;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PeopleYouMayKnowResponse_Suggestion() / PeopleYouMayKnowResponse_Suggestion.new instead')
  static PeopleYouMayKnowResponse_Suggestion create() =>
      PeopleYouMayKnowResponse_Suggestion._();
  static $pb.GeneratedMessage $_createMessage() =>
      PeopleYouMayKnowResponse_Suggestion._();
  @$core.override
  PeopleYouMayKnowResponse_Suggestion createEmptyInstance() =>
      PeopleYouMayKnowResponse_Suggestion._();
  @$core.pragma('dart2js:noInline')
  static PeopleYouMayKnowResponse_Suggestion getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              PeopleYouMayKnowResponse_Suggestion>(
          PeopleYouMayKnowResponse_Suggestion.$_createMessage);
  static PeopleYouMayKnowResponse_Suggestion? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get fullName => $_getSZ(1);
  @$pb.TagNumber(2)
  set fullName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFullName() => $_has(1);
  @$pb.TagNumber(2)
  void clearFullName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get avatarPath => $_getSZ(2);
  @$pb.TagNumber(3)
  set avatarPath($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAvatarPath() => $_has(2);
  @$pb.TagNumber(3)
  void clearAvatarPath() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get department => $_getSZ(3);
  @$pb.TagNumber(4)
  set department($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDepartment() => $_has(3);
  @$pb.TagNumber(4)
  void clearDepartment() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get graduationYear => $_getIZ(4);
  @$pb.TagNumber(5)
  set graduationYear($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasGraduationYear() => $_has(4);
  @$pb.TagNumber(5)
  void clearGraduationYear() => $_clearField(5);

  /// "Same batch · 2 mutual friends"
  @$pb.TagNumber(6)
  $core.String get reason => $_getSZ(5);
  @$pb.TagNumber(6)
  set reason($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasReason() => $_has(5);
  @$pb.TagNumber(6)
  void clearReason() => $_clearField(6);
}

class PeopleYouMayKnowResponse extends $pb.GeneratedMessage {
  factory PeopleYouMayKnowResponse({
    $core.Iterable<PeopleYouMayKnowResponse_Suggestion>? suggestions,
  }) {
    final result = PeopleYouMayKnowResponse._();
    if (suggestions != null) result.suggestions.addAll(suggestions);
    return result;
  }

  PeopleYouMayKnowResponse._();

  factory PeopleYouMayKnowResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PeopleYouMayKnowResponse()..mergeFromBuffer(data, registry);
  factory PeopleYouMayKnowResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PeopleYouMayKnowResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PeopleYouMayKnowResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: PeopleYouMayKnowResponse.$_createMessage)
    ..pPM<PeopleYouMayKnowResponse_Suggestion>(
        1, _omitFieldNames ? '' : 'suggestions',
        subBuilder: PeopleYouMayKnowResponse_Suggestion.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PeopleYouMayKnowResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PeopleYouMayKnowResponse copyWith(
          void Function(PeopleYouMayKnowResponse) updates) =>
      super.copyWith((message) => updates(message as PeopleYouMayKnowResponse))
          as PeopleYouMayKnowResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PeopleYouMayKnowResponse() / PeopleYouMayKnowResponse.new instead')
  static PeopleYouMayKnowResponse create() => PeopleYouMayKnowResponse._();
  static $pb.GeneratedMessage $_createMessage() => PeopleYouMayKnowResponse._();
  @$core.override
  PeopleYouMayKnowResponse createEmptyInstance() =>
      PeopleYouMayKnowResponse._();
  @$core.pragma('dart2js:noInline')
  static PeopleYouMayKnowResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PeopleYouMayKnowResponse>(
          PeopleYouMayKnowResponse.$_createMessage);
  static PeopleYouMayKnowResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<PeopleYouMayKnowResponse_Suggestion> get suggestions =>
      $_getList(0);
}

class DismissSuggestionRequest extends $pb.GeneratedMessage {
  factory DismissSuggestionRequest({
    $core.String? username,
  }) {
    final result = DismissSuggestionRequest._();
    if (username != null) result.username = username;
    return result;
  }

  DismissSuggestionRequest._();

  factory DismissSuggestionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DismissSuggestionRequest()..mergeFromBuffer(data, registry);
  factory DismissSuggestionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DismissSuggestionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DismissSuggestionRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: DismissSuggestionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DismissSuggestionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DismissSuggestionRequest copyWith(
          void Function(DismissSuggestionRequest) updates) =>
      super.copyWith((message) => updates(message as DismissSuggestionRequest))
          as DismissSuggestionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DismissSuggestionRequest() / DismissSuggestionRequest.new instead')
  static DismissSuggestionRequest create() => DismissSuggestionRequest._();
  static $pb.GeneratedMessage $_createMessage() => DismissSuggestionRequest._();
  @$core.override
  DismissSuggestionRequest createEmptyInstance() =>
      DismissSuggestionRequest._();
  @$core.pragma('dart2js:noInline')
  static DismissSuggestionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DismissSuggestionRequest>(
          DismissSuggestionRequest.$_createMessage);
  static DismissSuggestionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);
}

class DismissSuggestionResponse extends $pb.GeneratedMessage {
  factory DismissSuggestionResponse() => DismissSuggestionResponse._();

  DismissSuggestionResponse._();

  factory DismissSuggestionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DismissSuggestionResponse()..mergeFromBuffer(data, registry);
  factory DismissSuggestionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DismissSuggestionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DismissSuggestionResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: DismissSuggestionResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DismissSuggestionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DismissSuggestionResponse copyWith(
          void Function(DismissSuggestionResponse) updates) =>
      super.copyWith((message) => updates(message as DismissSuggestionResponse))
          as DismissSuggestionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DismissSuggestionResponse() / DismissSuggestionResponse.new instead')
  static DismissSuggestionResponse create() => DismissSuggestionResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      DismissSuggestionResponse._();
  @$core.override
  DismissSuggestionResponse createEmptyInstance() =>
      DismissSuggestionResponse._();
  @$core.pragma('dart2js:noInline')
  static DismissSuggestionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DismissSuggestionResponse>(
          DismissSuggestionResponse.$_createMessage);
  static DismissSuggestionResponse? _defaultInstance;
}

class SetUiStateRequest extends $pb.GeneratedMessage {
  factory SetUiStateRequest({
    $core.String? key,
    $core.String? valueJson,
  }) {
    final result = SetUiStateRequest._();
    if (key != null) result.key = key;
    if (valueJson != null) result.valueJson = valueJson;
    return result;
  }

  SetUiStateRequest._();

  factory SetUiStateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetUiStateRequest()..mergeFromBuffer(data, registry);
  factory SetUiStateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetUiStateRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetUiStateRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SetUiStateRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'key')
    ..aOS(2, _omitFieldNames ? '' : 'valueJson')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetUiStateRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetUiStateRequest copyWith(void Function(SetUiStateRequest) updates) =>
      super.copyWith((message) => updates(message as SetUiStateRequest))
          as SetUiStateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetUiStateRequest() / SetUiStateRequest.new instead')
  static SetUiStateRequest create() => SetUiStateRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetUiStateRequest._();
  @$core.override
  SetUiStateRequest createEmptyInstance() => SetUiStateRequest._();
  @$core.pragma('dart2js:noInline')
  static SetUiStateRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetUiStateRequest>(
          SetUiStateRequest.$_createMessage);
  static SetUiStateRequest? _defaultInstance;

  /// progress_card_dismissed_on, checklist_dismissed or uni_questions_dismissed.
  @$pb.TagNumber(1)
  $core.String get key => $_getSZ(0);
  @$pb.TagNumber(1)
  set key($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearKey() => $_clearField(1);

  /// A JSON value of at most 100 characters.
  @$pb.TagNumber(2)
  $core.String get valueJson => $_getSZ(1);
  @$pb.TagNumber(2)
  set valueJson($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasValueJson() => $_has(1);
  @$pb.TagNumber(2)
  void clearValueJson() => $_clearField(2);
}

class SetUiStateResponse extends $pb.GeneratedMessage {
  factory SetUiStateResponse() => SetUiStateResponse._();

  SetUiStateResponse._();

  factory SetUiStateResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetUiStateResponse()..mergeFromBuffer(data, registry);
  factory SetUiStateResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetUiStateResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetUiStateResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SetUiStateResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetUiStateResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetUiStateResponse copyWith(void Function(SetUiStateResponse) updates) =>
      super.copyWith((message) => updates(message as SetUiStateResponse))
          as SetUiStateResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetUiStateResponse() / SetUiStateResponse.new instead')
  static SetUiStateResponse create() => SetUiStateResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetUiStateResponse._();
  @$core.override
  SetUiStateResponse createEmptyInstance() => SetUiStateResponse._();
  @$core.pragma('dart2js:noInline')
  static SetUiStateResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetUiStateResponse>(
          SetUiStateResponse.$_createMessage);
  static SetUiStateResponse? _defaultInstance;
}

class SaveTourRequest extends $pb.GeneratedMessage {
  factory SaveTourRequest({
    $core.String? tour,
    $core.int? step,
    $core.String? outcome,
  }) {
    final result = SaveTourRequest._();
    if (tour != null) result.tour = tour;
    if (step != null) result.step = step;
    if (outcome != null) result.outcome = outcome;
    return result;
  }

  SaveTourRequest._();

  factory SaveTourRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveTourRequest()..mergeFromBuffer(data, registry);
  factory SaveTourRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveTourRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveTourRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SaveTourRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'tour')
    ..aI(2, _omitFieldNames ? '' : 'step')
    ..aOS(3, _omitFieldNames ? '' : 'outcome')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveTourRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveTourRequest copyWith(void Function(SaveTourRequest) updates) =>
      super.copyWith((message) => updates(message as SaveTourRequest))
          as SaveTourRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SaveTourRequest() / SaveTourRequest.new instead')
  static SaveTourRequest create() => SaveTourRequest._();
  static $pb.GeneratedMessage $_createMessage() => SaveTourRequest._();
  @$core.override
  SaveTourRequest createEmptyInstance() => SaveTourRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveTourRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SaveTourRequest>(
          SaveTourRequest.$_createMessage);
  static SaveTourRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get tour => $_getSZ(0);
  @$pb.TagNumber(1)
  set tour($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTour() => $_has(0);
  @$pb.TagNumber(1)
  void clearTour() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get step => $_getIZ(1);
  @$pb.TagNumber(2)
  set step($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStep() => $_has(1);
  @$pb.TagNumber(2)
  void clearStep() => $_clearField(2);

  /// progress, completed or skipped.
  @$pb.TagNumber(3)
  $core.String get outcome => $_getSZ(2);
  @$pb.TagNumber(3)
  set outcome($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOutcome() => $_has(2);
  @$pb.TagNumber(3)
  void clearOutcome() => $_clearField(3);
}

class SaveTourResponse extends $pb.GeneratedMessage {
  factory SaveTourResponse() => SaveTourResponse._();

  SaveTourResponse._();

  factory SaveTourResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveTourResponse()..mergeFromBuffer(data, registry);
  factory SaveTourResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveTourResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveTourResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SaveTourResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveTourResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveTourResponse copyWith(void Function(SaveTourResponse) updates) =>
      super.copyWith((message) => updates(message as SaveTourResponse))
          as SaveTourResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SaveTourResponse() / SaveTourResponse.new instead')
  static SaveTourResponse create() => SaveTourResponse._();
  static $pb.GeneratedMessage $_createMessage() => SaveTourResponse._();
  @$core.override
  SaveTourResponse createEmptyInstance() => SaveTourResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveTourResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SaveTourResponse>(
          SaveTourResponse.$_createMessage);
  static SaveTourResponse? _defaultInstance;
}

class RestartTourRequest extends $pb.GeneratedMessage {
  factory RestartTourRequest({
    $core.String? tour,
  }) {
    final result = RestartTourRequest._();
    if (tour != null) result.tour = tour;
    return result;
  }

  RestartTourRequest._();

  factory RestartTourRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestartTourRequest()..mergeFromBuffer(data, registry);
  factory RestartTourRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestartTourRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RestartTourRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: RestartTourRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'tour')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestartTourRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestartTourRequest copyWith(void Function(RestartTourRequest) updates) =>
      super.copyWith((message) => updates(message as RestartTourRequest))
          as RestartTourRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RestartTourRequest() / RestartTourRequest.new instead')
  static RestartTourRequest create() => RestartTourRequest._();
  static $pb.GeneratedMessage $_createMessage() => RestartTourRequest._();
  @$core.override
  RestartTourRequest createEmptyInstance() => RestartTourRequest._();
  @$core.pragma('dart2js:noInline')
  static RestartTourRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RestartTourRequest>(
          RestartTourRequest.$_createMessage);
  static RestartTourRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get tour => $_getSZ(0);
  @$pb.TagNumber(1)
  set tour($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTour() => $_has(0);
  @$pb.TagNumber(1)
  void clearTour() => $_clearField(1);
}

class RestartTourResponse extends $pb.GeneratedMessage {
  factory RestartTourResponse() => RestartTourResponse._();

  RestartTourResponse._();

  factory RestartTourResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestartTourResponse()..mergeFromBuffer(data, registry);
  factory RestartTourResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestartTourResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RestartTourResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: RestartTourResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestartTourResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestartTourResponse copyWith(void Function(RestartTourResponse) updates) =>
      super.copyWith((message) => updates(message as RestartTourResponse))
          as RestartTourResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use RestartTourResponse() / RestartTourResponse.new instead')
  static RestartTourResponse create() => RestartTourResponse._();
  static $pb.GeneratedMessage $_createMessage() => RestartTourResponse._();
  @$core.override
  RestartTourResponse createEmptyInstance() => RestartTourResponse._();
  @$core.pragma('dart2js:noInline')
  static RestartTourResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RestartTourResponse>(
          RestartTourResponse.$_createMessage);
  static RestartTourResponse? _defaultInstance;
}

class SeeTipRequest extends $pb.GeneratedMessage {
  factory SeeTipRequest({
    $core.String? tip,
  }) {
    final result = SeeTipRequest._();
    if (tip != null) result.tip = tip;
    return result;
  }

  SeeTipRequest._();

  factory SeeTipRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SeeTipRequest()..mergeFromBuffer(data, registry);
  factory SeeTipRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SeeTipRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SeeTipRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SeeTipRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'tip')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SeeTipRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SeeTipRequest copyWith(void Function(SeeTipRequest) updates) =>
      super.copyWith((message) => updates(message as SeeTipRequest))
          as SeeTipRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SeeTipRequest() / SeeTipRequest.new instead')
  static SeeTipRequest create() => SeeTipRequest._();
  static $pb.GeneratedMessage $_createMessage() => SeeTipRequest._();
  @$core.override
  SeeTipRequest createEmptyInstance() => SeeTipRequest._();
  @$core.pragma('dart2js:noInline')
  static SeeTipRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SeeTipRequest>(
          SeeTipRequest.$_createMessage);
  static SeeTipRequest? _defaultInstance;

  /// opportunities, venture, cv, score or privacy.
  @$pb.TagNumber(1)
  $core.String get tip => $_getSZ(0);
  @$pb.TagNumber(1)
  set tip($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTip() => $_has(0);
  @$pb.TagNumber(1)
  void clearTip() => $_clearField(1);
}

class SeeTipResponse extends $pb.GeneratedMessage {
  factory SeeTipResponse() => SeeTipResponse._();

  SeeTipResponse._();

  factory SeeTipResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SeeTipResponse()..mergeFromBuffer(data, registry);
  factory SeeTipResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SeeTipResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SeeTipResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SeeTipResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SeeTipResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SeeTipResponse copyWith(void Function(SeeTipResponse) updates) =>
      super.copyWith((message) => updates(message as SeeTipResponse))
          as SeeTipResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SeeTipResponse() / SeeTipResponse.new instead')
  static SeeTipResponse create() => SeeTipResponse._();
  static $pb.GeneratedMessage $_createMessage() => SeeTipResponse._();
  @$core.override
  SeeTipResponse createEmptyInstance() => SeeTipResponse._();
  @$core.pragma('dart2js:noInline')
  static SeeTipResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SeeTipResponse>(
          SeeTipResponse.$_createMessage);
  static SeeTipResponse? _defaultInstance;
}

class ListUniversitiesRequest extends $pb.GeneratedMessage {
  factory ListUniversitiesRequest({
    $core.String? domain,
  }) {
    final result = ListUniversitiesRequest._();
    if (domain != null) result.domain = domain;
    return result;
  }

  ListUniversitiesRequest._();

  factory ListUniversitiesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListUniversitiesRequest()..mergeFromBuffer(data, registry);
  factory ListUniversitiesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListUniversitiesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListUniversitiesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ListUniversitiesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'domain')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListUniversitiesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListUniversitiesRequest copyWith(
          void Function(ListUniversitiesRequest) updates) =>
      super.copyWith((message) => updates(message as ListUniversitiesRequest))
          as ListUniversitiesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListUniversitiesRequest() / ListUniversitiesRequest.new instead')
  static ListUniversitiesRequest create() => ListUniversitiesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListUniversitiesRequest._();
  @$core.override
  ListUniversitiesRequest createEmptyInstance() => ListUniversitiesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListUniversitiesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListUniversitiesRequest>(
          ListUniversitiesRequest.$_createMessage);
  static ListUniversitiesRequest? _defaultInstance;

  /// When set, only the universities that own this email domain (for students).
  @$pb.TagNumber(1)
  $core.String get domain => $_getSZ(0);
  @$pb.TagNumber(1)
  set domain($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomain() => $_clearField(1);
}

class ListUniversitiesResponse extends $pb.GeneratedMessage {
  factory ListUniversitiesResponse({
    $core.Iterable<University>? universities,
  }) {
    final result = ListUniversitiesResponse._();
    if (universities != null) result.universities.addAll(universities);
    return result;
  }

  ListUniversitiesResponse._();

  factory ListUniversitiesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListUniversitiesResponse()..mergeFromBuffer(data, registry);
  factory ListUniversitiesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListUniversitiesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListUniversitiesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ListUniversitiesResponse.$_createMessage)
    ..pPM<University>(1, _omitFieldNames ? '' : 'universities',
        subBuilder: University.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListUniversitiesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListUniversitiesResponse copyWith(
          void Function(ListUniversitiesResponse) updates) =>
      super.copyWith((message) => updates(message as ListUniversitiesResponse))
          as ListUniversitiesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListUniversitiesResponse() / ListUniversitiesResponse.new instead')
  static ListUniversitiesResponse create() => ListUniversitiesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListUniversitiesResponse._();
  @$core.override
  ListUniversitiesResponse createEmptyInstance() =>
      ListUniversitiesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListUniversitiesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListUniversitiesResponse>(
          ListUniversitiesResponse.$_createMessage);
  static ListUniversitiesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<University> get universities => $_getList(0);
}

class DomainDirectoryRequest extends $pb.GeneratedMessage {
  factory DomainDirectoryRequest() => DomainDirectoryRequest._();

  DomainDirectoryRequest._();

  factory DomainDirectoryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DomainDirectoryRequest()..mergeFromBuffer(data, registry);
  factory DomainDirectoryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DomainDirectoryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DomainDirectoryRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: DomainDirectoryRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DomainDirectoryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DomainDirectoryRequest copyWith(
          void Function(DomainDirectoryRequest) updates) =>
      super.copyWith((message) => updates(message as DomainDirectoryRequest))
          as DomainDirectoryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DomainDirectoryRequest() / DomainDirectoryRequest.new instead')
  static DomainDirectoryRequest create() => DomainDirectoryRequest._();
  static $pb.GeneratedMessage $_createMessage() => DomainDirectoryRequest._();
  @$core.override
  DomainDirectoryRequest createEmptyInstance() => DomainDirectoryRequest._();
  @$core.pragma('dart2js:noInline')
  static DomainDirectoryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DomainDirectoryRequest>(
          DomainDirectoryRequest.$_createMessage);
  static DomainDirectoryRequest? _defaultInstance;
}

class DomainDirectoryResponse_Entry extends $pb.GeneratedMessage {
  factory DomainDirectoryResponse_Entry({
    $core.String? domain,
    University? university,
  }) {
    final result = DomainDirectoryResponse_Entry._();
    if (domain != null) result.domain = domain;
    if (university != null) result.university = university;
    return result;
  }

  DomainDirectoryResponse_Entry._();

  factory DomainDirectoryResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DomainDirectoryResponse_Entry()..mergeFromBuffer(data, registry);
  factory DomainDirectoryResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DomainDirectoryResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DomainDirectoryResponse.Entry',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: DomainDirectoryResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'domain')
    ..aOM<University>(2, _omitFieldNames ? '' : 'university',
        subBuilder: University.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DomainDirectoryResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DomainDirectoryResponse_Entry copyWith(
          void Function(DomainDirectoryResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as DomainDirectoryResponse_Entry))
          as DomainDirectoryResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DomainDirectoryResponse_Entry() / DomainDirectoryResponse_Entry.new instead')
  static DomainDirectoryResponse_Entry create() =>
      DomainDirectoryResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      DomainDirectoryResponse_Entry._();
  @$core.override
  DomainDirectoryResponse_Entry createEmptyInstance() =>
      DomainDirectoryResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static DomainDirectoryResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DomainDirectoryResponse_Entry>(
          DomainDirectoryResponse_Entry.$_createMessage);
  static DomainDirectoryResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domain => $_getSZ(0);
  @$pb.TagNumber(1)
  set domain($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomain() => $_clearField(1);

  @$pb.TagNumber(2)
  University get university => $_getN(1);
  @$pb.TagNumber(2)
  set university(University value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasUniversity() => $_has(1);
  @$pb.TagNumber(2)
  void clearUniversity() => $_clearField(2);
  @$pb.TagNumber(2)
  University ensureUniversity() => $_ensure(1);
}

class DomainDirectoryResponse extends $pb.GeneratedMessage {
  factory DomainDirectoryResponse({
    $core.Iterable<DomainDirectoryResponse_Entry>? entries,
  }) {
    final result = DomainDirectoryResponse._();
    if (entries != null) result.entries.addAll(entries);
    return result;
  }

  DomainDirectoryResponse._();

  factory DomainDirectoryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DomainDirectoryResponse()..mergeFromBuffer(data, registry);
  factory DomainDirectoryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DomainDirectoryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DomainDirectoryResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: DomainDirectoryResponse.$_createMessage)
    ..pPM<DomainDirectoryResponse_Entry>(1, _omitFieldNames ? '' : 'entries',
        subBuilder: DomainDirectoryResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DomainDirectoryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DomainDirectoryResponse copyWith(
          void Function(DomainDirectoryResponse) updates) =>
      super.copyWith((message) => updates(message as DomainDirectoryResponse))
          as DomainDirectoryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DomainDirectoryResponse() / DomainDirectoryResponse.new instead')
  static DomainDirectoryResponse create() => DomainDirectoryResponse._();
  static $pb.GeneratedMessage $_createMessage() => DomainDirectoryResponse._();
  @$core.override
  DomainDirectoryResponse createEmptyInstance() => DomainDirectoryResponse._();
  @$core.pragma('dart2js:noInline')
  static DomainDirectoryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DomainDirectoryResponse>(
          DomainDirectoryResponse.$_createMessage);
  static DomainDirectoryResponse? _defaultInstance;

  /// Ordered by domain, then university name.
  @$pb.TagNumber(1)
  $pb.PbList<DomainDirectoryResponse_Entry> get entries => $_getList(0);
}

class RequestUniversityRequest extends $pb.GeneratedMessage {
  factory RequestUniversityRequest({
    $core.String? email,
    $core.String? universityName,
    $core.bool? consent,
    $core.String? token,
    $core.String? ipHash,
    $core.String? captchaToken,
  }) {
    final result = RequestUniversityRequest._();
    if (email != null) result.email = email;
    if (universityName != null) result.universityName = universityName;
    if (consent != null) result.consent = consent;
    if (token != null) result.token = token;
    if (ipHash != null) result.ipHash = ipHash;
    if (captchaToken != null) result.captchaToken = captchaToken;
    return result;
  }

  RequestUniversityRequest._();

  factory RequestUniversityRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestUniversityRequest()..mergeFromBuffer(data, registry);
  factory RequestUniversityRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestUniversityRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestUniversityRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: RequestUniversityRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOS(2, _omitFieldNames ? '' : 'universityName')
    ..aOB(3, _omitFieldNames ? '' : 'consent')
    ..aOS(4, _omitFieldNames ? '' : 'token')
    ..aOS(5, _omitFieldNames ? '' : 'ipHash')
    ..aOS(6, _omitFieldNames ? '' : 'captchaToken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestUniversityRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestUniversityRequest copyWith(
          void Function(RequestUniversityRequest) updates) =>
      super.copyWith((message) => updates(message as RequestUniversityRequest))
          as RequestUniversityRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RequestUniversityRequest() / RequestUniversityRequest.new instead')
  static RequestUniversityRequest create() => RequestUniversityRequest._();
  static $pb.GeneratedMessage $_createMessage() => RequestUniversityRequest._();
  @$core.override
  RequestUniversityRequest createEmptyInstance() =>
      RequestUniversityRequest._();
  @$core.pragma('dart2js:noInline')
  static RequestUniversityRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestUniversityRequest>(
          RequestUniversityRequest.$_createMessage);
  static RequestUniversityRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get universityName => $_getSZ(1);
  @$pb.TagNumber(2)
  set universityName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUniversityName() => $_has(1);
  @$pb.TagNumber(2)
  void clearUniversityName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get consent => $_getBF(2);
  @$pb.TagNumber(3)
  set consent($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasConsent() => $_has(2);
  @$pb.TagNumber(3)
  void clearConsent() => $_clearField(3);

  /// The confirmation token web emails (only its hash is stored).
  @$pb.TagNumber(4)
  $core.String get token => $_getSZ(3);
  @$pb.TagNumber(4)
  set token($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasToken() => $_has(3);
  @$pb.TagNumber(4)
  void clearToken() => $_clearField(4);

  /// The requester's network, hashed, for the rate limit.
  @$pb.TagNumber(5)
  $core.String get ipHash => $_getSZ(4);
  @$pb.TagNumber(5)
  set ipHash($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIpHash() => $_has(4);
  @$pb.TagNumber(5)
  void clearIpHash() => $_clearField(5);

  /// Cloudflare Turnstile token verified by people (W13 Q3).
  @$pb.TagNumber(6)
  $core.String get captchaToken => $_getSZ(5);
  @$pb.TagNumber(6)
  set captchaToken($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCaptchaToken() => $_has(5);
  @$pb.TagNumber(6)
  void clearCaptchaToken() => $_clearField(6);
}

class RequestUniversityResponse extends $pb.GeneratedMessage {
  factory RequestUniversityResponse({
    $core.String? status,
    $core.String? university,
  }) {
    final result = RequestUniversityResponse._();
    if (status != null) result.status = status;
    if (university != null) result.university = university;
    return result;
  }

  RequestUniversityResponse._();

  factory RequestUniversityResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestUniversityResponse()..mergeFromBuffer(data, registry);
  factory RequestUniversityResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestUniversityResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestUniversityResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: RequestUniversityResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..aOS(2, _omitFieldNames ? '' : 'university')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestUniversityResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestUniversityResponse copyWith(
          void Function(RequestUniversityResponse) updates) =>
      super.copyWith((message) => updates(message as RequestUniversityResponse))
          as RequestUniversityResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RequestUniversityResponse() / RequestUniversityResponse.new instead')
  static RequestUniversityResponse create() => RequestUniversityResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RequestUniversityResponse._();
  @$core.override
  RequestUniversityResponse createEmptyInstance() =>
      RequestUniversityResponse._();
  @$core.pragma('dart2js:noInline')
  static RequestUniversityResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestUniversityResponse>(
          RequestUniversityResponse.$_createMessage);
  static RequestUniversityResponse? _defaultInstance;

  /// created or exists.
  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get university => $_getSZ(1);
  @$pb.TagNumber(2)
  set university($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUniversity() => $_has(1);
  @$pb.TagNumber(2)
  void clearUniversity() => $_clearField(2);
}

class ConfirmUniversityRequestRequest extends $pb.GeneratedMessage {
  factory ConfirmUniversityRequestRequest({
    $core.String? token,
  }) {
    final result = ConfirmUniversityRequestRequest._();
    if (token != null) result.token = token;
    return result;
  }

  ConfirmUniversityRequestRequest._();

  factory ConfirmUniversityRequestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmUniversityRequestRequest()..mergeFromBuffer(data, registry);
  factory ConfirmUniversityRequestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmUniversityRequestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmUniversityRequestRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ConfirmUniversityRequestRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'token')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmUniversityRequestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmUniversityRequestRequest copyWith(
          void Function(ConfirmUniversityRequestRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ConfirmUniversityRequestRequest))
          as ConfirmUniversityRequestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmUniversityRequestRequest() / ConfirmUniversityRequestRequest.new instead')
  static ConfirmUniversityRequestRequest create() =>
      ConfirmUniversityRequestRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfirmUniversityRequestRequest._();
  @$core.override
  ConfirmUniversityRequestRequest createEmptyInstance() =>
      ConfirmUniversityRequestRequest._();
  @$core.pragma('dart2js:noInline')
  static ConfirmUniversityRequestRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmUniversityRequestRequest>(
          ConfirmUniversityRequestRequest.$_createMessage);
  static ConfirmUniversityRequestRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get token => $_getSZ(0);
  @$pb.TagNumber(1)
  set token($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearToken() => $_clearField(1);
}

class ConfirmUniversityRequestResponse extends $pb.GeneratedMessage {
  factory ConfirmUniversityRequestResponse({
    $core.String? university,
  }) {
    final result = ConfirmUniversityRequestResponse._();
    if (university != null) result.university = university;
    return result;
  }

  ConfirmUniversityRequestResponse._();

  factory ConfirmUniversityRequestResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmUniversityRequestResponse()..mergeFromBuffer(data, registry);
  factory ConfirmUniversityRequestResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmUniversityRequestResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmUniversityRequestResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ConfirmUniversityRequestResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'university')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmUniversityRequestResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmUniversityRequestResponse copyWith(
          void Function(ConfirmUniversityRequestResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ConfirmUniversityRequestResponse))
          as ConfirmUniversityRequestResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmUniversityRequestResponse() / ConfirmUniversityRequestResponse.new instead')
  static ConfirmUniversityRequestResponse create() =>
      ConfirmUniversityRequestResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfirmUniversityRequestResponse._();
  @$core.override
  ConfirmUniversityRequestResponse createEmptyInstance() =>
      ConfirmUniversityRequestResponse._();
  @$core.pragma('dart2js:noInline')
  static ConfirmUniversityRequestResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmUniversityRequestResponse>(
          ConfirmUniversityRequestResponse.$_createMessage);
  static ConfirmUniversityRequestResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get university => $_getSZ(0);
  @$pb.TagNumber(1)
  set university($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversity() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversity() => $_clearField(1);
}

class UnsubscribeUniversityRequestRequest extends $pb.GeneratedMessage {
  factory UnsubscribeUniversityRequestRequest({
    $core.String? token,
  }) {
    final result = UnsubscribeUniversityRequestRequest._();
    if (token != null) result.token = token;
    return result;
  }

  UnsubscribeUniversityRequestRequest._();

  factory UnsubscribeUniversityRequestRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnsubscribeUniversityRequestRequest()..mergeFromBuffer(data, registry);
  factory UnsubscribeUniversityRequestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnsubscribeUniversityRequestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UnsubscribeUniversityRequestRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: UnsubscribeUniversityRequestRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'token')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnsubscribeUniversityRequestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnsubscribeUniversityRequestRequest copyWith(
          void Function(UnsubscribeUniversityRequestRequest) updates) =>
      super.copyWith((message) =>
              updates(message as UnsubscribeUniversityRequestRequest))
          as UnsubscribeUniversityRequestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UnsubscribeUniversityRequestRequest() / UnsubscribeUniversityRequestRequest.new instead')
  static UnsubscribeUniversityRequestRequest create() =>
      UnsubscribeUniversityRequestRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UnsubscribeUniversityRequestRequest._();
  @$core.override
  UnsubscribeUniversityRequestRequest createEmptyInstance() =>
      UnsubscribeUniversityRequestRequest._();
  @$core.pragma('dart2js:noInline')
  static UnsubscribeUniversityRequestRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              UnsubscribeUniversityRequestRequest>(
          UnsubscribeUniversityRequestRequest.$_createMessage);
  static UnsubscribeUniversityRequestRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get token => $_getSZ(0);
  @$pb.TagNumber(1)
  set token($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearToken() => $_clearField(1);
}

class UnsubscribeUniversityRequestResponse extends $pb.GeneratedMessage {
  factory UnsubscribeUniversityRequestResponse({
    $core.bool? unsubscribed,
  }) {
    final result = UnsubscribeUniversityRequestResponse._();
    if (unsubscribed != null) result.unsubscribed = unsubscribed;
    return result;
  }

  UnsubscribeUniversityRequestResponse._();

  factory UnsubscribeUniversityRequestResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnsubscribeUniversityRequestResponse()..mergeFromBuffer(data, registry);
  factory UnsubscribeUniversityRequestResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnsubscribeUniversityRequestResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UnsubscribeUniversityRequestResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: UnsubscribeUniversityRequestResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'unsubscribed')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnsubscribeUniversityRequestResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnsubscribeUniversityRequestResponse copyWith(
          void Function(UnsubscribeUniversityRequestResponse) updates) =>
      super.copyWith((message) =>
              updates(message as UnsubscribeUniversityRequestResponse))
          as UnsubscribeUniversityRequestResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UnsubscribeUniversityRequestResponse() / UnsubscribeUniversityRequestResponse.new instead')
  static UnsubscribeUniversityRequestResponse create() =>
      UnsubscribeUniversityRequestResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UnsubscribeUniversityRequestResponse._();
  @$core.override
  UnsubscribeUniversityRequestResponse createEmptyInstance() =>
      UnsubscribeUniversityRequestResponse._();
  @$core.pragma('dart2js:noInline')
  static UnsubscribeUniversityRequestResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              UnsubscribeUniversityRequestResponse>(
          UnsubscribeUniversityRequestResponse.$_createMessage);
  static UnsubscribeUniversityRequestResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get unsubscribed => $_getBF(0);
  @$pb.TagNumber(1)
  set unsubscribed($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUnsubscribed() => $_has(0);
  @$pb.TagNumber(1)
  void clearUnsubscribed() => $_clearField(1);
}

class OpsUniversityRequestsRequest extends $pb.GeneratedMessage {
  factory OpsUniversityRequestsRequest() => OpsUniversityRequestsRequest._();

  OpsUniversityRequestsRequest._();

  factory OpsUniversityRequestsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsUniversityRequestsRequest()..mergeFromBuffer(data, registry);
  factory OpsUniversityRequestsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsUniversityRequestsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsUniversityRequestsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: OpsUniversityRequestsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsUniversityRequestsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsUniversityRequestsRequest copyWith(
          void Function(OpsUniversityRequestsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as OpsUniversityRequestsRequest))
          as OpsUniversityRequestsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsUniversityRequestsRequest() / OpsUniversityRequestsRequest.new instead')
  static OpsUniversityRequestsRequest create() =>
      OpsUniversityRequestsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsUniversityRequestsRequest._();
  @$core.override
  OpsUniversityRequestsRequest createEmptyInstance() =>
      OpsUniversityRequestsRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsUniversityRequestsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsUniversityRequestsRequest>(
          OpsUniversityRequestsRequest.$_createMessage);
  static OpsUniversityRequestsRequest? _defaultInstance;
}

class OpsUniversityRequestsResponse_Group extends $pb.GeneratedMessage {
  factory OpsUniversityRequestsResponse_Group({
    $core.String? domain,
    $core.String? universityId,
    $core.String? university,
    $core.bool? live,
    $core.int? requests,
    $core.int? confirmed,
    $core.int? notified,
    $core.String? latest,
  }) {
    final result = OpsUniversityRequestsResponse_Group._();
    if (domain != null) result.domain = domain;
    if (universityId != null) result.universityId = universityId;
    if (university != null) result.university = university;
    if (live != null) result.live = live;
    if (requests != null) result.requests = requests;
    if (confirmed != null) result.confirmed = confirmed;
    if (notified != null) result.notified = notified;
    if (latest != null) result.latest = latest;
    return result;
  }

  OpsUniversityRequestsResponse_Group._();

  factory OpsUniversityRequestsResponse_Group.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsUniversityRequestsResponse_Group()..mergeFromBuffer(data, registry);
  factory OpsUniversityRequestsResponse_Group.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsUniversityRequestsResponse_Group()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsUniversityRequestsResponse.Group',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: OpsUniversityRequestsResponse_Group.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'domain')
    ..aOS(2, _omitFieldNames ? '' : 'universityId')
    ..aOS(3, _omitFieldNames ? '' : 'university')
    ..aOB(4, _omitFieldNames ? '' : 'live')
    ..aI(5, _omitFieldNames ? '' : 'requests')
    ..aI(6, _omitFieldNames ? '' : 'confirmed')
    ..aI(7, _omitFieldNames ? '' : 'notified')
    ..aOS(8, _omitFieldNames ? '' : 'latest')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsUniversityRequestsResponse_Group clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsUniversityRequestsResponse_Group copyWith(
          void Function(OpsUniversityRequestsResponse_Group) updates) =>
      super.copyWith((message) =>
              updates(message as OpsUniversityRequestsResponse_Group))
          as OpsUniversityRequestsResponse_Group;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsUniversityRequestsResponse_Group() / OpsUniversityRequestsResponse_Group.new instead')
  static OpsUniversityRequestsResponse_Group create() =>
      OpsUniversityRequestsResponse_Group._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsUniversityRequestsResponse_Group._();
  @$core.override
  OpsUniversityRequestsResponse_Group createEmptyInstance() =>
      OpsUniversityRequestsResponse_Group._();
  @$core.pragma('dart2js:noInline')
  static OpsUniversityRequestsResponse_Group getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              OpsUniversityRequestsResponse_Group>(
          OpsUniversityRequestsResponse_Group.$_createMessage);
  static OpsUniversityRequestsResponse_Group? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domain => $_getSZ(0);
  @$pb.TagNumber(1)
  set domain($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomain() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get universityId => $_getSZ(1);
  @$pb.TagNumber(2)
  set universityId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUniversityId() => $_has(1);
  @$pb.TagNumber(2)
  void clearUniversityId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get university => $_getSZ(2);
  @$pb.TagNumber(3)
  set university($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUniversity() => $_has(2);
  @$pb.TagNumber(3)
  void clearUniversity() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get live => $_getBF(3);
  @$pb.TagNumber(4)
  set live($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLive() => $_has(3);
  @$pb.TagNumber(4)
  void clearLive() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get requests => $_getIZ(4);
  @$pb.TagNumber(5)
  set requests($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasRequests() => $_has(4);
  @$pb.TagNumber(5)
  void clearRequests() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get confirmed => $_getIZ(5);
  @$pb.TagNumber(6)
  set confirmed($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasConfirmed() => $_has(5);
  @$pb.TagNumber(6)
  void clearConfirmed() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get notified => $_getIZ(6);
  @$pb.TagNumber(7)
  set notified($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasNotified() => $_has(6);
  @$pb.TagNumber(7)
  void clearNotified() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get latest => $_getSZ(7);
  @$pb.TagNumber(8)
  set latest($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasLatest() => $_has(7);
  @$pb.TagNumber(8)
  void clearLatest() => $_clearField(8);
}

class OpsUniversityRequestsResponse extends $pb.GeneratedMessage {
  factory OpsUniversityRequestsResponse({
    $core.Iterable<OpsUniversityRequestsResponse_Group>? groups,
  }) {
    final result = OpsUniversityRequestsResponse._();
    if (groups != null) result.groups.addAll(groups);
    return result;
  }

  OpsUniversityRequestsResponse._();

  factory OpsUniversityRequestsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsUniversityRequestsResponse()..mergeFromBuffer(data, registry);
  factory OpsUniversityRequestsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsUniversityRequestsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsUniversityRequestsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: OpsUniversityRequestsResponse.$_createMessage)
    ..pPM<OpsUniversityRequestsResponse_Group>(
        1, _omitFieldNames ? '' : 'groups',
        subBuilder: OpsUniversityRequestsResponse_Group.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsUniversityRequestsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsUniversityRequestsResponse copyWith(
          void Function(OpsUniversityRequestsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as OpsUniversityRequestsResponse))
          as OpsUniversityRequestsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsUniversityRequestsResponse() / OpsUniversityRequestsResponse.new instead')
  static OpsUniversityRequestsResponse create() =>
      OpsUniversityRequestsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsUniversityRequestsResponse._();
  @$core.override
  OpsUniversityRequestsResponse createEmptyInstance() =>
      OpsUniversityRequestsResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsUniversityRequestsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsUniversityRequestsResponse>(
          OpsUniversityRequestsResponse.$_createMessage);
  static OpsUniversityRequestsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<OpsUniversityRequestsResponse_Group> get groups => $_getList(0);
}

class OpsBatchesRequest extends $pb.GeneratedMessage {
  factory OpsBatchesRequest() => OpsBatchesRequest._();

  OpsBatchesRequest._();

  factory OpsBatchesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsBatchesRequest()..mergeFromBuffer(data, registry);
  factory OpsBatchesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsBatchesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsBatchesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: OpsBatchesRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsBatchesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsBatchesRequest copyWith(void Function(OpsBatchesRequest) updates) =>
      super.copyWith((message) => updates(message as OpsBatchesRequest))
          as OpsBatchesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsBatchesRequest() / OpsBatchesRequest.new instead')
  static OpsBatchesRequest create() => OpsBatchesRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsBatchesRequest._();
  @$core.override
  OpsBatchesRequest createEmptyInstance() => OpsBatchesRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsBatchesRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OpsBatchesRequest>(
          OpsBatchesRequest.$_createMessage);
  static OpsBatchesRequest? _defaultInstance;
}

class OpsBatchesResponse_University extends $pb.GeneratedMessage {
  factory OpsBatchesResponse_University({
    $core.String? universityId,
    $core.String? name,
    $core.int? finalYearBatch,
    $core.int? students,
    $core.int? graduates,
  }) {
    final result = OpsBatchesResponse_University._();
    if (universityId != null) result.universityId = universityId;
    if (name != null) result.name = name;
    if (finalYearBatch != null) result.finalYearBatch = finalYearBatch;
    if (students != null) result.students = students;
    if (graduates != null) result.graduates = graduates;
    return result;
  }

  OpsBatchesResponse_University._();

  factory OpsBatchesResponse_University.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsBatchesResponse_University()..mergeFromBuffer(data, registry);
  factory OpsBatchesResponse_University.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsBatchesResponse_University()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsBatchesResponse.University',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: OpsBatchesResponse_University.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aI(3, _omitFieldNames ? '' : 'finalYearBatch')
    ..aI(4, _omitFieldNames ? '' : 'students')
    ..aI(5, _omitFieldNames ? '' : 'graduates')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsBatchesResponse_University clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsBatchesResponse_University copyWith(
          void Function(OpsBatchesResponse_University) updates) =>
      super.copyWith(
              (message) => updates(message as OpsBatchesResponse_University))
          as OpsBatchesResponse_University;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsBatchesResponse_University() / OpsBatchesResponse_University.new instead')
  static OpsBatchesResponse_University create() =>
      OpsBatchesResponse_University._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsBatchesResponse_University._();
  @$core.override
  OpsBatchesResponse_University createEmptyInstance() =>
      OpsBatchesResponse_University._();
  @$core.pragma('dart2js:noInline')
  static OpsBatchesResponse_University getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsBatchesResponse_University>(
          OpsBatchesResponse_University.$_createMessage);
  static OpsBatchesResponse_University? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get universityId => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get finalYearBatch => $_getIZ(2);
  @$pb.TagNumber(3)
  set finalYearBatch($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFinalYearBatch() => $_has(2);
  @$pb.TagNumber(3)
  void clearFinalYearBatch() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get students => $_getIZ(3);
  @$pb.TagNumber(4)
  set students($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasStudents() => $_has(3);
  @$pb.TagNumber(4)
  void clearStudents() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get graduates => $_getIZ(4);
  @$pb.TagNumber(5)
  set graduates($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasGraduates() => $_has(4);
  @$pb.TagNumber(5)
  void clearGraduates() => $_clearField(5);
}

class OpsBatchesResponse extends $pb.GeneratedMessage {
  factory OpsBatchesResponse({
    $core.Iterable<OpsBatchesResponse_University>? universities,
  }) {
    final result = OpsBatchesResponse._();
    if (universities != null) result.universities.addAll(universities);
    return result;
  }

  OpsBatchesResponse._();

  factory OpsBatchesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsBatchesResponse()..mergeFromBuffer(data, registry);
  factory OpsBatchesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsBatchesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsBatchesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: OpsBatchesResponse.$_createMessage)
    ..pPM<OpsBatchesResponse_University>(
        1, _omitFieldNames ? '' : 'universities',
        subBuilder: OpsBatchesResponse_University.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsBatchesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsBatchesResponse copyWith(void Function(OpsBatchesResponse) updates) =>
      super.copyWith((message) => updates(message as OpsBatchesResponse))
          as OpsBatchesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsBatchesResponse() / OpsBatchesResponse.new instead')
  static OpsBatchesResponse create() => OpsBatchesResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsBatchesResponse._();
  @$core.override
  OpsBatchesResponse createEmptyInstance() => OpsBatchesResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsBatchesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsBatchesResponse>(
          OpsBatchesResponse.$_createMessage);
  static OpsBatchesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<OpsBatchesResponse_University> get universities => $_getList(0);
}

class OpsSetUniversityLiveRequest extends $pb.GeneratedMessage {
  factory OpsSetUniversityLiveRequest({
    $core.String? universityId,
    $core.bool? live,
    $core.String? reason,
  }) {
    final result = OpsSetUniversityLiveRequest._();
    if (universityId != null) result.universityId = universityId;
    if (live != null) result.live = live;
    if (reason != null) result.reason = reason;
    return result;
  }

  OpsSetUniversityLiveRequest._();

  factory OpsSetUniversityLiveRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSetUniversityLiveRequest()..mergeFromBuffer(data, registry);
  factory OpsSetUniversityLiveRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSetUniversityLiveRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsSetUniversityLiveRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: OpsSetUniversityLiveRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..aOB(2, _omitFieldNames ? '' : 'live')
    ..aOS(3, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSetUniversityLiveRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSetUniversityLiveRequest copyWith(
          void Function(OpsSetUniversityLiveRequest) updates) =>
      super.copyWith(
              (message) => updates(message as OpsSetUniversityLiveRequest))
          as OpsSetUniversityLiveRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsSetUniversityLiveRequest() / OpsSetUniversityLiveRequest.new instead')
  static OpsSetUniversityLiveRequest create() =>
      OpsSetUniversityLiveRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsSetUniversityLiveRequest._();
  @$core.override
  OpsSetUniversityLiveRequest createEmptyInstance() =>
      OpsSetUniversityLiveRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsSetUniversityLiveRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsSetUniversityLiveRequest>(
          OpsSetUniversityLiveRequest.$_createMessage);
  static OpsSetUniversityLiveRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get universityId => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get live => $_getBF(1);
  @$pb.TagNumber(2)
  set live($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLive() => $_has(1);
  @$pb.TagNumber(2)
  void clearLive() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get reason => $_getSZ(2);
  @$pb.TagNumber(3)
  set reason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearReason() => $_clearField(3);
}

class OpsSetUniversityLiveResponse extends $pb.GeneratedMessage {
  factory OpsSetUniversityLiveResponse({
    $core.String? liveAt,
  }) {
    final result = OpsSetUniversityLiveResponse._();
    if (liveAt != null) result.liveAt = liveAt;
    return result;
  }

  OpsSetUniversityLiveResponse._();

  factory OpsSetUniversityLiveResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSetUniversityLiveResponse()..mergeFromBuffer(data, registry);
  factory OpsSetUniversityLiveResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSetUniversityLiveResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsSetUniversityLiveResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: OpsSetUniversityLiveResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'liveAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSetUniversityLiveResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSetUniversityLiveResponse copyWith(
          void Function(OpsSetUniversityLiveResponse) updates) =>
      super.copyWith(
              (message) => updates(message as OpsSetUniversityLiveResponse))
          as OpsSetUniversityLiveResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsSetUniversityLiveResponse() / OpsSetUniversityLiveResponse.new instead')
  static OpsSetUniversityLiveResponse create() =>
      OpsSetUniversityLiveResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsSetUniversityLiveResponse._();
  @$core.override
  OpsSetUniversityLiveResponse createEmptyInstance() =>
      OpsSetUniversityLiveResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsSetUniversityLiveResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsSetUniversityLiveResponse>(
          OpsSetUniversityLiveResponse.$_createMessage);
  static OpsSetUniversityLiveResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get liveAt => $_getSZ(0);
  @$pb.TagNumber(1)
  set liveAt($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLiveAt() => $_has(0);
  @$pb.TagNumber(1)
  void clearLiveAt() => $_clearField(1);
}

class OpsOpenAllUniversitiesRequest extends $pb.GeneratedMessage {
  factory OpsOpenAllUniversitiesRequest({
    $core.String? reason,
  }) {
    final result = OpsOpenAllUniversitiesRequest._();
    if (reason != null) result.reason = reason;
    return result;
  }

  OpsOpenAllUniversitiesRequest._();

  factory OpsOpenAllUniversitiesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsOpenAllUniversitiesRequest()..mergeFromBuffer(data, registry);
  factory OpsOpenAllUniversitiesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsOpenAllUniversitiesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsOpenAllUniversitiesRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: OpsOpenAllUniversitiesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsOpenAllUniversitiesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsOpenAllUniversitiesRequest copyWith(
          void Function(OpsOpenAllUniversitiesRequest) updates) =>
      super.copyWith(
              (message) => updates(message as OpsOpenAllUniversitiesRequest))
          as OpsOpenAllUniversitiesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsOpenAllUniversitiesRequest() / OpsOpenAllUniversitiesRequest.new instead')
  static OpsOpenAllUniversitiesRequest create() =>
      OpsOpenAllUniversitiesRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsOpenAllUniversitiesRequest._();
  @$core.override
  OpsOpenAllUniversitiesRequest createEmptyInstance() =>
      OpsOpenAllUniversitiesRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsOpenAllUniversitiesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsOpenAllUniversitiesRequest>(
          OpsOpenAllUniversitiesRequest.$_createMessage);
  static OpsOpenAllUniversitiesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get reason => $_getSZ(0);
  @$pb.TagNumber(1)
  set reason($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasReason() => $_has(0);
  @$pb.TagNumber(1)
  void clearReason() => $_clearField(1);
}

class OpsOpenAllUniversitiesResponse extends $pb.GeneratedMessage {
  factory OpsOpenAllUniversitiesResponse({
    $core.int? opened,
  }) {
    final result = OpsOpenAllUniversitiesResponse._();
    if (opened != null) result.opened = opened;
    return result;
  }

  OpsOpenAllUniversitiesResponse._();

  factory OpsOpenAllUniversitiesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsOpenAllUniversitiesResponse()..mergeFromBuffer(data, registry);
  factory OpsOpenAllUniversitiesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsOpenAllUniversitiesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsOpenAllUniversitiesResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: OpsOpenAllUniversitiesResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'opened')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsOpenAllUniversitiesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsOpenAllUniversitiesResponse copyWith(
          void Function(OpsOpenAllUniversitiesResponse) updates) =>
      super.copyWith(
              (message) => updates(message as OpsOpenAllUniversitiesResponse))
          as OpsOpenAllUniversitiesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsOpenAllUniversitiesResponse() / OpsOpenAllUniversitiesResponse.new instead')
  static OpsOpenAllUniversitiesResponse create() =>
      OpsOpenAllUniversitiesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsOpenAllUniversitiesResponse._();
  @$core.override
  OpsOpenAllUniversitiesResponse createEmptyInstance() =>
      OpsOpenAllUniversitiesResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsOpenAllUniversitiesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsOpenAllUniversitiesResponse>(
          OpsOpenAllUniversitiesResponse.$_createMessage);
  static OpsOpenAllUniversitiesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get opened => $_getIZ(0);
  @$pb.TagNumber(1)
  set opened($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOpened() => $_has(0);
  @$pb.TagNumber(1)
  void clearOpened() => $_clearField(1);
}

class OpsAddUniDomainRequest extends $pb.GeneratedMessage {
  factory OpsAddUniDomainRequest({
    $core.String? universityId,
    $core.String? domain,
    $core.String? kind,
    $core.String? reason,
  }) {
    final result = OpsAddUniDomainRequest._();
    if (universityId != null) result.universityId = universityId;
    if (domain != null) result.domain = domain;
    if (kind != null) result.kind = kind;
    if (reason != null) result.reason = reason;
    return result;
  }

  OpsAddUniDomainRequest._();

  factory OpsAddUniDomainRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAddUniDomainRequest()..mergeFromBuffer(data, registry);
  factory OpsAddUniDomainRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAddUniDomainRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsAddUniDomainRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: OpsAddUniDomainRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..aOS(2, _omitFieldNames ? '' : 'domain')
    ..aOS(3, _omitFieldNames ? '' : 'kind')
    ..aOS(4, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAddUniDomainRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAddUniDomainRequest copyWith(
          void Function(OpsAddUniDomainRequest) updates) =>
      super.copyWith((message) => updates(message as OpsAddUniDomainRequest))
          as OpsAddUniDomainRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsAddUniDomainRequest() / OpsAddUniDomainRequest.new instead')
  static OpsAddUniDomainRequest create() => OpsAddUniDomainRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsAddUniDomainRequest._();
  @$core.override
  OpsAddUniDomainRequest createEmptyInstance() => OpsAddUniDomainRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsAddUniDomainRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsAddUniDomainRequest>(
          OpsAddUniDomainRequest.$_createMessage);
  static OpsAddUniDomainRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get universityId => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get domain => $_getSZ(1);
  @$pb.TagNumber(2)
  set domain($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDomain() => $_has(1);
  @$pb.TagNumber(2)
  void clearDomain() => $_clearField(2);

  /// student, faculty or both.
  @$pb.TagNumber(3)
  $core.String get kind => $_getSZ(2);
  @$pb.TagNumber(3)
  set kind($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasKind() => $_has(2);
  @$pb.TagNumber(3)
  void clearKind() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get reason => $_getSZ(3);
  @$pb.TagNumber(4)
  set reason($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasReason() => $_has(3);
  @$pb.TagNumber(4)
  void clearReason() => $_clearField(4);
}

class OpsAddUniDomainResponse extends $pb.GeneratedMessage {
  factory OpsAddUniDomainResponse() => OpsAddUniDomainResponse._();

  OpsAddUniDomainResponse._();

  factory OpsAddUniDomainResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAddUniDomainResponse()..mergeFromBuffer(data, registry);
  factory OpsAddUniDomainResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAddUniDomainResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsAddUniDomainResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: OpsAddUniDomainResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAddUniDomainResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAddUniDomainResponse copyWith(
          void Function(OpsAddUniDomainResponse) updates) =>
      super.copyWith((message) => updates(message as OpsAddUniDomainResponse))
          as OpsAddUniDomainResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsAddUniDomainResponse() / OpsAddUniDomainResponse.new instead')
  static OpsAddUniDomainResponse create() => OpsAddUniDomainResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsAddUniDomainResponse._();
  @$core.override
  OpsAddUniDomainResponse createEmptyInstance() => OpsAddUniDomainResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsAddUniDomainResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsAddUniDomainResponse>(
          OpsAddUniDomainResponse.$_createMessage);
  static OpsAddUniDomainResponse? _defaultInstance;
}

class OpsSetFinalYearBatchRequest extends $pb.GeneratedMessage {
  factory OpsSetFinalYearBatchRequest({
    $core.String? universityId,
    $core.int? batch,
    $core.String? reason,
  }) {
    final result = OpsSetFinalYearBatchRequest._();
    if (universityId != null) result.universityId = universityId;
    if (batch != null) result.batch = batch;
    if (reason != null) result.reason = reason;
    return result;
  }

  OpsSetFinalYearBatchRequest._();

  factory OpsSetFinalYearBatchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSetFinalYearBatchRequest()..mergeFromBuffer(data, registry);
  factory OpsSetFinalYearBatchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSetFinalYearBatchRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsSetFinalYearBatchRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: OpsSetFinalYearBatchRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..aI(2, _omitFieldNames ? '' : 'batch')
    ..aOS(3, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSetFinalYearBatchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSetFinalYearBatchRequest copyWith(
          void Function(OpsSetFinalYearBatchRequest) updates) =>
      super.copyWith(
              (message) => updates(message as OpsSetFinalYearBatchRequest))
          as OpsSetFinalYearBatchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsSetFinalYearBatchRequest() / OpsSetFinalYearBatchRequest.new instead')
  static OpsSetFinalYearBatchRequest create() =>
      OpsSetFinalYearBatchRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsSetFinalYearBatchRequest._();
  @$core.override
  OpsSetFinalYearBatchRequest createEmptyInstance() =>
      OpsSetFinalYearBatchRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsSetFinalYearBatchRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsSetFinalYearBatchRequest>(
          OpsSetFinalYearBatchRequest.$_createMessage);
  static OpsSetFinalYearBatchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get universityId => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityId() => $_clearField(1);

  /// 0 clears it (back to the 1 September rule).
  @$pb.TagNumber(2)
  $core.int get batch => $_getIZ(1);
  @$pb.TagNumber(2)
  set batch($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBatch() => $_has(1);
  @$pb.TagNumber(2)
  void clearBatch() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get reason => $_getSZ(2);
  @$pb.TagNumber(3)
  set reason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearReason() => $_clearField(3);
}

class OpsSetFinalYearBatchResponse extends $pb.GeneratedMessage {
  factory OpsSetFinalYearBatchResponse() => OpsSetFinalYearBatchResponse._();

  OpsSetFinalYearBatchResponse._();

  factory OpsSetFinalYearBatchResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSetFinalYearBatchResponse()..mergeFromBuffer(data, registry);
  factory OpsSetFinalYearBatchResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsSetFinalYearBatchResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsSetFinalYearBatchResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: OpsSetFinalYearBatchResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSetFinalYearBatchResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsSetFinalYearBatchResponse copyWith(
          void Function(OpsSetFinalYearBatchResponse) updates) =>
      super.copyWith(
              (message) => updates(message as OpsSetFinalYearBatchResponse))
          as OpsSetFinalYearBatchResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsSetFinalYearBatchResponse() / OpsSetFinalYearBatchResponse.new instead')
  static OpsSetFinalYearBatchResponse create() =>
      OpsSetFinalYearBatchResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpsSetFinalYearBatchResponse._();
  @$core.override
  OpsSetFinalYearBatchResponse createEmptyInstance() =>
      OpsSetFinalYearBatchResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsSetFinalYearBatchResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsSetFinalYearBatchResponse>(
          OpsSetFinalYearBatchResponse.$_createMessage);
  static OpsSetFinalYearBatchResponse? _defaultInstance;
}

class SaveDepartmentRequest extends $pb.GeneratedMessage {
  factory SaveDepartmentRequest({
    $core.String? universityId,
    $core.String? id,
    $core.String? name,
  }) {
    final result = SaveDepartmentRequest._();
    if (universityId != null) result.universityId = universityId;
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    return result;
  }

  SaveDepartmentRequest._();

  factory SaveDepartmentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveDepartmentRequest()..mergeFromBuffer(data, registry);
  factory SaveDepartmentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveDepartmentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveDepartmentRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SaveDepartmentRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..aOS(2, _omitFieldNames ? '' : 'id')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveDepartmentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveDepartmentRequest copyWith(
          void Function(SaveDepartmentRequest) updates) =>
      super.copyWith((message) => updates(message as SaveDepartmentRequest))
          as SaveDepartmentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveDepartmentRequest() / SaveDepartmentRequest.new instead')
  static SaveDepartmentRequest create() => SaveDepartmentRequest._();
  static $pb.GeneratedMessage $_createMessage() => SaveDepartmentRequest._();
  @$core.override
  SaveDepartmentRequest createEmptyInstance() => SaveDepartmentRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveDepartmentRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveDepartmentRequest>(
          SaveDepartmentRequest.$_createMessage);
  static SaveDepartmentRequest? _defaultInstance;

  /// The university the caller's seat is at (market checks the seat).
  @$pb.TagNumber(1)
  $core.String get universityId => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityId() => $_clearField(1);

  /// Empty creates one.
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
}

class SaveDepartmentResponse extends $pb.GeneratedMessage {
  factory SaveDepartmentResponse({
    $core.String? id,
  }) {
    final result = SaveDepartmentResponse._();
    if (id != null) result.id = id;
    return result;
  }

  SaveDepartmentResponse._();

  factory SaveDepartmentResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveDepartmentResponse()..mergeFromBuffer(data, registry);
  factory SaveDepartmentResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveDepartmentResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveDepartmentResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SaveDepartmentResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveDepartmentResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveDepartmentResponse copyWith(
          void Function(SaveDepartmentResponse) updates) =>
      super.copyWith((message) => updates(message as SaveDepartmentResponse))
          as SaveDepartmentResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveDepartmentResponse() / SaveDepartmentResponse.new instead')
  static SaveDepartmentResponse create() => SaveDepartmentResponse._();
  static $pb.GeneratedMessage $_createMessage() => SaveDepartmentResponse._();
  @$core.override
  SaveDepartmentResponse createEmptyInstance() => SaveDepartmentResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveDepartmentResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveDepartmentResponse>(
          SaveDepartmentResponse.$_createMessage);
  static SaveDepartmentResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class DeleteDepartmentRequest extends $pb.GeneratedMessage {
  factory DeleteDepartmentRequest({
    $core.String? universityId,
    $core.String? id,
  }) {
    final result = DeleteDepartmentRequest._();
    if (universityId != null) result.universityId = universityId;
    if (id != null) result.id = id;
    return result;
  }

  DeleteDepartmentRequest._();

  factory DeleteDepartmentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteDepartmentRequest()..mergeFromBuffer(data, registry);
  factory DeleteDepartmentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteDepartmentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteDepartmentRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: DeleteDepartmentRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..aOS(2, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteDepartmentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteDepartmentRequest copyWith(
          void Function(DeleteDepartmentRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteDepartmentRequest))
          as DeleteDepartmentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteDepartmentRequest() / DeleteDepartmentRequest.new instead')
  static DeleteDepartmentRequest create() => DeleteDepartmentRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteDepartmentRequest._();
  @$core.override
  DeleteDepartmentRequest createEmptyInstance() => DeleteDepartmentRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteDepartmentRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteDepartmentRequest>(
          DeleteDepartmentRequest.$_createMessage);
  static DeleteDepartmentRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get universityId => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get id => $_getSZ(1);
  @$pb.TagNumber(2)
  set id($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasId() => $_has(1);
  @$pb.TagNumber(2)
  void clearId() => $_clearField(2);
}

class DeleteDepartmentResponse extends $pb.GeneratedMessage {
  factory DeleteDepartmentResponse() => DeleteDepartmentResponse._();

  DeleteDepartmentResponse._();

  factory DeleteDepartmentResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteDepartmentResponse()..mergeFromBuffer(data, registry);
  factory DeleteDepartmentResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteDepartmentResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteDepartmentResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: DeleteDepartmentResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteDepartmentResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteDepartmentResponse copyWith(
          void Function(DeleteDepartmentResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteDepartmentResponse))
          as DeleteDepartmentResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteDepartmentResponse() / DeleteDepartmentResponse.new instead')
  static DeleteDepartmentResponse create() => DeleteDepartmentResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteDepartmentResponse._();
  @$core.override
  DeleteDepartmentResponse createEmptyInstance() =>
      DeleteDepartmentResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteDepartmentResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteDepartmentResponse>(
          DeleteDepartmentResponse.$_createMessage);
  static DeleteDepartmentResponse? _defaultInstance;
}

class SaveProgrammeRequest extends $pb.GeneratedMessage {
  factory SaveProgrammeRequest({
    $core.String? universityId,
    $core.String? departmentId,
    $core.String? name,
  }) {
    final result = SaveProgrammeRequest._();
    if (universityId != null) result.universityId = universityId;
    if (departmentId != null) result.departmentId = departmentId;
    if (name != null) result.name = name;
    return result;
  }

  SaveProgrammeRequest._();

  factory SaveProgrammeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveProgrammeRequest()..mergeFromBuffer(data, registry);
  factory SaveProgrammeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveProgrammeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveProgrammeRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SaveProgrammeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..aOS(2, _omitFieldNames ? '' : 'departmentId')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveProgrammeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveProgrammeRequest copyWith(void Function(SaveProgrammeRequest) updates) =>
      super.copyWith((message) => updates(message as SaveProgrammeRequest))
          as SaveProgrammeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveProgrammeRequest() / SaveProgrammeRequest.new instead')
  static SaveProgrammeRequest create() => SaveProgrammeRequest._();
  static $pb.GeneratedMessage $_createMessage() => SaveProgrammeRequest._();
  @$core.override
  SaveProgrammeRequest createEmptyInstance() => SaveProgrammeRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveProgrammeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveProgrammeRequest>(
          SaveProgrammeRequest.$_createMessage);
  static SaveProgrammeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get universityId => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get departmentId => $_getSZ(1);
  @$pb.TagNumber(2)
  set departmentId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDepartmentId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDepartmentId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);
}

class SaveProgrammeResponse extends $pb.GeneratedMessage {
  factory SaveProgrammeResponse({
    $core.String? id,
  }) {
    final result = SaveProgrammeResponse._();
    if (id != null) result.id = id;
    return result;
  }

  SaveProgrammeResponse._();

  factory SaveProgrammeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveProgrammeResponse()..mergeFromBuffer(data, registry);
  factory SaveProgrammeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveProgrammeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveProgrammeResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: SaveProgrammeResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveProgrammeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveProgrammeResponse copyWith(
          void Function(SaveProgrammeResponse) updates) =>
      super.copyWith((message) => updates(message as SaveProgrammeResponse))
          as SaveProgrammeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveProgrammeResponse() / SaveProgrammeResponse.new instead')
  static SaveProgrammeResponse create() => SaveProgrammeResponse._();
  static $pb.GeneratedMessage $_createMessage() => SaveProgrammeResponse._();
  @$core.override
  SaveProgrammeResponse createEmptyInstance() => SaveProgrammeResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveProgrammeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveProgrammeResponse>(
          SaveProgrammeResponse.$_createMessage);
  static SaveProgrammeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class DeleteProgrammeRequest extends $pb.GeneratedMessage {
  factory DeleteProgrammeRequest({
    $core.String? universityId,
    $core.String? id,
  }) {
    final result = DeleteProgrammeRequest._();
    if (universityId != null) result.universityId = universityId;
    if (id != null) result.id = id;
    return result;
  }

  DeleteProgrammeRequest._();

  factory DeleteProgrammeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteProgrammeRequest()..mergeFromBuffer(data, registry);
  factory DeleteProgrammeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteProgrammeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteProgrammeRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: DeleteProgrammeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..aOS(2, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteProgrammeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteProgrammeRequest copyWith(
          void Function(DeleteProgrammeRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteProgrammeRequest))
          as DeleteProgrammeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteProgrammeRequest() / DeleteProgrammeRequest.new instead')
  static DeleteProgrammeRequest create() => DeleteProgrammeRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteProgrammeRequest._();
  @$core.override
  DeleteProgrammeRequest createEmptyInstance() => DeleteProgrammeRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteProgrammeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteProgrammeRequest>(
          DeleteProgrammeRequest.$_createMessage);
  static DeleteProgrammeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get universityId => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get id => $_getSZ(1);
  @$pb.TagNumber(2)
  set id($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasId() => $_has(1);
  @$pb.TagNumber(2)
  void clearId() => $_clearField(2);
}

class DeleteProgrammeResponse extends $pb.GeneratedMessage {
  factory DeleteProgrammeResponse() => DeleteProgrammeResponse._();

  DeleteProgrammeResponse._();

  factory DeleteProgrammeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteProgrammeResponse()..mergeFromBuffer(data, registry);
  factory DeleteProgrammeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteProgrammeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteProgrammeResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: DeleteProgrammeResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteProgrammeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteProgrammeResponse copyWith(
          void Function(DeleteProgrammeResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteProgrammeResponse))
          as DeleteProgrammeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteProgrammeResponse() / DeleteProgrammeResponse.new instead')
  static DeleteProgrammeResponse create() => DeleteProgrammeResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteProgrammeResponse._();
  @$core.override
  DeleteProgrammeResponse createEmptyInstance() => DeleteProgrammeResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteProgrammeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteProgrammeResponse>(
          DeleteProgrammeResponse.$_createMessage);
  static DeleteProgrammeResponse? _defaultInstance;
}

class ClaimLaunchRecipientsRequest extends $pb.GeneratedMessage {
  factory ClaimLaunchRecipientsRequest({
    $core.String? universityId,
  }) {
    final result = ClaimLaunchRecipientsRequest._();
    if (universityId != null) result.universityId = universityId;
    return result;
  }

  ClaimLaunchRecipientsRequest._();

  factory ClaimLaunchRecipientsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimLaunchRecipientsRequest()..mergeFromBuffer(data, registry);
  factory ClaimLaunchRecipientsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimLaunchRecipientsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClaimLaunchRecipientsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ClaimLaunchRecipientsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimLaunchRecipientsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimLaunchRecipientsRequest copyWith(
          void Function(ClaimLaunchRecipientsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ClaimLaunchRecipientsRequest))
          as ClaimLaunchRecipientsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ClaimLaunchRecipientsRequest() / ClaimLaunchRecipientsRequest.new instead')
  static ClaimLaunchRecipientsRequest create() =>
      ClaimLaunchRecipientsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ClaimLaunchRecipientsRequest._();
  @$core.override
  ClaimLaunchRecipientsRequest createEmptyInstance() =>
      ClaimLaunchRecipientsRequest._();
  @$core.pragma('dart2js:noInline')
  static ClaimLaunchRecipientsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClaimLaunchRecipientsRequest>(
          ClaimLaunchRecipientsRequest.$_createMessage);
  static ClaimLaunchRecipientsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get universityId => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityId() => $_clearField(1);
}

class ClaimLaunchRecipientsResponse_Recipient extends $pb.GeneratedMessage {
  factory ClaimLaunchRecipientsResponse_Recipient({
    $core.String? requestId,
    $core.String? email,
  }) {
    final result = ClaimLaunchRecipientsResponse_Recipient._();
    if (requestId != null) result.requestId = requestId;
    if (email != null) result.email = email;
    return result;
  }

  ClaimLaunchRecipientsResponse_Recipient._();

  factory ClaimLaunchRecipientsResponse_Recipient.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimLaunchRecipientsResponse_Recipient()
        ..mergeFromBuffer(data, registry);
  factory ClaimLaunchRecipientsResponse_Recipient.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimLaunchRecipientsResponse_Recipient()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClaimLaunchRecipientsResponse.Recipient',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance:
          ClaimLaunchRecipientsResponse_Recipient.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'requestId')
    ..aOS(2, _omitFieldNames ? '' : 'email')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimLaunchRecipientsResponse_Recipient clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimLaunchRecipientsResponse_Recipient copyWith(
          void Function(ClaimLaunchRecipientsResponse_Recipient) updates) =>
      super.copyWith((message) =>
              updates(message as ClaimLaunchRecipientsResponse_Recipient))
          as ClaimLaunchRecipientsResponse_Recipient;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ClaimLaunchRecipientsResponse_Recipient() / ClaimLaunchRecipientsResponse_Recipient.new instead')
  static ClaimLaunchRecipientsResponse_Recipient create() =>
      ClaimLaunchRecipientsResponse_Recipient._();
  static $pb.GeneratedMessage $_createMessage() =>
      ClaimLaunchRecipientsResponse_Recipient._();
  @$core.override
  ClaimLaunchRecipientsResponse_Recipient createEmptyInstance() =>
      ClaimLaunchRecipientsResponse_Recipient._();
  @$core.pragma('dart2js:noInline')
  static ClaimLaunchRecipientsResponse_Recipient getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              ClaimLaunchRecipientsResponse_Recipient>(
          ClaimLaunchRecipientsResponse_Recipient.$_createMessage);
  static ClaimLaunchRecipientsResponse_Recipient? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get requestId => $_getSZ(0);
  @$pb.TagNumber(1)
  set requestId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRequestId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRequestId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get email => $_getSZ(1);
  @$pb.TagNumber(2)
  set email($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmail() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmail() => $_clearField(2);
}

class ClaimLaunchRecipientsResponse extends $pb.GeneratedMessage {
  factory ClaimLaunchRecipientsResponse({
    $core.String? universityName,
    $core.Iterable<ClaimLaunchRecipientsResponse_Recipient>? recipients,
  }) {
    final result = ClaimLaunchRecipientsResponse._();
    if (universityName != null) result.universityName = universityName;
    if (recipients != null) result.recipients.addAll(recipients);
    return result;
  }

  ClaimLaunchRecipientsResponse._();

  factory ClaimLaunchRecipientsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimLaunchRecipientsResponse()..mergeFromBuffer(data, registry);
  factory ClaimLaunchRecipientsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimLaunchRecipientsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClaimLaunchRecipientsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: ClaimLaunchRecipientsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityName')
    ..pPM<ClaimLaunchRecipientsResponse_Recipient>(
        2, _omitFieldNames ? '' : 'recipients',
        subBuilder: ClaimLaunchRecipientsResponse_Recipient.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimLaunchRecipientsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimLaunchRecipientsResponse copyWith(
          void Function(ClaimLaunchRecipientsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ClaimLaunchRecipientsResponse))
          as ClaimLaunchRecipientsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ClaimLaunchRecipientsResponse() / ClaimLaunchRecipientsResponse.new instead')
  static ClaimLaunchRecipientsResponse create() =>
      ClaimLaunchRecipientsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ClaimLaunchRecipientsResponse._();
  @$core.override
  ClaimLaunchRecipientsResponse createEmptyInstance() =>
      ClaimLaunchRecipientsResponse._();
  @$core.pragma('dart2js:noInline')
  static ClaimLaunchRecipientsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClaimLaunchRecipientsResponse>(
          ClaimLaunchRecipientsResponse.$_createMessage);
  static ClaimLaunchRecipientsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get universityName => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityName() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityName() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<ClaimLaunchRecipientsResponse_Recipient> get recipients =>
      $_getList(1);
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
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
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

  /// profile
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
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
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
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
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
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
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

class UniversityFactsRequest extends $pb.GeneratedMessage {
  factory UniversityFactsRequest({
    $core.Iterable<$core.String>? universityIds,
  }) {
    final result = UniversityFactsRequest._();
    if (universityIds != null) result.universityIds.addAll(universityIds);
    return result;
  }

  UniversityFactsRequest._();

  factory UniversityFactsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityFactsRequest()..mergeFromBuffer(data, registry);
  factory UniversityFactsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityFactsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UniversityFactsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: UniversityFactsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'universityIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityFactsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityFactsRequest copyWith(
          void Function(UniversityFactsRequest) updates) =>
      super.copyWith((message) => updates(message as UniversityFactsRequest))
          as UniversityFactsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UniversityFactsRequest() / UniversityFactsRequest.new instead')
  static UniversityFactsRequest create() => UniversityFactsRequest._();
  static $pb.GeneratedMessage $_createMessage() => UniversityFactsRequest._();
  @$core.override
  UniversityFactsRequest createEmptyInstance() => UniversityFactsRequest._();
  @$core.pragma('dart2js:noInline')
  static UniversityFactsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UniversityFactsRequest>(
          UniversityFactsRequest.$_createMessage);
  static UniversityFactsRequest? _defaultInstance;

  /// At most 500.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get universityIds => $_getList(0);
}

class UniversityFactsResponse_Domain extends $pb.GeneratedMessage {
  factory UniversityFactsResponse_Domain({
    $core.String? domain,
    $core.String? kind,
    $core.String? source,
  }) {
    final result = UniversityFactsResponse_Domain._();
    if (domain != null) result.domain = domain;
    if (kind != null) result.kind = kind;
    if (source != null) result.source = source;
    return result;
  }

  UniversityFactsResponse_Domain._();

  factory UniversityFactsResponse_Domain.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityFactsResponse_Domain()..mergeFromBuffer(data, registry);
  factory UniversityFactsResponse_Domain.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityFactsResponse_Domain()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UniversityFactsResponse.Domain',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: UniversityFactsResponse_Domain.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'domain')
    ..aOS(2, _omitFieldNames ? '' : 'kind')
    ..aOS(3, _omitFieldNames ? '' : 'source')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityFactsResponse_Domain clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityFactsResponse_Domain copyWith(
          void Function(UniversityFactsResponse_Domain) updates) =>
      super.copyWith(
              (message) => updates(message as UniversityFactsResponse_Domain))
          as UniversityFactsResponse_Domain;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UniversityFactsResponse_Domain() / UniversityFactsResponse_Domain.new instead')
  static UniversityFactsResponse_Domain create() =>
      UniversityFactsResponse_Domain._();
  static $pb.GeneratedMessage $_createMessage() =>
      UniversityFactsResponse_Domain._();
  @$core.override
  UniversityFactsResponse_Domain createEmptyInstance() =>
      UniversityFactsResponse_Domain._();
  @$core.pragma('dart2js:noInline')
  static UniversityFactsResponse_Domain getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UniversityFactsResponse_Domain>(
          UniversityFactsResponse_Domain.$_createMessage);
  static UniversityFactsResponse_Domain? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domain => $_getSZ(0);
  @$pb.TagNumber(1)
  set domain($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomain() => $_clearField(1);

  /// student | faculty | both
  @$pb.TagNumber(2)
  $core.String get kind => $_getSZ(1);
  @$pb.TagNumber(2)
  set kind($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasKind() => $_has(1);
  @$pb.TagNumber(2)
  void clearKind() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get source => $_getSZ(2);
  @$pb.TagNumber(3)
  set source($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSource() => $_has(2);
  @$pb.TagNumber(3)
  void clearSource() => $_clearField(3);
}

class UniversityFactsResponse_Programme extends $pb.GeneratedMessage {
  factory UniversityFactsResponse_Programme({
    $core.String? id,
    $core.String? name,
  }) {
    final result = UniversityFactsResponse_Programme._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    return result;
  }

  UniversityFactsResponse_Programme._();

  factory UniversityFactsResponse_Programme.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityFactsResponse_Programme()..mergeFromBuffer(data, registry);
  factory UniversityFactsResponse_Programme.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityFactsResponse_Programme()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UniversityFactsResponse.Programme',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: UniversityFactsResponse_Programme.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityFactsResponse_Programme clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityFactsResponse_Programme copyWith(
          void Function(UniversityFactsResponse_Programme) updates) =>
      super.copyWith((message) =>
              updates(message as UniversityFactsResponse_Programme))
          as UniversityFactsResponse_Programme;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UniversityFactsResponse_Programme() / UniversityFactsResponse_Programme.new instead')
  static UniversityFactsResponse_Programme create() =>
      UniversityFactsResponse_Programme._();
  static $pb.GeneratedMessage $_createMessage() =>
      UniversityFactsResponse_Programme._();
  @$core.override
  UniversityFactsResponse_Programme createEmptyInstance() =>
      UniversityFactsResponse_Programme._();
  @$core.pragma('dart2js:noInline')
  static UniversityFactsResponse_Programme getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UniversityFactsResponse_Programme>(
          UniversityFactsResponse_Programme.$_createMessage);
  static UniversityFactsResponse_Programme? _defaultInstance;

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

class UniversityFactsResponse_Department extends $pb.GeneratedMessage {
  factory UniversityFactsResponse_Department({
    $core.String? id,
    $core.String? name,
    $core.int? students,
    $core.Iterable<UniversityFactsResponse_Programme>? programmes,
  }) {
    final result = UniversityFactsResponse_Department._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (students != null) result.students = students;
    if (programmes != null) result.programmes.addAll(programmes);
    return result;
  }

  UniversityFactsResponse_Department._();

  factory UniversityFactsResponse_Department.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityFactsResponse_Department()..mergeFromBuffer(data, registry);
  factory UniversityFactsResponse_Department.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityFactsResponse_Department()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UniversityFactsResponse.Department',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: UniversityFactsResponse_Department.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aI(3, _omitFieldNames ? '' : 'students')
    ..pPM<UniversityFactsResponse_Programme>(
        4, _omitFieldNames ? '' : 'programmes',
        subBuilder: UniversityFactsResponse_Programme.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityFactsResponse_Department clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityFactsResponse_Department copyWith(
          void Function(UniversityFactsResponse_Department) updates) =>
      super.copyWith((message) =>
              updates(message as UniversityFactsResponse_Department))
          as UniversityFactsResponse_Department;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UniversityFactsResponse_Department() / UniversityFactsResponse_Department.new instead')
  static UniversityFactsResponse_Department create() =>
      UniversityFactsResponse_Department._();
  static $pb.GeneratedMessage $_createMessage() =>
      UniversityFactsResponse_Department._();
  @$core.override
  UniversityFactsResponse_Department createEmptyInstance() =>
      UniversityFactsResponse_Department._();
  @$core.pragma('dart2js:noInline')
  static UniversityFactsResponse_Department getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UniversityFactsResponse_Department>(
          UniversityFactsResponse_Department.$_createMessage);
  static UniversityFactsResponse_Department? _defaultInstance;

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
  $core.int get students => $_getIZ(2);
  @$pb.TagNumber(3)
  set students($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStudents() => $_has(2);
  @$pb.TagNumber(3)
  void clearStudents() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<UniversityFactsResponse_Programme> get programmes => $_getList(3);
}

class UniversityFactsResponse_University extends $pb.GeneratedMessage {
  factory UniversityFactsResponse_University({
    $core.String? id,
    $core.String? name,
    $core.String? slug,
    $core.bool? live,
    $core.String? city,
    $core.int? finalYearBatch,
    $core.Iterable<UniversityFactsResponse_Domain>? domains,
    $core.Iterable<UniversityFactsResponse_Department>? departments,
    $core.int? unassigned,
    $core.int? students,
  }) {
    final result = UniversityFactsResponse_University._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (slug != null) result.slug = slug;
    if (live != null) result.live = live;
    if (city != null) result.city = city;
    if (finalYearBatch != null) result.finalYearBatch = finalYearBatch;
    if (domains != null) result.domains.addAll(domains);
    if (departments != null) result.departments.addAll(departments);
    if (unassigned != null) result.unassigned = unassigned;
    if (students != null) result.students = students;
    return result;
  }

  UniversityFactsResponse_University._();

  factory UniversityFactsResponse_University.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityFactsResponse_University()..mergeFromBuffer(data, registry);
  factory UniversityFactsResponse_University.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityFactsResponse_University()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UniversityFactsResponse.University',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: UniversityFactsResponse_University.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'slug')
    ..aOB(4, _omitFieldNames ? '' : 'live')
    ..aOS(5, _omitFieldNames ? '' : 'city')
    ..aI(6, _omitFieldNames ? '' : 'finalYearBatch')
    ..pPM<UniversityFactsResponse_Domain>(7, _omitFieldNames ? '' : 'domains',
        subBuilder: UniversityFactsResponse_Domain.$_createMessage)
    ..pPM<UniversityFactsResponse_Department>(
        8, _omitFieldNames ? '' : 'departments',
        subBuilder: UniversityFactsResponse_Department.$_createMessage)
    ..aI(9, _omitFieldNames ? '' : 'unassigned')
    ..aI(10, _omitFieldNames ? '' : 'students')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityFactsResponse_University clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityFactsResponse_University copyWith(
          void Function(UniversityFactsResponse_University) updates) =>
      super.copyWith((message) =>
              updates(message as UniversityFactsResponse_University))
          as UniversityFactsResponse_University;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UniversityFactsResponse_University() / UniversityFactsResponse_University.new instead')
  static UniversityFactsResponse_University create() =>
      UniversityFactsResponse_University._();
  static $pb.GeneratedMessage $_createMessage() =>
      UniversityFactsResponse_University._();
  @$core.override
  UniversityFactsResponse_University createEmptyInstance() =>
      UniversityFactsResponse_University._();
  @$core.pragma('dart2js:noInline')
  static UniversityFactsResponse_University getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UniversityFactsResponse_University>(
          UniversityFactsResponse_University.$_createMessage);
  static UniversityFactsResponse_University? _defaultInstance;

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
  $core.bool get live => $_getBF(3);
  @$pb.TagNumber(4)
  set live($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLive() => $_has(3);
  @$pb.TagNumber(4)
  void clearLive() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get city => $_getSZ(4);
  @$pb.TagNumber(5)
  set city($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCity() => $_has(4);
  @$pb.TagNumber(5)
  void clearCity() => $_clearField(5);

  /// 0 when none.
  @$pb.TagNumber(6)
  $core.int get finalYearBatch => $_getIZ(5);
  @$pb.TagNumber(6)
  set finalYearBatch($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasFinalYearBatch() => $_has(5);
  @$pb.TagNumber(6)
  void clearFinalYearBatch() => $_clearField(6);

  @$pb.TagNumber(7)
  $pb.PbList<UniversityFactsResponse_Domain> get domains => $_getList(6);

  @$pb.TagNumber(8)
  $pb.PbList<UniversityFactsResponse_Department> get departments =>
      $_getList(7);

  /// Students with no department while the university has some.
  @$pb.TagNumber(9)
  $core.int get unassigned => $_getIZ(8);
  @$pb.TagNumber(9)
  set unassigned($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasUnassigned() => $_has(8);
  @$pb.TagNumber(9)
  void clearUnassigned() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get students => $_getIZ(9);
  @$pb.TagNumber(10)
  set students($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasStudents() => $_has(9);
  @$pb.TagNumber(10)
  void clearStudents() => $_clearField(10);
}

class UniversityFactsResponse extends $pb.GeneratedMessage {
  factory UniversityFactsResponse({
    $core.Iterable<UniversityFactsResponse_University>? universities,
  }) {
    final result = UniversityFactsResponse._();
    if (universities != null) result.universities.addAll(universities);
    return result;
  }

  UniversityFactsResponse._();

  factory UniversityFactsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityFactsResponse()..mergeFromBuffer(data, registry);
  factory UniversityFactsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityFactsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UniversityFactsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: UniversityFactsResponse.$_createMessage)
    ..pPM<UniversityFactsResponse_University>(
        1, _omitFieldNames ? '' : 'universities',
        subBuilder: UniversityFactsResponse_University.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityFactsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityFactsResponse copyWith(
          void Function(UniversityFactsResponse) updates) =>
      super.copyWith((message) => updates(message as UniversityFactsResponse))
          as UniversityFactsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UniversityFactsResponse() / UniversityFactsResponse.new instead')
  static UniversityFactsResponse create() => UniversityFactsResponse._();
  static $pb.GeneratedMessage $_createMessage() => UniversityFactsResponse._();
  @$core.override
  UniversityFactsResponse createEmptyInstance() => UniversityFactsResponse._();
  @$core.pragma('dart2js:noInline')
  static UniversityFactsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UniversityFactsResponse>(
          UniversityFactsResponse.$_createMessage);
  static UniversityFactsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<UniversityFactsResponse_University> get universities =>
      $_getList(0);
}

class StudentsByNameRequest extends $pb.GeneratedMessage {
  factory StudentsByNameRequest({
    $core.String? query,
    $core.int? limit,
  }) {
    final result = StudentsByNameRequest._();
    if (query != null) result.query = query;
    if (limit != null) result.limit = limit;
    return result;
  }

  StudentsByNameRequest._();

  factory StudentsByNameRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StudentsByNameRequest()..mergeFromBuffer(data, registry);
  factory StudentsByNameRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StudentsByNameRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StudentsByNameRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: StudentsByNameRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'query')
    ..aI(2, _omitFieldNames ? '' : 'limit')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StudentsByNameRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StudentsByNameRequest copyWith(
          void Function(StudentsByNameRequest) updates) =>
      super.copyWith((message) => updates(message as StudentsByNameRequest))
          as StudentsByNameRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StudentsByNameRequest() / StudentsByNameRequest.new instead')
  static StudentsByNameRequest create() => StudentsByNameRequest._();
  static $pb.GeneratedMessage $_createMessage() => StudentsByNameRequest._();
  @$core.override
  StudentsByNameRequest createEmptyInstance() => StudentsByNameRequest._();
  @$core.pragma('dart2js:noInline')
  static StudentsByNameRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StudentsByNameRequest>(
          StudentsByNameRequest.$_createMessage);
  static StudentsByNameRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get query => $_getSZ(0);
  @$pb.TagNumber(1)
  set query($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQuery() => $_has(0);
  @$pb.TagNumber(1)
  void clearQuery() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get limit => $_getIZ(1);
  @$pb.TagNumber(2)
  set limit($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLimit() => $_has(1);
  @$pb.TagNumber(2)
  void clearLimit() => $_clearField(2);
}

class StudentsByNameResponse extends $pb.GeneratedMessage {
  factory StudentsByNameResponse({
    $core.Iterable<$core.String>? userIds,
  }) {
    final result = StudentsByNameResponse._();
    if (userIds != null) result.userIds.addAll(userIds);
    return result;
  }

  StudentsByNameResponse._();

  factory StudentsByNameResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StudentsByNameResponse()..mergeFromBuffer(data, registry);
  factory StudentsByNameResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StudentsByNameResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StudentsByNameResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.people.v1'),
      createEmptyInstance: StudentsByNameResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'userIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StudentsByNameResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StudentsByNameResponse copyWith(
          void Function(StudentsByNameResponse) updates) =>
      super.copyWith((message) => updates(message as StudentsByNameResponse))
          as StudentsByNameResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StudentsByNameResponse() / StudentsByNameResponse.new instead')
  static StudentsByNameResponse create() => StudentsByNameResponse._();
  static $pb.GeneratedMessage $_createMessage() => StudentsByNameResponse._();
  @$core.override
  StudentsByNameResponse createEmptyInstance() => StudentsByNameResponse._();
  @$core.pragma('dart2js:noInline')
  static StudentsByNameResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StudentsByNameResponse>(
          StudentsByNameResponse.$_createMessage);
  static StudentsByNameResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get userIds => $_getList(0);
}

/// people: profiles, universities and departments, friends, blocks, mutes, privacy settings, onboarding,
/// tours and tips, the page shell, people search and suggestions (docs/azure/prd.md, service catalogue;
/// docs/azure/people-function-bins.md maps every ported SQL function to a method here).
///
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/people/src/refusals.ts lists
/// each with today's wording for web). Times are RFC 3339 strings; an empty string means none.
/// Roles: student | faculty | recruiter | university_admin. Visibility: friends | university | global.
/// Status: active | graduate | deleting.
class PeopleServiceApi {
  final $pb.RpcClient _client;

  PeopleServiceApi(this._client);

  /// GetShell is what every signed-in page needs: the viewer's card, the student tour and the nav badges.
  $async.Future<GetShellResponse> getShell(
          $pb.ClientContext? ctx, GetShellRequest request) =>
      _client.invoke<GetShellResponse>(
          ctx, 'PeopleService', 'GetShell', request, GetShellResponse());

  /// TodoCounts is the to-do total and its parts (Home's progress card).
  $async.Future<TodoCountsResponse> todoCounts(
          $pb.ClientContext? ctx, TodoCountsRequest request) =>
      _client.invoke<TodoCountsResponse>(
          ctx, 'PeopleService', 'TodoCounts', request, TodoCountsResponse());

  /// NextBestAction is the one next step the progress card suggests.
  $async.Future<NextBestActionResponse> nextBestAction(
          $pb.ClientContext? ctx, NextBestActionRequest request) =>
      _client.invoke<NextBestActionResponse>(ctx, 'PeopleService',
          'NextBestAction', request, NextBestActionResponse());

  /// GettingStarted is the first-weeks checklist.
  $async.Future<GettingStartedResponse> gettingStarted(
          $pb.ClientContext? ctx, GettingStartedRequest request) =>
      _client.invoke<GettingStartedResponse>(ctx, 'PeopleService',
          'GettingStarted', request, GettingStartedResponse());

  /// LearnState is the viewer's small UI flags, tips seen and one tour's progress.
  $async.Future<LearnStateResponse> learnState(
          $pb.ClientContext? ctx, LearnStateRequest request) =>
      _client.invoke<LearnStateResponse>(
          ctx, 'PeopleService', 'LearnState', request, LearnStateResponse());

  /// GetMyProfile is the viewer's own profile with every privacy setting (Settings → Profile and Privacy).
  $async.Future<GetMyProfileResponse> getMyProfile(
          $pb.ClientContext? ctx, GetMyProfileRequest request) =>
      _client.invoke<GetMyProfileResponse>(ctx, 'PeopleService', 'GetMyProfile',
          request, GetMyProfileResponse());

  /// GetProfile opens a profile by username: the full profile, the restricted card, or not found. Counts
  /// toward the viewer's 300 profile views a day, so it is not side-effect free.
  $async.Future<GetProfileResponse> getProfile(
          $pb.ClientContext? ctx, GetProfileRequest request) =>
      _client.invoke<GetProfileResponse>(
          ctx, 'PeopleService', 'GetProfile', request, GetProfileResponse());

  /// ProfileCards is the batch read other services use for names, usernames, avatars and universities.
  $async.Future<ProfileCardsResponse> profileCards(
          $pb.ClientContext? ctx, ProfileCardsRequest request) =>
      _client.invoke<ProfileCardsResponse>(ctx, 'PeopleService', 'ProfileCards',
          request, ProfileCardsResponse());

  /// ResolveUsernames turns usernames into user ids, in one call.
  $async.Future<ResolveUsernamesResponse> resolveUsernames(
          $pb.ClientContext? ctx, ResolveUsernamesRequest request) =>
      _client.invoke<ResolveUsernamesResponse>(ctx, 'PeopleService',
          'ResolveUsernames', request, ResolveUsernamesResponse());

  /// FilterByName keeps, of the given people, those whose name contains the query or whose username starts with
  /// it, by name (at most `limit`), for community's check-in search over an event's registrants. Community only;
  /// at most 20,000 ids; one database trip.
  $async.Future<FilterByNameResponse> filterByName(
          $pb.ClientContext? ctx, FilterByNameRequest request) =>
      _client.invoke<FilterByNameResponse>(ctx, 'PeopleService', 'FilterByName',
          request, FilterByNameResponse());

  /// StudentsByName: students whose name contains the query or whose username starts with it, or whose id it is, by
  /// name (at most `limit`, up to 40), for billing's staff search (ops_billing_search). Billing only; one trip.
  $async.Future<StudentsByNameResponse> studentsByName(
          $pb.ClientContext? ctx, StudentsByNameRequest request) =>
      _client.invoke<StudentsByNameResponse>(ctx, 'PeopleService',
          'StudentsByName', request, StudentsByNameResponse());

  /// Relations says, for one user and many others, who are friends, blocked either way, or muted.
  $async.Future<RelationsResponse> relations(
          $pb.ClientContext? ctx, RelationsRequest request) =>
      _client.invoke<RelationsResponse>(
          ctx, 'PeopleService', 'Relations', request, RelationsResponse());

  /// UsernameAvailable checks a username (120 checks an hour per user).
  $async.Future<UsernameAvailableResponse> usernameAvailable(
          $pb.ClientContext? ctx, UsernameAvailableRequest request) =>
      _client.invoke<UsernameAvailableResponse>(ctx, 'PeopleService',
          'UsernameAvailable', request, UsernameAvailableResponse());

  /// UpdateProfile changes the fields a user may edit on their own profile.
  $async.Future<UpdateProfileResponse> updateProfile(
          $pb.ClientContext? ctx, UpdateProfileRequest request) =>
      _client.invoke<UpdateProfileResponse>(ctx, 'PeopleService',
          'UpdateProfile', request, UpdateProfileResponse());

  /// SetProfileImage records (or clears) the avatar or cover image the media service stored for the user.
  $async.Future<SetProfileImageResponse> setProfileImage(
          $pb.ClientContext? ctx, SetProfileImageRequest request) =>
      _client.invoke<SetProfileImageResponse>(ctx, 'PeopleService',
          'SetProfileImage', request, SetProfileImageResponse());

  /// SetReadReceipts turns chat read receipts on or off.
  $async.Future<SetReadReceiptsResponse> setReadReceipts(
          $pb.ClientContext? ctx, SetReadReceiptsRequest request) =>
      _client.invoke<SetReadReceiptsResponse>(ctx, 'PeopleService',
          'SetReadReceipts', request, SetReadReceiptsResponse());

  /// SetChatPrefs updates DM policy (everyone | university | friends), show_active presence switch, and read_receipts (part 5).
  $async.Future<SetChatPrefsResponse> setChatPrefs(
          $pb.ClientContext? ctx, SetChatPrefsRequest request) =>
      _client.invoke<SetChatPrefsResponse>(ctx, 'PeopleService', 'SetChatPrefs',
          request, SetChatPrefsResponse());

  /// SetLeaderboardOptOut hides or shows the user on leaderboards.
  $async.Future<SetLeaderboardOptOutResponse> setLeaderboardOptOut(
          $pb.ClientContext? ctx, SetLeaderboardOptOutRequest request) =>
      _client.invoke<SetLeaderboardOptOutResponse>(ctx, 'PeopleService',
          'SetLeaderboardOptOut', request, SetLeaderboardOptOutResponse());

  /// GetOnboarding is the wizard's state, the profile so far, the universities that own the email domain and
  /// the departments to choose from.
  $async.Future<GetOnboardingResponse> getOnboarding(
          $pb.ClientContext? ctx, GetOnboardingRequest request) =>
      _client.invoke<GetOnboardingResponse>(ctx, 'PeopleService',
          'GetOnboarding', request, GetOnboardingResponse());

  /// DepartmentOptions lists the departments and programmes of the viewer's university.
  $async.Future<DepartmentOptionsResponse> departmentOptions(
          $pb.ClientContext? ctx, DepartmentOptionsRequest request) =>
      _client.invoke<DepartmentOptionsResponse>(ctx, 'PeopleService',
          'DepartmentOptions', request, DepartmentOptionsResponse());

  /// Classmates lists onboarded people in the viewer's department and batch (onboarding step 6).
  $async.Future<ClassmatesResponse> classmates(
          $pb.ClientContext? ctx, ClassmatesRequest request) =>
      _client.invoke<ClassmatesResponse>(
          ctx, 'PeopleService', 'Classmates', request, ClassmatesResponse());

  /// SetMyUniversity picks one of the universities that own the student's email domain, before onboarding ends.
  $async.Future<SetMyUniversityResponse> setMyUniversity(
          $pb.ClientContext? ctx, SetMyUniversityRequest request) =>
      _client.invoke<SetMyUniversityResponse>(ctx, 'PeopleService',
          'SetMyUniversity', request, SetMyUniversityResponse());

  /// SaveUniversityStep saves step 1 (university, department, programme, batch, campus).
  $async.Future<SaveUniversityStepResponse> saveUniversityStep(
          $pb.ClientContext? ctx, SaveUniversityStepRequest request) =>
      _client.invoke<SaveUniversityStepResponse>(ctx, 'PeopleService',
          'SaveUniversityStep', request, SaveUniversityStepResponse());

  /// SaveProfileStep saves step 2 (username and intro).
  $async.Future<SaveProfileStepResponse> saveProfileStep(
          $pb.ClientContext? ctx, SaveProfileStepRequest request) =>
      _client.invoke<SaveProfileStepResponse>(ctx, 'PeopleService',
          'SaveProfileStep', request, SaveProfileStepResponse());

  /// SaveGithubStep records step 3's choice (the link itself is work's).
  $async.Future<SaveGithubStepResponse> saveGithubStep(
          $pb.ClientContext? ctx, SaveGithubStepRequest request) =>
      _client.invoke<SaveGithubStepResponse>(ctx, 'PeopleService',
          'SaveGithubStep', request, SaveGithubStepResponse());

  /// SaveSkillsStep records that step 4 was seen.
  $async.Future<SaveSkillsStepResponse> saveSkillsStep(
          $pb.ClientContext? ctx, SaveSkillsStepRequest request) =>
      _client.invoke<SaveSkillsStepResponse>(ctx, 'PeopleService',
          'SaveSkillsStep', request, SaveSkillsStepResponse());

  /// SaveLookingForStep saves step 5 (what the student is looking for, recruiter visibility).
  $async.Future<SaveLookingForStepResponse> saveLookingForStep(
          $pb.ClientContext? ctx, SaveLookingForStepRequest request) =>
      _client.invoke<SaveLookingForStepResponse>(ctx, 'PeopleService',
          'SaveLookingForStep', request, SaveLookingForStepResponse());

  /// CompleteOnboarding finishes the wizard when username, university, department and batch are set.
  $async.Future<CompleteOnboardingResponse> completeOnboarding(
          $pb.ClientContext? ctx, CompleteOnboardingRequest request) =>
      _client.invoke<CompleteOnboardingResponse>(ctx, 'PeopleService',
          'CompleteOnboarding', request, CompleteOnboardingResponse());
  $async.Future<ListFriendsResponse> listFriends(
          $pb.ClientContext? ctx, ListFriendsRequest request) =>
      _client.invoke<ListFriendsResponse>(
          ctx, 'PeopleService', 'ListFriends', request, ListFriendsResponse());
  $async.Future<ListFriendRequestsResponse> listFriendRequests(
          $pb.ClientContext? ctx, ListFriendRequestsRequest request) =>
      _client.invoke<ListFriendRequestsResponse>(ctx, 'PeopleService',
          'ListFriendRequests', request, ListFriendRequestsResponse());
  $async.Future<ListBlocksResponse> listBlocks(
          $pb.ClientContext? ctx, ListBlocksRequest request) =>
      _client.invoke<ListBlocksResponse>(
          ctx, 'PeopleService', 'ListBlocks', request, ListBlocksResponse());
  $async.Future<ListMutesResponse> listMutes(
          $pb.ClientContext? ctx, ListMutesRequest request) =>
      _client.invoke<ListMutesResponse>(
          ctx, 'PeopleService', 'ListMutes', request, ListMutesResponse());

  /// FriendshipState is the viewer's relation to one username (self, friends, sent, received, blocked, none).
  $async.Future<FriendshipStateResponse> friendshipState(
          $pb.ClientContext? ctx, FriendshipStateRequest request) =>
      _client.invoke<FriendshipStateResponse>(ctx, 'PeopleService',
          'FriendshipState', request, FriendshipStateResponse());
  $async.Future<PendingFriendRequestCountResponse> pendingFriendRequestCount(
          $pb.ClientContext? ctx, PendingFriendRequestCountRequest request) =>
      _client.invoke<PendingFriendRequestCountResponse>(
          ctx,
          'PeopleService',
          'PendingFriendRequestCount',
          request,
          PendingFriendRequestCountResponse());

  /// SendFriendRequest sends a request, or accepts theirs when they already asked.
  $async.Future<SendFriendRequestResponse> sendFriendRequest(
          $pb.ClientContext? ctx, SendFriendRequestRequest request) =>
      _client.invoke<SendFriendRequestResponse>(ctx, 'PeopleService',
          'SendFriendRequest', request, SendFriendRequestResponse());
  $async.Future<RespondFriendRequestResponse> respondFriendRequest(
          $pb.ClientContext? ctx, RespondFriendRequestRequest request) =>
      _client.invoke<RespondFriendRequestResponse>(ctx, 'PeopleService',
          'RespondFriendRequest', request, RespondFriendRequestResponse());
  $async.Future<CancelFriendRequestResponse> cancelFriendRequest(
          $pb.ClientContext? ctx, CancelFriendRequestRequest request) =>
      _client.invoke<CancelFriendRequestResponse>(ctx, 'PeopleService',
          'CancelFriendRequest', request, CancelFriendRequestResponse());

  /// MarkFriendRequestsSeen clears the Friends badge: the pending requests stay to answer, and only newer ones count again.
  $async.Future<MarkFriendRequestsSeenResponse> markFriendRequestsSeen(
          $pb.ClientContext? ctx, MarkFriendRequestsSeenRequest request) =>
      _client.invoke<MarkFriendRequestsSeenResponse>(ctx, 'PeopleService',
          'MarkFriendRequestsSeen', request, MarkFriendRequestsSeenResponse());
  $async.Future<UnfriendResponse> unfriend(
          $pb.ClientContext? ctx, UnfriendRequest request) =>
      _client.invoke<UnfriendResponse>(
          ctx, 'PeopleService', 'Unfriend', request, UnfriendResponse());

  /// BlockUser ends any friendship and request between the two; the other person isn't told.
  $async.Future<BlockUserResponse> blockUser(
          $pb.ClientContext? ctx, BlockUserRequest request) =>
      _client.invoke<BlockUserResponse>(
          ctx, 'PeopleService', 'BlockUser', request, BlockUserResponse());
  $async.Future<UnblockUserResponse> unblockUser(
          $pb.ClientContext? ctx, UnblockUserRequest request) =>
      _client.invoke<UnblockUserResponse>(
          ctx, 'PeopleService', 'UnblockUser', request, UnblockUserResponse());
  $async.Future<MuteUserResponse> muteUser(
          $pb.ClientContext? ctx, MuteUserRequest request) =>
      _client.invoke<MuteUserResponse>(
          ctx, 'PeopleService', 'MuteUser', request, MuteUserResponse());

  /// SearchPeople finds people by name, username or department (60 searches a minute per user).
  $async.Future<SearchPeopleResponse> searchPeople(
          $pb.ClientContext? ctx, SearchPeopleRequest request) =>
      _client.invoke<SearchPeopleResponse>(ctx, 'PeopleService', 'SearchPeople',
          request, SearchPeopleResponse());
  $async.Future<PeopleYouMayKnowResponse> peopleYouMayKnow(
          $pb.ClientContext? ctx, PeopleYouMayKnowRequest request) =>
      _client.invoke<PeopleYouMayKnowResponse>(ctx, 'PeopleService',
          'PeopleYouMayKnow', request, PeopleYouMayKnowResponse());
  $async.Future<DismissSuggestionResponse> dismissSuggestion(
          $pb.ClientContext? ctx, DismissSuggestionRequest request) =>
      _client.invoke<DismissSuggestionResponse>(ctx, 'PeopleService',
          'DismissSuggestion', request, DismissSuggestionResponse());
  $async.Future<SetUiStateResponse> setUiState(
          $pb.ClientContext? ctx, SetUiStateRequest request) =>
      _client.invoke<SetUiStateResponse>(
          ctx, 'PeopleService', 'SetUiState', request, SetUiStateResponse());
  $async.Future<SaveTourResponse> saveTour(
          $pb.ClientContext? ctx, SaveTourRequest request) =>
      _client.invoke<SaveTourResponse>(
          ctx, 'PeopleService', 'SaveTour', request, SaveTourResponse());
  $async.Future<RestartTourResponse> restartTour(
          $pb.ClientContext? ctx, RestartTourRequest request) =>
      _client.invoke<RestartTourResponse>(
          ctx, 'PeopleService', 'RestartTour', request, RestartTourResponse());
  $async.Future<SeeTipResponse> seeTip(
          $pb.ClientContext? ctx, SeeTipRequest request) =>
      _client.invoke<SeeTipResponse>(
          ctx, 'PeopleService', 'SeeTip', request, SeeTipResponse());

  /// ListUniversities lists universities (with whether signups are open), optionally those owning a domain.
  $async.Future<ListUniversitiesResponse> listUniversities(
          $pb.ClientContext? ctx, ListUniversitiesRequest request) =>
      _client.invoke<ListUniversitiesResponse>(ctx, 'PeopleService',
          'ListUniversities', request, ListUniversitiesResponse());

  /// DomainDirectory lists every email domain that admits students with its universities (the signup page's fast
  /// feedback; signed-out web).
  $async.Future<DomainDirectoryResponse> domainDirectory(
          $pb.ClientContext? ctx, DomainDirectoryRequest request) =>
      _client.invoke<DomainDirectoryResponse>(ctx, 'PeopleService',
          'DomainDirectory', request, DomainDirectoryResponse());

  /// RequestUniversity asks to be emailed when a university joins (signed out; the email stays in people).
  $async.Future<RequestUniversityResponse> requestUniversity(
          $pb.ClientContext? ctx, RequestUniversityRequest request) =>
      _client.invoke<RequestUniversityResponse>(ctx, 'PeopleService',
          'RequestUniversity', request, RequestUniversityResponse());
  $async.Future<ConfirmUniversityRequestResponse> confirmUniversityRequest(
          $pb.ClientContext? ctx, ConfirmUniversityRequestRequest request) =>
      _client.invoke<ConfirmUniversityRequestResponse>(
          ctx,
          'PeopleService',
          'ConfirmUniversityRequest',
          request,
          ConfirmUniversityRequestResponse());
  $async.Future<UnsubscribeUniversityRequestResponse>
      unsubscribeUniversityRequest($pb.ClientContext? ctx,
              UnsubscribeUniversityRequestRequest request) =>
          _client.invoke<UnsubscribeUniversityRequestResponse>(
              ctx,
              'PeopleService',
              'UnsubscribeUniversityRequest',
              request,
              UnsubscribeUniversityRequestResponse());
  $async.Future<OpsUniversityRequestsResponse> opsUniversityRequests(
          $pb.ClientContext? ctx, OpsUniversityRequestsRequest request) =>
      _client.invoke<OpsUniversityRequestsResponse>(ctx, 'PeopleService',
          'OpsUniversityRequests', request, OpsUniversityRequestsResponse());
  $async.Future<OpsBatchesResponse> opsBatches(
          $pb.ClientContext? ctx, OpsBatchesRequest request) =>
      _client.invoke<OpsBatchesResponse>(
          ctx, 'PeopleService', 'OpsBatches', request, OpsBatchesResponse());
  $async.Future<OpsSetUniversityLiveResponse> opsSetUniversityLive(
          $pb.ClientContext? ctx, OpsSetUniversityLiveRequest request) =>
      _client.invoke<OpsSetUniversityLiveResponse>(ctx, 'PeopleService',
          'OpsSetUniversityLive', request, OpsSetUniversityLiveResponse());
  $async.Future<OpsOpenAllUniversitiesResponse> opsOpenAllUniversities(
          $pb.ClientContext? ctx, OpsOpenAllUniversitiesRequest request) =>
      _client.invoke<OpsOpenAllUniversitiesResponse>(ctx, 'PeopleService',
          'OpsOpenAllUniversities', request, OpsOpenAllUniversitiesResponse());
  $async.Future<OpsAddUniDomainResponse> opsAddUniDomain(
          $pb.ClientContext? ctx, OpsAddUniDomainRequest request) =>
      _client.invoke<OpsAddUniDomainResponse>(ctx, 'PeopleService',
          'OpsAddUniDomain', request, OpsAddUniDomainResponse());
  $async.Future<OpsSetFinalYearBatchResponse> opsSetFinalYearBatch(
          $pb.ClientContext? ctx, OpsSetFinalYearBatchRequest request) =>
      _client.invoke<OpsSetFinalYearBatchResponse>(ctx, 'PeopleService',
          'OpsSetFinalYearBatch', request, OpsSetFinalYearBatchResponse());
  $async.Future<SaveDepartmentResponse> saveDepartment(
          $pb.ClientContext? ctx, SaveDepartmentRequest request) =>
      _client.invoke<SaveDepartmentResponse>(ctx, 'PeopleService',
          'SaveDepartment', request, SaveDepartmentResponse());
  $async.Future<DeleteDepartmentResponse> deleteDepartment(
          $pb.ClientContext? ctx, DeleteDepartmentRequest request) =>
      _client.invoke<DeleteDepartmentResponse>(ctx, 'PeopleService',
          'DeleteDepartment', request, DeleteDepartmentResponse());
  $async.Future<SaveProgrammeResponse> saveProgramme(
          $pb.ClientContext? ctx, SaveProgrammeRequest request) =>
      _client.invoke<SaveProgrammeResponse>(ctx, 'PeopleService',
          'SaveProgramme', request, SaveProgrammeResponse());
  $async.Future<DeleteProgrammeResponse> deleteProgramme(
          $pb.ClientContext? ctx, DeleteProgrammeRequest request) =>
      _client.invoke<DeleteProgrammeResponse>(ctx, 'PeopleService',
          'DeleteProgramme', request, DeleteProgrammeResponse());

  /// ClaimLaunchRecipients: the requesters a newly live university's launch email goes to (consented, confirmed,
  /// not unsubscribed, not yet emailed), marked notified in the same transaction (notify, W9). At most 500 a call.
  $async.Future<ClaimLaunchRecipientsResponse> claimLaunchRecipients(
          $pb.ClientContext? ctx, ClaimLaunchRecipientsRequest request) =>
      _client.invoke<ClaimLaunchRecipientsResponse>(ctx, 'PeopleService',
          'ClaimLaunchRecipients', request, ClaimLaunchRecipientsResponse());

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  $async.Future<ReportTargetsResponse> reportTargets(
          $pb.ClientContext? ctx, ReportTargetsRequest request) =>
      _client.invoke<ReportTargetsResponse>(ctx, 'PeopleService',
          'ReportTargets', request, ReportTargetsResponse());

  /// UniversityFacts: what the university portal shows about universities people owns (names, slugs, cities,
  /// domains, the final-year batch, departments with programmes and student counts). Market only, after its seat check.
  $async.Future<UniversityFactsResponse> universityFacts(
          $pb.ClientContext? ctx, UniversityFactsRequest request) =>
      _client.invoke<UniversityFactsResponse>(ctx, 'PeopleService',
          'UniversityFacts', request, UniversityFactsResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
