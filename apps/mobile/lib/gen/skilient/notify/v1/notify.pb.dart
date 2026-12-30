// This is a generated file - do not edit.
//
// Generated from skilient/notify/v1/notify.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'notify.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'notify.pbenum.dart';

class Notification extends $pb.GeneratedMessage {
  factory Notification({
    $core.String? id,
    $core.String? type,
    $core.String? category,
    $core.String? actorUsername,
    $core.String? actorName,
    $core.String? actorAvatarPath,
    $core.String? entityType,
    $core.String? entityId,
    $core.String? dataJson,
    $core.String? readAt,
    $core.String? createdAt,
  }) {
    final result = Notification._();
    if (id != null) result.id = id;
    if (type != null) result.type = type;
    if (category != null) result.category = category;
    if (actorUsername != null) result.actorUsername = actorUsername;
    if (actorName != null) result.actorName = actorName;
    if (actorAvatarPath != null) result.actorAvatarPath = actorAvatarPath;
    if (entityType != null) result.entityType = entityType;
    if (entityId != null) result.entityId = entityId;
    if (dataJson != null) result.dataJson = dataJson;
    if (readAt != null) result.readAt = readAt;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  Notification._();

  factory Notification.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Notification()..mergeFromBuffer(data, registry);
  factory Notification.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Notification()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Notification',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: Notification.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'type')
    ..aOS(3, _omitFieldNames ? '' : 'category')
    ..aOS(4, _omitFieldNames ? '' : 'actorUsername')
    ..aOS(5, _omitFieldNames ? '' : 'actorName')
    ..aOS(6, _omitFieldNames ? '' : 'actorAvatarPath')
    ..aOS(7, _omitFieldNames ? '' : 'entityType')
    ..aOS(8, _omitFieldNames ? '' : 'entityId')
    ..aOS(9, _omitFieldNames ? '' : 'dataJson')
    ..aOS(10, _omitFieldNames ? '' : 'readAt')
    ..aOS(11, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Notification clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Notification copyWith(void Function(Notification) updates) =>
      super.copyWith((message) => updates(message as Notification))
          as Notification;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Notification() / Notification.new instead')
  static Notification create() => Notification._();
  static $pb.GeneratedMessage $_createMessage() => Notification._();
  @$core.override
  Notification createEmptyInstance() => Notification._();
  @$core.pragma('dart2js:noInline')
  static Notification getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Notification>(
          Notification.$_createMessage);
  static Notification? _defaultInstance;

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
  $core.String get category => $_getSZ(2);
  @$pb.TagNumber(3)
  set category($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCategory() => $_has(2);
  @$pb.TagNumber(3)
  void clearCategory() => $_clearField(3);

  /// Empty where the reader may not see the actor's profile.
  @$pb.TagNumber(4)
  $core.String get actorUsername => $_getSZ(3);
  @$pb.TagNumber(4)
  set actorUsername($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasActorUsername() => $_has(3);
  @$pb.TagNumber(4)
  void clearActorUsername() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get actorName => $_getSZ(4);
  @$pb.TagNumber(5)
  set actorName($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasActorName() => $_has(4);
  @$pb.TagNumber(5)
  void clearActorName() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get actorAvatarPath => $_getSZ(5);
  @$pb.TagNumber(6)
  set actorAvatarPath($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasActorAvatarPath() => $_has(5);
  @$pb.TagNumber(6)
  void clearActorAvatarPath() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get entityType => $_getSZ(6);
  @$pb.TagNumber(7)
  set entityType($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasEntityType() => $_has(6);
  @$pb.TagNumber(7)
  void clearEntityType() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get entityId => $_getSZ(7);
  @$pb.TagNumber(8)
  set entityId($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasEntityId() => $_has(7);
  @$pb.TagNumber(8)
  void clearEntityId() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get dataJson => $_getSZ(8);
  @$pb.TagNumber(9)
  set dataJson($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasDataJson() => $_has(8);
  @$pb.TagNumber(9)
  void clearDataJson() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get readAt => $_getSZ(9);
  @$pb.TagNumber(10)
  set readAt($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasReadAt() => $_has(9);
  @$pb.TagNumber(10)
  void clearReadAt() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get createdAt => $_getSZ(10);
  @$pb.TagNumber(11)
  set createdAt($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasCreatedAt() => $_has(10);
  @$pb.TagNumber(11)
  void clearCreatedAt() => $_clearField(11);
}

class MyNotificationsRequest extends $pb.GeneratedMessage {
  factory MyNotificationsRequest({
    $core.String? before,
    $core.int? limit,
  }) {
    final result = MyNotificationsRequest._();
    if (before != null) result.before = before;
    if (limit != null) result.limit = limit;
    return result;
  }

  MyNotificationsRequest._();

  factory MyNotificationsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyNotificationsRequest()..mergeFromBuffer(data, registry);
  factory MyNotificationsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyNotificationsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyNotificationsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: MyNotificationsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'before')
    ..aI(2, _omitFieldNames ? '' : 'limit')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyNotificationsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyNotificationsRequest copyWith(
          void Function(MyNotificationsRequest) updates) =>
      super.copyWith((message) => updates(message as MyNotificationsRequest))
          as MyNotificationsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyNotificationsRequest() / MyNotificationsRequest.new instead')
  static MyNotificationsRequest create() => MyNotificationsRequest._();
  static $pb.GeneratedMessage $_createMessage() => MyNotificationsRequest._();
  @$core.override
  MyNotificationsRequest createEmptyInstance() => MyNotificationsRequest._();
  @$core.pragma('dart2js:noInline')
  static MyNotificationsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyNotificationsRequest>(
          MyNotificationsRequest.$_createMessage);
  static MyNotificationsRequest? _defaultInstance;

  /// Only notices made before this time (RFC 3339); empty for the newest.
  @$pb.TagNumber(1)
  $core.String get before => $_getSZ(0);
  @$pb.TagNumber(1)
  set before($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBefore() => $_has(0);
  @$pb.TagNumber(1)
  void clearBefore() => $_clearField(1);

  /// 1 to 50; 0 means 50.
  @$pb.TagNumber(2)
  $core.int get limit => $_getIZ(1);
  @$pb.TagNumber(2)
  set limit($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLimit() => $_has(1);
  @$pb.TagNumber(2)
  void clearLimit() => $_clearField(2);
}

class MyNotificationsResponse extends $pb.GeneratedMessage {
  factory MyNotificationsResponse({
    $core.Iterable<Notification>? notifications,
  }) {
    final result = MyNotificationsResponse._();
    if (notifications != null) result.notifications.addAll(notifications);
    return result;
  }

  MyNotificationsResponse._();

  factory MyNotificationsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyNotificationsResponse()..mergeFromBuffer(data, registry);
  factory MyNotificationsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyNotificationsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyNotificationsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: MyNotificationsResponse.$_createMessage)
    ..pPM<Notification>(1, _omitFieldNames ? '' : 'notifications',
        subBuilder: Notification.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyNotificationsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyNotificationsResponse copyWith(
          void Function(MyNotificationsResponse) updates) =>
      super.copyWith((message) => updates(message as MyNotificationsResponse))
          as MyNotificationsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyNotificationsResponse() / MyNotificationsResponse.new instead')
  static MyNotificationsResponse create() => MyNotificationsResponse._();
  static $pb.GeneratedMessage $_createMessage() => MyNotificationsResponse._();
  @$core.override
  MyNotificationsResponse createEmptyInstance() => MyNotificationsResponse._();
  @$core.pragma('dart2js:noInline')
  static MyNotificationsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyNotificationsResponse>(
          MyNotificationsResponse.$_createMessage);
  static MyNotificationsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Notification> get notifications => $_getList(0);
}

class UnreadCountRequest extends $pb.GeneratedMessage {
  factory UnreadCountRequest() => UnreadCountRequest._();

  UnreadCountRequest._();

  factory UnreadCountRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnreadCountRequest()..mergeFromBuffer(data, registry);
  factory UnreadCountRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnreadCountRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UnreadCountRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: UnreadCountRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnreadCountRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnreadCountRequest copyWith(void Function(UnreadCountRequest) updates) =>
      super.copyWith((message) => updates(message as UnreadCountRequest))
          as UnreadCountRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UnreadCountRequest() / UnreadCountRequest.new instead')
  static UnreadCountRequest create() => UnreadCountRequest._();
  static $pb.GeneratedMessage $_createMessage() => UnreadCountRequest._();
  @$core.override
  UnreadCountRequest createEmptyInstance() => UnreadCountRequest._();
  @$core.pragma('dart2js:noInline')
  static UnreadCountRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UnreadCountRequest>(
          UnreadCountRequest.$_createMessage);
  static UnreadCountRequest? _defaultInstance;
}

class UnreadCountResponse extends $pb.GeneratedMessage {
  factory UnreadCountResponse({
    $core.int? count,
  }) {
    final result = UnreadCountResponse._();
    if (count != null) result.count = count;
    return result;
  }

  UnreadCountResponse._();

  factory UnreadCountResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnreadCountResponse()..mergeFromBuffer(data, registry);
  factory UnreadCountResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnreadCountResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UnreadCountResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: UnreadCountResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'count')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnreadCountResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnreadCountResponse copyWith(void Function(UnreadCountResponse) updates) =>
      super.copyWith((message) => updates(message as UnreadCountResponse))
          as UnreadCountResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use UnreadCountResponse() / UnreadCountResponse.new instead')
  static UnreadCountResponse create() => UnreadCountResponse._();
  static $pb.GeneratedMessage $_createMessage() => UnreadCountResponse._();
  @$core.override
  UnreadCountResponse createEmptyInstance() => UnreadCountResponse._();
  @$core.pragma('dart2js:noInline')
  static UnreadCountResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UnreadCountResponse>(
          UnreadCountResponse.$_createMessage);
  static UnreadCountResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get count => $_getIZ(0);
  @$pb.TagNumber(1)
  set count($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCount() => $_has(0);
  @$pb.TagNumber(1)
  void clearCount() => $_clearField(1);
}

class MarkReadRequest extends $pb.GeneratedMessage {
  factory MarkReadRequest({
    $core.String? id,
  }) {
    final result = MarkReadRequest._();
    if (id != null) result.id = id;
    return result;
  }

  MarkReadRequest._();

  factory MarkReadRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkReadRequest()..mergeFromBuffer(data, registry);
  factory MarkReadRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkReadRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkReadRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: MarkReadRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkReadRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkReadRequest copyWith(void Function(MarkReadRequest) updates) =>
      super.copyWith((message) => updates(message as MarkReadRequest))
          as MarkReadRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MarkReadRequest() / MarkReadRequest.new instead')
  static MarkReadRequest create() => MarkReadRequest._();
  static $pb.GeneratedMessage $_createMessage() => MarkReadRequest._();
  @$core.override
  MarkReadRequest createEmptyInstance() => MarkReadRequest._();
  @$core.pragma('dart2js:noInline')
  static MarkReadRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MarkReadRequest>(
          MarkReadRequest.$_createMessage);
  static MarkReadRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class MarkReadResponse extends $pb.GeneratedMessage {
  factory MarkReadResponse() => MarkReadResponse._();

  MarkReadResponse._();

  factory MarkReadResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkReadResponse()..mergeFromBuffer(data, registry);
  factory MarkReadResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkReadResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkReadResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: MarkReadResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkReadResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkReadResponse copyWith(void Function(MarkReadResponse) updates) =>
      super.copyWith((message) => updates(message as MarkReadResponse))
          as MarkReadResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MarkReadResponse() / MarkReadResponse.new instead')
  static MarkReadResponse create() => MarkReadResponse._();
  static $pb.GeneratedMessage $_createMessage() => MarkReadResponse._();
  @$core.override
  MarkReadResponse createEmptyInstance() => MarkReadResponse._();
  @$core.pragma('dart2js:noInline')
  static MarkReadResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MarkReadResponse>(
          MarkReadResponse.$_createMessage);
  static MarkReadResponse? _defaultInstance;
}

class MarkAllReadRequest extends $pb.GeneratedMessage {
  factory MarkAllReadRequest() => MarkAllReadRequest._();

  MarkAllReadRequest._();

  factory MarkAllReadRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkAllReadRequest()..mergeFromBuffer(data, registry);
  factory MarkAllReadRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkAllReadRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkAllReadRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: MarkAllReadRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkAllReadRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkAllReadRequest copyWith(void Function(MarkAllReadRequest) updates) =>
      super.copyWith((message) => updates(message as MarkAllReadRequest))
          as MarkAllReadRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MarkAllReadRequest() / MarkAllReadRequest.new instead')
  static MarkAllReadRequest create() => MarkAllReadRequest._();
  static $pb.GeneratedMessage $_createMessage() => MarkAllReadRequest._();
  @$core.override
  MarkAllReadRequest createEmptyInstance() => MarkAllReadRequest._();
  @$core.pragma('dart2js:noInline')
  static MarkAllReadRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MarkAllReadRequest>(
          MarkAllReadRequest.$_createMessage);
  static MarkAllReadRequest? _defaultInstance;
}

class MarkAllReadResponse extends $pb.GeneratedMessage {
  factory MarkAllReadResponse({
    $core.int? count,
  }) {
    final result = MarkAllReadResponse._();
    if (count != null) result.count = count;
    return result;
  }

  MarkAllReadResponse._();

  factory MarkAllReadResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkAllReadResponse()..mergeFromBuffer(data, registry);
  factory MarkAllReadResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkAllReadResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkAllReadResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: MarkAllReadResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'count')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkAllReadResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkAllReadResponse copyWith(void Function(MarkAllReadResponse) updates) =>
      super.copyWith((message) => updates(message as MarkAllReadResponse))
          as MarkAllReadResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use MarkAllReadResponse() / MarkAllReadResponse.new instead')
  static MarkAllReadResponse create() => MarkAllReadResponse._();
  static $pb.GeneratedMessage $_createMessage() => MarkAllReadResponse._();
  @$core.override
  MarkAllReadResponse createEmptyInstance() => MarkAllReadResponse._();
  @$core.pragma('dart2js:noInline')
  static MarkAllReadResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MarkAllReadResponse>(
          MarkAllReadResponse.$_createMessage);
  static MarkAllReadResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get count => $_getIZ(0);
  @$pb.TagNumber(1)
  set count($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCount() => $_has(0);
  @$pb.TagNumber(1)
  void clearCount() => $_clearField(1);
}

class TouchActivityRequest extends $pb.GeneratedMessage {
  factory TouchActivityRequest() => TouchActivityRequest._();

  TouchActivityRequest._();

  factory TouchActivityRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TouchActivityRequest()..mergeFromBuffer(data, registry);
  factory TouchActivityRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TouchActivityRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TouchActivityRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: TouchActivityRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TouchActivityRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TouchActivityRequest copyWith(void Function(TouchActivityRequest) updates) =>
      super.copyWith((message) => updates(message as TouchActivityRequest))
          as TouchActivityRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use TouchActivityRequest() / TouchActivityRequest.new instead')
  static TouchActivityRequest create() => TouchActivityRequest._();
  static $pb.GeneratedMessage $_createMessage() => TouchActivityRequest._();
  @$core.override
  TouchActivityRequest createEmptyInstance() => TouchActivityRequest._();
  @$core.pragma('dart2js:noInline')
  static TouchActivityRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TouchActivityRequest>(
          TouchActivityRequest.$_createMessage);
  static TouchActivityRequest? _defaultInstance;
}

class TouchActivityResponse extends $pb.GeneratedMessage {
  factory TouchActivityResponse() => TouchActivityResponse._();

  TouchActivityResponse._();

  factory TouchActivityResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TouchActivityResponse()..mergeFromBuffer(data, registry);
  factory TouchActivityResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TouchActivityResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TouchActivityResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: TouchActivityResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TouchActivityResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TouchActivityResponse copyWith(
          void Function(TouchActivityResponse) updates) =>
      super.copyWith((message) => updates(message as TouchActivityResponse))
          as TouchActivityResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use TouchActivityResponse() / TouchActivityResponse.new instead')
  static TouchActivityResponse create() => TouchActivityResponse._();
  static $pb.GeneratedMessage $_createMessage() => TouchActivityResponse._();
  @$core.override
  TouchActivityResponse createEmptyInstance() => TouchActivityResponse._();
  @$core.pragma('dart2js:noInline')
  static TouchActivityResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TouchActivityResponse>(
          TouchActivityResponse.$_createMessage);
  static TouchActivityResponse? _defaultInstance;
}

class MySettingsRequest extends $pb.GeneratedMessage {
  factory MySettingsRequest() => MySettingsRequest._();

  MySettingsRequest._();

  factory MySettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySettingsRequest()..mergeFromBuffer(data, registry);
  factory MySettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MySettingsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: MySettingsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySettingsRequest copyWith(void Function(MySettingsRequest) updates) =>
      super.copyWith((message) => updates(message as MySettingsRequest))
          as MySettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MySettingsRequest() / MySettingsRequest.new instead')
  static MySettingsRequest create() => MySettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() => MySettingsRequest._();
  @$core.override
  MySettingsRequest createEmptyInstance() => MySettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static MySettingsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MySettingsRequest>(
          MySettingsRequest.$_createMessage);
  static MySettingsRequest? _defaultInstance;
}

class MySettingsResponse_Category extends $pb.GeneratedMessage {
  factory MySettingsResponse_Category({
    $core.String? category,
    $core.String? label,
    $core.String? description,
    EmailChannel? channel,
    $core.bool? allowInstant,
  }) {
    final result = MySettingsResponse_Category._();
    if (category != null) result.category = category;
    if (label != null) result.label = label;
    if (description != null) result.description = description;
    if (channel != null) result.channel = channel;
    if (allowInstant != null) result.allowInstant = allowInstant;
    return result;
  }

  MySettingsResponse_Category._();

  factory MySettingsResponse_Category.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySettingsResponse_Category()..mergeFromBuffer(data, registry);
  factory MySettingsResponse_Category.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySettingsResponse_Category()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MySettingsResponse.Category',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: MySettingsResponse_Category.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'category')
    ..aOS(2, _omitFieldNames ? '' : 'label')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..aE<EmailChannel>(4, _omitFieldNames ? '' : 'channel',
        enumValues: EmailChannel.values)
    ..aOB(5, _omitFieldNames ? '' : 'allowInstant')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySettingsResponse_Category clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySettingsResponse_Category copyWith(
          void Function(MySettingsResponse_Category) updates) =>
      super.copyWith(
              (message) => updates(message as MySettingsResponse_Category))
          as MySettingsResponse_Category;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MySettingsResponse_Category() / MySettingsResponse_Category.new instead')
  static MySettingsResponse_Category create() =>
      MySettingsResponse_Category._();
  static $pb.GeneratedMessage $_createMessage() =>
      MySettingsResponse_Category._();
  @$core.override
  MySettingsResponse_Category createEmptyInstance() =>
      MySettingsResponse_Category._();
  @$core.pragma('dart2js:noInline')
  static MySettingsResponse_Category getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MySettingsResponse_Category>(
          MySettingsResponse_Category.$_createMessage);
  static MySettingsResponse_Category? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get category => $_getSZ(0);
  @$pb.TagNumber(1)
  set category($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCategory() => $_has(0);
  @$pb.TagNumber(1)
  void clearCategory() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get label => $_getSZ(1);
  @$pb.TagNumber(2)
  set label($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLabel() => $_has(1);
  @$pb.TagNumber(2)
  void clearLabel() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get description => $_getSZ(2);
  @$pb.TagNumber(3)
  set description($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDescription() => $_has(2);
  @$pb.TagNumber(3)
  void clearDescription() => $_clearField(3);

  @$pb.TagNumber(4)
  EmailChannel get channel => $_getN(3);
  @$pb.TagNumber(4)
  set channel(EmailChannel value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasChannel() => $_has(3);
  @$pb.TagNumber(4)
  void clearChannel() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get allowInstant => $_getBF(4);
  @$pb.TagNumber(5)
  set allowInstant($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAllowInstant() => $_has(4);
  @$pb.TagNumber(5)
  void clearAllowInstant() => $_clearField(5);
}

class MySettingsResponse extends $pb.GeneratedMessage {
  factory MySettingsResponse({
    $core.Iterable<MySettingsResponse_Category>? categories,
  }) {
    final result = MySettingsResponse._();
    if (categories != null) result.categories.addAll(categories);
    return result;
  }

  MySettingsResponse._();

  factory MySettingsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySettingsResponse()..mergeFromBuffer(data, registry);
  factory MySettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MySettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MySettingsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: MySettingsResponse.$_createMessage)
    ..pPM<MySettingsResponse_Category>(1, _omitFieldNames ? '' : 'categories',
        subBuilder: MySettingsResponse_Category.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MySettingsResponse copyWith(void Function(MySettingsResponse) updates) =>
      super.copyWith((message) => updates(message as MySettingsResponse))
          as MySettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MySettingsResponse() / MySettingsResponse.new instead')
  static MySettingsResponse create() => MySettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() => MySettingsResponse._();
  @$core.override
  MySettingsResponse createEmptyInstance() => MySettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static MySettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MySettingsResponse>(
          MySettingsResponse.$_createMessage);
  static MySettingsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<MySettingsResponse_Category> get categories => $_getList(0);
}

class SetPrefRequest extends $pb.GeneratedMessage {
  factory SetPrefRequest({
    $core.String? category,
    EmailChannel? channel,
  }) {
    final result = SetPrefRequest._();
    if (category != null) result.category = category;
    if (channel != null) result.channel = channel;
    return result;
  }

  SetPrefRequest._();

  factory SetPrefRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetPrefRequest()..mergeFromBuffer(data, registry);
  factory SetPrefRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetPrefRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetPrefRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: SetPrefRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'category')
    ..aE<EmailChannel>(2, _omitFieldNames ? '' : 'channel',
        enumValues: EmailChannel.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetPrefRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetPrefRequest copyWith(void Function(SetPrefRequest) updates) =>
      super.copyWith((message) => updates(message as SetPrefRequest))
          as SetPrefRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetPrefRequest() / SetPrefRequest.new instead')
  static SetPrefRequest create() => SetPrefRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetPrefRequest._();
  @$core.override
  SetPrefRequest createEmptyInstance() => SetPrefRequest._();
  @$core.pragma('dart2js:noInline')
  static SetPrefRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetPrefRequest>(
          SetPrefRequest.$_createMessage);
  static SetPrefRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get category => $_getSZ(0);
  @$pb.TagNumber(1)
  set category($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCategory() => $_has(0);
  @$pb.TagNumber(1)
  void clearCategory() => $_clearField(1);

  @$pb.TagNumber(2)
  EmailChannel get channel => $_getN(1);
  @$pb.TagNumber(2)
  set channel(EmailChannel value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasChannel() => $_has(1);
  @$pb.TagNumber(2)
  void clearChannel() => $_clearField(2);
}

class SetPrefResponse extends $pb.GeneratedMessage {
  factory SetPrefResponse() => SetPrefResponse._();

  SetPrefResponse._();

  factory SetPrefResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetPrefResponse()..mergeFromBuffer(data, registry);
  factory SetPrefResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetPrefResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetPrefResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: SetPrefResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetPrefResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetPrefResponse copyWith(void Function(SetPrefResponse) updates) =>
      super.copyWith((message) => updates(message as SetPrefResponse))
          as SetPrefResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetPrefResponse() / SetPrefResponse.new instead')
  static SetPrefResponse create() => SetPrefResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetPrefResponse._();
  @$core.override
  SetPrefResponse createEmptyInstance() => SetPrefResponse._();
  @$core.pragma('dart2js:noInline')
  static SetPrefResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetPrefResponse>(
          SetPrefResponse.$_createMessage);
  static SetPrefResponse? _defaultInstance;
}

class PushPublicKeyRequest extends $pb.GeneratedMessage {
  factory PushPublicKeyRequest() => PushPublicKeyRequest._();

  PushPublicKeyRequest._();

  factory PushPublicKeyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PushPublicKeyRequest()..mergeFromBuffer(data, registry);
  factory PushPublicKeyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PushPublicKeyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PushPublicKeyRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: PushPublicKeyRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PushPublicKeyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PushPublicKeyRequest copyWith(void Function(PushPublicKeyRequest) updates) =>
      super.copyWith((message) => updates(message as PushPublicKeyRequest))
          as PushPublicKeyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PushPublicKeyRequest() / PushPublicKeyRequest.new instead')
  static PushPublicKeyRequest create() => PushPublicKeyRequest._();
  static $pb.GeneratedMessage $_createMessage() => PushPublicKeyRequest._();
  @$core.override
  PushPublicKeyRequest createEmptyInstance() => PushPublicKeyRequest._();
  @$core.pragma('dart2js:noInline')
  static PushPublicKeyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PushPublicKeyRequest>(
          PushPublicKeyRequest.$_createMessage);
  static PushPublicKeyRequest? _defaultInstance;
}

class PushPublicKeyResponse extends $pb.GeneratedMessage {
  factory PushPublicKeyResponse({
    $core.String? publicKey,
  }) {
    final result = PushPublicKeyResponse._();
    if (publicKey != null) result.publicKey = publicKey;
    return result;
  }

  PushPublicKeyResponse._();

  factory PushPublicKeyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PushPublicKeyResponse()..mergeFromBuffer(data, registry);
  factory PushPublicKeyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PushPublicKeyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PushPublicKeyResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: PushPublicKeyResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'publicKey')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PushPublicKeyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PushPublicKeyResponse copyWith(
          void Function(PushPublicKeyResponse) updates) =>
      super.copyWith((message) => updates(message as PushPublicKeyResponse))
          as PushPublicKeyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PushPublicKeyResponse() / PushPublicKeyResponse.new instead')
  static PushPublicKeyResponse create() => PushPublicKeyResponse._();
  static $pb.GeneratedMessage $_createMessage() => PushPublicKeyResponse._();
  @$core.override
  PushPublicKeyResponse createEmptyInstance() => PushPublicKeyResponse._();
  @$core.pragma('dart2js:noInline')
  static PushPublicKeyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PushPublicKeyResponse>(
          PushPublicKeyResponse.$_createMessage);
  static PushPublicKeyResponse? _defaultInstance;

  /// Empty until the VAPID keys are set up.
  @$pb.TagNumber(1)
  $core.String get publicKey => $_getSZ(0);
  @$pb.TagNumber(1)
  set publicKey($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPublicKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearPublicKey() => $_clearField(1);
}

class MyPushSettingsRequest extends $pb.GeneratedMessage {
  factory MyPushSettingsRequest() => MyPushSettingsRequest._();

  MyPushSettingsRequest._();

  factory MyPushSettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyPushSettingsRequest()..mergeFromBuffer(data, registry);
  factory MyPushSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyPushSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyPushSettingsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: MyPushSettingsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyPushSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyPushSettingsRequest copyWith(
          void Function(MyPushSettingsRequest) updates) =>
      super.copyWith((message) => updates(message as MyPushSettingsRequest))
          as MyPushSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyPushSettingsRequest() / MyPushSettingsRequest.new instead')
  static MyPushSettingsRequest create() => MyPushSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() => MyPushSettingsRequest._();
  @$core.override
  MyPushSettingsRequest createEmptyInstance() => MyPushSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static MyPushSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyPushSettingsRequest>(
          MyPushSettingsRequest.$_createMessage);
  static MyPushSettingsRequest? _defaultInstance;
}

class MyPushSettingsResponse_Category extends $pb.GeneratedMessage {
  factory MyPushSettingsResponse_Category({
    $core.String? category,
    $core.String? label,
    $core.bool? push,
  }) {
    final result = MyPushSettingsResponse_Category._();
    if (category != null) result.category = category;
    if (label != null) result.label = label;
    if (push != null) result.push = push;
    return result;
  }

  MyPushSettingsResponse_Category._();

  factory MyPushSettingsResponse_Category.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyPushSettingsResponse_Category()..mergeFromBuffer(data, registry);
  factory MyPushSettingsResponse_Category.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyPushSettingsResponse_Category()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyPushSettingsResponse.Category',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: MyPushSettingsResponse_Category.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'category')
    ..aOS(2, _omitFieldNames ? '' : 'label')
    ..aOB(3, _omitFieldNames ? '' : 'push')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyPushSettingsResponse_Category clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyPushSettingsResponse_Category copyWith(
          void Function(MyPushSettingsResponse_Category) updates) =>
      super.copyWith(
              (message) => updates(message as MyPushSettingsResponse_Category))
          as MyPushSettingsResponse_Category;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyPushSettingsResponse_Category() / MyPushSettingsResponse_Category.new instead')
  static MyPushSettingsResponse_Category create() =>
      MyPushSettingsResponse_Category._();
  static $pb.GeneratedMessage $_createMessage() =>
      MyPushSettingsResponse_Category._();
  @$core.override
  MyPushSettingsResponse_Category createEmptyInstance() =>
      MyPushSettingsResponse_Category._();
  @$core.pragma('dart2js:noInline')
  static MyPushSettingsResponse_Category getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyPushSettingsResponse_Category>(
          MyPushSettingsResponse_Category.$_createMessage);
  static MyPushSettingsResponse_Category? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get category => $_getSZ(0);
  @$pb.TagNumber(1)
  set category($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCategory() => $_has(0);
  @$pb.TagNumber(1)
  void clearCategory() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get label => $_getSZ(1);
  @$pb.TagNumber(2)
  set label($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLabel() => $_has(1);
  @$pb.TagNumber(2)
  void clearLabel() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get push => $_getBF(2);
  @$pb.TagNumber(3)
  set push($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPush() => $_has(2);
  @$pb.TagNumber(3)
  void clearPush() => $_clearField(3);
}

class MyPushSettingsResponse extends $pb.GeneratedMessage {
  factory MyPushSettingsResponse({
    $core.int? devices,
    $core.Iterable<MyPushSettingsResponse_Category>? categories,
  }) {
    final result = MyPushSettingsResponse._();
    if (devices != null) result.devices = devices;
    if (categories != null) result.categories.addAll(categories);
    return result;
  }

  MyPushSettingsResponse._();

  factory MyPushSettingsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyPushSettingsResponse()..mergeFromBuffer(data, registry);
  factory MyPushSettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyPushSettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyPushSettingsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: MyPushSettingsResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'devices')
    ..pPM<MyPushSettingsResponse_Category>(
        2, _omitFieldNames ? '' : 'categories',
        subBuilder: MyPushSettingsResponse_Category.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyPushSettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyPushSettingsResponse copyWith(
          void Function(MyPushSettingsResponse) updates) =>
      super.copyWith((message) => updates(message as MyPushSettingsResponse))
          as MyPushSettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MyPushSettingsResponse() / MyPushSettingsResponse.new instead')
  static MyPushSettingsResponse create() => MyPushSettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() => MyPushSettingsResponse._();
  @$core.override
  MyPushSettingsResponse createEmptyInstance() => MyPushSettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static MyPushSettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MyPushSettingsResponse>(
          MyPushSettingsResponse.$_createMessage);
  static MyPushSettingsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get devices => $_getIZ(0);
  @$pb.TagNumber(1)
  set devices($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDevices() => $_has(0);
  @$pb.TagNumber(1)
  void clearDevices() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<MyPushSettingsResponse_Category> get categories => $_getList(1);
}

class SetPushPrefRequest extends $pb.GeneratedMessage {
  factory SetPushPrefRequest({
    $core.String? category,
    $core.bool? on,
  }) {
    final result = SetPushPrefRequest._();
    if (category != null) result.category = category;
    if (on != null) result.on = on;
    return result;
  }

  SetPushPrefRequest._();

  factory SetPushPrefRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetPushPrefRequest()..mergeFromBuffer(data, registry);
  factory SetPushPrefRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetPushPrefRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetPushPrefRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: SetPushPrefRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'category')
    ..aOB(2, _omitFieldNames ? '' : 'on')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetPushPrefRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetPushPrefRequest copyWith(void Function(SetPushPrefRequest) updates) =>
      super.copyWith((message) => updates(message as SetPushPrefRequest))
          as SetPushPrefRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetPushPrefRequest() / SetPushPrefRequest.new instead')
  static SetPushPrefRequest create() => SetPushPrefRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetPushPrefRequest._();
  @$core.override
  SetPushPrefRequest createEmptyInstance() => SetPushPrefRequest._();
  @$core.pragma('dart2js:noInline')
  static SetPushPrefRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetPushPrefRequest>(
          SetPushPrefRequest.$_createMessage);
  static SetPushPrefRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get category => $_getSZ(0);
  @$pb.TagNumber(1)
  set category($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCategory() => $_has(0);
  @$pb.TagNumber(1)
  void clearCategory() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get on => $_getBF(1);
  @$pb.TagNumber(2)
  set on($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOn() => $_has(1);
  @$pb.TagNumber(2)
  void clearOn() => $_clearField(2);
}

class SetPushPrefResponse extends $pb.GeneratedMessage {
  factory SetPushPrefResponse() => SetPushPrefResponse._();

  SetPushPrefResponse._();

  factory SetPushPrefResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetPushPrefResponse()..mergeFromBuffer(data, registry);
  factory SetPushPrefResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetPushPrefResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetPushPrefResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: SetPushPrefResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetPushPrefResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetPushPrefResponse copyWith(void Function(SetPushPrefResponse) updates) =>
      super.copyWith((message) => updates(message as SetPushPrefResponse))
          as SetPushPrefResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SetPushPrefResponse() / SetPushPrefResponse.new instead')
  static SetPushPrefResponse create() => SetPushPrefResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetPushPrefResponse._();
  @$core.override
  SetPushPrefResponse createEmptyInstance() => SetPushPrefResponse._();
  @$core.pragma('dart2js:noInline')
  static SetPushPrefResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetPushPrefResponse>(
          SetPushPrefResponse.$_createMessage);
  static SetPushPrefResponse? _defaultInstance;
}

class SavePushSubscriptionRequest extends $pb.GeneratedMessage {
  factory SavePushSubscriptionRequest({
    $core.String? endpoint,
    $core.String? p256dh,
    $core.String? auth,
    $core.String? userAgent,
  }) {
    final result = SavePushSubscriptionRequest._();
    if (endpoint != null) result.endpoint = endpoint;
    if (p256dh != null) result.p256dh = p256dh;
    if (auth != null) result.auth = auth;
    if (userAgent != null) result.userAgent = userAgent;
    return result;
  }

  SavePushSubscriptionRequest._();

  factory SavePushSubscriptionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SavePushSubscriptionRequest()..mergeFromBuffer(data, registry);
  factory SavePushSubscriptionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SavePushSubscriptionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SavePushSubscriptionRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: SavePushSubscriptionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'endpoint')
    ..aOS(2, _omitFieldNames ? '' : 'p256dh')
    ..aOS(3, _omitFieldNames ? '' : 'auth')
    ..aOS(4, _omitFieldNames ? '' : 'userAgent')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SavePushSubscriptionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SavePushSubscriptionRequest copyWith(
          void Function(SavePushSubscriptionRequest) updates) =>
      super.copyWith(
              (message) => updates(message as SavePushSubscriptionRequest))
          as SavePushSubscriptionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SavePushSubscriptionRequest() / SavePushSubscriptionRequest.new instead')
  static SavePushSubscriptionRequest create() =>
      SavePushSubscriptionRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SavePushSubscriptionRequest._();
  @$core.override
  SavePushSubscriptionRequest createEmptyInstance() =>
      SavePushSubscriptionRequest._();
  @$core.pragma('dart2js:noInline')
  static SavePushSubscriptionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SavePushSubscriptionRequest>(
          SavePushSubscriptionRequest.$_createMessage);
  static SavePushSubscriptionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get endpoint => $_getSZ(0);
  @$pb.TagNumber(1)
  set endpoint($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEndpoint() => $_has(0);
  @$pb.TagNumber(1)
  void clearEndpoint() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get p256dh => $_getSZ(1);
  @$pb.TagNumber(2)
  set p256dh($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasP256dh() => $_has(1);
  @$pb.TagNumber(2)
  void clearP256dh() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get auth => $_getSZ(2);
  @$pb.TagNumber(3)
  set auth($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAuth() => $_has(2);
  @$pb.TagNumber(3)
  void clearAuth() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get userAgent => $_getSZ(3);
  @$pb.TagNumber(4)
  set userAgent($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUserAgent() => $_has(3);
  @$pb.TagNumber(4)
  void clearUserAgent() => $_clearField(4);
}

class SavePushSubscriptionResponse extends $pb.GeneratedMessage {
  factory SavePushSubscriptionResponse() => SavePushSubscriptionResponse._();

  SavePushSubscriptionResponse._();

  factory SavePushSubscriptionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SavePushSubscriptionResponse()..mergeFromBuffer(data, registry);
  factory SavePushSubscriptionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SavePushSubscriptionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SavePushSubscriptionResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: SavePushSubscriptionResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SavePushSubscriptionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SavePushSubscriptionResponse copyWith(
          void Function(SavePushSubscriptionResponse) updates) =>
      super.copyWith(
              (message) => updates(message as SavePushSubscriptionResponse))
          as SavePushSubscriptionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SavePushSubscriptionResponse() / SavePushSubscriptionResponse.new instead')
  static SavePushSubscriptionResponse create() =>
      SavePushSubscriptionResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SavePushSubscriptionResponse._();
  @$core.override
  SavePushSubscriptionResponse createEmptyInstance() =>
      SavePushSubscriptionResponse._();
  @$core.pragma('dart2js:noInline')
  static SavePushSubscriptionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SavePushSubscriptionResponse>(
          SavePushSubscriptionResponse.$_createMessage);
  static SavePushSubscriptionResponse? _defaultInstance;
}

class DeletePushSubscriptionRequest extends $pb.GeneratedMessage {
  factory DeletePushSubscriptionRequest({
    $core.String? endpoint,
  }) {
    final result = DeletePushSubscriptionRequest._();
    if (endpoint != null) result.endpoint = endpoint;
    return result;
  }

  DeletePushSubscriptionRequest._();

  factory DeletePushSubscriptionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeletePushSubscriptionRequest()..mergeFromBuffer(data, registry);
  factory DeletePushSubscriptionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeletePushSubscriptionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeletePushSubscriptionRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: DeletePushSubscriptionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'endpoint')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeletePushSubscriptionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeletePushSubscriptionRequest copyWith(
          void Function(DeletePushSubscriptionRequest) updates) =>
      super.copyWith(
              (message) => updates(message as DeletePushSubscriptionRequest))
          as DeletePushSubscriptionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeletePushSubscriptionRequest() / DeletePushSubscriptionRequest.new instead')
  static DeletePushSubscriptionRequest create() =>
      DeletePushSubscriptionRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeletePushSubscriptionRequest._();
  @$core.override
  DeletePushSubscriptionRequest createEmptyInstance() =>
      DeletePushSubscriptionRequest._();
  @$core.pragma('dart2js:noInline')
  static DeletePushSubscriptionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeletePushSubscriptionRequest>(
          DeletePushSubscriptionRequest.$_createMessage);
  static DeletePushSubscriptionRequest? _defaultInstance;

  /// Empty: every device of the caller's.
  @$pb.TagNumber(1)
  $core.String get endpoint => $_getSZ(0);
  @$pb.TagNumber(1)
  set endpoint($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEndpoint() => $_has(0);
  @$pb.TagNumber(1)
  void clearEndpoint() => $_clearField(1);
}

class DeletePushSubscriptionResponse extends $pb.GeneratedMessage {
  factory DeletePushSubscriptionResponse() =>
      DeletePushSubscriptionResponse._();

  DeletePushSubscriptionResponse._();

  factory DeletePushSubscriptionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeletePushSubscriptionResponse()..mergeFromBuffer(data, registry);
  factory DeletePushSubscriptionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeletePushSubscriptionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeletePushSubscriptionResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: DeletePushSubscriptionResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeletePushSubscriptionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeletePushSubscriptionResponse copyWith(
          void Function(DeletePushSubscriptionResponse) updates) =>
      super.copyWith(
              (message) => updates(message as DeletePushSubscriptionResponse))
          as DeletePushSubscriptionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeletePushSubscriptionResponse() / DeletePushSubscriptionResponse.new instead')
  static DeletePushSubscriptionResponse create() =>
      DeletePushSubscriptionResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeletePushSubscriptionResponse._();
  @$core.override
  DeletePushSubscriptionResponse createEmptyInstance() =>
      DeletePushSubscriptionResponse._();
  @$core.pragma('dart2js:noInline')
  static DeletePushSubscriptionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeletePushSubscriptionResponse>(
          DeletePushSubscriptionResponse.$_createMessage);
  static DeletePushSubscriptionResponse? _defaultInstance;
}

class SaveAppDeviceRequest extends $pb.GeneratedMessage {
  factory SaveAppDeviceRequest({
    $core.String? platform,
    $core.String? fcmToken,
    $core.String? p256dh,
    $core.String? auth,
    $core.String? appVersion,
  }) {
    final result = SaveAppDeviceRequest._();
    if (platform != null) result.platform = platform;
    if (fcmToken != null) result.fcmToken = fcmToken;
    if (p256dh != null) result.p256dh = p256dh;
    if (auth != null) result.auth = auth;
    if (appVersion != null) result.appVersion = appVersion;
    return result;
  }

  SaveAppDeviceRequest._();

  factory SaveAppDeviceRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveAppDeviceRequest()..mergeFromBuffer(data, registry);
  factory SaveAppDeviceRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveAppDeviceRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveAppDeviceRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: SaveAppDeviceRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'platform')
    ..aOS(2, _omitFieldNames ? '' : 'fcmToken')
    ..aOS(3, _omitFieldNames ? '' : 'p256dh')
    ..aOS(4, _omitFieldNames ? '' : 'auth')
    ..aOS(5, _omitFieldNames ? '' : 'appVersion')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveAppDeviceRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveAppDeviceRequest copyWith(void Function(SaveAppDeviceRequest) updates) =>
      super.copyWith((message) => updates(message as SaveAppDeviceRequest))
          as SaveAppDeviceRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveAppDeviceRequest() / SaveAppDeviceRequest.new instead')
  static SaveAppDeviceRequest create() => SaveAppDeviceRequest._();
  static $pb.GeneratedMessage $_createMessage() => SaveAppDeviceRequest._();
  @$core.override
  SaveAppDeviceRequest createEmptyInstance() => SaveAppDeviceRequest._();
  @$core.pragma('dart2js:noInline')
  static SaveAppDeviceRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveAppDeviceRequest>(
          SaveAppDeviceRequest.$_createMessage);
  static SaveAppDeviceRequest? _defaultInstance;

  /// android
  @$pb.TagNumber(1)
  $core.String get platform => $_getSZ(0);
  @$pb.TagNumber(1)
  set platform($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPlatform() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlatform() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get fcmToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set fcmToken($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFcmToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearFcmToken() => $_clearField(2);

  /// The device's public key (P-256, uncompressed) and authentication secret, base64url without padding, as in Web Push.
  @$pb.TagNumber(3)
  $core.String get p256dh => $_getSZ(2);
  @$pb.TagNumber(3)
  set p256dh($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasP256dh() => $_has(2);
  @$pb.TagNumber(3)
  void clearP256dh() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get auth => $_getSZ(3);
  @$pb.TagNumber(4)
  set auth($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAuth() => $_has(3);
  @$pb.TagNumber(4)
  void clearAuth() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get appVersion => $_getSZ(4);
  @$pb.TagNumber(5)
  set appVersion($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAppVersion() => $_has(4);
  @$pb.TagNumber(5)
  void clearAppVersion() => $_clearField(5);
}

class SaveAppDeviceResponse extends $pb.GeneratedMessage {
  factory SaveAppDeviceResponse() => SaveAppDeviceResponse._();

  SaveAppDeviceResponse._();

  factory SaveAppDeviceResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveAppDeviceResponse()..mergeFromBuffer(data, registry);
  factory SaveAppDeviceResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaveAppDeviceResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaveAppDeviceResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: SaveAppDeviceResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveAppDeviceResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaveAppDeviceResponse copyWith(
          void Function(SaveAppDeviceResponse) updates) =>
      super.copyWith((message) => updates(message as SaveAppDeviceResponse))
          as SaveAppDeviceResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SaveAppDeviceResponse() / SaveAppDeviceResponse.new instead')
  static SaveAppDeviceResponse create() => SaveAppDeviceResponse._();
  static $pb.GeneratedMessage $_createMessage() => SaveAppDeviceResponse._();
  @$core.override
  SaveAppDeviceResponse createEmptyInstance() => SaveAppDeviceResponse._();
  @$core.pragma('dart2js:noInline')
  static SaveAppDeviceResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaveAppDeviceResponse>(
          SaveAppDeviceResponse.$_createMessage);
  static SaveAppDeviceResponse? _defaultInstance;
}

class DeleteAppDeviceRequest extends $pb.GeneratedMessage {
  factory DeleteAppDeviceRequest({
    $core.String? fcmToken,
  }) {
    final result = DeleteAppDeviceRequest._();
    if (fcmToken != null) result.fcmToken = fcmToken;
    return result;
  }

  DeleteAppDeviceRequest._();

  factory DeleteAppDeviceRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteAppDeviceRequest()..mergeFromBuffer(data, registry);
  factory DeleteAppDeviceRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteAppDeviceRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteAppDeviceRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: DeleteAppDeviceRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'fcmToken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteAppDeviceRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteAppDeviceRequest copyWith(
          void Function(DeleteAppDeviceRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteAppDeviceRequest))
          as DeleteAppDeviceRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteAppDeviceRequest() / DeleteAppDeviceRequest.new instead')
  static DeleteAppDeviceRequest create() => DeleteAppDeviceRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteAppDeviceRequest._();
  @$core.override
  DeleteAppDeviceRequest createEmptyInstance() => DeleteAppDeviceRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteAppDeviceRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteAppDeviceRequest>(
          DeleteAppDeviceRequest.$_createMessage);
  static DeleteAppDeviceRequest? _defaultInstance;

  /// Empty: every phone of the caller's.
  @$pb.TagNumber(1)
  $core.String get fcmToken => $_getSZ(0);
  @$pb.TagNumber(1)
  set fcmToken($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFcmToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearFcmToken() => $_clearField(1);
}

class DeleteAppDeviceResponse extends $pb.GeneratedMessage {
  factory DeleteAppDeviceResponse() => DeleteAppDeviceResponse._();

  DeleteAppDeviceResponse._();

  factory DeleteAppDeviceResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteAppDeviceResponse()..mergeFromBuffer(data, registry);
  factory DeleteAppDeviceResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteAppDeviceResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteAppDeviceResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: DeleteAppDeviceResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteAppDeviceResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteAppDeviceResponse copyWith(
          void Function(DeleteAppDeviceResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteAppDeviceResponse))
          as DeleteAppDeviceResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteAppDeviceResponse() / DeleteAppDeviceResponse.new instead')
  static DeleteAppDeviceResponse create() => DeleteAppDeviceResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteAppDeviceResponse._();
  @$core.override
  DeleteAppDeviceResponse createEmptyInstance() => DeleteAppDeviceResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteAppDeviceResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteAppDeviceResponse>(
          DeleteAppDeviceResponse.$_createMessage);
  static DeleteAppDeviceResponse? _defaultInstance;
}

class QueueOpsAlertRequest extends $pb.GeneratedMessage {
  factory QueueOpsAlertRequest({
    $core.String? key,
    $core.String? state,
    $core.String? title,
    $core.String? detail,
    $core.String? since,
    $core.Iterable<$core.String>? recipients,
  }) {
    final result = QueueOpsAlertRequest._();
    if (key != null) result.key = key;
    if (state != null) result.state = state;
    if (title != null) result.title = title;
    if (detail != null) result.detail = detail;
    if (since != null) result.since = since;
    if (recipients != null) result.recipients.addAll(recipients);
    return result;
  }

  QueueOpsAlertRequest._();

  factory QueueOpsAlertRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      QueueOpsAlertRequest()..mergeFromBuffer(data, registry);
  factory QueueOpsAlertRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      QueueOpsAlertRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'QueueOpsAlertRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: QueueOpsAlertRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'key')
    ..aOS(2, _omitFieldNames ? '' : 'state')
    ..aOS(3, _omitFieldNames ? '' : 'title')
    ..aOS(4, _omitFieldNames ? '' : 'detail')
    ..aOS(5, _omitFieldNames ? '' : 'since')
    ..pPS(6, _omitFieldNames ? '' : 'recipients')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QueueOpsAlertRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QueueOpsAlertRequest copyWith(void Function(QueueOpsAlertRequest) updates) =>
      super.copyWith((message) => updates(message as QueueOpsAlertRequest))
          as QueueOpsAlertRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use QueueOpsAlertRequest() / QueueOpsAlertRequest.new instead')
  static QueueOpsAlertRequest create() => QueueOpsAlertRequest._();
  static $pb.GeneratedMessage $_createMessage() => QueueOpsAlertRequest._();
  @$core.override
  QueueOpsAlertRequest createEmptyInstance() => QueueOpsAlertRequest._();
  @$core.pragma('dart2js:noInline')
  static QueueOpsAlertRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<QueueOpsAlertRequest>(
          QueueOpsAlertRequest.$_createMessage);
  static QueueOpsAlertRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get key => $_getSZ(0);
  @$pb.TagNumber(1)
  set key($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearKey() => $_clearField(1);

  /// firing | resolved
  @$pb.TagNumber(2)
  $core.String get state => $_getSZ(1);
  @$pb.TagNumber(2)
  set state($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasState() => $_has(1);
  @$pb.TagNumber(2)
  void clearState() => $_clearField(2);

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
  $core.String get since => $_getSZ(4);
  @$pb.TagNumber(5)
  set since($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSince() => $_has(4);
  @$pb.TagNumber(5)
  void clearSince() => $_clearField(5);

  /// alerts.recipients (trust's config); none: skipped and logged.
  @$pb.TagNumber(6)
  $pb.PbList<$core.String> get recipients => $_getList(5);
}

class QueueOpsAlertResponse extends $pb.GeneratedMessage {
  factory QueueOpsAlertResponse() => QueueOpsAlertResponse._();

  QueueOpsAlertResponse._();

  factory QueueOpsAlertResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      QueueOpsAlertResponse()..mergeFromBuffer(data, registry);
  factory QueueOpsAlertResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      QueueOpsAlertResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'QueueOpsAlertResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: QueueOpsAlertResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QueueOpsAlertResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QueueOpsAlertResponse copyWith(
          void Function(QueueOpsAlertResponse) updates) =>
      super.copyWith((message) => updates(message as QueueOpsAlertResponse))
          as QueueOpsAlertResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use QueueOpsAlertResponse() / QueueOpsAlertResponse.new instead')
  static QueueOpsAlertResponse create() => QueueOpsAlertResponse._();
  static $pb.GeneratedMessage $_createMessage() => QueueOpsAlertResponse._();
  @$core.override
  QueueOpsAlertResponse createEmptyInstance() => QueueOpsAlertResponse._();
  @$core.pragma('dart2js:noInline')
  static QueueOpsAlertResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<QueueOpsAlertResponse>(
          QueueOpsAlertResponse.$_createMessage);
  static QueueOpsAlertResponse? _defaultInstance;
}

class SendTransactionalRequest extends $pb.GeneratedMessage {
  factory SendTransactionalRequest({
    $core.String? template,
    $core.String? to,
    $core.Iterable<$core.MapEntry<$core.String, $core.String>>? params,
  }) {
    final result = SendTransactionalRequest._();
    if (template != null) result.template = template;
    if (to != null) result.to = to;
    if (params != null) result.params.addEntries(params);
    return result;
  }

  SendTransactionalRequest._();

  factory SendTransactionalRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendTransactionalRequest()..mergeFromBuffer(data, registry);
  factory SendTransactionalRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendTransactionalRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendTransactionalRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: SendTransactionalRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'template')
    ..aOS(2, _omitFieldNames ? '' : 'to')
    ..m<$core.String, $core.String>(3, _omitFieldNames ? '' : 'params',
        entryClassName: 'SendTransactionalRequest.ParamsEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('skilient.notify.v1'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendTransactionalRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendTransactionalRequest copyWith(
          void Function(SendTransactionalRequest) updates) =>
      super.copyWith((message) => updates(message as SendTransactionalRequest))
          as SendTransactionalRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SendTransactionalRequest() / SendTransactionalRequest.new instead')
  static SendTransactionalRequest create() => SendTransactionalRequest._();
  static $pb.GeneratedMessage $_createMessage() => SendTransactionalRequest._();
  @$core.override
  SendTransactionalRequest createEmptyInstance() =>
      SendTransactionalRequest._();
  @$core.pragma('dart2js:noInline')
  static SendTransactionalRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SendTransactionalRequest>(
          SendTransactionalRequest.$_createMessage);
  static SendTransactionalRequest? _defaultInstance;

  /// university_request | org_invite | uni_admin_invite | fair_invite
  @$pb.TagNumber(1)
  $core.String get template => $_getSZ(0);
  @$pb.TagNumber(1)
  set template($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTemplate() => $_has(0);
  @$pb.TagNumber(1)
  void clearTemplate() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get to => $_getSZ(1);
  @$pb.TagNumber(2)
  set to($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTo() => $_has(1);
  @$pb.TagNumber(2)
  void clearTo() => $_clearField(2);

  /// Template parameters, validated per template by notify.
  @$pb.TagNumber(3)
  $pb.PbMap<$core.String, $core.String> get params => $_getMap(2);
}

class SendTransactionalResponse extends $pb.GeneratedMessage {
  factory SendTransactionalResponse({
    $core.bool? queued,
  }) {
    final result = SendTransactionalResponse._();
    if (queued != null) result.queued = queued;
    return result;
  }

  SendTransactionalResponse._();

  factory SendTransactionalResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendTransactionalResponse()..mergeFromBuffer(data, registry);
  factory SendTransactionalResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendTransactionalResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendTransactionalResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: SendTransactionalResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'queued')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendTransactionalResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendTransactionalResponse copyWith(
          void Function(SendTransactionalResponse) updates) =>
      super.copyWith((message) => updates(message as SendTransactionalResponse))
          as SendTransactionalResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SendTransactionalResponse() / SendTransactionalResponse.new instead')
  static SendTransactionalResponse create() => SendTransactionalResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SendTransactionalResponse._();
  @$core.override
  SendTransactionalResponse createEmptyInstance() =>
      SendTransactionalResponse._();
  @$core.pragma('dart2js:noInline')
  static SendTransactionalResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SendTransactionalResponse>(
          SendTransactionalResponse.$_createMessage);
  static SendTransactionalResponse? _defaultInstance;

  /// True when notify's email transport is configured and the email was queued.
  @$pb.TagNumber(1)
  $core.bool get queued => $_getBF(0);
  @$pb.TagNumber(1)
  set queued($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQueued() => $_has(0);
  @$pb.TagNumber(1)
  void clearQueued() => $_clearField(1);
}

class LastActiveRequest extends $pb.GeneratedMessage {
  factory LastActiveRequest({
    $core.Iterable<$core.String>? userIds,
  }) {
    final result = LastActiveRequest._();
    if (userIds != null) result.userIds.addAll(userIds);
    return result;
  }

  LastActiveRequest._();

  factory LastActiveRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LastActiveRequest()..mergeFromBuffer(data, registry);
  factory LastActiveRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LastActiveRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LastActiveRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: LastActiveRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'userIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LastActiveRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LastActiveRequest copyWith(void Function(LastActiveRequest) updates) =>
      super.copyWith((message) => updates(message as LastActiveRequest))
          as LastActiveRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LastActiveRequest() / LastActiveRequest.new instead')
  static LastActiveRequest create() => LastActiveRequest._();
  static $pb.GeneratedMessage $_createMessage() => LastActiveRequest._();
  @$core.override
  LastActiveRequest createEmptyInstance() => LastActiveRequest._();
  @$core.pragma('dart2js:noInline')
  static LastActiveRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<LastActiveRequest>(
          LastActiveRequest.$_createMessage);
  static LastActiveRequest? _defaultInstance;

  /// At most 500.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get userIds => $_getList(0);
}

class LastActiveResponse_Entry extends $pb.GeneratedMessage {
  factory LastActiveResponse_Entry({
    $core.String? userId,
    $core.String? lastActiveAt,
  }) {
    final result = LastActiveResponse_Entry._();
    if (userId != null) result.userId = userId;
    if (lastActiveAt != null) result.lastActiveAt = lastActiveAt;
    return result;
  }

  LastActiveResponse_Entry._();

  factory LastActiveResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LastActiveResponse_Entry()..mergeFromBuffer(data, registry);
  factory LastActiveResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LastActiveResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LastActiveResponse.Entry',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: LastActiveResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'lastActiveAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LastActiveResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LastActiveResponse_Entry copyWith(
          void Function(LastActiveResponse_Entry) updates) =>
      super.copyWith((message) => updates(message as LastActiveResponse_Entry))
          as LastActiveResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LastActiveResponse_Entry() / LastActiveResponse_Entry.new instead')
  static LastActiveResponse_Entry create() => LastActiveResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() => LastActiveResponse_Entry._();
  @$core.override
  LastActiveResponse_Entry createEmptyInstance() =>
      LastActiveResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static LastActiveResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LastActiveResponse_Entry>(
          LastActiveResponse_Entry.$_createMessage);
  static LastActiveResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get lastActiveAt => $_getSZ(1);
  @$pb.TagNumber(2)
  set lastActiveAt($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLastActiveAt() => $_has(1);
  @$pb.TagNumber(2)
  void clearLastActiveAt() => $_clearField(2);
}

class LastActiveResponse extends $pb.GeneratedMessage {
  factory LastActiveResponse({
    $core.Iterable<LastActiveResponse_Entry>? users,
  }) {
    final result = LastActiveResponse._();
    if (users != null) result.users.addAll(users);
    return result;
  }

  LastActiveResponse._();

  factory LastActiveResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LastActiveResponse()..mergeFromBuffer(data, registry);
  factory LastActiveResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LastActiveResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LastActiveResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.notify.v1'),
      createEmptyInstance: LastActiveResponse.$_createMessage)
    ..pPM<LastActiveResponse_Entry>(1, _omitFieldNames ? '' : 'users',
        subBuilder: LastActiveResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LastActiveResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LastActiveResponse copyWith(void Function(LastActiveResponse) updates) =>
      super.copyWith((message) => updates(message as LastActiveResponse))
          as LastActiveResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LastActiveResponse() / LastActiveResponse.new instead')
  static LastActiveResponse create() => LastActiveResponse._();
  static $pb.GeneratedMessage $_createMessage() => LastActiveResponse._();
  @$core.override
  LastActiveResponse createEmptyInstance() => LastActiveResponse._();
  @$core.pragma('dart2js:noInline')
  static LastActiveResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LastActiveResponse>(
          LastActiveResponse.$_createMessage);
  static LastActiveResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<LastActiveResponse_Entry> get users => $_getList(0);
}

/// notify: in-app notifications (the bell and its nav badge), email preferences per category, push preferences and
/// push subscriptions, the daily digest, instant email through Brevo (60 notification emails a UTC day; ops alerts
/// go past the cap), web push (VAPID, aes128gcm) and the one-off emails (university launch, Record claims)
/// (docs/azure/prd.md, service catalogue; docs/azure/notify-function-bins.md maps every ported SQL function and the
/// notify-worker's logic to a method, a consumer or a job here).
///
/// Notifications are written only by notify, from other services' events. Refusals carry a short snake_case reason
/// in the x-refusal metadata (services/notify/src/refusals.ts lists each with today's wording). Times are RFC 3339
/// strings; an empty string means none. A notification's `data_json` is the snapshot its wording reads (titles and
/// excerpts as they were when it was made), as the stack stored it.
class NotifyServiceApi {
  final $pb.RpcClient _client;

  NotifyServiceApi(this._client);

  /// MyNotifications: newest first, 50 a page, the actor's name (and username and photo where the reader may see
  /// the profile); notices from someone blocked either way are left out. One database trip.
  $async.Future<MyNotificationsResponse> myNotifications(
          $pb.ClientContext? ctx, MyNotificationsRequest request) =>
      _client.invoke<MyNotificationsResponse>(ctx, 'NotifyService',
          'MyNotifications', request, MyNotificationsResponse());

  /// UnreadCount: the nav badge. One database trip.
  $async.Future<UnreadCountResponse> unreadCount(
          $pb.ClientContext? ctx, UnreadCountRequest request) =>
      _client.invoke<UnreadCountResponse>(
          ctx, 'NotifyService', 'UnreadCount', request, UnreadCountResponse());
  $async.Future<MarkReadResponse> markRead(
          $pb.ClientContext? ctx, MarkReadRequest request) =>
      _client.invoke<MarkReadResponse>(
          ctx, 'NotifyService', 'MarkRead', request, MarkReadResponse());
  $async.Future<MarkAllReadResponse> markAllRead(
          $pb.ClientContext? ctx, MarkAllReadRequest request) =>
      _client.invoke<MarkAllReadResponse>(
          ctx, 'NotifyService', 'MarkAllRead', request, MarkAllReadResponse());

  /// TouchActivity: the signed-in layout's heartbeat (at most one write an hour); the digest skips active people.
  $async.Future<TouchActivityResponse> touchActivity(
          $pb.ClientContext? ctx, TouchActivityRequest request) =>
      _client.invoke<TouchActivityResponse>(ctx, 'NotifyService',
          'TouchActivity', request, TouchActivityResponse());

  /// MySettings: every category with the caller's channel and whether it may be instant. One database trip.
  $async.Future<MySettingsResponse> mySettings(
          $pb.ClientContext? ctx, MySettingsRequest request) =>
      _client.invoke<MySettingsResponse>(
          ctx, 'NotifyService', 'MySettings', request, MySettingsResponse());
  $async.Future<SetPrefResponse> setPref(
          $pb.ClientContext? ctx, SetPrefRequest request) =>
      _client.invoke<SetPrefResponse>(
          ctx, 'NotifyService', 'SetPref', request, SetPrefResponse());

  /// PushPublicKey: the VAPID public key the browser subscribes with (anyone). No database trip.
  $async.Future<PushPublicKeyResponse> pushPublicKey(
          $pb.ClientContext? ctx, PushPublicKeyRequest request) =>
      _client.invoke<PushPublicKeyResponse>(ctx, 'NotifyService',
          'PushPublicKey', request, PushPublicKeyResponse());

  /// MyPushSettings: subscribed devices and each pushed category's choice. One database trip.
  $async.Future<MyPushSettingsResponse> myPushSettings(
          $pb.ClientContext? ctx, MyPushSettingsRequest request) =>
      _client.invoke<MyPushSettingsResponse>(ctx, 'NotifyService',
          'MyPushSettings', request, MyPushSettingsResponse());
  $async.Future<SetPushPrefResponse> setPushPref(
          $pb.ClientContext? ctx, SetPushPrefRequest request) =>
      _client.invoke<SetPushPrefResponse>(
          ctx, 'NotifyService', 'SetPushPref', request, SetPushPrefResponse());

  /// SavePushSubscription: only the browsers' push services; at most 10 devices; a shared device moves to whoever
  /// subscribed last. The reply is not kept for retries (the endpoint is personal data).
  $async.Future<SavePushSubscriptionResponse> savePushSubscription(
          $pb.ClientContext? ctx, SavePushSubscriptionRequest request) =>
      _client.invoke<SavePushSubscriptionResponse>(ctx, 'NotifyService',
          'SavePushSubscription', request, SavePushSubscriptionResponse());

  /// DeletePushSubscription: one device (endpoint) or all of the caller's (empty endpoint).
  $async.Future<DeletePushSubscriptionResponse> deletePushSubscription(
          $pb.ClientContext? ctx, DeletePushSubscriptionRequest request) =>
      _client.invoke<DeletePushSubscriptionResponse>(ctx, 'NotifyService',
          'DeletePushSubscription', request, DeletePushSubscriptionResponse());

  /// SaveAppDevice: the caller's phone for app pushes (Firebase Cloud Messaging); at most 10 devices; a shared device
  /// moves to whoever signed in last. The payload is encrypted to the device's key, so Google can't read it. The reply
  /// is not kept for retries (the token is personal data).
  $async.Future<SaveAppDeviceResponse> saveAppDevice(
          $pb.ClientContext? ctx, SaveAppDeviceRequest request) =>
      _client.invoke<SaveAppDeviceResponse>(ctx, 'NotifyService',
          'SaveAppDevice', request, SaveAppDeviceResponse());

  /// DeleteAppDevice: one phone (fcm_token) or all of the caller's (empty fcm_token).
  $async.Future<DeleteAppDeviceResponse> deleteAppDevice(
          $pb.ClientContext? ctx, DeleteAppDeviceRequest request) =>
      _client.invoke<DeleteAppDeviceResponse>(ctx, 'NotifyService',
          'DeleteAppDevice', request, DeleteAppDeviceResponse());

  /// QueueOpsAlert: an operational alert to the given addresses (trust's watchdog, W10). Never held by the cap.
  $async.Future<QueueOpsAlertResponse> queueOpsAlert(
          $pb.ClientContext? ctx, QueueOpsAlertRequest request) =>
      _client.invoke<QueueOpsAlertResponse>(ctx, 'NotifyService',
          'QueueOpsAlert', request, QueueOpsAlertResponse());

  /// SendTransactional: queues one of web's transactional emails (university_request, org_invite,
  /// uni_admin_invite, fair_invite) through notify's Azure Communication Services drain (W13 Q2). Never held by the cap.
  $async.Future<SendTransactionalResponse> sendTransactional(
          $pb.ClientContext? ctx, SendTransactionalRequest request) =>
      _client.invoke<SendTransactionalResponse>(ctx, 'NotifyService',
          'SendTransactional', request, SendTransactionalResponse());

  /// LastActive: when each account was last active (TouchActivity), for the talent index and university stats.
  $async.Future<LastActiveResponse> lastActive(
          $pb.ClientContext? ctx, LastActiveRequest request) =>
      _client.invoke<LastActiveResponse>(
          ctx, 'NotifyService', 'LastActive', request, LastActiveResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
