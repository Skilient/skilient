// This is a generated file - do not edit.
//
// Generated from skilient/messaging/v1/messaging.proto.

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

class GetOrCreateDmRequest extends $pb.GeneratedMessage {
  factory GetOrCreateDmRequest({
    $core.String? username,
  }) {
    final result = GetOrCreateDmRequest._();
    if (username != null) result.username = username;
    return result;
  }

  GetOrCreateDmRequest._();

  factory GetOrCreateDmRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetOrCreateDmRequest()..mergeFromBuffer(data, registry);
  factory GetOrCreateDmRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetOrCreateDmRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetOrCreateDmRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: GetOrCreateDmRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetOrCreateDmRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetOrCreateDmRequest copyWith(void Function(GetOrCreateDmRequest) updates) =>
      super.copyWith((message) => updates(message as GetOrCreateDmRequest))
          as GetOrCreateDmRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetOrCreateDmRequest() / GetOrCreateDmRequest.new instead')
  static GetOrCreateDmRequest create() => GetOrCreateDmRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetOrCreateDmRequest._();
  @$core.override
  GetOrCreateDmRequest createEmptyInstance() => GetOrCreateDmRequest._();
  @$core.pragma('dart2js:noInline')
  static GetOrCreateDmRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetOrCreateDmRequest>(
          GetOrCreateDmRequest.$_createMessage);
  static GetOrCreateDmRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);
}

class GetOrCreateDmResponse extends $pb.GeneratedMessage {
  factory GetOrCreateDmResponse({
    $core.String? threadId,
  }) {
    final result = GetOrCreateDmResponse._();
    if (threadId != null) result.threadId = threadId;
    return result;
  }

  GetOrCreateDmResponse._();

  factory GetOrCreateDmResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetOrCreateDmResponse()..mergeFromBuffer(data, registry);
  factory GetOrCreateDmResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetOrCreateDmResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetOrCreateDmResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: GetOrCreateDmResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetOrCreateDmResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetOrCreateDmResponse copyWith(
          void Function(GetOrCreateDmResponse) updates) =>
      super.copyWith((message) => updates(message as GetOrCreateDmResponse))
          as GetOrCreateDmResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetOrCreateDmResponse() / GetOrCreateDmResponse.new instead')
  static GetOrCreateDmResponse create() => GetOrCreateDmResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetOrCreateDmResponse._();
  @$core.override
  GetOrCreateDmResponse createEmptyInstance() => GetOrCreateDmResponse._();
  @$core.pragma('dart2js:noInline')
  static GetOrCreateDmResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetOrCreateDmResponse>(
          GetOrCreateDmResponse.$_createMessage);
  static GetOrCreateDmResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);
}

class MyThreadsRequest extends $pb.GeneratedMessage {
  factory MyThreadsRequest() => MyThreadsRequest._();

  MyThreadsRequest._();

  factory MyThreadsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyThreadsRequest()..mergeFromBuffer(data, registry);
  factory MyThreadsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyThreadsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyThreadsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: MyThreadsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyThreadsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyThreadsRequest copyWith(void Function(MyThreadsRequest) updates) =>
      super.copyWith((message) => updates(message as MyThreadsRequest))
          as MyThreadsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyThreadsRequest() / MyThreadsRequest.new instead')
  static MyThreadsRequest create() => MyThreadsRequest._();
  static $pb.GeneratedMessage $_createMessage() => MyThreadsRequest._();
  @$core.override
  MyThreadsRequest createEmptyInstance() => MyThreadsRequest._();
  @$core.pragma('dart2js:noInline')
  static MyThreadsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyThreadsRequest>(
          MyThreadsRequest.$_createMessage);
  static MyThreadsRequest? _defaultInstance;
}

class Thread extends $pb.GeneratedMessage {
  factory Thread({
    $core.String? id,
    $core.String? type,
    $core.String? title,
    $core.String? username,
    $core.String? avatarPath,
    $core.String? ventureId,
    $core.String? lastMessage,
    $core.String? lastMessageAt,
    $core.bool? lastSenderIsMe,
    $core.int? unread,
    $core.bool? muted,
    $core.String? eventId,
    $core.String? societyId,
    $core.String? readOnlyAfter,
    $core.bool? canModerate,
    $core.String? requestState,
    $core.bool? requestIncoming,
    $core.String? pinnedAt,
    $core.String? archivedAt,
    $core.String? otherDeliveredAt,
    $core.String? otherReadAt,
    $core.String? otherId,
  }) {
    final result = Thread._();
    if (id != null) result.id = id;
    if (type != null) result.type = type;
    if (title != null) result.title = title;
    if (username != null) result.username = username;
    if (avatarPath != null) result.avatarPath = avatarPath;
    if (ventureId != null) result.ventureId = ventureId;
    if (lastMessage != null) result.lastMessage = lastMessage;
    if (lastMessageAt != null) result.lastMessageAt = lastMessageAt;
    if (lastSenderIsMe != null) result.lastSenderIsMe = lastSenderIsMe;
    if (unread != null) result.unread = unread;
    if (muted != null) result.muted = muted;
    if (eventId != null) result.eventId = eventId;
    if (societyId != null) result.societyId = societyId;
    if (readOnlyAfter != null) result.readOnlyAfter = readOnlyAfter;
    if (canModerate != null) result.canModerate = canModerate;
    if (requestState != null) result.requestState = requestState;
    if (requestIncoming != null) result.requestIncoming = requestIncoming;
    if (pinnedAt != null) result.pinnedAt = pinnedAt;
    if (archivedAt != null) result.archivedAt = archivedAt;
    if (otherDeliveredAt != null) result.otherDeliveredAt = otherDeliveredAt;
    if (otherReadAt != null) result.otherReadAt = otherReadAt;
    if (otherId != null) result.otherId = otherId;
    return result;
  }

  Thread._();

  factory Thread.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Thread()..mergeFromBuffer(data, registry);
  factory Thread.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Thread()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Thread',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: Thread.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'type')
    ..aOS(3, _omitFieldNames ? '' : 'title')
    ..aOS(4, _omitFieldNames ? '' : 'username')
    ..aOS(5, _omitFieldNames ? '' : 'avatarPath')
    ..aOS(6, _omitFieldNames ? '' : 'ventureId')
    ..aOS(7, _omitFieldNames ? '' : 'lastMessage')
    ..aOS(8, _omitFieldNames ? '' : 'lastMessageAt')
    ..aOB(9, _omitFieldNames ? '' : 'lastSenderIsMe')
    ..aI(10, _omitFieldNames ? '' : 'unread')
    ..aOB(11, _omitFieldNames ? '' : 'muted')
    ..aOS(12, _omitFieldNames ? '' : 'eventId')
    ..aOS(13, _omitFieldNames ? '' : 'societyId')
    ..aOS(14, _omitFieldNames ? '' : 'readOnlyAfter')
    ..aOB(15, _omitFieldNames ? '' : 'canModerate')
    ..aOS(16, _omitFieldNames ? '' : 'requestState')
    ..aOB(17, _omitFieldNames ? '' : 'requestIncoming')
    ..aOS(18, _omitFieldNames ? '' : 'pinnedAt')
    ..aOS(19, _omitFieldNames ? '' : 'archivedAt')
    ..aOS(20, _omitFieldNames ? '' : 'otherDeliveredAt')
    ..aOS(21, _omitFieldNames ? '' : 'otherReadAt')
    ..aOS(22, _omitFieldNames ? '' : 'otherId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Thread clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Thread copyWith(void Function(Thread) updates) =>
      super.copyWith((message) => updates(message as Thread)) as Thread;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Thread() / Thread.new instead')
  static Thread create() => Thread._();
  static $pb.GeneratedMessage $_createMessage() => Thread._();
  @$core.override
  Thread createEmptyInstance() => Thread._();
  @$core.pragma('dart2js:noInline')
  static Thread getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Thread>(Thread.$_createMessage);
  static Thread? _defaultInstance;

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

  /// A DM's other person's name (with the organisation for a contact DM), a venture chat's title, or
  /// "Deleted account" / "Venture chat" when unknown.
  @$pb.TagNumber(3)
  $core.String get title => $_getSZ(2);
  @$pb.TagNumber(3)
  set title($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTitle() => $_has(2);
  @$pb.TagNumber(3)
  void clearTitle() => $_clearField(3);

  /// Empty unless the viewer may see the other person's profile.
  @$pb.TagNumber(4)
  $core.String get username => $_getSZ(3);
  @$pb.TagNumber(4)
  set username($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUsername() => $_has(3);
  @$pb.TagNumber(4)
  void clearUsername() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get avatarPath => $_getSZ(4);
  @$pb.TagNumber(5)
  set avatarPath($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAvatarPath() => $_has(4);
  @$pb.TagNumber(5)
  void clearAvatarPath() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get ventureId => $_getSZ(5);
  @$pb.TagNumber(6)
  set ventureId($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasVentureId() => $_has(5);
  @$pb.TagNumber(6)
  void clearVentureId() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get lastMessage => $_getSZ(6);
  @$pb.TagNumber(7)
  set lastMessage($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasLastMessage() => $_has(6);
  @$pb.TagNumber(7)
  void clearLastMessage() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get lastMessageAt => $_getSZ(7);
  @$pb.TagNumber(8)
  set lastMessageAt($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasLastMessageAt() => $_has(7);
  @$pb.TagNumber(8)
  void clearLastMessageAt() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.bool get lastSenderIsMe => $_getBF(8);
  @$pb.TagNumber(9)
  set lastSenderIsMe($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasLastSenderIsMe() => $_has(8);
  @$pb.TagNumber(9)
  void clearLastSenderIsMe() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get unread => $_getIZ(9);
  @$pb.TagNumber(10)
  set unread($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasUnread() => $_has(9);
  @$pb.TagNumber(10)
  void clearUnread() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.bool get muted => $_getBF(10);
  @$pb.TagNumber(11)
  set muted($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasMuted() => $_has(10);
  @$pb.TagNumber(11)
  void clearMuted() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get eventId => $_getSZ(11);
  @$pb.TagNumber(12)
  set eventId($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasEventId() => $_has(11);
  @$pb.TagNumber(12)
  void clearEventId() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get societyId => $_getSZ(12);
  @$pb.TagNumber(13)
  set societyId($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasSocietyId() => $_has(12);
  @$pb.TagNumber(13)
  void clearSocietyId() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get readOnlyAfter => $_getSZ(13);
  @$pb.TagNumber(14)
  set readOnlyAfter($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasReadOnlyAfter() => $_has(13);
  @$pb.TagNumber(14)
  void clearReadOnlyAfter() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.bool get canModerate => $_getBF(14);
  @$pb.TagNumber(15)
  set canModerate($core.bool value) => $_setBool(14, value);
  @$pb.TagNumber(15)
  $core.bool hasCanModerate() => $_has(14);
  @$pb.TagNumber(15)
  void clearCanModerate() => $_clearField(15);

  /// DM request state: "" | "pending" | "accepted" | "declined" (part 5).
  @$pb.TagNumber(16)
  $core.String get requestState => $_getSZ(15);
  @$pb.TagNumber(16)
  set requestState($core.String value) => $_setString(15, value);
  @$pb.TagNumber(16)
  $core.bool hasRequestState() => $_has(15);
  @$pb.TagNumber(16)
  void clearRequestState() => $_clearField(16);

  /// True when the viewer received this pending DM request and may accept or decline it.
  @$pb.TagNumber(17)
  $core.bool get requestIncoming => $_getBF(16);
  @$pb.TagNumber(17)
  set requestIncoming($core.bool value) => $_setBool(16, value);
  @$pb.TagNumber(17)
  $core.bool hasRequestIncoming() => $_has(16);
  @$pb.TagNumber(17)
  void clearRequestIncoming() => $_clearField(17);

  /// Non-empty when pinned in the viewer's inbox (up to 3).
  @$pb.TagNumber(18)
  $core.String get pinnedAt => $_getSZ(17);
  @$pb.TagNumber(18)
  set pinnedAt($core.String value) => $_setString(17, value);
  @$pb.TagNumber(18)
  $core.bool hasPinnedAt() => $_has(17);
  @$pb.TagNumber(18)
  void clearPinnedAt() => $_clearField(18);

  /// Non-empty when archived in the viewer's inbox.
  @$pb.TagNumber(19)
  $core.String get archivedAt => $_getSZ(18);
  @$pb.TagNumber(19)
  set archivedAt($core.String value) => $_setString(18, value);
  @$pb.TagNumber(19)
  $core.bool hasArchivedAt() => $_has(18);
  @$pb.TagNumber(19)
  void clearArchivedAt() => $_clearField(19);

  /// When the other DM participant last received messages.
  @$pb.TagNumber(20)
  $core.String get otherDeliveredAt => $_getSZ(19);
  @$pb.TagNumber(20)
  set otherDeliveredAt($core.String value) => $_setString(19, value);
  @$pb.TagNumber(20)
  $core.bool hasOtherDeliveredAt() => $_has(19);
  @$pb.TagNumber(20)
  void clearOtherDeliveredAt() => $_clearField(20);

  /// When the other DM participant last read messages (empty if receipts off or request pending).
  @$pb.TagNumber(21)
  $core.String get otherReadAt => $_getSZ(20);
  @$pb.TagNumber(21)
  set otherReadAt($core.String value) => $_setString(20, value);
  @$pb.TagNumber(21)
  $core.bool hasOtherReadAt() => $_has(20);
  @$pb.TagNumber(21)
  void clearOtherReadAt() => $_clearField(21);

  /// The other DM participant's user id (for live presence).
  @$pb.TagNumber(22)
  $core.String get otherId => $_getSZ(21);
  @$pb.TagNumber(22)
  set otherId($core.String value) => $_setString(21, value);
  @$pb.TagNumber(22)
  $core.bool hasOtherId() => $_has(21);
  @$pb.TagNumber(22)
  void clearOtherId() => $_clearField(22);
}

class MyThreadsResponse extends $pb.GeneratedMessage {
  factory MyThreadsResponse({
    $core.Iterable<Thread>? threads,
  }) {
    final result = MyThreadsResponse._();
    if (threads != null) result.threads.addAll(threads);
    return result;
  }

  MyThreadsResponse._();

  factory MyThreadsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyThreadsResponse()..mergeFromBuffer(data, registry);
  factory MyThreadsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyThreadsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyThreadsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: MyThreadsResponse.$_createMessage)
    ..pPM<Thread>(1, _omitFieldNames ? '' : 'threads',
        subBuilder: Thread.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyThreadsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyThreadsResponse copyWith(void Function(MyThreadsResponse) updates) =>
      super.copyWith((message) => updates(message as MyThreadsResponse))
          as MyThreadsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyThreadsResponse() / MyThreadsResponse.new instead')
  static MyThreadsResponse create() => MyThreadsResponse._();
  static $pb.GeneratedMessage $_createMessage() => MyThreadsResponse._();
  @$core.override
  MyThreadsResponse createEmptyInstance() => MyThreadsResponse._();
  @$core.pragma('dart2js:noInline')
  static MyThreadsResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyThreadsResponse>(
          MyThreadsResponse.$_createMessage);
  static MyThreadsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Thread> get threads => $_getList(0);
}

class GetThreadRequest extends $pb.GeneratedMessage {
  factory GetThreadRequest({
    $core.String? threadId,
  }) {
    final result = GetThreadRequest._();
    if (threadId != null) result.threadId = threadId;
    return result;
  }

  GetThreadRequest._();

  factory GetThreadRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetThreadRequest()..mergeFromBuffer(data, registry);
  factory GetThreadRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetThreadRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetThreadRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: GetThreadRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetThreadRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetThreadRequest copyWith(void Function(GetThreadRequest) updates) =>
      super.copyWith((message) => updates(message as GetThreadRequest))
          as GetThreadRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetThreadRequest() / GetThreadRequest.new instead')
  static GetThreadRequest create() => GetThreadRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetThreadRequest._();
  @$core.override
  GetThreadRequest createEmptyInstance() => GetThreadRequest._();
  @$core.pragma('dart2js:noInline')
  static GetThreadRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetThreadRequest>(
          GetThreadRequest.$_createMessage);
  static GetThreadRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);
}

class GetThreadResponse extends $pb.GeneratedMessage {
  factory GetThreadResponse({
    Thread? thread,
    $core.bool? canPin,
  }) {
    final result = GetThreadResponse._();
    if (thread != null) result.thread = thread;
    if (canPin != null) result.canPin = canPin;
    return result;
  }

  GetThreadResponse._();

  factory GetThreadResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetThreadResponse()..mergeFromBuffer(data, registry);
  factory GetThreadResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetThreadResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetThreadResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: GetThreadResponse.$_createMessage)
    ..aOM<Thread>(1, _omitFieldNames ? '' : 'thread',
        subBuilder: Thread.$_createMessage)
    ..aOB(2, _omitFieldNames ? '' : 'canPin')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetThreadResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetThreadResponse copyWith(void Function(GetThreadResponse) updates) =>
      super.copyWith((message) => updates(message as GetThreadResponse))
          as GetThreadResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetThreadResponse() / GetThreadResponse.new instead')
  static GetThreadResponse create() => GetThreadResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetThreadResponse._();
  @$core.override
  GetThreadResponse createEmptyInstance() => GetThreadResponse._();
  @$core.pragma('dart2js:noInline')
  static GetThreadResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetThreadResponse>(
          GetThreadResponse.$_createMessage);
  static GetThreadResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Thread get thread => $_getN(0);
  @$pb.TagNumber(1)
  set thread(Thread value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasThread() => $_has(0);
  @$pb.TagNumber(1)
  void clearThread() => $_clearField(1);
  @$pb.TagNumber(1)
  Thread ensureThread() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.bool get canPin => $_getBF(1);
  @$pb.TagNumber(2)
  set canPin($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCanPin() => $_has(1);
  @$pb.TagNumber(2)
  void clearCanPin() => $_clearField(2);
}

class ImageLinksRequest extends $pb.GeneratedMessage {
  factory ImageLinksRequest({
    $core.String? threadId,
    $core.Iterable<$core.String>? paths,
  }) {
    final result = ImageLinksRequest._();
    if (threadId != null) result.threadId = threadId;
    if (paths != null) result.paths.addAll(paths);
    return result;
  }

  ImageLinksRequest._();

  factory ImageLinksRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImageLinksRequest()..mergeFromBuffer(data, registry);
  factory ImageLinksRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImageLinksRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImageLinksRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ImageLinksRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..pPS(2, _omitFieldNames ? '' : 'paths')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImageLinksRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImageLinksRequest copyWith(void Function(ImageLinksRequest) updates) =>
      super.copyWith((message) => updates(message as ImageLinksRequest))
          as ImageLinksRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ImageLinksRequest() / ImageLinksRequest.new instead')
  static ImageLinksRequest create() => ImageLinksRequest._();
  static $pb.GeneratedMessage $_createMessage() => ImageLinksRequest._();
  @$core.override
  ImageLinksRequest createEmptyInstance() => ImageLinksRequest._();
  @$core.pragma('dart2js:noInline')
  static ImageLinksRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ImageLinksRequest>(
          ImageLinksRequest.$_createMessage);
  static ImageLinksRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);

  /// At most 50 paths.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get paths => $_getList(1);
}

class ImageLinksResponse_Link extends $pb.GeneratedMessage {
  factory ImageLinksResponse_Link({
    $core.String? path,
    $core.String? url,
  }) {
    final result = ImageLinksResponse_Link._();
    if (path != null) result.path = path;
    if (url != null) result.url = url;
    return result;
  }

  ImageLinksResponse_Link._();

  factory ImageLinksResponse_Link.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImageLinksResponse_Link()..mergeFromBuffer(data, registry);
  factory ImageLinksResponse_Link.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImageLinksResponse_Link()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImageLinksResponse.Link',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ImageLinksResponse_Link.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..aOS(2, _omitFieldNames ? '' : 'url')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImageLinksResponse_Link clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImageLinksResponse_Link copyWith(
          void Function(ImageLinksResponse_Link) updates) =>
      super.copyWith((message) => updates(message as ImageLinksResponse_Link))
          as ImageLinksResponse_Link;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ImageLinksResponse_Link() / ImageLinksResponse_Link.new instead')
  static ImageLinksResponse_Link create() => ImageLinksResponse_Link._();
  static $pb.GeneratedMessage $_createMessage() => ImageLinksResponse_Link._();
  @$core.override
  ImageLinksResponse_Link createEmptyInstance() => ImageLinksResponse_Link._();
  @$core.pragma('dart2js:noInline')
  static ImageLinksResponse_Link getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ImageLinksResponse_Link>(
          ImageLinksResponse_Link.$_createMessage);
  static ImageLinksResponse_Link? _defaultInstance;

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

class ImageLinksResponse extends $pb.GeneratedMessage {
  factory ImageLinksResponse({
    $core.Iterable<ImageLinksResponse_Link>? links,
  }) {
    final result = ImageLinksResponse._();
    if (links != null) result.links.addAll(links);
    return result;
  }

  ImageLinksResponse._();

  factory ImageLinksResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImageLinksResponse()..mergeFromBuffer(data, registry);
  factory ImageLinksResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImageLinksResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImageLinksResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ImageLinksResponse.$_createMessage)
    ..pPM<ImageLinksResponse_Link>(1, _omitFieldNames ? '' : 'links',
        subBuilder: ImageLinksResponse_Link.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImageLinksResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImageLinksResponse copyWith(void Function(ImageLinksResponse) updates) =>
      super.copyWith((message) => updates(message as ImageLinksResponse))
          as ImageLinksResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ImageLinksResponse() / ImageLinksResponse.new instead')
  static ImageLinksResponse create() => ImageLinksResponse._();
  static $pb.GeneratedMessage $_createMessage() => ImageLinksResponse._();
  @$core.override
  ImageLinksResponse createEmptyInstance() => ImageLinksResponse._();
  @$core.pragma('dart2js:noInline')
  static ImageLinksResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ImageLinksResponse>(
          ImageLinksResponse.$_createMessage);
  static ImageLinksResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ImageLinksResponse_Link> get links => $_getList(0);
}

class ReactionSummaryRequest extends $pb.GeneratedMessage {
  factory ReactionSummaryRequest({
    $core.Iterable<$core.String>? messageIds,
  }) {
    final result = ReactionSummaryRequest._();
    if (messageIds != null) result.messageIds.addAll(messageIds);
    return result;
  }

  ReactionSummaryRequest._();

  factory ReactionSummaryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReactionSummaryRequest()..mergeFromBuffer(data, registry);
  factory ReactionSummaryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReactionSummaryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReactionSummaryRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ReactionSummaryRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'messageIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReactionSummaryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReactionSummaryRequest copyWith(
          void Function(ReactionSummaryRequest) updates) =>
      super.copyWith((message) => updates(message as ReactionSummaryRequest))
          as ReactionSummaryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReactionSummaryRequest() / ReactionSummaryRequest.new instead')
  static ReactionSummaryRequest create() => ReactionSummaryRequest._();
  static $pb.GeneratedMessage $_createMessage() => ReactionSummaryRequest._();
  @$core.override
  ReactionSummaryRequest createEmptyInstance() => ReactionSummaryRequest._();
  @$core.pragma('dart2js:noInline')
  static ReactionSummaryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReactionSummaryRequest>(
          ReactionSummaryRequest.$_createMessage);
  static ReactionSummaryRequest? _defaultInstance;

  /// At most 100 messages.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get messageIds => $_getList(0);
}

class ReactionSummaryResponse_Entry extends $pb.GeneratedMessage {
  factory ReactionSummaryResponse_Entry({
    $core.String? messageId,
    $core.Iterable<Reaction>? reactions,
  }) {
    final result = ReactionSummaryResponse_Entry._();
    if (messageId != null) result.messageId = messageId;
    if (reactions != null) result.reactions.addAll(reactions);
    return result;
  }

  ReactionSummaryResponse_Entry._();

  factory ReactionSummaryResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReactionSummaryResponse_Entry()..mergeFromBuffer(data, registry);
  factory ReactionSummaryResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReactionSummaryResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReactionSummaryResponse.Entry',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ReactionSummaryResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'messageId')
    ..pPM<Reaction>(2, _omitFieldNames ? '' : 'reactions',
        subBuilder: Reaction.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReactionSummaryResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReactionSummaryResponse_Entry copyWith(
          void Function(ReactionSummaryResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as ReactionSummaryResponse_Entry))
          as ReactionSummaryResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReactionSummaryResponse_Entry() / ReactionSummaryResponse_Entry.new instead')
  static ReactionSummaryResponse_Entry create() =>
      ReactionSummaryResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      ReactionSummaryResponse_Entry._();
  @$core.override
  ReactionSummaryResponse_Entry createEmptyInstance() =>
      ReactionSummaryResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static ReactionSummaryResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReactionSummaryResponse_Entry>(
          ReactionSummaryResponse_Entry.$_createMessage);
  static ReactionSummaryResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get messageId => $_getSZ(0);
  @$pb.TagNumber(1)
  set messageId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMessageId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMessageId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<Reaction> get reactions => $_getList(1);
}

class ReactionSummaryResponse extends $pb.GeneratedMessage {
  factory ReactionSummaryResponse({
    $core.Iterable<ReactionSummaryResponse_Entry>? messages,
  }) {
    final result = ReactionSummaryResponse._();
    if (messages != null) result.messages.addAll(messages);
    return result;
  }

  ReactionSummaryResponse._();

  factory ReactionSummaryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReactionSummaryResponse()..mergeFromBuffer(data, registry);
  factory ReactionSummaryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReactionSummaryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReactionSummaryResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ReactionSummaryResponse.$_createMessage)
    ..pPM<ReactionSummaryResponse_Entry>(1, _omitFieldNames ? '' : 'messages',
        subBuilder: ReactionSummaryResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReactionSummaryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReactionSummaryResponse copyWith(
          void Function(ReactionSummaryResponse) updates) =>
      super.copyWith((message) => updates(message as ReactionSummaryResponse))
          as ReactionSummaryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReactionSummaryResponse() / ReactionSummaryResponse.new instead')
  static ReactionSummaryResponse create() => ReactionSummaryResponse._();
  static $pb.GeneratedMessage $_createMessage() => ReactionSummaryResponse._();
  @$core.override
  ReactionSummaryResponse createEmptyInstance() => ReactionSummaryResponse._();
  @$core.pragma('dart2js:noInline')
  static ReactionSummaryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReactionSummaryResponse>(
          ReactionSummaryResponse.$_createMessage);
  static ReactionSummaryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ReactionSummaryResponse_Entry> get messages => $_getList(0);
}

class UnreadChatCountRequest extends $pb.GeneratedMessage {
  factory UnreadChatCountRequest() => UnreadChatCountRequest._();

  UnreadChatCountRequest._();

  factory UnreadChatCountRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnreadChatCountRequest()..mergeFromBuffer(data, registry);
  factory UnreadChatCountRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnreadChatCountRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UnreadChatCountRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: UnreadChatCountRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnreadChatCountRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnreadChatCountRequest copyWith(
          void Function(UnreadChatCountRequest) updates) =>
      super.copyWith((message) => updates(message as UnreadChatCountRequest))
          as UnreadChatCountRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UnreadChatCountRequest() / UnreadChatCountRequest.new instead')
  static UnreadChatCountRequest create() => UnreadChatCountRequest._();
  static $pb.GeneratedMessage $_createMessage() => UnreadChatCountRequest._();
  @$core.override
  UnreadChatCountRequest createEmptyInstance() => UnreadChatCountRequest._();
  @$core.pragma('dart2js:noInline')
  static UnreadChatCountRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UnreadChatCountRequest>(
          UnreadChatCountRequest.$_createMessage);
  static UnreadChatCountRequest? _defaultInstance;
}

class UnreadChatCountResponse extends $pb.GeneratedMessage {
  factory UnreadChatCountResponse({
    $core.int? count,
  }) {
    final result = UnreadChatCountResponse._();
    if (count != null) result.count = count;
    return result;
  }

  UnreadChatCountResponse._();

  factory UnreadChatCountResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnreadChatCountResponse()..mergeFromBuffer(data, registry);
  factory UnreadChatCountResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnreadChatCountResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UnreadChatCountResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: UnreadChatCountResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'count')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnreadChatCountResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnreadChatCountResponse copyWith(
          void Function(UnreadChatCountResponse) updates) =>
      super.copyWith((message) => updates(message as UnreadChatCountResponse))
          as UnreadChatCountResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UnreadChatCountResponse() / UnreadChatCountResponse.new instead')
  static UnreadChatCountResponse create() => UnreadChatCountResponse._();
  static $pb.GeneratedMessage $_createMessage() => UnreadChatCountResponse._();
  @$core.override
  UnreadChatCountResponse createEmptyInstance() => UnreadChatCountResponse._();
  @$core.pragma('dart2js:noInline')
  static UnreadChatCountResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UnreadChatCountResponse>(
          UnreadChatCountResponse.$_createMessage);
  static UnreadChatCountResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get count => $_getIZ(0);
  @$pb.TagNumber(1)
  set count($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCount() => $_has(0);
  @$pb.TagNumber(1)
  void clearCount() => $_clearField(1);
}

class VentureChatRequest extends $pb.GeneratedMessage {
  factory VentureChatRequest({
    $core.String? ventureId,
  }) {
    final result = VentureChatRequest._();
    if (ventureId != null) result.ventureId = ventureId;
    return result;
  }

  VentureChatRequest._();

  factory VentureChatRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureChatRequest()..mergeFromBuffer(data, registry);
  factory VentureChatRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureChatRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VentureChatRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: VentureChatRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ventureId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureChatRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureChatRequest copyWith(void Function(VentureChatRequest) updates) =>
      super.copyWith((message) => updates(message as VentureChatRequest))
          as VentureChatRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VentureChatRequest() / VentureChatRequest.new instead')
  static VentureChatRequest create() => VentureChatRequest._();
  static $pb.GeneratedMessage $_createMessage() => VentureChatRequest._();
  @$core.override
  VentureChatRequest createEmptyInstance() => VentureChatRequest._();
  @$core.pragma('dart2js:noInline')
  static VentureChatRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VentureChatRequest>(
          VentureChatRequest.$_createMessage);
  static VentureChatRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ventureId => $_getSZ(0);
  @$pb.TagNumber(1)
  set ventureId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVentureId() => $_has(0);
  @$pb.TagNumber(1)
  void clearVentureId() => $_clearField(1);
}

class VentureChatResponse extends $pb.GeneratedMessage {
  factory VentureChatResponse({
    $core.String? threadId,
  }) {
    final result = VentureChatResponse._();
    if (threadId != null) result.threadId = threadId;
    return result;
  }

  VentureChatResponse._();

  factory VentureChatResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureChatResponse()..mergeFromBuffer(data, registry);
  factory VentureChatResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VentureChatResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VentureChatResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: VentureChatResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureChatResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VentureChatResponse copyWith(void Function(VentureChatResponse) updates) =>
      super.copyWith((message) => updates(message as VentureChatResponse))
          as VentureChatResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use VentureChatResponse() / VentureChatResponse.new instead')
  static VentureChatResponse create() => VentureChatResponse._();
  static $pb.GeneratedMessage $_createMessage() => VentureChatResponse._();
  @$core.override
  VentureChatResponse createEmptyInstance() => VentureChatResponse._();
  @$core.pragma('dart2js:noInline')
  static VentureChatResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VentureChatResponse>(
          VentureChatResponse.$_createMessage);
  static VentureChatResponse? _defaultInstance;

  /// Empty when the viewer is not in the venture's chat.
  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);
}

class EventChatRequest extends $pb.GeneratedMessage {
  factory EventChatRequest({
    $core.String? eventId,
  }) {
    final result = EventChatRequest._();
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  EventChatRequest._();

  factory EventChatRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventChatRequest()..mergeFromBuffer(data, registry);
  factory EventChatRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventChatRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventChatRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: EventChatRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventChatRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventChatRequest copyWith(void Function(EventChatRequest) updates) =>
      super.copyWith((message) => updates(message as EventChatRequest))
          as EventChatRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EventChatRequest() / EventChatRequest.new instead')
  static EventChatRequest create() => EventChatRequest._();
  static $pb.GeneratedMessage $_createMessage() => EventChatRequest._();
  @$core.override
  EventChatRequest createEmptyInstance() => EventChatRequest._();
  @$core.pragma('dart2js:noInline')
  static EventChatRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EventChatRequest>(
          EventChatRequest.$_createMessage);
  static EventChatRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);
}

class EventChatResponse extends $pb.GeneratedMessage {
  factory EventChatResponse({
    $core.String? threadId,
  }) {
    final result = EventChatResponse._();
    if (threadId != null) result.threadId = threadId;
    return result;
  }

  EventChatResponse._();

  factory EventChatResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventChatResponse()..mergeFromBuffer(data, registry);
  factory EventChatResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventChatResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventChatResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: EventChatResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventChatResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventChatResponse copyWith(void Function(EventChatResponse) updates) =>
      super.copyWith((message) => updates(message as EventChatResponse))
          as EventChatResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EventChatResponse() / EventChatResponse.new instead')
  static EventChatResponse create() => EventChatResponse._();
  static $pb.GeneratedMessage $_createMessage() => EventChatResponse._();
  @$core.override
  EventChatResponse createEmptyInstance() => EventChatResponse._();
  @$core.pragma('dart2js:noInline')
  static EventChatResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EventChatResponse>(
          EventChatResponse.$_createMessage);
  static EventChatResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);
}

class SocietyChatRequest extends $pb.GeneratedMessage {
  factory SocietyChatRequest({
    $core.String? societyId,
  }) {
    final result = SocietyChatRequest._();
    if (societyId != null) result.societyId = societyId;
    return result;
  }

  SocietyChatRequest._();

  factory SocietyChatRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyChatRequest()..mergeFromBuffer(data, registry);
  factory SocietyChatRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyChatRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyChatRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: SocietyChatRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'societyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyChatRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyChatRequest copyWith(void Function(SocietyChatRequest) updates) =>
      super.copyWith((message) => updates(message as SocietyChatRequest))
          as SocietyChatRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SocietyChatRequest() / SocietyChatRequest.new instead')
  static SocietyChatRequest create() => SocietyChatRequest._();
  static $pb.GeneratedMessage $_createMessage() => SocietyChatRequest._();
  @$core.override
  SocietyChatRequest createEmptyInstance() => SocietyChatRequest._();
  @$core.pragma('dart2js:noInline')
  static SocietyChatRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyChatRequest>(
          SocietyChatRequest.$_createMessage);
  static SocietyChatRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get societyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set societyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSocietyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSocietyId() => $_clearField(1);
}

class SocietyChatResponse extends $pb.GeneratedMessage {
  factory SocietyChatResponse({
    $core.String? threadId,
  }) {
    final result = SocietyChatResponse._();
    if (threadId != null) result.threadId = threadId;
    return result;
  }

  SocietyChatResponse._();

  factory SocietyChatResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyChatResponse()..mergeFromBuffer(data, registry);
  factory SocietyChatResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SocietyChatResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocietyChatResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: SocietyChatResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyChatResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocietyChatResponse copyWith(void Function(SocietyChatResponse) updates) =>
      super.copyWith((message) => updates(message as SocietyChatResponse))
          as SocietyChatResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SocietyChatResponse() / SocietyChatResponse.new instead')
  static SocietyChatResponse create() => SocietyChatResponse._();
  static $pb.GeneratedMessage $_createMessage() => SocietyChatResponse._();
  @$core.override
  SocietyChatResponse createEmptyInstance() => SocietyChatResponse._();
  @$core.pragma('dart2js:noInline')
  static SocietyChatResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocietyChatResponse>(
          SocietyChatResponse.$_createMessage);
  static SocietyChatResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);
}

class LeaveThreadRequest extends $pb.GeneratedMessage {
  factory LeaveThreadRequest({
    $core.String? threadId,
  }) {
    final result = LeaveThreadRequest._();
    if (threadId != null) result.threadId = threadId;
    return result;
  }

  LeaveThreadRequest._();

  factory LeaveThreadRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaveThreadRequest()..mergeFromBuffer(data, registry);
  factory LeaveThreadRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaveThreadRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LeaveThreadRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: LeaveThreadRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaveThreadRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaveThreadRequest copyWith(void Function(LeaveThreadRequest) updates) =>
      super.copyWith((message) => updates(message as LeaveThreadRequest))
          as LeaveThreadRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LeaveThreadRequest() / LeaveThreadRequest.new instead')
  static LeaveThreadRequest create() => LeaveThreadRequest._();
  static $pb.GeneratedMessage $_createMessage() => LeaveThreadRequest._();
  @$core.override
  LeaveThreadRequest createEmptyInstance() => LeaveThreadRequest._();
  @$core.pragma('dart2js:noInline')
  static LeaveThreadRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LeaveThreadRequest>(
          LeaveThreadRequest.$_createMessage);
  static LeaveThreadRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);
}

class LeaveThreadResponse extends $pb.GeneratedMessage {
  factory LeaveThreadResponse() => LeaveThreadResponse._();

  LeaveThreadResponse._();

  factory LeaveThreadResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaveThreadResponse()..mergeFromBuffer(data, registry);
  factory LeaveThreadResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaveThreadResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LeaveThreadResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: LeaveThreadResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaveThreadResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaveThreadResponse copyWith(void Function(LeaveThreadResponse) updates) =>
      super.copyWith((message) => updates(message as LeaveThreadResponse))
          as LeaveThreadResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use LeaveThreadResponse() / LeaveThreadResponse.new instead')
  static LeaveThreadResponse create() => LeaveThreadResponse._();
  static $pb.GeneratedMessage $_createMessage() => LeaveThreadResponse._();
  @$core.override
  LeaveThreadResponse createEmptyInstance() => LeaveThreadResponse._();
  @$core.pragma('dart2js:noInline')
  static LeaveThreadResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LeaveThreadResponse>(
          LeaveThreadResponse.$_createMessage);
  static LeaveThreadResponse? _defaultInstance;
}

class ModerateThreadRequest extends $pb.GeneratedMessage {
  factory ModerateThreadRequest({
    $core.String? threadId,
    $core.String? action,
    $core.String? messageId,
    $core.String? userId,
    $core.int? hours,
  }) {
    final result = ModerateThreadRequest._();
    if (threadId != null) result.threadId = threadId;
    if (action != null) result.action = action;
    if (messageId != null) result.messageId = messageId;
    if (userId != null) result.userId = userId;
    if (hours != null) result.hours = hours;
    return result;
  }

  ModerateThreadRequest._();

  factory ModerateThreadRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ModerateThreadRequest()..mergeFromBuffer(data, registry);
  factory ModerateThreadRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ModerateThreadRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ModerateThreadRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ModerateThreadRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..aOS(2, _omitFieldNames ? '' : 'action')
    ..aOS(3, _omitFieldNames ? '' : 'messageId')
    ..aOS(4, _omitFieldNames ? '' : 'userId')
    ..aI(5, _omitFieldNames ? '' : 'hours')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModerateThreadRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModerateThreadRequest copyWith(
          void Function(ModerateThreadRequest) updates) =>
      super.copyWith((message) => updates(message as ModerateThreadRequest))
          as ModerateThreadRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ModerateThreadRequest() / ModerateThreadRequest.new instead')
  static ModerateThreadRequest create() => ModerateThreadRequest._();
  static $pb.GeneratedMessage $_createMessage() => ModerateThreadRequest._();
  @$core.override
  ModerateThreadRequest createEmptyInstance() => ModerateThreadRequest._();
  @$core.pragma('dart2js:noInline')
  static ModerateThreadRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ModerateThreadRequest>(
          ModerateThreadRequest.$_createMessage);
  static ModerateThreadRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);

  /// remove_message | mute_member | unmute_member.
  @$pb.TagNumber(2)
  $core.String get action => $_getSZ(1);
  @$pb.TagNumber(2)
  set action($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAction() => $_has(1);
  @$pb.TagNumber(2)
  void clearAction() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get messageId => $_getSZ(2);
  @$pb.TagNumber(3)
  set messageId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMessageId() => $_has(2);
  @$pb.TagNumber(3)
  void clearMessageId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get userId => $_getSZ(3);
  @$pb.TagNumber(4)
  set userId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUserId() => $_has(3);
  @$pb.TagNumber(4)
  void clearUserId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get hours => $_getIZ(4);
  @$pb.TagNumber(5)
  set hours($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasHours() => $_has(4);
  @$pb.TagNumber(5)
  void clearHours() => $_clearField(5);
}

class ModerateThreadResponse extends $pb.GeneratedMessage {
  factory ModerateThreadResponse() => ModerateThreadResponse._();

  ModerateThreadResponse._();

  factory ModerateThreadResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ModerateThreadResponse()..mergeFromBuffer(data, registry);
  factory ModerateThreadResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ModerateThreadResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ModerateThreadResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ModerateThreadResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModerateThreadResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModerateThreadResponse copyWith(
          void Function(ModerateThreadResponse) updates) =>
      super.copyWith((message) => updates(message as ModerateThreadResponse))
          as ModerateThreadResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ModerateThreadResponse() / ModerateThreadResponse.new instead')
  static ModerateThreadResponse create() => ModerateThreadResponse._();
  static $pb.GeneratedMessage $_createMessage() => ModerateThreadResponse._();
  @$core.override
  ModerateThreadResponse createEmptyInstance() => ModerateThreadResponse._();
  @$core.pragma('dart2js:noInline')
  static ModerateThreadResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ModerateThreadResponse>(
          ModerateThreadResponse.$_createMessage);
  static ModerateThreadResponse? _defaultInstance;
}

class ThreadPeopleRequest extends $pb.GeneratedMessage {
  factory ThreadPeopleRequest({
    $core.String? threadId,
  }) {
    final result = ThreadPeopleRequest._();
    if (threadId != null) result.threadId = threadId;
    return result;
  }

  ThreadPeopleRequest._();

  factory ThreadPeopleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThreadPeopleRequest()..mergeFromBuffer(data, registry);
  factory ThreadPeopleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThreadPeopleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ThreadPeopleRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ThreadPeopleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThreadPeopleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThreadPeopleRequest copyWith(void Function(ThreadPeopleRequest) updates) =>
      super.copyWith((message) => updates(message as ThreadPeopleRequest))
          as ThreadPeopleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ThreadPeopleRequest() / ThreadPeopleRequest.new instead')
  static ThreadPeopleRequest create() => ThreadPeopleRequest._();
  static $pb.GeneratedMessage $_createMessage() => ThreadPeopleRequest._();
  @$core.override
  ThreadPeopleRequest createEmptyInstance() => ThreadPeopleRequest._();
  @$core.pragma('dart2js:noInline')
  static ThreadPeopleRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ThreadPeopleRequest>(
          ThreadPeopleRequest.$_createMessage);
  static ThreadPeopleRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);
}

class ThreadPeopleResponse_Person extends $pb.GeneratedMessage {
  factory ThreadPeopleResponse_Person({
    $core.String? userId,
    $core.String? name,
    $core.String? username,
    $core.String? avatarPath,
    $core.bool? blocked,
    $core.bool? isMe,
  }) {
    final result = ThreadPeopleResponse_Person._();
    if (userId != null) result.userId = userId;
    if (name != null) result.name = name;
    if (username != null) result.username = username;
    if (avatarPath != null) result.avatarPath = avatarPath;
    if (blocked != null) result.blocked = blocked;
    if (isMe != null) result.isMe = isMe;
    return result;
  }

  ThreadPeopleResponse_Person._();

  factory ThreadPeopleResponse_Person.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThreadPeopleResponse_Person()..mergeFromBuffer(data, registry);
  factory ThreadPeopleResponse_Person.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThreadPeopleResponse_Person()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ThreadPeopleResponse.Person',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ThreadPeopleResponse_Person.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'username')
    ..aOS(4, _omitFieldNames ? '' : 'avatarPath')
    ..aOB(5, _omitFieldNames ? '' : 'blocked')
    ..aOB(6, _omitFieldNames ? '' : 'isMe')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThreadPeopleResponse_Person clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThreadPeopleResponse_Person copyWith(
          void Function(ThreadPeopleResponse_Person) updates) =>
      super.copyWith(
              (message) => updates(message as ThreadPeopleResponse_Person))
          as ThreadPeopleResponse_Person;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ThreadPeopleResponse_Person() / ThreadPeopleResponse_Person.new instead')
  static ThreadPeopleResponse_Person create() =>
      ThreadPeopleResponse_Person._();
  static $pb.GeneratedMessage $_createMessage() =>
      ThreadPeopleResponse_Person._();
  @$core.override
  ThreadPeopleResponse_Person createEmptyInstance() =>
      ThreadPeopleResponse_Person._();
  @$core.pragma('dart2js:noInline')
  static ThreadPeopleResponse_Person getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ThreadPeopleResponse_Person>(
          ThreadPeopleResponse_Person.$_createMessage);
  static ThreadPeopleResponse_Person? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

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
  $core.bool get blocked => $_getBF(4);
  @$pb.TagNumber(5)
  set blocked($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBlocked() => $_has(4);
  @$pb.TagNumber(5)
  void clearBlocked() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get isMe => $_getBF(5);
  @$pb.TagNumber(6)
  set isMe($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasIsMe() => $_has(5);
  @$pb.TagNumber(6)
  void clearIsMe() => $_clearField(6);
}

class ThreadPeopleResponse extends $pb.GeneratedMessage {
  factory ThreadPeopleResponse({
    $core.Iterable<ThreadPeopleResponse_Person>? people,
  }) {
    final result = ThreadPeopleResponse._();
    if (people != null) result.people.addAll(people);
    return result;
  }

  ThreadPeopleResponse._();

  factory ThreadPeopleResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThreadPeopleResponse()..mergeFromBuffer(data, registry);
  factory ThreadPeopleResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThreadPeopleResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ThreadPeopleResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ThreadPeopleResponse.$_createMessage)
    ..pPM<ThreadPeopleResponse_Person>(1, _omitFieldNames ? '' : 'people',
        subBuilder: ThreadPeopleResponse_Person.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThreadPeopleResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThreadPeopleResponse copyWith(void Function(ThreadPeopleResponse) updates) =>
      super.copyWith((message) => updates(message as ThreadPeopleResponse))
          as ThreadPeopleResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ThreadPeopleResponse() / ThreadPeopleResponse.new instead')
  static ThreadPeopleResponse create() => ThreadPeopleResponse._();
  static $pb.GeneratedMessage $_createMessage() => ThreadPeopleResponse._();
  @$core.override
  ThreadPeopleResponse createEmptyInstance() => ThreadPeopleResponse._();
  @$core.pragma('dart2js:noInline')
  static ThreadPeopleResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ThreadPeopleResponse>(
          ThreadPeopleResponse.$_createMessage);
  static ThreadPeopleResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ThreadPeopleResponse_Person> get people => $_getList(0);
}

class MuteThreadRequest extends $pb.GeneratedMessage {
  factory MuteThreadRequest({
    $core.String? threadId,
    $core.int? hours,
  }) {
    final result = MuteThreadRequest._();
    if (threadId != null) result.threadId = threadId;
    if (hours != null) result.hours = hours;
    return result;
  }

  MuteThreadRequest._();

  factory MuteThreadRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MuteThreadRequest()..mergeFromBuffer(data, registry);
  factory MuteThreadRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MuteThreadRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MuteThreadRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: MuteThreadRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..aI(2, _omitFieldNames ? '' : 'hours')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MuteThreadRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MuteThreadRequest copyWith(void Function(MuteThreadRequest) updates) =>
      super.copyWith((message) => updates(message as MuteThreadRequest))
          as MuteThreadRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MuteThreadRequest() / MuteThreadRequest.new instead')
  static MuteThreadRequest create() => MuteThreadRequest._();
  static $pb.GeneratedMessage $_createMessage() => MuteThreadRequest._();
  @$core.override
  MuteThreadRequest createEmptyInstance() => MuteThreadRequest._();
  @$core.pragma('dart2js:noInline')
  static MuteThreadRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MuteThreadRequest>(
          MuteThreadRequest.$_createMessage);
  static MuteThreadRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get hours => $_getIZ(1);
  @$pb.TagNumber(2)
  set hours($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHours() => $_has(1);
  @$pb.TagNumber(2)
  void clearHours() => $_clearField(2);
}

class MuteThreadResponse extends $pb.GeneratedMessage {
  factory MuteThreadResponse() => MuteThreadResponse._();

  MuteThreadResponse._();

  factory MuteThreadResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MuteThreadResponse()..mergeFromBuffer(data, registry);
  factory MuteThreadResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MuteThreadResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MuteThreadResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: MuteThreadResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MuteThreadResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MuteThreadResponse copyWith(void Function(MuteThreadResponse) updates) =>
      super.copyWith((message) => updates(message as MuteThreadResponse))
          as MuteThreadResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MuteThreadResponse() / MuteThreadResponse.new instead')
  static MuteThreadResponse create() => MuteThreadResponse._();
  static $pb.GeneratedMessage $_createMessage() => MuteThreadResponse._();
  @$core.override
  MuteThreadResponse createEmptyInstance() => MuteThreadResponse._();
  @$core.pragma('dart2js:noInline')
  static MuteThreadResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MuteThreadResponse>(
          MuteThreadResponse.$_createMessage);
  static MuteThreadResponse? _defaultInstance;
}

class MarkThreadReadRequest extends $pb.GeneratedMessage {
  factory MarkThreadReadRequest({
    $core.String? threadId,
  }) {
    final result = MarkThreadReadRequest._();
    if (threadId != null) result.threadId = threadId;
    return result;
  }

  MarkThreadReadRequest._();

  factory MarkThreadReadRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkThreadReadRequest()..mergeFromBuffer(data, registry);
  factory MarkThreadReadRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkThreadReadRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkThreadReadRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: MarkThreadReadRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkThreadReadRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkThreadReadRequest copyWith(
          void Function(MarkThreadReadRequest) updates) =>
      super.copyWith((message) => updates(message as MarkThreadReadRequest))
          as MarkThreadReadRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MarkThreadReadRequest() / MarkThreadReadRequest.new instead')
  static MarkThreadReadRequest create() => MarkThreadReadRequest._();
  static $pb.GeneratedMessage $_createMessage() => MarkThreadReadRequest._();
  @$core.override
  MarkThreadReadRequest createEmptyInstance() => MarkThreadReadRequest._();
  @$core.pragma('dart2js:noInline')
  static MarkThreadReadRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MarkThreadReadRequest>(
          MarkThreadReadRequest.$_createMessage);
  static MarkThreadReadRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);
}

class MarkThreadReadResponse extends $pb.GeneratedMessage {
  factory MarkThreadReadResponse({
    $core.int? unreadTotal,
  }) {
    final result = MarkThreadReadResponse._();
    if (unreadTotal != null) result.unreadTotal = unreadTotal;
    return result;
  }

  MarkThreadReadResponse._();

  factory MarkThreadReadResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkThreadReadResponse()..mergeFromBuffer(data, registry);
  factory MarkThreadReadResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkThreadReadResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkThreadReadResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: MarkThreadReadResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'unreadTotal')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkThreadReadResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkThreadReadResponse copyWith(
          void Function(MarkThreadReadResponse) updates) =>
      super.copyWith((message) => updates(message as MarkThreadReadResponse))
          as MarkThreadReadResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MarkThreadReadResponse() / MarkThreadReadResponse.new instead')
  static MarkThreadReadResponse create() => MarkThreadReadResponse._();
  static $pb.GeneratedMessage $_createMessage() => MarkThreadReadResponse._();
  @$core.override
  MarkThreadReadResponse createEmptyInstance() => MarkThreadReadResponse._();
  @$core.pragma('dart2js:noInline')
  static MarkThreadReadResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MarkThreadReadResponse>(
          MarkThreadReadResponse.$_createMessage);
  static MarkThreadReadResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get unreadTotal => $_getIZ(0);
  @$pb.TagNumber(1)
  set unreadTotal($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUnreadTotal() => $_has(0);
  @$pb.TagNumber(1)
  void clearUnreadTotal() => $_clearField(1);
}

class DmReceiptRequest extends $pb.GeneratedMessage {
  factory DmReceiptRequest({
    $core.String? threadId,
  }) {
    final result = DmReceiptRequest._();
    if (threadId != null) result.threadId = threadId;
    return result;
  }

  DmReceiptRequest._();

  factory DmReceiptRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DmReceiptRequest()..mergeFromBuffer(data, registry);
  factory DmReceiptRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DmReceiptRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DmReceiptRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: DmReceiptRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DmReceiptRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DmReceiptRequest copyWith(void Function(DmReceiptRequest) updates) =>
      super.copyWith((message) => updates(message as DmReceiptRequest))
          as DmReceiptRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DmReceiptRequest() / DmReceiptRequest.new instead')
  static DmReceiptRequest create() => DmReceiptRequest._();
  static $pb.GeneratedMessage $_createMessage() => DmReceiptRequest._();
  @$core.override
  DmReceiptRequest createEmptyInstance() => DmReceiptRequest._();
  @$core.pragma('dart2js:noInline')
  static DmReceiptRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DmReceiptRequest>(
          DmReceiptRequest.$_createMessage);
  static DmReceiptRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);
}

class DmReceiptResponse extends $pb.GeneratedMessage {
  factory DmReceiptResponse({
    $core.String? readAt,
  }) {
    final result = DmReceiptResponse._();
    if (readAt != null) result.readAt = readAt;
    return result;
  }

  DmReceiptResponse._();

  factory DmReceiptResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DmReceiptResponse()..mergeFromBuffer(data, registry);
  factory DmReceiptResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DmReceiptResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DmReceiptResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: DmReceiptResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'readAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DmReceiptResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DmReceiptResponse copyWith(void Function(DmReceiptResponse) updates) =>
      super.copyWith((message) => updates(message as DmReceiptResponse))
          as DmReceiptResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DmReceiptResponse() / DmReceiptResponse.new instead')
  static DmReceiptResponse create() => DmReceiptResponse._();
  static $pb.GeneratedMessage $_createMessage() => DmReceiptResponse._();
  @$core.override
  DmReceiptResponse createEmptyInstance() => DmReceiptResponse._();
  @$core.pragma('dart2js:noInline')
  static DmReceiptResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DmReceiptResponse>(
          DmReceiptResponse.$_createMessage);
  static DmReceiptResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get readAt => $_getSZ(0);
  @$pb.TagNumber(1)
  set readAt($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasReadAt() => $_has(0);
  @$pb.TagNumber(1)
  void clearReadAt() => $_clearField(1);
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
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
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

class SendMessageRequest extends $pb.GeneratedMessage {
  factory SendMessageRequest({
    $core.String? threadId,
    $core.String? body,
    Media? media,
    $core.String? replyToId,
  }) {
    final result = SendMessageRequest._();
    if (threadId != null) result.threadId = threadId;
    if (body != null) result.body = body;
    if (media != null) result.media = media;
    if (replyToId != null) result.replyToId = replyToId;
    return result;
  }

  SendMessageRequest._();

  factory SendMessageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendMessageRequest()..mergeFromBuffer(data, registry);
  factory SendMessageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendMessageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendMessageRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: SendMessageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..aOS(2, _omitFieldNames ? '' : 'body')
    ..aOM<Media>(3, _omitFieldNames ? '' : 'media',
        subBuilder: Media.$_createMessage)
    ..aOS(4, _omitFieldNames ? '' : 'replyToId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendMessageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendMessageRequest copyWith(void Function(SendMessageRequest) updates) =>
      super.copyWith((message) => updates(message as SendMessageRequest))
          as SendMessageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SendMessageRequest() / SendMessageRequest.new instead')
  static SendMessageRequest create() => SendMessageRequest._();
  static $pb.GeneratedMessage $_createMessage() => SendMessageRequest._();
  @$core.override
  SendMessageRequest createEmptyInstance() => SendMessageRequest._();
  @$core.pragma('dart2js:noInline')
  static SendMessageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SendMessageRequest>(
          SendMessageRequest.$_createMessage);
  static SendMessageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get body => $_getSZ(1);
  @$pb.TagNumber(2)
  set body($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBody() => $_has(1);
  @$pb.TagNumber(2)
  void clearBody() => $_clearField(2);

  @$pb.TagNumber(3)
  Media get media => $_getN(2);
  @$pb.TagNumber(3)
  set media(Media value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasMedia() => $_has(2);
  @$pb.TagNumber(3)
  void clearMedia() => $_clearField(3);
  @$pb.TagNumber(3)
  Media ensureMedia() => $_ensure(2);

  @$pb.TagNumber(4)
  $core.String get replyToId => $_getSZ(3);
  @$pb.TagNumber(4)
  set replyToId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasReplyToId() => $_has(3);
  @$pb.TagNumber(4)
  void clearReplyToId() => $_clearField(4);
}

class SendMessageResponse extends $pb.GeneratedMessage {
  factory SendMessageResponse({
    $core.String? messageId,
  }) {
    final result = SendMessageResponse._();
    if (messageId != null) result.messageId = messageId;
    return result;
  }

  SendMessageResponse._();

  factory SendMessageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendMessageResponse()..mergeFromBuffer(data, registry);
  factory SendMessageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendMessageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendMessageResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: SendMessageResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'messageId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendMessageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendMessageResponse copyWith(void Function(SendMessageResponse) updates) =>
      super.copyWith((message) => updates(message as SendMessageResponse))
          as SendMessageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SendMessageResponse() / SendMessageResponse.new instead')
  static SendMessageResponse create() => SendMessageResponse._();
  static $pb.GeneratedMessage $_createMessage() => SendMessageResponse._();
  @$core.override
  SendMessageResponse createEmptyInstance() => SendMessageResponse._();
  @$core.pragma('dart2js:noInline')
  static SendMessageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SendMessageResponse>(
          SendMessageResponse.$_createMessage);
  static SendMessageResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get messageId => $_getSZ(0);
  @$pb.TagNumber(1)
  set messageId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMessageId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMessageId() => $_clearField(1);
}

class EditMessageRequest extends $pb.GeneratedMessage {
  factory EditMessageRequest({
    $core.String? messageId,
    $core.String? body,
  }) {
    final result = EditMessageRequest._();
    if (messageId != null) result.messageId = messageId;
    if (body != null) result.body = body;
    return result;
  }

  EditMessageRequest._();

  factory EditMessageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EditMessageRequest()..mergeFromBuffer(data, registry);
  factory EditMessageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EditMessageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EditMessageRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: EditMessageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'messageId')
    ..aOS(2, _omitFieldNames ? '' : 'body')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EditMessageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EditMessageRequest copyWith(void Function(EditMessageRequest) updates) =>
      super.copyWith((message) => updates(message as EditMessageRequest))
          as EditMessageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EditMessageRequest() / EditMessageRequest.new instead')
  static EditMessageRequest create() => EditMessageRequest._();
  static $pb.GeneratedMessage $_createMessage() => EditMessageRequest._();
  @$core.override
  EditMessageRequest createEmptyInstance() => EditMessageRequest._();
  @$core.pragma('dart2js:noInline')
  static EditMessageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EditMessageRequest>(
          EditMessageRequest.$_createMessage);
  static EditMessageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get messageId => $_getSZ(0);
  @$pb.TagNumber(1)
  set messageId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMessageId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMessageId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get body => $_getSZ(1);
  @$pb.TagNumber(2)
  set body($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBody() => $_has(1);
  @$pb.TagNumber(2)
  void clearBody() => $_clearField(2);
}

class EditMessageResponse extends $pb.GeneratedMessage {
  factory EditMessageResponse() => EditMessageResponse._();

  EditMessageResponse._();

  factory EditMessageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EditMessageResponse()..mergeFromBuffer(data, registry);
  factory EditMessageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EditMessageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EditMessageResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: EditMessageResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EditMessageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EditMessageResponse copyWith(void Function(EditMessageResponse) updates) =>
      super.copyWith((message) => updates(message as EditMessageResponse))
          as EditMessageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use EditMessageResponse() / EditMessageResponse.new instead')
  static EditMessageResponse create() => EditMessageResponse._();
  static $pb.GeneratedMessage $_createMessage() => EditMessageResponse._();
  @$core.override
  EditMessageResponse createEmptyInstance() => EditMessageResponse._();
  @$core.pragma('dart2js:noInline')
  static EditMessageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EditMessageResponse>(
          EditMessageResponse.$_createMessage);
  static EditMessageResponse? _defaultInstance;
}

class DeleteMessageRequest extends $pb.GeneratedMessage {
  factory DeleteMessageRequest({
    $core.String? messageId,
  }) {
    final result = DeleteMessageRequest._();
    if (messageId != null) result.messageId = messageId;
    return result;
  }

  DeleteMessageRequest._();

  factory DeleteMessageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteMessageRequest()..mergeFromBuffer(data, registry);
  factory DeleteMessageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteMessageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteMessageRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: DeleteMessageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'messageId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteMessageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteMessageRequest copyWith(void Function(DeleteMessageRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteMessageRequest))
          as DeleteMessageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteMessageRequest() / DeleteMessageRequest.new instead')
  static DeleteMessageRequest create() => DeleteMessageRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteMessageRequest._();
  @$core.override
  DeleteMessageRequest createEmptyInstance() => DeleteMessageRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteMessageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteMessageRequest>(
          DeleteMessageRequest.$_createMessage);
  static DeleteMessageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get messageId => $_getSZ(0);
  @$pb.TagNumber(1)
  set messageId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMessageId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMessageId() => $_clearField(1);
}

class DeleteMessageResponse extends $pb.GeneratedMessage {
  factory DeleteMessageResponse({
    $core.String? mediaPath,
  }) {
    final result = DeleteMessageResponse._();
    if (mediaPath != null) result.mediaPath = mediaPath;
    return result;
  }

  DeleteMessageResponse._();

  factory DeleteMessageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteMessageResponse()..mergeFromBuffer(data, registry);
  factory DeleteMessageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteMessageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteMessageResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: DeleteMessageResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'mediaPath')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteMessageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteMessageResponse copyWith(
          void Function(DeleteMessageResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteMessageResponse))
          as DeleteMessageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteMessageResponse() / DeleteMessageResponse.new instead')
  static DeleteMessageResponse create() => DeleteMessageResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteMessageResponse._();
  @$core.override
  DeleteMessageResponse createEmptyInstance() => DeleteMessageResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteMessageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteMessageResponse>(
          DeleteMessageResponse.$_createMessage);
  static DeleteMessageResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get mediaPath => $_getSZ(0);
  @$pb.TagNumber(1)
  set mediaPath($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMediaPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearMediaPath() => $_clearField(1);
}

class ThreadMessagesRequest extends $pb.GeneratedMessage {
  factory ThreadMessagesRequest({
    $core.String? threadId,
    $core.String? before,
    $core.int? limit,
  }) {
    final result = ThreadMessagesRequest._();
    if (threadId != null) result.threadId = threadId;
    if (before != null) result.before = before;
    if (limit != null) result.limit = limit;
    return result;
  }

  ThreadMessagesRequest._();

  factory ThreadMessagesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThreadMessagesRequest()..mergeFromBuffer(data, registry);
  factory ThreadMessagesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThreadMessagesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ThreadMessagesRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ThreadMessagesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..aOS(2, _omitFieldNames ? '' : 'before')
    ..aI(3, _omitFieldNames ? '' : 'limit')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThreadMessagesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThreadMessagesRequest copyWith(
          void Function(ThreadMessagesRequest) updates) =>
      super.copyWith((message) => updates(message as ThreadMessagesRequest))
          as ThreadMessagesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ThreadMessagesRequest() / ThreadMessagesRequest.new instead')
  static ThreadMessagesRequest create() => ThreadMessagesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ThreadMessagesRequest._();
  @$core.override
  ThreadMessagesRequest createEmptyInstance() => ThreadMessagesRequest._();
  @$core.pragma('dart2js:noInline')
  static ThreadMessagesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ThreadMessagesRequest>(
          ThreadMessagesRequest.$_createMessage);
  static ThreadMessagesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get before => $_getSZ(1);
  @$pb.TagNumber(2)
  set before($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBefore() => $_has(1);
  @$pb.TagNumber(2)
  void clearBefore() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get limit => $_getIZ(2);
  @$pb.TagNumber(3)
  set limit($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLimit() => $_has(2);
  @$pb.TagNumber(3)
  void clearLimit() => $_clearField(3);
}

class Reaction extends $pb.GeneratedMessage {
  factory Reaction({
    $core.String? emoji,
    $core.int? count,
    $core.bool? mine,
  }) {
    final result = Reaction._();
    if (emoji != null) result.emoji = emoji;
    if (count != null) result.count = count;
    if (mine != null) result.mine = mine;
    return result;
  }

  Reaction._();

  factory Reaction.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Reaction()..mergeFromBuffer(data, registry);
  factory Reaction.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Reaction()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Reaction',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: Reaction.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'emoji')
    ..aI(2, _omitFieldNames ? '' : 'count')
    ..aOB(3, _omitFieldNames ? '' : 'mine')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Reaction clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Reaction copyWith(void Function(Reaction) updates) =>
      super.copyWith((message) => updates(message as Reaction)) as Reaction;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Reaction() / Reaction.new instead')
  static Reaction create() => Reaction._();
  static $pb.GeneratedMessage $_createMessage() => Reaction._();
  @$core.override
  Reaction createEmptyInstance() => Reaction._();
  @$core.pragma('dart2js:noInline')
  static Reaction getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Reaction>(Reaction.$_createMessage);
  static Reaction? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get emoji => $_getSZ(0);
  @$pb.TagNumber(1)
  set emoji($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmoji() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmoji() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get count => $_getIZ(1);
  @$pb.TagNumber(2)
  set count($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get mine => $_getBF(2);
  @$pb.TagNumber(3)
  set mine($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMine() => $_has(2);
  @$pb.TagNumber(3)
  void clearMine() => $_clearField(3);
}

class Message_Link extends $pb.GeneratedMessage {
  factory Message_Link({
    $core.String? url,
    $core.String? title,
    $core.String? description,
    $core.String? siteName,
  }) {
    final result = Message_Link._();
    if (url != null) result.url = url;
    if (title != null) result.title = title;
    if (description != null) result.description = description;
    if (siteName != null) result.siteName = siteName;
    return result;
  }

  Message_Link._();

  factory Message_Link.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Message_Link()..mergeFromBuffer(data, registry);
  factory Message_Link.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Message_Link()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Message.Link',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: Message_Link.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'url')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..aOS(4, _omitFieldNames ? '' : 'siteName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Message_Link clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Message_Link copyWith(void Function(Message_Link) updates) =>
      super.copyWith((message) => updates(message as Message_Link))
          as Message_Link;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Message_Link() / Message_Link.new instead')
  static Message_Link create() => Message_Link._();
  static $pb.GeneratedMessage $_createMessage() => Message_Link._();
  @$core.override
  Message_Link createEmptyInstance() => Message_Link._();
  @$core.pragma('dart2js:noInline')
  static Message_Link getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Message_Link>(
          Message_Link.$_createMessage);
  static Message_Link? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get url => $_getSZ(0);
  @$pb.TagNumber(1)
  set url($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUrl() => $_has(0);
  @$pb.TagNumber(1)
  void clearUrl() => $_clearField(1);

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
  $core.String get siteName => $_getSZ(3);
  @$pb.TagNumber(4)
  set siteName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSiteName() => $_has(3);
  @$pb.TagNumber(4)
  void clearSiteName() => $_clearField(4);
}

class Message extends $pb.GeneratedMessage {
  factory Message({
    $core.String? id,
    $core.String? senderId,
    $core.String? body,
    Media? media,
    $core.String? createdAt,
    $core.String? editedAt,
    $core.bool? deleted,
    $core.String? replyToId,
    $core.String? replySenderId,
    $core.String? replyExcerpt,
    $core.Iterable<Reaction>? reactions,
    $core.bool? pinned,
    Message_Link? link,
    $core.String? sharedPostId,
    $core.bool? shared,
  }) {
    final result = Message._();
    if (id != null) result.id = id;
    if (senderId != null) result.senderId = senderId;
    if (body != null) result.body = body;
    if (media != null) result.media = media;
    if (createdAt != null) result.createdAt = createdAt;
    if (editedAt != null) result.editedAt = editedAt;
    if (deleted != null) result.deleted = deleted;
    if (replyToId != null) result.replyToId = replyToId;
    if (replySenderId != null) result.replySenderId = replySenderId;
    if (replyExcerpt != null) result.replyExcerpt = replyExcerpt;
    if (reactions != null) result.reactions.addAll(reactions);
    if (pinned != null) result.pinned = pinned;
    if (link != null) result.link = link;
    if (sharedPostId != null) result.sharedPostId = sharedPostId;
    if (shared != null) result.shared = shared;
    return result;
  }

  Message._();

  factory Message.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Message()..mergeFromBuffer(data, registry);
  factory Message.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Message()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Message',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: Message.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'senderId')
    ..aOS(3, _omitFieldNames ? '' : 'body')
    ..aOM<Media>(4, _omitFieldNames ? '' : 'media',
        subBuilder: Media.$_createMessage)
    ..aOS(5, _omitFieldNames ? '' : 'createdAt')
    ..aOS(6, _omitFieldNames ? '' : 'editedAt')
    ..aOB(7, _omitFieldNames ? '' : 'deleted')
    ..aOS(8, _omitFieldNames ? '' : 'replyToId')
    ..aOS(9, _omitFieldNames ? '' : 'replySenderId')
    ..aOS(10, _omitFieldNames ? '' : 'replyExcerpt')
    ..pPM<Reaction>(11, _omitFieldNames ? '' : 'reactions',
        subBuilder: Reaction.$_createMessage)
    ..aOB(12, _omitFieldNames ? '' : 'pinned')
    ..aOM<Message_Link>(13, _omitFieldNames ? '' : 'link',
        subBuilder: Message_Link.$_createMessage)
    ..aOS(14, _omitFieldNames ? '' : 'sharedPostId')
    ..aOB(15, _omitFieldNames ? '' : 'shared')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Message clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Message copyWith(void Function(Message) updates) =>
      super.copyWith((message) => updates(message as Message)) as Message;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Message() / Message.new instead')
  static Message create() => Message._();
  static $pb.GeneratedMessage $_createMessage() => Message._();
  @$core.override
  Message createEmptyInstance() => Message._();
  @$core.pragma('dart2js:noInline')
  static Message getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Message>(Message.$_createMessage);
  static Message? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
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
  Media get media => $_getN(3);
  @$pb.TagNumber(4)
  set media(Media value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasMedia() => $_has(3);
  @$pb.TagNumber(4)
  void clearMedia() => $_clearField(4);
  @$pb.TagNumber(4)
  Media ensureMedia() => $_ensure(3);

  @$pb.TagNumber(5)
  $core.String get createdAt => $_getSZ(4);
  @$pb.TagNumber(5)
  set createdAt($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCreatedAt() => $_has(4);
  @$pb.TagNumber(5)
  void clearCreatedAt() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get editedAt => $_getSZ(5);
  @$pb.TagNumber(6)
  set editedAt($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasEditedAt() => $_has(5);
  @$pb.TagNumber(6)
  void clearEditedAt() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get deleted => $_getBF(6);
  @$pb.TagNumber(7)
  set deleted($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasDeleted() => $_has(6);
  @$pb.TagNumber(7)
  void clearDeleted() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get replyToId => $_getSZ(7);
  @$pb.TagNumber(8)
  set replyToId($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasReplyToId() => $_has(7);
  @$pb.TagNumber(8)
  void clearReplyToId() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get replySenderId => $_getSZ(8);
  @$pb.TagNumber(9)
  set replySenderId($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasReplySenderId() => $_has(8);
  @$pb.TagNumber(9)
  void clearReplySenderId() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get replyExcerpt => $_getSZ(9);
  @$pb.TagNumber(10)
  set replyExcerpt($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasReplyExcerpt() => $_has(9);
  @$pb.TagNumber(10)
  void clearReplyExcerpt() => $_clearField(10);

  @$pb.TagNumber(11)
  $pb.PbList<Reaction> get reactions => $_getList(10);

  @$pb.TagNumber(12)
  $core.bool get pinned => $_getBF(11);
  @$pb.TagNumber(12)
  set pinned($core.bool value) => $_setBool(11, value);
  @$pb.TagNumber(12)
  $core.bool hasPinned() => $_has(11);
  @$pb.TagNumber(12)
  void clearPinned() => $_clearField(12);

  @$pb.TagNumber(13)
  Message_Link get link => $_getN(12);
  @$pb.TagNumber(13)
  set link(Message_Link value) => $_setField(13, value);
  @$pb.TagNumber(13)
  $core.bool hasLink() => $_has(12);
  @$pb.TagNumber(13)
  void clearLink() => $_clearField(13);
  @$pb.TagNumber(13)
  Message_Link ensureLink() => $_ensure(12);

  @$pb.TagNumber(14)
  $core.String get sharedPostId => $_getSZ(13);
  @$pb.TagNumber(14)
  set sharedPostId($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasSharedPostId() => $_has(13);
  @$pb.TagNumber(14)
  void clearSharedPostId() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.bool get shared => $_getBF(14);
  @$pb.TagNumber(15)
  set shared($core.bool value) => $_setBool(14, value);
  @$pb.TagNumber(15)
  $core.bool hasShared() => $_has(14);
  @$pb.TagNumber(15)
  void clearShared() => $_clearField(15);
}

class ThreadMessagesResponse extends $pb.GeneratedMessage {
  factory ThreadMessagesResponse({
    $core.Iterable<Message>? messages,
  }) {
    final result = ThreadMessagesResponse._();
    if (messages != null) result.messages.addAll(messages);
    return result;
  }

  ThreadMessagesResponse._();

  factory ThreadMessagesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThreadMessagesResponse()..mergeFromBuffer(data, registry);
  factory ThreadMessagesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThreadMessagesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ThreadMessagesResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ThreadMessagesResponse.$_createMessage)
    ..pPM<Message>(1, _omitFieldNames ? '' : 'messages',
        subBuilder: Message.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThreadMessagesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThreadMessagesResponse copyWith(
          void Function(ThreadMessagesResponse) updates) =>
      super.copyWith((message) => updates(message as ThreadMessagesResponse))
          as ThreadMessagesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ThreadMessagesResponse() / ThreadMessagesResponse.new instead')
  static ThreadMessagesResponse create() => ThreadMessagesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ThreadMessagesResponse._();
  @$core.override
  ThreadMessagesResponse createEmptyInstance() => ThreadMessagesResponse._();
  @$core.pragma('dart2js:noInline')
  static ThreadMessagesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ThreadMessagesResponse>(
          ThreadMessagesResponse.$_createMessage);
  static ThreadMessagesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Message> get messages => $_getList(0);
}

class ToggleReactionRequest extends $pb.GeneratedMessage {
  factory ToggleReactionRequest({
    $core.String? messageId,
    $core.String? emoji,
  }) {
    final result = ToggleReactionRequest._();
    if (messageId != null) result.messageId = messageId;
    if (emoji != null) result.emoji = emoji;
    return result;
  }

  ToggleReactionRequest._();

  factory ToggleReactionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleReactionRequest()..mergeFromBuffer(data, registry);
  factory ToggleReactionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleReactionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleReactionRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ToggleReactionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'messageId')
    ..aOS(2, _omitFieldNames ? '' : 'emoji')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleReactionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleReactionRequest copyWith(
          void Function(ToggleReactionRequest) updates) =>
      super.copyWith((message) => updates(message as ToggleReactionRequest))
          as ToggleReactionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ToggleReactionRequest() / ToggleReactionRequest.new instead')
  static ToggleReactionRequest create() => ToggleReactionRequest._();
  static $pb.GeneratedMessage $_createMessage() => ToggleReactionRequest._();
  @$core.override
  ToggleReactionRequest createEmptyInstance() => ToggleReactionRequest._();
  @$core.pragma('dart2js:noInline')
  static ToggleReactionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleReactionRequest>(
          ToggleReactionRequest.$_createMessage);
  static ToggleReactionRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get messageId => $_getSZ(0);
  @$pb.TagNumber(1)
  set messageId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMessageId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMessageId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get emoji => $_getSZ(1);
  @$pb.TagNumber(2)
  set emoji($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmoji() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmoji() => $_clearField(2);
}

class ToggleReactionResponse extends $pb.GeneratedMessage {
  factory ToggleReactionResponse({
    $core.bool? on,
  }) {
    final result = ToggleReactionResponse._();
    if (on != null) result.on = on;
    return result;
  }

  ToggleReactionResponse._();

  factory ToggleReactionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleReactionResponse()..mergeFromBuffer(data, registry);
  factory ToggleReactionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ToggleReactionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ToggleReactionResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ToggleReactionResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'on')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleReactionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ToggleReactionResponse copyWith(
          void Function(ToggleReactionResponse) updates) =>
      super.copyWith((message) => updates(message as ToggleReactionResponse))
          as ToggleReactionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ToggleReactionResponse() / ToggleReactionResponse.new instead')
  static ToggleReactionResponse create() => ToggleReactionResponse._();
  static $pb.GeneratedMessage $_createMessage() => ToggleReactionResponse._();
  @$core.override
  ToggleReactionResponse createEmptyInstance() => ToggleReactionResponse._();
  @$core.pragma('dart2js:noInline')
  static ToggleReactionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ToggleReactionResponse>(
          ToggleReactionResponse.$_createMessage);
  static ToggleReactionResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get on => $_getBF(0);
  @$pb.TagNumber(1)
  set on($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOn() => $_has(0);
  @$pb.TagNumber(1)
  void clearOn() => $_clearField(1);
}

class PinMessageRequest extends $pb.GeneratedMessage {
  factory PinMessageRequest({
    $core.String? messageId,
    $core.bool? pin,
  }) {
    final result = PinMessageRequest._();
    if (messageId != null) result.messageId = messageId;
    if (pin != null) result.pin = pin;
    return result;
  }

  PinMessageRequest._();

  factory PinMessageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinMessageRequest()..mergeFromBuffer(data, registry);
  factory PinMessageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinMessageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PinMessageRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: PinMessageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'messageId')
    ..aOB(2, _omitFieldNames ? '' : 'pin')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinMessageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinMessageRequest copyWith(void Function(PinMessageRequest) updates) =>
      super.copyWith((message) => updates(message as PinMessageRequest))
          as PinMessageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PinMessageRequest() / PinMessageRequest.new instead')
  static PinMessageRequest create() => PinMessageRequest._();
  static $pb.GeneratedMessage $_createMessage() => PinMessageRequest._();
  @$core.override
  PinMessageRequest createEmptyInstance() => PinMessageRequest._();
  @$core.pragma('dart2js:noInline')
  static PinMessageRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PinMessageRequest>(
          PinMessageRequest.$_createMessage);
  static PinMessageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get messageId => $_getSZ(0);
  @$pb.TagNumber(1)
  set messageId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMessageId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMessageId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get pin => $_getBF(1);
  @$pb.TagNumber(2)
  set pin($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPin() => $_has(1);
  @$pb.TagNumber(2)
  void clearPin() => $_clearField(2);
}

class PinMessageResponse extends $pb.GeneratedMessage {
  factory PinMessageResponse() => PinMessageResponse._();

  PinMessageResponse._();

  factory PinMessageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinMessageResponse()..mergeFromBuffer(data, registry);
  factory PinMessageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinMessageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PinMessageResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: PinMessageResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinMessageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinMessageResponse copyWith(void Function(PinMessageResponse) updates) =>
      super.copyWith((message) => updates(message as PinMessageResponse))
          as PinMessageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PinMessageResponse() / PinMessageResponse.new instead')
  static PinMessageResponse create() => PinMessageResponse._();
  static $pb.GeneratedMessage $_createMessage() => PinMessageResponse._();
  @$core.override
  PinMessageResponse createEmptyInstance() => PinMessageResponse._();
  @$core.pragma('dart2js:noInline')
  static PinMessageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PinMessageResponse>(
          PinMessageResponse.$_createMessage);
  static PinMessageResponse? _defaultInstance;
}

class ThreadPinsRequest extends $pb.GeneratedMessage {
  factory ThreadPinsRequest({
    $core.String? threadId,
  }) {
    final result = ThreadPinsRequest._();
    if (threadId != null) result.threadId = threadId;
    return result;
  }

  ThreadPinsRequest._();

  factory ThreadPinsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThreadPinsRequest()..mergeFromBuffer(data, registry);
  factory ThreadPinsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThreadPinsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ThreadPinsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ThreadPinsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThreadPinsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThreadPinsRequest copyWith(void Function(ThreadPinsRequest) updates) =>
      super.copyWith((message) => updates(message as ThreadPinsRequest))
          as ThreadPinsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ThreadPinsRequest() / ThreadPinsRequest.new instead')
  static ThreadPinsRequest create() => ThreadPinsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ThreadPinsRequest._();
  @$core.override
  ThreadPinsRequest createEmptyInstance() => ThreadPinsRequest._();
  @$core.pragma('dart2js:noInline')
  static ThreadPinsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ThreadPinsRequest>(
          ThreadPinsRequest.$_createMessage);
  static ThreadPinsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);
}

class ThreadPinsResponse_Pin extends $pb.GeneratedMessage {
  factory ThreadPinsResponse_Pin({
    $core.String? messageId,
    $core.String? senderId,
    $core.String? excerpt,
    $core.String? pinnedAt,
  }) {
    final result = ThreadPinsResponse_Pin._();
    if (messageId != null) result.messageId = messageId;
    if (senderId != null) result.senderId = senderId;
    if (excerpt != null) result.excerpt = excerpt;
    if (pinnedAt != null) result.pinnedAt = pinnedAt;
    return result;
  }

  ThreadPinsResponse_Pin._();

  factory ThreadPinsResponse_Pin.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThreadPinsResponse_Pin()..mergeFromBuffer(data, registry);
  factory ThreadPinsResponse_Pin.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThreadPinsResponse_Pin()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ThreadPinsResponse.Pin',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ThreadPinsResponse_Pin.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'messageId')
    ..aOS(2, _omitFieldNames ? '' : 'senderId')
    ..aOS(3, _omitFieldNames ? '' : 'excerpt')
    ..aOS(4, _omitFieldNames ? '' : 'pinnedAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThreadPinsResponse_Pin clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThreadPinsResponse_Pin copyWith(
          void Function(ThreadPinsResponse_Pin) updates) =>
      super.copyWith((message) => updates(message as ThreadPinsResponse_Pin))
          as ThreadPinsResponse_Pin;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ThreadPinsResponse_Pin() / ThreadPinsResponse_Pin.new instead')
  static ThreadPinsResponse_Pin create() => ThreadPinsResponse_Pin._();
  static $pb.GeneratedMessage $_createMessage() => ThreadPinsResponse_Pin._();
  @$core.override
  ThreadPinsResponse_Pin createEmptyInstance() => ThreadPinsResponse_Pin._();
  @$core.pragma('dart2js:noInline')
  static ThreadPinsResponse_Pin getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ThreadPinsResponse_Pin>(
          ThreadPinsResponse_Pin.$_createMessage);
  static ThreadPinsResponse_Pin? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get messageId => $_getSZ(0);
  @$pb.TagNumber(1)
  set messageId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMessageId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMessageId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get senderId => $_getSZ(1);
  @$pb.TagNumber(2)
  set senderId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSenderId() => $_has(1);
  @$pb.TagNumber(2)
  void clearSenderId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get excerpt => $_getSZ(2);
  @$pb.TagNumber(3)
  set excerpt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasExcerpt() => $_has(2);
  @$pb.TagNumber(3)
  void clearExcerpt() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get pinnedAt => $_getSZ(3);
  @$pb.TagNumber(4)
  set pinnedAt($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPinnedAt() => $_has(3);
  @$pb.TagNumber(4)
  void clearPinnedAt() => $_clearField(4);
}

class ThreadPinsResponse extends $pb.GeneratedMessage {
  factory ThreadPinsResponse({
    $core.Iterable<ThreadPinsResponse_Pin>? pins,
  }) {
    final result = ThreadPinsResponse._();
    if (pins != null) result.pins.addAll(pins);
    return result;
  }

  ThreadPinsResponse._();

  factory ThreadPinsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThreadPinsResponse()..mergeFromBuffer(data, registry);
  factory ThreadPinsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThreadPinsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ThreadPinsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ThreadPinsResponse.$_createMessage)
    ..pPM<ThreadPinsResponse_Pin>(1, _omitFieldNames ? '' : 'pins',
        subBuilder: ThreadPinsResponse_Pin.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThreadPinsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThreadPinsResponse copyWith(void Function(ThreadPinsResponse) updates) =>
      super.copyWith((message) => updates(message as ThreadPinsResponse))
          as ThreadPinsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ThreadPinsResponse() / ThreadPinsResponse.new instead')
  static ThreadPinsResponse create() => ThreadPinsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ThreadPinsResponse._();
  @$core.override
  ThreadPinsResponse createEmptyInstance() => ThreadPinsResponse._();
  @$core.pragma('dart2js:noInline')
  static ThreadPinsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ThreadPinsResponse>(
          ThreadPinsResponse.$_createMessage);
  static ThreadPinsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ThreadPinsResponse_Pin> get pins => $_getList(0);
}

class SearchChatsRequest extends $pb.GeneratedMessage {
  factory SearchChatsRequest({
    $core.String? q,
    $core.String? threadId,
  }) {
    final result = SearchChatsRequest._();
    if (q != null) result.q = q;
    if (threadId != null) result.threadId = threadId;
    return result;
  }

  SearchChatsRequest._();

  factory SearchChatsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchChatsRequest()..mergeFromBuffer(data, registry);
  factory SearchChatsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchChatsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SearchChatsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: SearchChatsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'q')
    ..aOS(2, _omitFieldNames ? '' : 'threadId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchChatsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchChatsRequest copyWith(void Function(SearchChatsRequest) updates) =>
      super.copyWith((message) => updates(message as SearchChatsRequest))
          as SearchChatsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SearchChatsRequest() / SearchChatsRequest.new instead')
  static SearchChatsRequest create() => SearchChatsRequest._();
  static $pb.GeneratedMessage $_createMessage() => SearchChatsRequest._();
  @$core.override
  SearchChatsRequest createEmptyInstance() => SearchChatsRequest._();
  @$core.pragma('dart2js:noInline')
  static SearchChatsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SearchChatsRequest>(
          SearchChatsRequest.$_createMessage);
  static SearchChatsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get q => $_getSZ(0);
  @$pb.TagNumber(1)
  set q($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQ() => $_has(0);
  @$pb.TagNumber(1)
  void clearQ() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get threadId => $_getSZ(1);
  @$pb.TagNumber(2)
  set threadId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasThreadId() => $_has(1);
  @$pb.TagNumber(2)
  void clearThreadId() => $_clearField(2);
}

class SearchChatsResponse_Hit extends $pb.GeneratedMessage {
  factory SearchChatsResponse_Hit({
    $core.String? messageId,
    $core.String? threadId,
    $core.String? threadTitle,
    $core.String? senderName,
    $core.String? excerpt,
    $core.String? createdAt,
  }) {
    final result = SearchChatsResponse_Hit._();
    if (messageId != null) result.messageId = messageId;
    if (threadId != null) result.threadId = threadId;
    if (threadTitle != null) result.threadTitle = threadTitle;
    if (senderName != null) result.senderName = senderName;
    if (excerpt != null) result.excerpt = excerpt;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  SearchChatsResponse_Hit._();

  factory SearchChatsResponse_Hit.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchChatsResponse_Hit()..mergeFromBuffer(data, registry);
  factory SearchChatsResponse_Hit.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchChatsResponse_Hit()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SearchChatsResponse.Hit',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: SearchChatsResponse_Hit.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'messageId')
    ..aOS(2, _omitFieldNames ? '' : 'threadId')
    ..aOS(3, _omitFieldNames ? '' : 'threadTitle')
    ..aOS(4, _omitFieldNames ? '' : 'senderName')
    ..aOS(5, _omitFieldNames ? '' : 'excerpt')
    ..aOS(6, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchChatsResponse_Hit clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchChatsResponse_Hit copyWith(
          void Function(SearchChatsResponse_Hit) updates) =>
      super.copyWith((message) => updates(message as SearchChatsResponse_Hit))
          as SearchChatsResponse_Hit;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SearchChatsResponse_Hit() / SearchChatsResponse_Hit.new instead')
  static SearchChatsResponse_Hit create() => SearchChatsResponse_Hit._();
  static $pb.GeneratedMessage $_createMessage() => SearchChatsResponse_Hit._();
  @$core.override
  SearchChatsResponse_Hit createEmptyInstance() => SearchChatsResponse_Hit._();
  @$core.pragma('dart2js:noInline')
  static SearchChatsResponse_Hit getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SearchChatsResponse_Hit>(
          SearchChatsResponse_Hit.$_createMessage);
  static SearchChatsResponse_Hit? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get messageId => $_getSZ(0);
  @$pb.TagNumber(1)
  set messageId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMessageId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMessageId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get threadId => $_getSZ(1);
  @$pb.TagNumber(2)
  set threadId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasThreadId() => $_has(1);
  @$pb.TagNumber(2)
  void clearThreadId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get threadTitle => $_getSZ(2);
  @$pb.TagNumber(3)
  set threadTitle($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasThreadTitle() => $_has(2);
  @$pb.TagNumber(3)
  void clearThreadTitle() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get senderName => $_getSZ(3);
  @$pb.TagNumber(4)
  set senderName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSenderName() => $_has(3);
  @$pb.TagNumber(4)
  void clearSenderName() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get excerpt => $_getSZ(4);
  @$pb.TagNumber(5)
  set excerpt($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasExcerpt() => $_has(4);
  @$pb.TagNumber(5)
  void clearExcerpt() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get createdAt => $_getSZ(5);
  @$pb.TagNumber(6)
  set createdAt($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCreatedAt() => $_has(5);
  @$pb.TagNumber(6)
  void clearCreatedAt() => $_clearField(6);
}

class SearchChatsResponse extends $pb.GeneratedMessage {
  factory SearchChatsResponse({
    $core.Iterable<SearchChatsResponse_Hit>? hits,
  }) {
    final result = SearchChatsResponse._();
    if (hits != null) result.hits.addAll(hits);
    return result;
  }

  SearchChatsResponse._();

  factory SearchChatsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchChatsResponse()..mergeFromBuffer(data, registry);
  factory SearchChatsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SearchChatsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SearchChatsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: SearchChatsResponse.$_createMessage)
    ..pPM<SearchChatsResponse_Hit>(1, _omitFieldNames ? '' : 'hits',
        subBuilder: SearchChatsResponse_Hit.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchChatsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchChatsResponse copyWith(void Function(SearchChatsResponse) updates) =>
      super.copyWith((message) => updates(message as SearchChatsResponse))
          as SearchChatsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SearchChatsResponse() / SearchChatsResponse.new instead')
  static SearchChatsResponse create() => SearchChatsResponse._();
  static $pb.GeneratedMessage $_createMessage() => SearchChatsResponse._();
  @$core.override
  SearchChatsResponse createEmptyInstance() => SearchChatsResponse._();
  @$core.pragma('dart2js:noInline')
  static SearchChatsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SearchChatsResponse>(
          SearchChatsResponse.$_createMessage);
  static SearchChatsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SearchChatsResponse_Hit> get hits => $_getList(0);
}

class ShareTargetsRequest extends $pb.GeneratedMessage {
  factory ShareTargetsRequest({
    $core.String? q,
  }) {
    final result = ShareTargetsRequest._();
    if (q != null) result.q = q;
    return result;
  }

  ShareTargetsRequest._();

  factory ShareTargetsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShareTargetsRequest()..mergeFromBuffer(data, registry);
  factory ShareTargetsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShareTargetsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ShareTargetsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ShareTargetsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'q')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShareTargetsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShareTargetsRequest copyWith(void Function(ShareTargetsRequest) updates) =>
      super.copyWith((message) => updates(message as ShareTargetsRequest))
          as ShareTargetsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ShareTargetsRequest() / ShareTargetsRequest.new instead')
  static ShareTargetsRequest create() => ShareTargetsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ShareTargetsRequest._();
  @$core.override
  ShareTargetsRequest createEmptyInstance() => ShareTargetsRequest._();
  @$core.pragma('dart2js:noInline')
  static ShareTargetsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ShareTargetsRequest>(
          ShareTargetsRequest.$_createMessage);
  static ShareTargetsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get q => $_getSZ(0);
  @$pb.TagNumber(1)
  set q($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQ() => $_has(0);
  @$pb.TagNumber(1)
  void clearQ() => $_clearField(1);
}

class ShareTargetsResponse_Target extends $pb.GeneratedMessage {
  factory ShareTargetsResponse_Target({
    $core.String? id,
    $core.String? type,
    $core.String? title,
    $core.String? username,
    $core.String? avatarPath,
    $core.String? lastAt,
  }) {
    final result = ShareTargetsResponse_Target._();
    if (id != null) result.id = id;
    if (type != null) result.type = type;
    if (title != null) result.title = title;
    if (username != null) result.username = username;
    if (avatarPath != null) result.avatarPath = avatarPath;
    if (lastAt != null) result.lastAt = lastAt;
    return result;
  }

  ShareTargetsResponse_Target._();

  factory ShareTargetsResponse_Target.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShareTargetsResponse_Target()..mergeFromBuffer(data, registry);
  factory ShareTargetsResponse_Target.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShareTargetsResponse_Target()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ShareTargetsResponse.Target',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ShareTargetsResponse_Target.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'type')
    ..aOS(3, _omitFieldNames ? '' : 'title')
    ..aOS(4, _omitFieldNames ? '' : 'username')
    ..aOS(5, _omitFieldNames ? '' : 'avatarPath')
    ..aOS(6, _omitFieldNames ? '' : 'lastAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShareTargetsResponse_Target clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShareTargetsResponse_Target copyWith(
          void Function(ShareTargetsResponse_Target) updates) =>
      super.copyWith(
              (message) => updates(message as ShareTargetsResponse_Target))
          as ShareTargetsResponse_Target;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ShareTargetsResponse_Target() / ShareTargetsResponse_Target.new instead')
  static ShareTargetsResponse_Target create() =>
      ShareTargetsResponse_Target._();
  static $pb.GeneratedMessage $_createMessage() =>
      ShareTargetsResponse_Target._();
  @$core.override
  ShareTargetsResponse_Target createEmptyInstance() =>
      ShareTargetsResponse_Target._();
  @$core.pragma('dart2js:noInline')
  static ShareTargetsResponse_Target getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ShareTargetsResponse_Target>(
          ShareTargetsResponse_Target.$_createMessage);
  static ShareTargetsResponse_Target? _defaultInstance;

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
  $core.String get username => $_getSZ(3);
  @$pb.TagNumber(4)
  set username($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUsername() => $_has(3);
  @$pb.TagNumber(4)
  void clearUsername() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get avatarPath => $_getSZ(4);
  @$pb.TagNumber(5)
  set avatarPath($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAvatarPath() => $_has(4);
  @$pb.TagNumber(5)
  void clearAvatarPath() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get lastAt => $_getSZ(5);
  @$pb.TagNumber(6)
  set lastAt($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasLastAt() => $_has(5);
  @$pb.TagNumber(6)
  void clearLastAt() => $_clearField(6);
}

class ShareTargetsResponse extends $pb.GeneratedMessage {
  factory ShareTargetsResponse({
    $core.Iterable<ShareTargetsResponse_Target>? targets,
  }) {
    final result = ShareTargetsResponse._();
    if (targets != null) result.targets.addAll(targets);
    return result;
  }

  ShareTargetsResponse._();

  factory ShareTargetsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShareTargetsResponse()..mergeFromBuffer(data, registry);
  factory ShareTargetsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShareTargetsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ShareTargetsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ShareTargetsResponse.$_createMessage)
    ..pPM<ShareTargetsResponse_Target>(1, _omitFieldNames ? '' : 'targets',
        subBuilder: ShareTargetsResponse_Target.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShareTargetsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShareTargetsResponse copyWith(void Function(ShareTargetsResponse) updates) =>
      super.copyWith((message) => updates(message as ShareTargetsResponse))
          as ShareTargetsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ShareTargetsResponse() / ShareTargetsResponse.new instead')
  static ShareTargetsResponse create() => ShareTargetsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ShareTargetsResponse._();
  @$core.override
  ShareTargetsResponse createEmptyInstance() => ShareTargetsResponse._();
  @$core.pragma('dart2js:noInline')
  static ShareTargetsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ShareTargetsResponse>(
          ShareTargetsResponse.$_createMessage);
  static ShareTargetsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ShareTargetsResponse_Target> get targets => $_getList(0);
}

class SharePostRequest extends $pb.GeneratedMessage {
  factory SharePostRequest({
    $core.String? postId,
    $core.Iterable<$core.String>? threadIds,
    $core.String? note,
  }) {
    final result = SharePostRequest._();
    if (postId != null) result.postId = postId;
    if (threadIds != null) result.threadIds.addAll(threadIds);
    if (note != null) result.note = note;
    return result;
  }

  SharePostRequest._();

  factory SharePostRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharePostRequest()..mergeFromBuffer(data, registry);
  factory SharePostRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharePostRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SharePostRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: SharePostRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..pPS(2, _omitFieldNames ? '' : 'threadIds')
    ..aOS(3, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharePostRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharePostRequest copyWith(void Function(SharePostRequest) updates) =>
      super.copyWith((message) => updates(message as SharePostRequest))
          as SharePostRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SharePostRequest() / SharePostRequest.new instead')
  static SharePostRequest create() => SharePostRequest._();
  static $pb.GeneratedMessage $_createMessage() => SharePostRequest._();
  @$core.override
  SharePostRequest createEmptyInstance() => SharePostRequest._();
  @$core.pragma('dart2js:noInline')
  static SharePostRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SharePostRequest>(
          SharePostRequest.$_createMessage);
  static SharePostRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);

  /// At most 5.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get threadIds => $_getList(1);

  @$pb.TagNumber(3)
  $core.String get note => $_getSZ(2);
  @$pb.TagNumber(3)
  set note($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNote() => $_has(2);
  @$pb.TagNumber(3)
  void clearNote() => $_clearField(3);
}

class SharePostResponse extends $pb.GeneratedMessage {
  factory SharePostResponse({
    $core.Iterable<$core.String>? messageIds,
  }) {
    final result = SharePostResponse._();
    if (messageIds != null) result.messageIds.addAll(messageIds);
    return result;
  }

  SharePostResponse._();

  factory SharePostResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharePostResponse()..mergeFromBuffer(data, registry);
  factory SharePostResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SharePostResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SharePostResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: SharePostResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'messageIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharePostResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SharePostResponse copyWith(void Function(SharePostResponse) updates) =>
      super.copyWith((message) => updates(message as SharePostResponse))
          as SharePostResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SharePostResponse() / SharePostResponse.new instead')
  static SharePostResponse create() => SharePostResponse._();
  static $pb.GeneratedMessage $_createMessage() => SharePostResponse._();
  @$core.override
  SharePostResponse createEmptyInstance() => SharePostResponse._();
  @$core.pragma('dart2js:noInline')
  static SharePostResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SharePostResponse>(
          SharePostResponse.$_createMessage);
  static SharePostResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get messageIds => $_getList(0);
}

class UndoShareRequest extends $pb.GeneratedMessage {
  factory UndoShareRequest({
    $core.Iterable<$core.String>? messageIds,
  }) {
    final result = UndoShareRequest._();
    if (messageIds != null) result.messageIds.addAll(messageIds);
    return result;
  }

  UndoShareRequest._();

  factory UndoShareRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UndoShareRequest()..mergeFromBuffer(data, registry);
  factory UndoShareRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UndoShareRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UndoShareRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: UndoShareRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'messageIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UndoShareRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UndoShareRequest copyWith(void Function(UndoShareRequest) updates) =>
      super.copyWith((message) => updates(message as UndoShareRequest))
          as UndoShareRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UndoShareRequest() / UndoShareRequest.new instead')
  static UndoShareRequest create() => UndoShareRequest._();
  static $pb.GeneratedMessage $_createMessage() => UndoShareRequest._();
  @$core.override
  UndoShareRequest createEmptyInstance() => UndoShareRequest._();
  @$core.pragma('dart2js:noInline')
  static UndoShareRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UndoShareRequest>(
          UndoShareRequest.$_createMessage);
  static UndoShareRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get messageIds => $_getList(0);
}

class UndoShareResponse extends $pb.GeneratedMessage {
  factory UndoShareResponse({
    $core.int? removed,
  }) {
    final result = UndoShareResponse._();
    if (removed != null) result.removed = removed;
    return result;
  }

  UndoShareResponse._();

  factory UndoShareResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UndoShareResponse()..mergeFromBuffer(data, registry);
  factory UndoShareResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UndoShareResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UndoShareResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: UndoShareResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'removed')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UndoShareResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UndoShareResponse copyWith(void Function(UndoShareResponse) updates) =>
      super.copyWith((message) => updates(message as UndoShareResponse))
          as UndoShareResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UndoShareResponse() / UndoShareResponse.new instead')
  static UndoShareResponse create() => UndoShareResponse._();
  static $pb.GeneratedMessage $_createMessage() => UndoShareResponse._();
  @$core.override
  UndoShareResponse createEmptyInstance() => UndoShareResponse._();
  @$core.pragma('dart2js:noInline')
  static UndoShareResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UndoShareResponse>(
          UndoShareResponse.$_createMessage);
  static UndoShareResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get removed => $_getIZ(0);
  @$pb.TagNumber(1)
  set removed($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRemoved() => $_has(0);
  @$pb.TagNumber(1)
  void clearRemoved() => $_clearField(1);
}

class CanListenRequest extends $pb.GeneratedMessage {
  factory CanListenRequest({
    $core.String? userId,
    $core.String? threadId,
  }) {
    final result = CanListenRequest._();
    if (userId != null) result.userId = userId;
    if (threadId != null) result.threadId = threadId;
    return result;
  }

  CanListenRequest._();

  factory CanListenRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CanListenRequest()..mergeFromBuffer(data, registry);
  factory CanListenRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CanListenRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CanListenRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: CanListenRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'threadId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CanListenRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CanListenRequest copyWith(void Function(CanListenRequest) updates) =>
      super.copyWith((message) => updates(message as CanListenRequest))
          as CanListenRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CanListenRequest() / CanListenRequest.new instead')
  static CanListenRequest create() => CanListenRequest._();
  static $pb.GeneratedMessage $_createMessage() => CanListenRequest._();
  @$core.override
  CanListenRequest createEmptyInstance() => CanListenRequest._();
  @$core.pragma('dart2js:noInline')
  static CanListenRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CanListenRequest>(
          CanListenRequest.$_createMessage);
  static CanListenRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get threadId => $_getSZ(1);
  @$pb.TagNumber(2)
  set threadId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasThreadId() => $_has(1);
  @$pb.TagNumber(2)
  void clearThreadId() => $_clearField(2);
}

class CanListenResponse extends $pb.GeneratedMessage {
  factory CanListenResponse({
    $core.bool? allowed,
  }) {
    final result = CanListenResponse._();
    if (allowed != null) result.allowed = allowed;
    return result;
  }

  CanListenResponse._();

  factory CanListenResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CanListenResponse()..mergeFromBuffer(data, registry);
  factory CanListenResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CanListenResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CanListenResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: CanListenResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'allowed')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CanListenResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CanListenResponse copyWith(void Function(CanListenResponse) updates) =>
      super.copyWith((message) => updates(message as CanListenResponse))
          as CanListenResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CanListenResponse() / CanListenResponse.new instead')
  static CanListenResponse create() => CanListenResponse._();
  static $pb.GeneratedMessage $_createMessage() => CanListenResponse._();
  @$core.override
  CanListenResponse createEmptyInstance() => CanListenResponse._();
  @$core.pragma('dart2js:noInline')
  static CanListenResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CanListenResponse>(
          CanListenResponse.$_createMessage);
  static CanListenResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get allowed => $_getBF(0);
  @$pb.TagNumber(1)
  set allowed($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAllowed() => $_has(0);
  @$pb.TagNumber(1)
  void clearAllowed() => $_clearField(1);
}

class OpenContactThreadRequest extends $pb.GeneratedMessage {
  factory OpenContactThreadRequest({
    $core.String? studentId,
    $core.String? recruiterId,
    $core.String? orgId,
    $core.String? openingMessage,
    $core.String? openingSentAt,
  }) {
    final result = OpenContactThreadRequest._();
    if (studentId != null) result.studentId = studentId;
    if (recruiterId != null) result.recruiterId = recruiterId;
    if (orgId != null) result.orgId = orgId;
    if (openingMessage != null) result.openingMessage = openingMessage;
    if (openingSentAt != null) result.openingSentAt = openingSentAt;
    return result;
  }

  OpenContactThreadRequest._();

  factory OpenContactThreadRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenContactThreadRequest()..mergeFromBuffer(data, registry);
  factory OpenContactThreadRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenContactThreadRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpenContactThreadRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: OpenContactThreadRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'studentId')
    ..aOS(2, _omitFieldNames ? '' : 'recruiterId')
    ..aOS(3, _omitFieldNames ? '' : 'orgId')
    ..aOS(4, _omitFieldNames ? '' : 'openingMessage')
    ..aOS(5, _omitFieldNames ? '' : 'openingSentAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenContactThreadRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenContactThreadRequest copyWith(
          void Function(OpenContactThreadRequest) updates) =>
      super.copyWith((message) => updates(message as OpenContactThreadRequest))
          as OpenContactThreadRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpenContactThreadRequest() / OpenContactThreadRequest.new instead')
  static OpenContactThreadRequest create() => OpenContactThreadRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpenContactThreadRequest._();
  @$core.override
  OpenContactThreadRequest createEmptyInstance() =>
      OpenContactThreadRequest._();
  @$core.pragma('dart2js:noInline')
  static OpenContactThreadRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpenContactThreadRequest>(
          OpenContactThreadRequest.$_createMessage);
  static OpenContactThreadRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get studentId => $_getSZ(0);
  @$pb.TagNumber(1)
  set studentId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStudentId() => $_has(0);
  @$pb.TagNumber(1)
  void clearStudentId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get recruiterId => $_getSZ(1);
  @$pb.TagNumber(2)
  set recruiterId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRecruiterId() => $_has(1);
  @$pb.TagNumber(2)
  void clearRecruiterId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get orgId => $_getSZ(2);
  @$pb.TagNumber(3)
  set orgId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOrgId() => $_has(2);
  @$pb.TagNumber(3)
  void clearOrgId() => $_clearField(3);

  /// The recruiter's message, posted first in the thread with its original time (W11); empty for none.
  @$pb.TagNumber(4)
  $core.String get openingMessage => $_getSZ(3);
  @$pb.TagNumber(4)
  set openingMessage($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasOpeningMessage() => $_has(3);
  @$pb.TagNumber(4)
  void clearOpeningMessage() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get openingSentAt => $_getSZ(4);
  @$pb.TagNumber(5)
  set openingSentAt($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasOpeningSentAt() => $_has(4);
  @$pb.TagNumber(5)
  void clearOpeningSentAt() => $_clearField(5);
}

class OpenContactThreadResponse extends $pb.GeneratedMessage {
  factory OpenContactThreadResponse({
    $core.String? threadId,
  }) {
    final result = OpenContactThreadResponse._();
    if (threadId != null) result.threadId = threadId;
    return result;
  }

  OpenContactThreadResponse._();

  factory OpenContactThreadResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenContactThreadResponse()..mergeFromBuffer(data, registry);
  factory OpenContactThreadResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenContactThreadResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpenContactThreadResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: OpenContactThreadResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenContactThreadResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenContactThreadResponse copyWith(
          void Function(OpenContactThreadResponse) updates) =>
      super.copyWith((message) => updates(message as OpenContactThreadResponse))
          as OpenContactThreadResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpenContactThreadResponse() / OpenContactThreadResponse.new instead')
  static OpenContactThreadResponse create() => OpenContactThreadResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      OpenContactThreadResponse._();
  @$core.override
  OpenContactThreadResponse createEmptyInstance() =>
      OpenContactThreadResponse._();
  @$core.pragma('dart2js:noInline')
  static OpenContactThreadResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpenContactThreadResponse>(
          OpenContactThreadResponse.$_createMessage);
  static OpenContactThreadResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);
}

class CloseThreadRequest extends $pb.GeneratedMessage {
  factory CloseThreadRequest({
    $core.String? threadId,
  }) {
    final result = CloseThreadRequest._();
    if (threadId != null) result.threadId = threadId;
    return result;
  }

  CloseThreadRequest._();

  factory CloseThreadRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CloseThreadRequest()..mergeFromBuffer(data, registry);
  factory CloseThreadRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CloseThreadRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CloseThreadRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: CloseThreadRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseThreadRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseThreadRequest copyWith(void Function(CloseThreadRequest) updates) =>
      super.copyWith((message) => updates(message as CloseThreadRequest))
          as CloseThreadRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CloseThreadRequest() / CloseThreadRequest.new instead')
  static CloseThreadRequest create() => CloseThreadRequest._();
  static $pb.GeneratedMessage $_createMessage() => CloseThreadRequest._();
  @$core.override
  CloseThreadRequest createEmptyInstance() => CloseThreadRequest._();
  @$core.pragma('dart2js:noInline')
  static CloseThreadRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CloseThreadRequest>(
          CloseThreadRequest.$_createMessage);
  static CloseThreadRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);
}

class CloseThreadResponse extends $pb.GeneratedMessage {
  factory CloseThreadResponse() => CloseThreadResponse._();

  CloseThreadResponse._();

  factory CloseThreadResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CloseThreadResponse()..mergeFromBuffer(data, registry);
  factory CloseThreadResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CloseThreadResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CloseThreadResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: CloseThreadResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseThreadResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseThreadResponse copyWith(void Function(CloseThreadResponse) updates) =>
      super.copyWith((message) => updates(message as CloseThreadResponse))
          as CloseThreadResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CloseThreadResponse() / CloseThreadResponse.new instead')
  static CloseThreadResponse create() => CloseThreadResponse._();
  static $pb.GeneratedMessage $_createMessage() => CloseThreadResponse._();
  @$core.override
  CloseThreadResponse createEmptyInstance() => CloseThreadResponse._();
  @$core.pragma('dart2js:noInline')
  static CloseThreadResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CloseThreadResponse>(
          CloseThreadResponse.$_createMessage);
  static CloseThreadResponse? _defaultInstance;
}

class MessageExcerptsRequest extends $pb.GeneratedMessage {
  factory MessageExcerptsRequest({
    $core.Iterable<$core.String>? messageIds,
  }) {
    final result = MessageExcerptsRequest._();
    if (messageIds != null) result.messageIds.addAll(messageIds);
    return result;
  }

  MessageExcerptsRequest._();

  factory MessageExcerptsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MessageExcerptsRequest()..mergeFromBuffer(data, registry);
  factory MessageExcerptsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MessageExcerptsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MessageExcerptsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: MessageExcerptsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'messageIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MessageExcerptsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MessageExcerptsRequest copyWith(
          void Function(MessageExcerptsRequest) updates) =>
      super.copyWith((message) => updates(message as MessageExcerptsRequest))
          as MessageExcerptsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MessageExcerptsRequest() / MessageExcerptsRequest.new instead')
  static MessageExcerptsRequest create() => MessageExcerptsRequest._();
  static $pb.GeneratedMessage $_createMessage() => MessageExcerptsRequest._();
  @$core.override
  MessageExcerptsRequest createEmptyInstance() => MessageExcerptsRequest._();
  @$core.pragma('dart2js:noInline')
  static MessageExcerptsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MessageExcerptsRequest>(
          MessageExcerptsRequest.$_createMessage);
  static MessageExcerptsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get messageIds => $_getList(0);
}

class MessageExcerptsResponse_Entry extends $pb.GeneratedMessage {
  factory MessageExcerptsResponse_Entry({
    $core.String? messageId,
    $core.String? threadId,
    $core.String? excerpt,
    $core.String? ventureId,
  }) {
    final result = MessageExcerptsResponse_Entry._();
    if (messageId != null) result.messageId = messageId;
    if (threadId != null) result.threadId = threadId;
    if (excerpt != null) result.excerpt = excerpt;
    if (ventureId != null) result.ventureId = ventureId;
    return result;
  }

  MessageExcerptsResponse_Entry._();

  factory MessageExcerptsResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MessageExcerptsResponse_Entry()..mergeFromBuffer(data, registry);
  factory MessageExcerptsResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MessageExcerptsResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MessageExcerptsResponse.Entry',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: MessageExcerptsResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'messageId')
    ..aOS(2, _omitFieldNames ? '' : 'threadId')
    ..aOS(3, _omitFieldNames ? '' : 'excerpt')
    ..aOS(4, _omitFieldNames ? '' : 'ventureId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MessageExcerptsResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MessageExcerptsResponse_Entry copyWith(
          void Function(MessageExcerptsResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as MessageExcerptsResponse_Entry))
          as MessageExcerptsResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MessageExcerptsResponse_Entry() / MessageExcerptsResponse_Entry.new instead')
  static MessageExcerptsResponse_Entry create() =>
      MessageExcerptsResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      MessageExcerptsResponse_Entry._();
  @$core.override
  MessageExcerptsResponse_Entry createEmptyInstance() =>
      MessageExcerptsResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static MessageExcerptsResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MessageExcerptsResponse_Entry>(
          MessageExcerptsResponse_Entry.$_createMessage);
  static MessageExcerptsResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get messageId => $_getSZ(0);
  @$pb.TagNumber(1)
  set messageId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMessageId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMessageId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get threadId => $_getSZ(1);
  @$pb.TagNumber(2)
  set threadId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasThreadId() => $_has(1);
  @$pb.TagNumber(2)
  void clearThreadId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get excerpt => $_getSZ(2);
  @$pb.TagNumber(3)
  set excerpt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasExcerpt() => $_has(2);
  @$pb.TagNumber(3)
  void clearExcerpt() => $_clearField(3);

  /// A team chat's venture; empty for a DM.
  @$pb.TagNumber(4)
  $core.String get ventureId => $_getSZ(3);
  @$pb.TagNumber(4)
  set ventureId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVentureId() => $_has(3);
  @$pb.TagNumber(4)
  void clearVentureId() => $_clearField(4);
}

class MessageExcerptsResponse extends $pb.GeneratedMessage {
  factory MessageExcerptsResponse({
    $core.Iterable<MessageExcerptsResponse_Entry>? messages,
  }) {
    final result = MessageExcerptsResponse._();
    if (messages != null) result.messages.addAll(messages);
    return result;
  }

  MessageExcerptsResponse._();

  factory MessageExcerptsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MessageExcerptsResponse()..mergeFromBuffer(data, registry);
  factory MessageExcerptsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MessageExcerptsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MessageExcerptsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: MessageExcerptsResponse.$_createMessage)
    ..pPM<MessageExcerptsResponse_Entry>(1, _omitFieldNames ? '' : 'messages',
        subBuilder: MessageExcerptsResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MessageExcerptsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MessageExcerptsResponse copyWith(
          void Function(MessageExcerptsResponse) updates) =>
      super.copyWith((message) => updates(message as MessageExcerptsResponse))
          as MessageExcerptsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MessageExcerptsResponse() / MessageExcerptsResponse.new instead')
  static MessageExcerptsResponse create() => MessageExcerptsResponse._();
  static $pb.GeneratedMessage $_createMessage() => MessageExcerptsResponse._();
  @$core.override
  MessageExcerptsResponse createEmptyInstance() => MessageExcerptsResponse._();
  @$core.pragma('dart2js:noInline')
  static MessageExcerptsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MessageExcerptsResponse>(
          MessageExcerptsResponse.$_createMessage);
  static MessageExcerptsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<MessageExcerptsResponse_Entry> get messages => $_getList(0);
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
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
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

  /// message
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
    $core.Iterable<$core.String>? contextIds,
  }) {
    final result = ReportTargetsRequest._();
    if (viewerId != null) result.viewerId = viewerId;
    if (targets != null) result.targets.addAll(targets);
    if (contextIds != null) result.contextIds.addAll(contextIds);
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
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ReportTargetsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'viewerId')
    ..pPM<ReportTargetsRequest_Target>(2, _omitFieldNames ? '' : 'targets',
        subBuilder: ReportTargetsRequest_Target.$_createMessage)
    ..pPS(3, _omitFieldNames ? '' : 'contextIds')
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

  /// Earlier messages to copy with a message report: only those of the same chat, sent before it, not deleted.
  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get contextIds => $_getList(2);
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
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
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

class ReportTargetsResponse_ContextMessage extends $pb.GeneratedMessage {
  factory ReportTargetsResponse_ContextMessage({
    $core.String? messageId,
    $core.String? senderId,
    $core.String? body,
    $core.bool? hadImage,
    $core.String? sentAt,
    $core.bool? isReported,
  }) {
    final result = ReportTargetsResponse_ContextMessage._();
    if (messageId != null) result.messageId = messageId;
    if (senderId != null) result.senderId = senderId;
    if (body != null) result.body = body;
    if (hadImage != null) result.hadImage = hadImage;
    if (sentAt != null) result.sentAt = sentAt;
    if (isReported != null) result.isReported = isReported;
    return result;
  }

  ReportTargetsResponse_ContextMessage._();

  factory ReportTargetsResponse_ContextMessage.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportTargetsResponse_ContextMessage()..mergeFromBuffer(data, registry);
  factory ReportTargetsResponse_ContextMessage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportTargetsResponse_ContextMessage()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReportTargetsResponse.ContextMessage',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ReportTargetsResponse_ContextMessage.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'messageId')
    ..aOS(2, _omitFieldNames ? '' : 'senderId')
    ..aOS(3, _omitFieldNames ? '' : 'body')
    ..aOB(4, _omitFieldNames ? '' : 'hadImage')
    ..aOS(5, _omitFieldNames ? '' : 'sentAt')
    ..aOB(6, _omitFieldNames ? '' : 'isReported')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportTargetsResponse_ContextMessage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportTargetsResponse_ContextMessage copyWith(
          void Function(ReportTargetsResponse_ContextMessage) updates) =>
      super.copyWith((message) =>
              updates(message as ReportTargetsResponse_ContextMessage))
          as ReportTargetsResponse_ContextMessage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReportTargetsResponse_ContextMessage() / ReportTargetsResponse_ContextMessage.new instead')
  static ReportTargetsResponse_ContextMessage create() =>
      ReportTargetsResponse_ContextMessage._();
  static $pb.GeneratedMessage $_createMessage() =>
      ReportTargetsResponse_ContextMessage._();
  @$core.override
  ReportTargetsResponse_ContextMessage createEmptyInstance() =>
      ReportTargetsResponse_ContextMessage._();
  @$core.pragma('dart2js:noInline')
  static ReportTargetsResponse_ContextMessage getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              ReportTargetsResponse_ContextMessage>(
          ReportTargetsResponse_ContextMessage.$_createMessage);
  static ReportTargetsResponse_ContextMessage? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get messageId => $_getSZ(0);
  @$pb.TagNumber(1)
  set messageId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMessageId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMessageId() => $_clearField(1);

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
  $core.bool get hadImage => $_getBF(3);
  @$pb.TagNumber(4)
  set hadImage($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasHadImage() => $_has(3);
  @$pb.TagNumber(4)
  void clearHadImage() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get sentAt => $_getSZ(4);
  @$pb.TagNumber(5)
  set sentAt($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSentAt() => $_has(4);
  @$pb.TagNumber(5)
  void clearSentAt() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get isReported => $_getBF(5);
  @$pb.TagNumber(6)
  set isReported($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasIsReported() => $_has(5);
  @$pb.TagNumber(6)
  void clearIsReported() => $_clearField(6);
}

class ReportTargetsResponse extends $pb.GeneratedMessage {
  factory ReportTargetsResponse({
    $core.Iterable<ReportTargetsResponse_Fact>? facts,
    $core.Iterable<ReportTargetsResponse_ContextMessage>? messages,
  }) {
    final result = ReportTargetsResponse._();
    if (facts != null) result.facts.addAll(facts);
    if (messages != null) result.messages.addAll(messages);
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
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ReportTargetsResponse.$_createMessage)
    ..pPM<ReportTargetsResponse_Fact>(1, _omitFieldNames ? '' : 'facts',
        subBuilder: ReportTargetsResponse_Fact.$_createMessage)
    ..pPM<ReportTargetsResponse_ContextMessage>(
        2, _omitFieldNames ? '' : 'messages',
        subBuilder: ReportTargetsResponse_ContextMessage.$_createMessage)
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

  /// The reported message and the valid context messages (body as stored; never sent to the browser).
  @$pb.TagNumber(2)
  $pb.PbList<ReportTargetsResponse_ContextMessage> get messages => $_getList(1);
}

class RespondDmRequestRequest extends $pb.GeneratedMessage {
  factory RespondDmRequestRequest({
    $core.String? threadId,
    $core.bool? accept,
  }) {
    final result = RespondDmRequestRequest._();
    if (threadId != null) result.threadId = threadId;
    if (accept != null) result.accept = accept;
    return result;
  }

  RespondDmRequestRequest._();

  factory RespondDmRequestRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondDmRequestRequest()..mergeFromBuffer(data, registry);
  factory RespondDmRequestRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondDmRequestRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RespondDmRequestRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: RespondDmRequestRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..aOB(2, _omitFieldNames ? '' : 'accept')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondDmRequestRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondDmRequestRequest copyWith(
          void Function(RespondDmRequestRequest) updates) =>
      super.copyWith((message) => updates(message as RespondDmRequestRequest))
          as RespondDmRequestRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RespondDmRequestRequest() / RespondDmRequestRequest.new instead')
  static RespondDmRequestRequest create() => RespondDmRequestRequest._();
  static $pb.GeneratedMessage $_createMessage() => RespondDmRequestRequest._();
  @$core.override
  RespondDmRequestRequest createEmptyInstance() => RespondDmRequestRequest._();
  @$core.pragma('dart2js:noInline')
  static RespondDmRequestRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RespondDmRequestRequest>(
          RespondDmRequestRequest.$_createMessage);
  static RespondDmRequestRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get accept => $_getBF(1);
  @$pb.TagNumber(2)
  set accept($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAccept() => $_has(1);
  @$pb.TagNumber(2)
  void clearAccept() => $_clearField(2);
}

class RespondDmRequestResponse extends $pb.GeneratedMessage {
  factory RespondDmRequestResponse() => RespondDmRequestResponse._();

  RespondDmRequestResponse._();

  factory RespondDmRequestResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondDmRequestResponse()..mergeFromBuffer(data, registry);
  factory RespondDmRequestResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RespondDmRequestResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RespondDmRequestResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: RespondDmRequestResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondDmRequestResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RespondDmRequestResponse copyWith(
          void Function(RespondDmRequestResponse) updates) =>
      super.copyWith((message) => updates(message as RespondDmRequestResponse))
          as RespondDmRequestResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RespondDmRequestResponse() / RespondDmRequestResponse.new instead')
  static RespondDmRequestResponse create() => RespondDmRequestResponse._();
  static $pb.GeneratedMessage $_createMessage() => RespondDmRequestResponse._();
  @$core.override
  RespondDmRequestResponse createEmptyInstance() =>
      RespondDmRequestResponse._();
  @$core.pragma('dart2js:noInline')
  static RespondDmRequestResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RespondDmRequestResponse>(
          RespondDmRequestResponse.$_createMessage);
  static RespondDmRequestResponse? _defaultInstance;
}

class MarkThreadDeliveredRequest extends $pb.GeneratedMessage {
  factory MarkThreadDeliveredRequest({
    $core.String? threadId,
  }) {
    final result = MarkThreadDeliveredRequest._();
    if (threadId != null) result.threadId = threadId;
    return result;
  }

  MarkThreadDeliveredRequest._();

  factory MarkThreadDeliveredRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkThreadDeliveredRequest()..mergeFromBuffer(data, registry);
  factory MarkThreadDeliveredRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkThreadDeliveredRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkThreadDeliveredRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: MarkThreadDeliveredRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkThreadDeliveredRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkThreadDeliveredRequest copyWith(
          void Function(MarkThreadDeliveredRequest) updates) =>
      super.copyWith(
              (message) => updates(message as MarkThreadDeliveredRequest))
          as MarkThreadDeliveredRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MarkThreadDeliveredRequest() / MarkThreadDeliveredRequest.new instead')
  static MarkThreadDeliveredRequest create() => MarkThreadDeliveredRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      MarkThreadDeliveredRequest._();
  @$core.override
  MarkThreadDeliveredRequest createEmptyInstance() =>
      MarkThreadDeliveredRequest._();
  @$core.pragma('dart2js:noInline')
  static MarkThreadDeliveredRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MarkThreadDeliveredRequest>(
          MarkThreadDeliveredRequest.$_createMessage);
  static MarkThreadDeliveredRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);
}

class MarkThreadDeliveredResponse extends $pb.GeneratedMessage {
  factory MarkThreadDeliveredResponse() => MarkThreadDeliveredResponse._();

  MarkThreadDeliveredResponse._();

  factory MarkThreadDeliveredResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkThreadDeliveredResponse()..mergeFromBuffer(data, registry);
  factory MarkThreadDeliveredResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkThreadDeliveredResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkThreadDeliveredResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: MarkThreadDeliveredResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkThreadDeliveredResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkThreadDeliveredResponse copyWith(
          void Function(MarkThreadDeliveredResponse) updates) =>
      super.copyWith(
              (message) => updates(message as MarkThreadDeliveredResponse))
          as MarkThreadDeliveredResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MarkThreadDeliveredResponse() / MarkThreadDeliveredResponse.new instead')
  static MarkThreadDeliveredResponse create() =>
      MarkThreadDeliveredResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      MarkThreadDeliveredResponse._();
  @$core.override
  MarkThreadDeliveredResponse createEmptyInstance() =>
      MarkThreadDeliveredResponse._();
  @$core.pragma('dart2js:noInline')
  static MarkThreadDeliveredResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MarkThreadDeliveredResponse>(
          MarkThreadDeliveredResponse.$_createMessage);
  static MarkThreadDeliveredResponse? _defaultInstance;
}

class PinThreadRequest extends $pb.GeneratedMessage {
  factory PinThreadRequest({
    $core.String? threadId,
    $core.bool? pin,
  }) {
    final result = PinThreadRequest._();
    if (threadId != null) result.threadId = threadId;
    if (pin != null) result.pin = pin;
    return result;
  }

  PinThreadRequest._();

  factory PinThreadRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinThreadRequest()..mergeFromBuffer(data, registry);
  factory PinThreadRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinThreadRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PinThreadRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: PinThreadRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..aOB(2, _omitFieldNames ? '' : 'pin')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinThreadRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinThreadRequest copyWith(void Function(PinThreadRequest) updates) =>
      super.copyWith((message) => updates(message as PinThreadRequest))
          as PinThreadRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PinThreadRequest() / PinThreadRequest.new instead')
  static PinThreadRequest create() => PinThreadRequest._();
  static $pb.GeneratedMessage $_createMessage() => PinThreadRequest._();
  @$core.override
  PinThreadRequest createEmptyInstance() => PinThreadRequest._();
  @$core.pragma('dart2js:noInline')
  static PinThreadRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PinThreadRequest>(
          PinThreadRequest.$_createMessage);
  static PinThreadRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get pin => $_getBF(1);
  @$pb.TagNumber(2)
  set pin($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPin() => $_has(1);
  @$pb.TagNumber(2)
  void clearPin() => $_clearField(2);
}

class PinThreadResponse extends $pb.GeneratedMessage {
  factory PinThreadResponse() => PinThreadResponse._();

  PinThreadResponse._();

  factory PinThreadResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinThreadResponse()..mergeFromBuffer(data, registry);
  factory PinThreadResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinThreadResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PinThreadResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: PinThreadResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinThreadResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinThreadResponse copyWith(void Function(PinThreadResponse) updates) =>
      super.copyWith((message) => updates(message as PinThreadResponse))
          as PinThreadResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PinThreadResponse() / PinThreadResponse.new instead')
  static PinThreadResponse create() => PinThreadResponse._();
  static $pb.GeneratedMessage $_createMessage() => PinThreadResponse._();
  @$core.override
  PinThreadResponse createEmptyInstance() => PinThreadResponse._();
  @$core.pragma('dart2js:noInline')
  static PinThreadResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PinThreadResponse>(
          PinThreadResponse.$_createMessage);
  static PinThreadResponse? _defaultInstance;
}

class ArchiveThreadRequest extends $pb.GeneratedMessage {
  factory ArchiveThreadRequest({
    $core.String? threadId,
    $core.bool? archive,
  }) {
    final result = ArchiveThreadRequest._();
    if (threadId != null) result.threadId = threadId;
    if (archive != null) result.archive = archive;
    return result;
  }

  ArchiveThreadRequest._();

  factory ArchiveThreadRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ArchiveThreadRequest()..mergeFromBuffer(data, registry);
  factory ArchiveThreadRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ArchiveThreadRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ArchiveThreadRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ArchiveThreadRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'threadId')
    ..aOB(2, _omitFieldNames ? '' : 'archive')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ArchiveThreadRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ArchiveThreadRequest copyWith(void Function(ArchiveThreadRequest) updates) =>
      super.copyWith((message) => updates(message as ArchiveThreadRequest))
          as ArchiveThreadRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ArchiveThreadRequest() / ArchiveThreadRequest.new instead')
  static ArchiveThreadRequest create() => ArchiveThreadRequest._();
  static $pb.GeneratedMessage $_createMessage() => ArchiveThreadRequest._();
  @$core.override
  ArchiveThreadRequest createEmptyInstance() => ArchiveThreadRequest._();
  @$core.pragma('dart2js:noInline')
  static ArchiveThreadRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ArchiveThreadRequest>(
          ArchiveThreadRequest.$_createMessage);
  static ArchiveThreadRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get threadId => $_getSZ(0);
  @$pb.TagNumber(1)
  set threadId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreadId() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreadId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get archive => $_getBF(1);
  @$pb.TagNumber(2)
  set archive($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasArchive() => $_has(1);
  @$pb.TagNumber(2)
  void clearArchive() => $_clearField(2);
}

class ArchiveThreadResponse extends $pb.GeneratedMessage {
  factory ArchiveThreadResponse() => ArchiveThreadResponse._();

  ArchiveThreadResponse._();

  factory ArchiveThreadResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ArchiveThreadResponse()..mergeFromBuffer(data, registry);
  factory ArchiveThreadResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ArchiveThreadResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ArchiveThreadResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.messaging.v1'),
      createEmptyInstance: ArchiveThreadResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ArchiveThreadResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ArchiveThreadResponse copyWith(
          void Function(ArchiveThreadResponse) updates) =>
      super.copyWith((message) => updates(message as ArchiveThreadResponse))
          as ArchiveThreadResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ArchiveThreadResponse() / ArchiveThreadResponse.new instead')
  static ArchiveThreadResponse create() => ArchiveThreadResponse._();
  static $pb.GeneratedMessage $_createMessage() => ArchiveThreadResponse._();
  @$core.override
  ArchiveThreadResponse createEmptyInstance() => ArchiveThreadResponse._();
  @$core.pragma('dart2js:noInline')
  static ArchiveThreadResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ArchiveThreadResponse>(
          ArchiveThreadResponse.$_createMessage);
  static ArchiveThreadResponse? _defaultInstance;
}

/// messaging: chat threads (DMs and venture team chats), members, messages, reactions, pins, read receipts,
/// chat search, and the chat half of sharing a post (docs/azure/prd.md, service catalogue;
/// docs/azure/messaging-function-bins.md maps every ported SQL function to a method here). Live delivery is the
/// `realtime` service's: messaging sends each new message to the topic thread:{id} with Postgres NOTIFY in the
/// same transaction, and a badge update to user:{id}.
///
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/messaging/src/refusals.ts lists
/// each with today's wording for web). Times are RFC 3339 strings; an empty string means none.
/// Thread types: dm | group.
class MessagingServiceApi {
  final $pb.RpcClient _client;

  MessagingServiceApi(this._client);

  /// GetOrCreateDm opens the DM with someone (friends, or people an accepted application or skill swap joins).
  $async.Future<GetOrCreateDmResponse> getOrCreateDm(
          $pb.ClientContext? ctx, GetOrCreateDmRequest request) =>
      _client.invoke<GetOrCreateDmResponse>(ctx, 'MessagingService',
          'GetOrCreateDm', request, GetOrCreateDmResponse());

  /// MyThreads is the viewer's chat list, newest first, with unread counts.
  $async.Future<MyThreadsResponse> myThreads(
          $pb.ClientContext? ctx, MyThreadsRequest request) =>
      _client.invoke<MyThreadsResponse>(
          ctx, 'MessagingService', 'MyThreads', request, MyThreadsResponse());

  /// UnreadChatCount is the chat badge: unread messages in threads that are not muted.
  $async.Future<UnreadChatCountResponse> unreadChatCount(
          $pb.ClientContext? ctx, UnreadChatCountRequest request) =>
      _client.invoke<UnreadChatCountResponse>(ctx, 'MessagingService',
          'UnreadChatCount', request, UnreadChatCountResponse());

  /// GetThread is one thread the viewer is in, even before its first message (a new DM), with whether the viewer
  /// may pin in it (the venture owner, in the team chat). Refuses with not_in_chat for anyone else.
  $async.Future<GetThreadResponse> getThread(
          $pb.ClientContext? ctx, GetThreadRequest request) =>
      _client.invoke<GetThreadResponse>(
          ctx, 'MessagingService', 'GetThread', request, GetThreadResponse());

  /// ImageLinks signs short-lived links for the images of a thread's messages, for the thread's members only
  /// (chat-media is private; media signs for messaging, which checks membership and that each path is a
  /// message image of that thread).
  $async.Future<ImageLinksResponse> imageLinks(
          $pb.ClientContext? ctx, ImageLinksRequest request) =>
      _client.invoke<ImageLinksResponse>(
          ctx, 'MessagingService', 'ImageLinks', request, ImageLinksResponse());

  /// ReactionSummary is each message's reactions for the viewer (members only; blocked people's left out).
  $async.Future<ReactionSummaryResponse> reactionSummary(
          $pb.ClientContext? ctx, ReactionSummaryRequest request) =>
      _client.invoke<ReactionSummaryResponse>(ctx, 'MessagingService',
          'ReactionSummary', request, ReactionSummaryResponse());

  /// VentureChat is a venture's team chat, if the viewer is in it.
  $async.Future<VentureChatResponse> ventureChat(
          $pb.ClientContext? ctx, VentureChatRequest request) =>
      _client.invoke<VentureChatResponse>(ctx, 'MessagingService',
          'VentureChat', request, VentureChatResponse());

  /// EventChat is an event's group chat, if the viewer is in it (December 2026 rework, part 3.5).
  $async.Future<EventChatResponse> eventChat(
          $pb.ClientContext? ctx, EventChatRequest request) =>
      _client.invoke<EventChatResponse>(
          ctx, 'MessagingService', 'EventChat', request, EventChatResponse());

  /// SocietyChat is a society's member chat, if the viewer is in it (December 2026 rework, part 3.5).
  $async.Future<SocietyChatResponse> societyChat(
          $pb.ClientContext? ctx, SocietyChatRequest request) =>
      _client.invoke<SocietyChatResponse>(ctx, 'MessagingService',
          'SocietyChat', request, SocietyChatResponse());

  /// LeaveThread lets a member leave an event chat (part 3.5, Ahmed Q38).
  $async.Future<LeaveThreadResponse> leaveThread(
          $pb.ClientContext? ctx, LeaveThreadRequest request) =>
      _client.invoke<LeaveThreadResponse>(ctx, 'MessagingService',
          'LeaveThread', request, LeaveThreadResponse());

  /// ModerateThread lets an event host/co-host or society officer remove a message or mute a member in the chat (part 3.5).
  $async.Future<ModerateThreadResponse> moderateThread(
          $pb.ClientContext? ctx, ModerateThreadRequest request) =>
      _client.invoke<ModerateThreadResponse>(ctx, 'MessagingService',
          'ModerateThread', request, ModerateThreadResponse());

  /// RespondDmRequest accepts or declines an incoming message request (part 5).
  $async.Future<RespondDmRequestResponse> respondDmRequest(
          $pb.ClientContext? ctx, RespondDmRequestRequest request) =>
      _client.invoke<RespondDmRequestResponse>(ctx, 'MessagingService',
          'RespondDmRequest', request, RespondDmRequestResponse());

  /// MarkThreadDelivered marks messages in a thread delivered for the caller (part 5).
  $async.Future<MarkThreadDeliveredResponse> markThreadDelivered(
          $pb.ClientContext? ctx, MarkThreadDeliveredRequest request) =>
      _client.invoke<MarkThreadDeliveredResponse>(ctx, 'MessagingService',
          'MarkThreadDelivered', request, MarkThreadDeliveredResponse());

  /// PinThread pins (up to 3) or unpins a thread in the caller's inbox (part 5).
  $async.Future<PinThreadResponse> pinThread(
          $pb.ClientContext? ctx, PinThreadRequest request) =>
      _client.invoke<PinThreadResponse>(
          ctx, 'MessagingService', 'PinThread', request, PinThreadResponse());

  /// ArchiveThread archives or unarchives a thread in the caller's inbox (part 5).
  $async.Future<ArchiveThreadResponse> archiveThread(
          $pb.ClientContext? ctx, ArchiveThreadRequest request) =>
      _client.invoke<ArchiveThreadResponse>(ctx, 'MessagingService',
          'ArchiveThread', request, ArchiveThreadResponse());

  /// ThreadPeople is who is in a thread (names from people; blocked members shown as such).
  $async.Future<ThreadPeopleResponse> threadPeople(
          $pb.ClientContext? ctx, ThreadPeopleRequest request) =>
      _client.invoke<ThreadPeopleResponse>(ctx, 'MessagingService',
          'ThreadPeople', request, ThreadPeopleResponse());

  /// MuteThread mutes a thread for some hours (0 unmutes; a year or more is "until I unmute").
  $async.Future<MuteThreadResponse> muteThread(
          $pb.ClientContext? ctx, MuteThreadRequest request) =>
      _client.invoke<MuteThreadResponse>(
          ctx, 'MessagingService', 'MuteThread', request, MuteThreadResponse());

  /// MarkThreadRead moves the viewer's read mark to now and says what is still unread in their other chats (the nav badge).
  $async.Future<MarkThreadReadResponse> markThreadRead(
          $pb.ClientContext? ctx, MarkThreadReadRequest request) =>
      _client.invoke<MarkThreadReadResponse>(ctx, 'MessagingService',
          'MarkThreadRead', request, MarkThreadReadResponse());

  /// DmReceipt is when the other person last read the DM, when both have read receipts on.
  $async.Future<DmReceiptResponse> dmReceipt(
          $pb.ClientContext? ctx, DmReceiptRequest request) =>
      _client.invoke<DmReceiptResponse>(
          ctx, 'MessagingService', 'DmReceipt', request, DmReceiptResponse());

  /// SendMessage sends text, an image, or both, optionally as a reply. Returns the new id.
  $async.Future<SendMessageResponse> sendMessage(
          $pb.ClientContext? ctx, SendMessageRequest request) =>
      _client.invoke<SendMessageResponse>(ctx, 'MessagingService',
          'SendMessage', request, SendMessageResponse());

  /// EditMessage changes the viewer's own message.
  $async.Future<EditMessageResponse> editMessage(
          $pb.ClientContext? ctx, EditMessageRequest request) =>
      _client.invoke<EditMessageResponse>(ctx, 'MessagingService',
          'EditMessage', request, EditMessageResponse());

  /// DeleteMessage blanks the viewer's own message; returns its image path for the browser's cache.
  $async.Future<DeleteMessageResponse> deleteMessage(
          $pb.ClientContext? ctx, DeleteMessageRequest request) =>
      _client.invoke<DeleteMessageResponse>(ctx, 'MessagingService',
          'DeleteMessage', request, DeleteMessageResponse());

  /// ThreadMessages is a page of a thread, newest first.
  $async.Future<ThreadMessagesResponse> threadMessages(
          $pb.ClientContext? ctx, ThreadMessagesRequest request) =>
      _client.invoke<ThreadMessagesResponse>(ctx, 'MessagingService',
          'ThreadMessages', request, ThreadMessagesResponse());

  /// ToggleReaction adds, changes or removes the viewer's one reaction on a message. Returns whether it is on.
  $async.Future<ToggleReactionResponse> toggleReaction(
          $pb.ClientContext? ctx, ToggleReactionRequest request) =>
      _client.invoke<ToggleReactionResponse>(ctx, 'MessagingService',
          'ToggleReaction', request, ToggleReactionResponse());

  /// PinMessage pins or unpins a message in a venture's team chat (the venture's owner; at most 3).
  $async.Future<PinMessageResponse> pinMessage(
          $pb.ClientContext? ctx, PinMessageRequest request) =>
      _client.invoke<PinMessageResponse>(
          ctx, 'MessagingService', 'PinMessage', request, PinMessageResponse());

  /// ThreadPins is a thread's pinned messages.
  $async.Future<ThreadPinsResponse> threadPins(
          $pb.ClientContext? ctx, ThreadPinsRequest request) =>
      _client.invoke<ThreadPinsResponse>(
          ctx, 'MessagingService', 'ThreadPins', request, ThreadPinsResponse());

  /// SearchChats searches the viewer's messages (at least 2 characters), optionally in one thread.
  $async.Future<SearchChatsResponse> searchChats(
          $pb.ClientContext? ctx, SearchChatsRequest request) =>
      _client.invoke<SearchChatsResponse>(ctx, 'MessagingService',
          'SearchChats', request, SearchChatsResponse());

  /// ShareTargets is the DMs and venture chats a post can be shared into.
  $async.Future<ShareTargetsResponse> shareTargets(
          $pb.ClientContext? ctx, ShareTargetsRequest request) =>
      _client.invoke<ShareTargetsResponse>(ctx, 'MessagingService',
          'ShareTargets', request, ShareTargetsResponse());

  /// SharePost sends a post (with an optional note) into up to 5 chats. Returns the new message ids.
  $async.Future<SharePostResponse> sharePost(
          $pb.ClientContext? ctx, SharePostRequest request) =>
      _client.invoke<SharePostResponse>(
          ctx, 'MessagingService', 'SharePost', request, SharePostResponse());

  /// UndoShare removes the shared messages within 15 seconds. Returns how many were removed.
  $async.Future<UndoShareResponse> undoShare(
          $pb.ClientContext? ctx, UndoShareRequest request) =>
      _client.invoke<UndoShareResponse>(
          ctx, 'MessagingService', 'UndoShare', request, UndoShareResponse());

  /// CanListen says whether a user may listen to a thread's live topic (realtime asks; cached 60 s there).
  $async.Future<CanListenResponse> canListen(
          $pb.ClientContext? ctx, CanListenRequest request) =>
      _client.invoke<CanListenResponse>(
          ctx, 'MessagingService', 'CanListen', request, CanListenResponse());

  /// OpenContactThread opens (or returns) the DM a recruiter's accepted contact request starts, labelled with
  /// the organisation (market, W11).
  $async.Future<OpenContactThreadResponse> openContactThread(
          $pb.ClientContext? ctx, OpenContactThreadRequest request) =>
      _client.invoke<OpenContactThreadResponse>(ctx, 'MessagingService',
          'OpenContactThread', request, OpenContactThreadResponse());

  /// CloseThread closes a contact DM: it stays readable, and no one can send (market, W11).
  $async.Future<CloseThreadResponse> closeThread(
          $pb.ClientContext? ctx, CloseThreadRequest request) =>
      _client.invoke<CloseThreadResponse>(ctx, 'MessagingService',
          'CloseThread', request, CloseThreadResponse());

  /// MessageExcerpts: what a chat notice says about messages (the first 120 characters, "Shared a post" or "Sent
  /// an image") and the venture of a team chat (notify, W9). At most 200.
  $async.Future<MessageExcerptsResponse> messageExcerpts(
          $pb.ClientContext? ctx, MessageExcerptsRequest request) =>
      _client.invoke<MessageExcerptsResponse>(ctx, 'MessagingService',
          'MessageExcerpts', request, MessageExcerptsResponse());

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  $async.Future<ReportTargetsResponse> reportTargets(
          $pb.ClientContext? ctx, ReportTargetsRequest request) =>
      _client.invoke<ReportTargetsResponse>(ctx, 'MessagingService',
          'ReportTargets', request, ReportTargetsResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
