// This is a generated file - do not edit.
//
// Generated from skilient/content/v1/content.proto.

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
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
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

class EventDetails extends $pb.GeneratedMessage {
  factory EventDetails({
    $core.String? startsAt,
    $core.String? place,
    $core.String? url,
  }) {
    final result = EventDetails._();
    if (startsAt != null) result.startsAt = startsAt;
    if (place != null) result.place = place;
    if (url != null) result.url = url;
    return result;
  }

  EventDetails._();

  factory EventDetails.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventDetails()..mergeFromBuffer(data, registry);
  factory EventDetails.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventDetails()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventDetails',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: EventDetails.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'startsAt')
    ..aOS(2, _omitFieldNames ? '' : 'place')
    ..aOS(3, _omitFieldNames ? '' : 'url')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventDetails clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventDetails copyWith(void Function(EventDetails) updates) =>
      super.copyWith((message) => updates(message as EventDetails))
          as EventDetails;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EventDetails() / EventDetails.new instead')
  static EventDetails create() => EventDetails._();
  static $pb.GeneratedMessage $_createMessage() => EventDetails._();
  @$core.override
  EventDetails createEmptyInstance() => EventDetails._();
  @$core.pragma('dart2js:noInline')
  static EventDetails getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EventDetails>(
          EventDetails.$_createMessage);
  static EventDetails? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get startsAt => $_getSZ(0);
  @$pb.TagNumber(1)
  set startsAt($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStartsAt() => $_has(0);
  @$pb.TagNumber(1)
  void clearStartsAt() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get place => $_getSZ(1);
  @$pb.TagNumber(2)
  set place($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPlace() => $_has(1);
  @$pb.TagNumber(2)
  void clearPlace() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get url => $_getSZ(2);
  @$pb.TagNumber(3)
  set url($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearUrl() => $_clearField(3);
}

class PollDetails extends $pb.GeneratedMessage {
  factory PollDetails({
    $core.Iterable<$core.String>? options,
    $core.int? days,
  }) {
    final result = PollDetails._();
    if (options != null) result.options.addAll(options);
    if (days != null) result.days = days;
    return result;
  }

  PollDetails._();

  factory PollDetails.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PollDetails()..mergeFromBuffer(data, registry);
  factory PollDetails.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PollDetails()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PollDetails',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PollDetails.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'options')
    ..aI(2, _omitFieldNames ? '' : 'days')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PollDetails clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PollDetails copyWith(void Function(PollDetails) updates) =>
      super.copyWith((message) => updates(message as PollDetails))
          as PollDetails;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PollDetails() / PollDetails.new instead')
  static PollDetails create() => PollDetails._();
  static $pb.GeneratedMessage $_createMessage() => PollDetails._();
  @$core.override
  PollDetails createEmptyInstance() => PollDetails._();
  @$core.pragma('dart2js:noInline')
  static PollDetails getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PollDetails>(
          PollDetails.$_createMessage);
  static PollDetails? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get options => $_getList(0);

  @$pb.TagNumber(2)
  $core.int get days => $_getIZ(1);
  @$pb.TagNumber(2)
  set days($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDays() => $_has(1);
  @$pb.TagNumber(2)
  void clearDays() => $_clearField(2);
}

class CreatePostRequest extends $pb.GeneratedMessage {
  factory CreatePostRequest({
    $core.String? type,
    $core.String? audience,
    $core.String? body,
    $core.Iterable<Media>? media,
    $core.String? ventureId,
    $core.String? societyId,
    EventDetails? event,
    PollDetails? poll,
    $core.int? pinDays,
  }) {
    final result = CreatePostRequest._();
    if (type != null) result.type = type;
    if (audience != null) result.audience = audience;
    if (body != null) result.body = body;
    if (media != null) result.media.addAll(media);
    if (ventureId != null) result.ventureId = ventureId;
    if (societyId != null) result.societyId = societyId;
    if (event != null) result.event = event;
    if (poll != null) result.poll = poll;
    if (pinDays != null) result.pinDays = pinDays;
    return result;
  }

  CreatePostRequest._();

  factory CreatePostRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreatePostRequest()..mergeFromBuffer(data, registry);
  factory CreatePostRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreatePostRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreatePostRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: CreatePostRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'type')
    ..aOS(2, _omitFieldNames ? '' : 'audience')
    ..aOS(3, _omitFieldNames ? '' : 'body')
    ..pPM<Media>(4, _omitFieldNames ? '' : 'media',
        subBuilder: Media.$_createMessage)
    ..aOS(5, _omitFieldNames ? '' : 'ventureId')
    ..aOS(6, _omitFieldNames ? '' : 'societyId')
    ..aOM<EventDetails>(7, _omitFieldNames ? '' : 'event',
        subBuilder: EventDetails.$_createMessage)
    ..aOM<PollDetails>(8, _omitFieldNames ? '' : 'poll',
        subBuilder: PollDetails.$_createMessage)
    ..aI(9, _omitFieldNames ? '' : 'pinDays')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreatePostRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreatePostRequest copyWith(void Function(CreatePostRequest) updates) =>
      super.copyWith((message) => updates(message as CreatePostRequest))
          as CreatePostRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CreatePostRequest() / CreatePostRequest.new instead')
  static CreatePostRequest create() => CreatePostRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreatePostRequest._();
  @$core.override
  CreatePostRequest createEmptyInstance() => CreatePostRequest._();
  @$core.pragma('dart2js:noInline')
  static CreatePostRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CreatePostRequest>(
          CreatePostRequest.$_createMessage);
  static CreatePostRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get type => $_getSZ(0);
  @$pb.TagNumber(1)
  set type($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get audience => $_getSZ(1);
  @$pb.TagNumber(2)
  set audience($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAudience() => $_has(1);
  @$pb.TagNumber(2)
  void clearAudience() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get body => $_getSZ(2);
  @$pb.TagNumber(3)
  set body($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBody() => $_has(2);
  @$pb.TagNumber(3)
  void clearBody() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<Media> get media => $_getList(3);

  @$pb.TagNumber(5)
  $core.String get ventureId => $_getSZ(4);
  @$pb.TagNumber(5)
  set ventureId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasVentureId() => $_has(4);
  @$pb.TagNumber(5)
  void clearVentureId() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get societyId => $_getSZ(5);
  @$pb.TagNumber(6)
  set societyId($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSocietyId() => $_has(5);
  @$pb.TagNumber(6)
  void clearSocietyId() => $_clearField(6);

  @$pb.TagNumber(7)
  EventDetails get event => $_getN(6);
  @$pb.TagNumber(7)
  set event(EventDetails value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasEvent() => $_has(6);
  @$pb.TagNumber(7)
  void clearEvent() => $_clearField(7);
  @$pb.TagNumber(7)
  EventDetails ensureEvent() => $_ensure(6);

  @$pb.TagNumber(8)
  PollDetails get poll => $_getN(7);
  @$pb.TagNumber(8)
  set poll(PollDetails value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasPoll() => $_has(7);
  @$pb.TagNumber(8)
  void clearPoll() => $_clearField(8);
  @$pb.TagNumber(8)
  PollDetails ensurePoll() => $_ensure(7);

  @$pb.TagNumber(9)
  $core.int get pinDays => $_getIZ(8);
  @$pb.TagNumber(9)
  set pinDays($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasPinDays() => $_has(8);
  @$pb.TagNumber(9)
  void clearPinDays() => $_clearField(9);
}

class CreatePostResponse extends $pb.GeneratedMessage {
  factory CreatePostResponse({
    $core.String? postId,
  }) {
    final result = CreatePostResponse._();
    if (postId != null) result.postId = postId;
    return result;
  }

  CreatePostResponse._();

  factory CreatePostResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreatePostResponse()..mergeFromBuffer(data, registry);
  factory CreatePostResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreatePostResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreatePostResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: CreatePostResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreatePostResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreatePostResponse copyWith(void Function(CreatePostResponse) updates) =>
      super.copyWith((message) => updates(message as CreatePostResponse))
          as CreatePostResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CreatePostResponse() / CreatePostResponse.new instead')
  static CreatePostResponse create() => CreatePostResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreatePostResponse._();
  @$core.override
  CreatePostResponse createEmptyInstance() => CreatePostResponse._();
  @$core.pragma('dart2js:noInline')
  static CreatePostResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreatePostResponse>(
          CreatePostResponse.$_createMessage);
  static CreatePostResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);
}

class EditPostRequest extends $pb.GeneratedMessage {
  factory EditPostRequest({
    $core.String? postId,
    $core.String? body,
  }) {
    final result = EditPostRequest._();
    if (postId != null) result.postId = postId;
    if (body != null) result.body = body;
    return result;
  }

  EditPostRequest._();

  factory EditPostRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EditPostRequest()..mergeFromBuffer(data, registry);
  factory EditPostRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EditPostRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EditPostRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: EditPostRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..aOS(2, _omitFieldNames ? '' : 'body')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EditPostRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EditPostRequest copyWith(void Function(EditPostRequest) updates) =>
      super.copyWith((message) => updates(message as EditPostRequest))
          as EditPostRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EditPostRequest() / EditPostRequest.new instead')
  static EditPostRequest create() => EditPostRequest._();
  static $pb.GeneratedMessage $_createMessage() => EditPostRequest._();
  @$core.override
  EditPostRequest createEmptyInstance() => EditPostRequest._();
  @$core.pragma('dart2js:noInline')
  static EditPostRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EditPostRequest>(
          EditPostRequest.$_createMessage);
  static EditPostRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get body => $_getSZ(1);
  @$pb.TagNumber(2)
  set body($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBody() => $_has(1);
  @$pb.TagNumber(2)
  void clearBody() => $_clearField(2);
}

class EditPostResponse extends $pb.GeneratedMessage {
  factory EditPostResponse() => EditPostResponse._();

  EditPostResponse._();

  factory EditPostResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EditPostResponse()..mergeFromBuffer(data, registry);
  factory EditPostResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EditPostResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EditPostResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: EditPostResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EditPostResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EditPostResponse copyWith(void Function(EditPostResponse) updates) =>
      super.copyWith((message) => updates(message as EditPostResponse))
          as EditPostResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EditPostResponse() / EditPostResponse.new instead')
  static EditPostResponse create() => EditPostResponse._();
  static $pb.GeneratedMessage $_createMessage() => EditPostResponse._();
  @$core.override
  EditPostResponse createEmptyInstance() => EditPostResponse._();
  @$core.pragma('dart2js:noInline')
  static EditPostResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EditPostResponse>(
          EditPostResponse.$_createMessage);
  static EditPostResponse? _defaultInstance;
}

class DeletePostRequest extends $pb.GeneratedMessage {
  factory DeletePostRequest({
    $core.String? postId,
  }) {
    final result = DeletePostRequest._();
    if (postId != null) result.postId = postId;
    return result;
  }

  DeletePostRequest._();

  factory DeletePostRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeletePostRequest()..mergeFromBuffer(data, registry);
  factory DeletePostRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeletePostRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeletePostRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: DeletePostRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeletePostRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeletePostRequest copyWith(void Function(DeletePostRequest) updates) =>
      super.copyWith((message) => updates(message as DeletePostRequest))
          as DeletePostRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeletePostRequest() / DeletePostRequest.new instead')
  static DeletePostRequest create() => DeletePostRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeletePostRequest._();
  @$core.override
  DeletePostRequest createEmptyInstance() => DeletePostRequest._();
  @$core.pragma('dart2js:noInline')
  static DeletePostRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeletePostRequest>(
          DeletePostRequest.$_createMessage);
  static DeletePostRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);
}

class DeletePostResponse extends $pb.GeneratedMessage {
  factory DeletePostResponse({
    $core.Iterable<$core.String>? mediaPaths,
  }) {
    final result = DeletePostResponse._();
    if (mediaPaths != null) result.mediaPaths.addAll(mediaPaths);
    return result;
  }

  DeletePostResponse._();

  factory DeletePostResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeletePostResponse()..mergeFromBuffer(data, registry);
  factory DeletePostResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeletePostResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeletePostResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: DeletePostResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'mediaPaths')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeletePostResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeletePostResponse copyWith(void Function(DeletePostResponse) updates) =>
      super.copyWith((message) => updates(message as DeletePostResponse))
          as DeletePostResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeletePostResponse() / DeletePostResponse.new instead')
  static DeletePostResponse create() => DeletePostResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeletePostResponse._();
  @$core.override
  DeletePostResponse createEmptyInstance() => DeletePostResponse._();
  @$core.pragma('dart2js:noInline')
  static DeletePostResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeletePostResponse>(
          DeletePostResponse.$_createMessage);
  static DeletePostResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get mediaPaths => $_getList(0);
}

class VotePollRequest extends $pb.GeneratedMessage {
  factory VotePollRequest({
    $core.String? postId,
    $core.int? position,
  }) {
    final result = VotePollRequest._();
    if (postId != null) result.postId = postId;
    if (position != null) result.position = position;
    return result;
  }

  VotePollRequest._();

  factory VotePollRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VotePollRequest()..mergeFromBuffer(data, registry);
  factory VotePollRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VotePollRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VotePollRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: VotePollRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..aI(2, _omitFieldNames ? '' : 'position')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VotePollRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VotePollRequest copyWith(void Function(VotePollRequest) updates) =>
      super.copyWith((message) => updates(message as VotePollRequest))
          as VotePollRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VotePollRequest() / VotePollRequest.new instead')
  static VotePollRequest create() => VotePollRequest._();
  static $pb.GeneratedMessage $_createMessage() => VotePollRequest._();
  @$core.override
  VotePollRequest createEmptyInstance() => VotePollRequest._();
  @$core.pragma('dart2js:noInline')
  static VotePollRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VotePollRequest>(
          VotePollRequest.$_createMessage);
  static VotePollRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get position => $_getIZ(1);
  @$pb.TagNumber(2)
  set position($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPosition() => $_has(1);
  @$pb.TagNumber(2)
  void clearPosition() => $_clearField(2);
}

class VotePollResponse extends $pb.GeneratedMessage {
  factory VotePollResponse() => VotePollResponse._();

  VotePollResponse._();

  factory VotePollResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VotePollResponse()..mergeFromBuffer(data, registry);
  factory VotePollResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VotePollResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VotePollResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: VotePollResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VotePollResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VotePollResponse copyWith(void Function(VotePollResponse) updates) =>
      super.copyWith((message) => updates(message as VotePollResponse))
          as VotePollResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VotePollResponse() / VotePollResponse.new instead')
  static VotePollResponse create() => VotePollResponse._();
  static $pb.GeneratedMessage $_createMessage() => VotePollResponse._();
  @$core.override
  VotePollResponse createEmptyInstance() => VotePollResponse._();
  @$core.pragma('dart2js:noInline')
  static VotePollResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VotePollResponse>(
          VotePollResponse.$_createMessage);
  static VotePollResponse? _defaultInstance;
}

class RsvpEventRequest extends $pb.GeneratedMessage {
  factory RsvpEventRequest({
    $core.String? postId,
    $core.String? status,
  }) {
    final result = RsvpEventRequest._();
    if (postId != null) result.postId = postId;
    if (status != null) result.status = status;
    return result;
  }

  RsvpEventRequest._();

  factory RsvpEventRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RsvpEventRequest()..mergeFromBuffer(data, registry);
  factory RsvpEventRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RsvpEventRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RsvpEventRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: RsvpEventRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..aOS(2, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RsvpEventRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RsvpEventRequest copyWith(void Function(RsvpEventRequest) updates) =>
      super.copyWith((message) => updates(message as RsvpEventRequest))
          as RsvpEventRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RsvpEventRequest() / RsvpEventRequest.new instead')
  static RsvpEventRequest create() => RsvpEventRequest._();
  static $pb.GeneratedMessage $_createMessage() => RsvpEventRequest._();
  @$core.override
  RsvpEventRequest createEmptyInstance() => RsvpEventRequest._();
  @$core.pragma('dart2js:noInline')
  static RsvpEventRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RsvpEventRequest>(
          RsvpEventRequest.$_createMessage);
  static RsvpEventRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);

  /// going | interested; empty clears the RSVP.
  @$pb.TagNumber(2)
  $core.String get status => $_getSZ(1);
  @$pb.TagNumber(2)
  set status($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatus() => $_clearField(2);
}

class RsvpEventResponse extends $pb.GeneratedMessage {
  factory RsvpEventResponse() => RsvpEventResponse._();

  RsvpEventResponse._();

  factory RsvpEventResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RsvpEventResponse()..mergeFromBuffer(data, registry);
  factory RsvpEventResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RsvpEventResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RsvpEventResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: RsvpEventResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RsvpEventResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RsvpEventResponse copyWith(void Function(RsvpEventResponse) updates) =>
      super.copyWith((message) => updates(message as RsvpEventResponse))
          as RsvpEventResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RsvpEventResponse() / RsvpEventResponse.new instead')
  static RsvpEventResponse create() => RsvpEventResponse._();
  static $pb.GeneratedMessage $_createMessage() => RsvpEventResponse._();
  @$core.override
  RsvpEventResponse createEmptyInstance() => RsvpEventResponse._();
  @$core.pragma('dart2js:noInline')
  static RsvpEventResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RsvpEventResponse>(
          RsvpEventResponse.$_createMessage);
  static RsvpEventResponse? _defaultInstance;
}

class PostCardsRequest extends $pb.GeneratedMessage {
  factory PostCardsRequest({
    $core.Iterable<$core.String>? postIds,
  }) {
    final result = PostCardsRequest._();
    if (postIds != null) result.postIds.addAll(postIds);
    return result;
  }

  PostCardsRequest._();

  factory PostCardsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCardsRequest()..mergeFromBuffer(data, registry);
  factory PostCardsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCardsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PostCardsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PostCardsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'postIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCardsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCardsRequest copyWith(void Function(PostCardsRequest) updates) =>
      super.copyWith((message) => updates(message as PostCardsRequest))
          as PostCardsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PostCardsRequest() / PostCardsRequest.new instead')
  static PostCardsRequest create() => PostCardsRequest._();
  static $pb.GeneratedMessage $_createMessage() => PostCardsRequest._();
  @$core.override
  PostCardsRequest createEmptyInstance() => PostCardsRequest._();
  @$core.pragma('dart2js:noInline')
  static PostCardsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PostCardsRequest>(
          PostCardsRequest.$_createMessage);
  static PostCardsRequest? _defaultInstance;

  /// At most 50.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get postIds => $_getList(0);
}

class PostCard_Event extends $pb.GeneratedMessage {
  factory PostCard_Event({
    $core.String? startsAt,
    $core.String? place,
    $core.String? url,
    $core.int? going,
    $core.int? interested,
    $core.String? mine,
  }) {
    final result = PostCard_Event._();
    if (startsAt != null) result.startsAt = startsAt;
    if (place != null) result.place = place;
    if (url != null) result.url = url;
    if (going != null) result.going = going;
    if (interested != null) result.interested = interested;
    if (mine != null) result.mine = mine;
    return result;
  }

  PostCard_Event._();

  factory PostCard_Event.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCard_Event()..mergeFromBuffer(data, registry);
  factory PostCard_Event.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCard_Event()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PostCard.Event',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PostCard_Event.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'startsAt')
    ..aOS(2, _omitFieldNames ? '' : 'place')
    ..aOS(3, _omitFieldNames ? '' : 'url')
    ..aI(4, _omitFieldNames ? '' : 'going')
    ..aI(5, _omitFieldNames ? '' : 'interested')
    ..aOS(6, _omitFieldNames ? '' : 'mine')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCard_Event clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCard_Event copyWith(void Function(PostCard_Event) updates) =>
      super.copyWith((message) => updates(message as PostCard_Event))
          as PostCard_Event;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PostCard_Event() / PostCard_Event.new instead')
  static PostCard_Event create() => PostCard_Event._();
  static $pb.GeneratedMessage $_createMessage() => PostCard_Event._();
  @$core.override
  PostCard_Event createEmptyInstance() => PostCard_Event._();
  @$core.pragma('dart2js:noInline')
  static PostCard_Event getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PostCard_Event>(
          PostCard_Event.$_createMessage);
  static PostCard_Event? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get startsAt => $_getSZ(0);
  @$pb.TagNumber(1)
  set startsAt($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStartsAt() => $_has(0);
  @$pb.TagNumber(1)
  void clearStartsAt() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get place => $_getSZ(1);
  @$pb.TagNumber(2)
  set place($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPlace() => $_has(1);
  @$pb.TagNumber(2)
  void clearPlace() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get url => $_getSZ(2);
  @$pb.TagNumber(3)
  set url($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearUrl() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get going => $_getIZ(3);
  @$pb.TagNumber(4)
  set going($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasGoing() => $_has(3);
  @$pb.TagNumber(4)
  void clearGoing() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get interested => $_getIZ(4);
  @$pb.TagNumber(5)
  set interested($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasInterested() => $_has(4);
  @$pb.TagNumber(5)
  void clearInterested() => $_clearField(5);

  /// going | interested | "".
  @$pb.TagNumber(6)
  $core.String get mine => $_getSZ(5);
  @$pb.TagNumber(6)
  set mine($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasMine() => $_has(5);
  @$pb.TagNumber(6)
  void clearMine() => $_clearField(6);
}

class PostCard_PollOption extends $pb.GeneratedMessage {
  factory PostCard_PollOption({
    $core.int? position,
    $core.String? label,
    $core.int? votes,
  }) {
    final result = PostCard_PollOption._();
    if (position != null) result.position = position;
    if (label != null) result.label = label;
    if (votes != null) result.votes = votes;
    return result;
  }

  PostCard_PollOption._();

  factory PostCard_PollOption.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCard_PollOption()..mergeFromBuffer(data, registry);
  factory PostCard_PollOption.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCard_PollOption()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PostCard.PollOption',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PostCard_PollOption.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'position')
    ..aOS(2, _omitFieldNames ? '' : 'label')
    ..aI(3, _omitFieldNames ? '' : 'votes')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCard_PollOption clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCard_PollOption copyWith(void Function(PostCard_PollOption) updates) =>
      super.copyWith((message) => updates(message as PostCard_PollOption))
          as PostCard_PollOption;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use PostCard_PollOption() / PostCard_PollOption.new instead')
  static PostCard_PollOption create() => PostCard_PollOption._();
  static $pb.GeneratedMessage $_createMessage() => PostCard_PollOption._();
  @$core.override
  PostCard_PollOption createEmptyInstance() => PostCard_PollOption._();
  @$core.pragma('dart2js:noInline')
  static PostCard_PollOption getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PostCard_PollOption>(
          PostCard_PollOption.$_createMessage);
  static PostCard_PollOption? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get position => $_getIZ(0);
  @$pb.TagNumber(1)
  set position($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPosition() => $_has(0);
  @$pb.TagNumber(1)
  void clearPosition() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get label => $_getSZ(1);
  @$pb.TagNumber(2)
  set label($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLabel() => $_has(1);
  @$pb.TagNumber(2)
  void clearLabel() => $_clearField(2);

  /// -1 while hidden (the viewer has not voted, the poll is open and is not theirs).
  @$pb.TagNumber(3)
  $core.int get votes => $_getIZ(2);
  @$pb.TagNumber(3)
  set votes($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasVotes() => $_has(2);
  @$pb.TagNumber(3)
  void clearVotes() => $_clearField(3);
}

class PostCard_Poll extends $pb.GeneratedMessage {
  factory PostCard_Poll({
    $core.String? closesAt,
    $core.bool? closed,
    $core.int? myVote,
    $core.int? total,
    $core.Iterable<PostCard_PollOption>? options,
  }) {
    final result = PostCard_Poll._();
    if (closesAt != null) result.closesAt = closesAt;
    if (closed != null) result.closed = closed;
    if (myVote != null) result.myVote = myVote;
    if (total != null) result.total = total;
    if (options != null) result.options.addAll(options);
    return result;
  }

  PostCard_Poll._();

  factory PostCard_Poll.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCard_Poll()..mergeFromBuffer(data, registry);
  factory PostCard_Poll.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCard_Poll()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PostCard.Poll',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PostCard_Poll.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'closesAt')
    ..aOB(2, _omitFieldNames ? '' : 'closed')
    ..aI(3, _omitFieldNames ? '' : 'myVote')
    ..aI(4, _omitFieldNames ? '' : 'total')
    ..pPM<PostCard_PollOption>(5, _omitFieldNames ? '' : 'options',
        subBuilder: PostCard_PollOption.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCard_Poll clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCard_Poll copyWith(void Function(PostCard_Poll) updates) =>
      super.copyWith((message) => updates(message as PostCard_Poll))
          as PostCard_Poll;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PostCard_Poll() / PostCard_Poll.new instead')
  static PostCard_Poll create() => PostCard_Poll._();
  static $pb.GeneratedMessage $_createMessage() => PostCard_Poll._();
  @$core.override
  PostCard_Poll createEmptyInstance() => PostCard_Poll._();
  @$core.pragma('dart2js:noInline')
  static PostCard_Poll getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PostCard_Poll>(
          PostCard_Poll.$_createMessage);
  static PostCard_Poll? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get closesAt => $_getSZ(0);
  @$pb.TagNumber(1)
  set closesAt($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasClosesAt() => $_has(0);
  @$pb.TagNumber(1)
  void clearClosesAt() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get closed => $_getBF(1);
  @$pb.TagNumber(2)
  set closed($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasClosed() => $_has(1);
  @$pb.TagNumber(2)
  void clearClosed() => $_clearField(2);

  /// 0 when the viewer has not voted.
  @$pb.TagNumber(3)
  $core.int get myVote => $_getIZ(2);
  @$pb.TagNumber(3)
  set myVote($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMyVote() => $_has(2);
  @$pb.TagNumber(3)
  void clearMyVote() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get total => $_getIZ(3);
  @$pb.TagNumber(4)
  set total($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTotal() => $_has(3);
  @$pb.TagNumber(4)
  void clearTotal() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<PostCard_PollOption> get options => $_getList(4);
}

class PostCard_Link extends $pb.GeneratedMessage {
  factory PostCard_Link({
    $core.String? url,
    $core.String? title,
    $core.String? description,
    $core.String? imageUrl,
    $core.String? siteName,
  }) {
    final result = PostCard_Link._();
    if (url != null) result.url = url;
    if (title != null) result.title = title;
    if (description != null) result.description = description;
    if (imageUrl != null) result.imageUrl = imageUrl;
    if (siteName != null) result.siteName = siteName;
    return result;
  }

  PostCard_Link._();

  factory PostCard_Link.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCard_Link()..mergeFromBuffer(data, registry);
  factory PostCard_Link.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCard_Link()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PostCard.Link',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PostCard_Link.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'url')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..aOS(4, _omitFieldNames ? '' : 'imageUrl')
    ..aOS(5, _omitFieldNames ? '' : 'siteName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCard_Link clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCard_Link copyWith(void Function(PostCard_Link) updates) =>
      super.copyWith((message) => updates(message as PostCard_Link))
          as PostCard_Link;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PostCard_Link() / PostCard_Link.new instead')
  static PostCard_Link create() => PostCard_Link._();
  static $pb.GeneratedMessage $_createMessage() => PostCard_Link._();
  @$core.override
  PostCard_Link createEmptyInstance() => PostCard_Link._();
  @$core.pragma('dart2js:noInline')
  static PostCard_Link getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PostCard_Link>(
          PostCard_Link.$_createMessage);
  static PostCard_Link? _defaultInstance;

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
  $core.String get imageUrl => $_getSZ(3);
  @$pb.TagNumber(4)
  set imageUrl($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasImageUrl() => $_has(3);
  @$pb.TagNumber(4)
  void clearImageUrl() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get siteName => $_getSZ(4);
  @$pb.TagNumber(5)
  set siteName($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSiteName() => $_has(4);
  @$pb.TagNumber(5)
  void clearSiteName() => $_clearField(5);
}

class PostCard extends $pb.GeneratedMessage {
  factory PostCard({
    $core.String? id,
    $core.String? type,
    $core.String? audience,
    $core.String? body,
    $core.String? createdAt,
    $core.String? editedAt,
    $core.String? pinnedUntil,
    $core.String? stage,
    $core.String? authorId,
    $core.String? authorUsername,
    $core.String? authorName,
    $core.String? authorAvatarPath,
    $core.bool? isMine,
    $core.bool? canEdit,
    $core.Iterable<Media>? media,
    PostCard_Event? event,
    PostCard_Poll? poll,
    $core.String? ventureId,
    $core.String? ventureJson,
    $core.int? commentCount,
    PostCard_Link? link,
    $core.bool? authorMuted,
    $core.String? societyId,
    $core.String? societyJson,
  }) {
    final result = PostCard._();
    if (id != null) result.id = id;
    if (type != null) result.type = type;
    if (audience != null) result.audience = audience;
    if (body != null) result.body = body;
    if (createdAt != null) result.createdAt = createdAt;
    if (editedAt != null) result.editedAt = editedAt;
    if (pinnedUntil != null) result.pinnedUntil = pinnedUntil;
    if (stage != null) result.stage = stage;
    if (authorId != null) result.authorId = authorId;
    if (authorUsername != null) result.authorUsername = authorUsername;
    if (authorName != null) result.authorName = authorName;
    if (authorAvatarPath != null) result.authorAvatarPath = authorAvatarPath;
    if (isMine != null) result.isMine = isMine;
    if (canEdit != null) result.canEdit = canEdit;
    if (media != null) result.media.addAll(media);
    if (event != null) result.event = event;
    if (poll != null) result.poll = poll;
    if (ventureId != null) result.ventureId = ventureId;
    if (ventureJson != null) result.ventureJson = ventureJson;
    if (commentCount != null) result.commentCount = commentCount;
    if (link != null) result.link = link;
    if (authorMuted != null) result.authorMuted = authorMuted;
    if (societyId != null) result.societyId = societyId;
    if (societyJson != null) result.societyJson = societyJson;
    return result;
  }

  PostCard._();

  factory PostCard.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCard()..mergeFromBuffer(data, registry);
  factory PostCard.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCard()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PostCard',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PostCard.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'type')
    ..aOS(3, _omitFieldNames ? '' : 'audience')
    ..aOS(4, _omitFieldNames ? '' : 'body')
    ..aOS(5, _omitFieldNames ? '' : 'createdAt')
    ..aOS(6, _omitFieldNames ? '' : 'editedAt')
    ..aOS(7, _omitFieldNames ? '' : 'pinnedUntil')
    ..aOS(8, _omitFieldNames ? '' : 'stage')
    ..aOS(9, _omitFieldNames ? '' : 'authorId')
    ..aOS(10, _omitFieldNames ? '' : 'authorUsername')
    ..aOS(11, _omitFieldNames ? '' : 'authorName')
    ..aOS(12, _omitFieldNames ? '' : 'authorAvatarPath')
    ..aOB(13, _omitFieldNames ? '' : 'isMine')
    ..aOB(14, _omitFieldNames ? '' : 'canEdit')
    ..pPM<Media>(15, _omitFieldNames ? '' : 'media',
        subBuilder: Media.$_createMessage)
    ..aOM<PostCard_Event>(16, _omitFieldNames ? '' : 'event',
        subBuilder: PostCard_Event.$_createMessage)
    ..aOM<PostCard_Poll>(17, _omitFieldNames ? '' : 'poll',
        subBuilder: PostCard_Poll.$_createMessage)
    ..aOS(18, _omitFieldNames ? '' : 'ventureId')
    ..aOS(19, _omitFieldNames ? '' : 'ventureJson')
    ..aI(20, _omitFieldNames ? '' : 'commentCount')
    ..aOM<PostCard_Link>(21, _omitFieldNames ? '' : 'link',
        subBuilder: PostCard_Link.$_createMessage)
    ..aOB(22, _omitFieldNames ? '' : 'authorMuted')
    ..aOS(23, _omitFieldNames ? '' : 'societyId')
    ..aOS(24, _omitFieldNames ? '' : 'societyJson')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCard clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCard copyWith(void Function(PostCard) updates) =>
      super.copyWith((message) => updates(message as PostCard)) as PostCard;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PostCard() / PostCard.new instead')
  static PostCard create() => PostCard._();
  static $pb.GeneratedMessage $_createMessage() => PostCard._();
  @$core.override
  PostCard createEmptyInstance() => PostCard._();
  @$core.pragma('dart2js:noInline')
  static PostCard getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PostCard>(PostCard.$_createMessage);
  static PostCard? _defaultInstance;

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
  $core.String get audience => $_getSZ(2);
  @$pb.TagNumber(3)
  set audience($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAudience() => $_has(2);
  @$pb.TagNumber(3)
  void clearAudience() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get body => $_getSZ(3);
  @$pb.TagNumber(4)
  set body($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasBody() => $_has(3);
  @$pb.TagNumber(4)
  void clearBody() => $_clearField(4);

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
  $core.String get pinnedUntil => $_getSZ(6);
  @$pb.TagNumber(7)
  set pinnedUntil($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasPinnedUntil() => $_has(6);
  @$pb.TagNumber(7)
  void clearPinnedUntil() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get stage => $_getSZ(7);
  @$pb.TagNumber(8)
  set stage($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasStage() => $_has(7);
  @$pb.TagNumber(8)
  void clearStage() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get authorId => $_getSZ(8);
  @$pb.TagNumber(9)
  set authorId($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasAuthorId() => $_has(8);
  @$pb.TagNumber(9)
  void clearAuthorId() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get authorUsername => $_getSZ(9);
  @$pb.TagNumber(10)
  set authorUsername($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasAuthorUsername() => $_has(9);
  @$pb.TagNumber(10)
  void clearAuthorUsername() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get authorName => $_getSZ(10);
  @$pb.TagNumber(11)
  set authorName($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasAuthorName() => $_has(10);
  @$pb.TagNumber(11)
  void clearAuthorName() => $_clearField(11);

  /// Empty unless the viewer may see the author's profile.
  @$pb.TagNumber(12)
  $core.String get authorAvatarPath => $_getSZ(11);
  @$pb.TagNumber(12)
  set authorAvatarPath($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasAuthorAvatarPath() => $_has(11);
  @$pb.TagNumber(12)
  void clearAuthorAvatarPath() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.bool get isMine => $_getBF(12);
  @$pb.TagNumber(13)
  set isMine($core.bool value) => $_setBool(12, value);
  @$pb.TagNumber(13)
  $core.bool hasIsMine() => $_has(12);
  @$pb.TagNumber(13)
  void clearIsMine() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.bool get canEdit => $_getBF(13);
  @$pb.TagNumber(14)
  set canEdit($core.bool value) => $_setBool(13, value);
  @$pb.TagNumber(14)
  $core.bool hasCanEdit() => $_has(13);
  @$pb.TagNumber(14)
  void clearCanEdit() => $_clearField(14);

  @$pb.TagNumber(15)
  $pb.PbList<Media> get media => $_getList(14);

  @$pb.TagNumber(16)
  PostCard_Event get event => $_getN(15);
  @$pb.TagNumber(16)
  set event(PostCard_Event value) => $_setField(16, value);
  @$pb.TagNumber(16)
  $core.bool hasEvent() => $_has(15);
  @$pb.TagNumber(16)
  void clearEvent() => $_clearField(16);
  @$pb.TagNumber(16)
  PostCard_Event ensureEvent() => $_ensure(15);

  @$pb.TagNumber(17)
  PostCard_Poll get poll => $_getN(16);
  @$pb.TagNumber(17)
  set poll(PostCard_Poll value) => $_setField(17, value);
  @$pb.TagNumber(17)
  $core.bool hasPoll() => $_has(16);
  @$pb.TagNumber(17)
  void clearPoll() => $_clearField(17);
  @$pb.TagNumber(17)
  PostCard_Poll ensurePoll() => $_ensure(16);

  @$pb.TagNumber(18)
  $core.String get ventureId => $_getSZ(17);
  @$pb.TagNumber(18)
  set ventureId($core.String value) => $_setString(17, value);
  @$pb.TagNumber(18)
  $core.bool hasVentureId() => $_has(17);
  @$pb.TagNumber(18)
  void clearVentureId() => $_clearField(18);

  /// The venture block as JSON, from work's batch read (empty until work serves it, W5).
  @$pb.TagNumber(19)
  $core.String get ventureJson => $_getSZ(18);
  @$pb.TagNumber(19)
  set ventureJson($core.String value) => $_setString(18, value);
  @$pb.TagNumber(19)
  $core.bool hasVentureJson() => $_has(18);
  @$pb.TagNumber(19)
  void clearVentureJson() => $_clearField(19);

  @$pb.TagNumber(20)
  $core.int get commentCount => $_getIZ(19);
  @$pb.TagNumber(20)
  set commentCount($core.int value) => $_setSignedInt32(19, value);
  @$pb.TagNumber(20)
  $core.bool hasCommentCount() => $_has(19);
  @$pb.TagNumber(20)
  void clearCommentCount() => $_clearField(20);

  @$pb.TagNumber(21)
  PostCard_Link get link => $_getN(20);
  @$pb.TagNumber(21)
  set link(PostCard_Link value) => $_setField(21, value);
  @$pb.TagNumber(21)
  $core.bool hasLink() => $_has(20);
  @$pb.TagNumber(21)
  void clearLink() => $_clearField(21);
  @$pb.TagNumber(21)
  PostCard_Link ensureLink() => $_ensure(20);

  @$pb.TagNumber(22)
  $core.bool get authorMuted => $_getBF(21);
  @$pb.TagNumber(22)
  set authorMuted($core.bool value) => $_setBool(21, value);
  @$pb.TagNumber(22)
  $core.bool hasAuthorMuted() => $_has(21);
  @$pb.TagNumber(22)
  void clearAuthorMuted() => $_clearField(22);

  @$pb.TagNumber(23)
  $core.String get societyId => $_getSZ(22);
  @$pb.TagNumber(23)
  set societyId($core.String value) => $_setString(22, value);
  @$pb.TagNumber(23)
  $core.bool hasSocietyId() => $_has(22);
  @$pb.TagNumber(23)
  void clearSocietyId() => $_clearField(23);

  /// The society block as JSON, from community's batch read (empty until community serves it, W7).
  @$pb.TagNumber(24)
  $core.String get societyJson => $_getSZ(23);
  @$pb.TagNumber(24)
  set societyJson($core.String value) => $_setString(23, value);
  @$pb.TagNumber(24)
  $core.bool hasSocietyJson() => $_has(23);
  @$pb.TagNumber(24)
  void clearSocietyJson() => $_clearField(24);
}

class PostCardsResponse extends $pb.GeneratedMessage {
  factory PostCardsResponse({
    $core.Iterable<PostCard>? cards,
  }) {
    final result = PostCardsResponse._();
    if (cards != null) result.cards.addAll(cards);
    return result;
  }

  PostCardsResponse._();

  factory PostCardsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCardsResponse()..mergeFromBuffer(data, registry);
  factory PostCardsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCardsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PostCardsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PostCardsResponse.$_createMessage)
    ..pPM<PostCard>(1, _omitFieldNames ? '' : 'cards',
        subBuilder: PostCard.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCardsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCardsResponse copyWith(void Function(PostCardsResponse) updates) =>
      super.copyWith((message) => updates(message as PostCardsResponse))
          as PostCardsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PostCardsResponse() / PostCardsResponse.new instead')
  static PostCardsResponse create() => PostCardsResponse._();
  static $pb.GeneratedMessage $_createMessage() => PostCardsResponse._();
  @$core.override
  PostCardsResponse createEmptyInstance() => PostCardsResponse._();
  @$core.pragma('dart2js:noInline')
  static PostCardsResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PostCardsResponse>(
          PostCardsResponse.$_createMessage);
  static PostCardsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<PostCard> get cards => $_getList(0);
}

class PublicPostRequest extends $pb.GeneratedMessage {
  factory PublicPostRequest({
    $core.String? postId,
  }) {
    final result = PublicPostRequest._();
    if (postId != null) result.postId = postId;
    return result;
  }

  PublicPostRequest._();

  factory PublicPostRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublicPostRequest()..mergeFromBuffer(data, registry);
  factory PublicPostRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublicPostRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PublicPostRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PublicPostRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicPostRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicPostRequest copyWith(void Function(PublicPostRequest) updates) =>
      super.copyWith((message) => updates(message as PublicPostRequest))
          as PublicPostRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PublicPostRequest() / PublicPostRequest.new instead')
  static PublicPostRequest create() => PublicPostRequest._();
  static $pb.GeneratedMessage $_createMessage() => PublicPostRequest._();
  @$core.override
  PublicPostRequest createEmptyInstance() => PublicPostRequest._();
  @$core.pragma('dart2js:noInline')
  static PublicPostRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PublicPostRequest>(
          PublicPostRequest.$_createMessage);
  static PublicPostRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);
}

/// A university-only post, for a signed-out teaser: never its full text or its images' paths reach the browser.
class PublicPostResponse_Teaser extends $pb.GeneratedMessage {
  factory PublicPostResponse_Teaser({
    $core.String? id,
    $core.String? type,
    $core.String? createdAt,
    $core.String? authorName,
    $core.String? authorAvatarPath,
    $core.String? universityId,
    $core.String? firstLine,
    $core.String? imagePath,
    $core.int? imageWidth,
    $core.int? imageHeight,
    $core.int? imageCount,
    $core.int? commentCount,
  }) {
    final result = PublicPostResponse_Teaser._();
    if (id != null) result.id = id;
    if (type != null) result.type = type;
    if (createdAt != null) result.createdAt = createdAt;
    if (authorName != null) result.authorName = authorName;
    if (authorAvatarPath != null) result.authorAvatarPath = authorAvatarPath;
    if (universityId != null) result.universityId = universityId;
    if (firstLine != null) result.firstLine = firstLine;
    if (imagePath != null) result.imagePath = imagePath;
    if (imageWidth != null) result.imageWidth = imageWidth;
    if (imageHeight != null) result.imageHeight = imageHeight;
    if (imageCount != null) result.imageCount = imageCount;
    if (commentCount != null) result.commentCount = commentCount;
    return result;
  }

  PublicPostResponse_Teaser._();

  factory PublicPostResponse_Teaser.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublicPostResponse_Teaser()..mergeFromBuffer(data, registry);
  factory PublicPostResponse_Teaser.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublicPostResponse_Teaser()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PublicPostResponse.Teaser',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PublicPostResponse_Teaser.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'type')
    ..aOS(3, _omitFieldNames ? '' : 'createdAt')
    ..aOS(4, _omitFieldNames ? '' : 'authorName')
    ..aOS(5, _omitFieldNames ? '' : 'authorAvatarPath')
    ..aOS(6, _omitFieldNames ? '' : 'universityId')
    ..aOS(7, _omitFieldNames ? '' : 'firstLine')
    ..aOS(8, _omitFieldNames ? '' : 'imagePath')
    ..aI(9, _omitFieldNames ? '' : 'imageWidth')
    ..aI(10, _omitFieldNames ? '' : 'imageHeight')
    ..aI(11, _omitFieldNames ? '' : 'imageCount')
    ..aI(12, _omitFieldNames ? '' : 'commentCount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicPostResponse_Teaser clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicPostResponse_Teaser copyWith(
          void Function(PublicPostResponse_Teaser) updates) =>
      super.copyWith((message) => updates(message as PublicPostResponse_Teaser))
          as PublicPostResponse_Teaser;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PublicPostResponse_Teaser() / PublicPostResponse_Teaser.new instead')
  static PublicPostResponse_Teaser create() => PublicPostResponse_Teaser._();
  static $pb.GeneratedMessage $_createMessage() =>
      PublicPostResponse_Teaser._();
  @$core.override
  PublicPostResponse_Teaser createEmptyInstance() =>
      PublicPostResponse_Teaser._();
  @$core.pragma('dart2js:noInline')
  static PublicPostResponse_Teaser getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PublicPostResponse_Teaser>(
          PublicPostResponse_Teaser.$_createMessage);
  static PublicPostResponse_Teaser? _defaultInstance;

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
  $core.String get createdAt => $_getSZ(2);
  @$pb.TagNumber(3)
  set createdAt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCreatedAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearCreatedAt() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get authorName => $_getSZ(3);
  @$pb.TagNumber(4)
  set authorName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAuthorName() => $_has(3);
  @$pb.TagNumber(4)
  void clearAuthorName() => $_clearField(4);

  /// Empty unless the author's profile is visible to everyone.
  @$pb.TagNumber(5)
  $core.String get authorAvatarPath => $_getSZ(4);
  @$pb.TagNumber(5)
  set authorAvatarPath($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAuthorAvatarPath() => $_has(4);
  @$pb.TagNumber(5)
  void clearAuthorAvatarPath() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get universityId => $_getSZ(5);
  @$pb.TagNumber(6)
  set universityId($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasUniversityId() => $_has(5);
  @$pb.TagNumber(6)
  void clearUniversityId() => $_clearField(6);

  /// The body's first line, at most 140 characters.
  @$pb.TagNumber(7)
  $core.String get firstLine => $_getSZ(6);
  @$pb.TagNumber(7)
  set firstLine($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasFirstLine() => $_has(6);
  @$pb.TagNumber(7)
  void clearFirstLine() => $_clearField(7);

  /// The first image, for web to blur on the server; never sent to the browser. Empty when the post has none.
  @$pb.TagNumber(8)
  $core.String get imagePath => $_getSZ(7);
  @$pb.TagNumber(8)
  set imagePath($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasImagePath() => $_has(7);
  @$pb.TagNumber(8)
  void clearImagePath() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get imageWidth => $_getIZ(8);
  @$pb.TagNumber(9)
  set imageWidth($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasImageWidth() => $_has(8);
  @$pb.TagNumber(9)
  void clearImageWidth() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get imageHeight => $_getIZ(9);
  @$pb.TagNumber(10)
  set imageHeight($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasImageHeight() => $_has(9);
  @$pb.TagNumber(10)
  void clearImageHeight() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get imageCount => $_getIZ(10);
  @$pb.TagNumber(11)
  set imageCount($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasImageCount() => $_has(10);
  @$pb.TagNumber(11)
  void clearImageCount() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get commentCount => $_getIZ(11);
  @$pb.TagNumber(12)
  set commentCount($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasCommentCount() => $_has(11);
  @$pb.TagNumber(12)
  void clearCommentCount() => $_clearField(12);
}

class PublicPostResponse_Comment extends $pb.GeneratedMessage {
  factory PublicPostResponse_Comment({
    $core.String? id,
    $core.String? body,
    $core.String? createdAt,
    $core.String? authorName,
    $core.String? authorAvatarPath,
  }) {
    final result = PublicPostResponse_Comment._();
    if (id != null) result.id = id;
    if (body != null) result.body = body;
    if (createdAt != null) result.createdAt = createdAt;
    if (authorName != null) result.authorName = authorName;
    if (authorAvatarPath != null) result.authorAvatarPath = authorAvatarPath;
    return result;
  }

  PublicPostResponse_Comment._();

  factory PublicPostResponse_Comment.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublicPostResponse_Comment()..mergeFromBuffer(data, registry);
  factory PublicPostResponse_Comment.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublicPostResponse_Comment()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PublicPostResponse.Comment',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PublicPostResponse_Comment.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'body')
    ..aOS(3, _omitFieldNames ? '' : 'createdAt')
    ..aOS(4, _omitFieldNames ? '' : 'authorName')
    ..aOS(5, _omitFieldNames ? '' : 'authorAvatarPath')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicPostResponse_Comment clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicPostResponse_Comment copyWith(
          void Function(PublicPostResponse_Comment) updates) =>
      super.copyWith(
              (message) => updates(message as PublicPostResponse_Comment))
          as PublicPostResponse_Comment;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PublicPostResponse_Comment() / PublicPostResponse_Comment.new instead')
  static PublicPostResponse_Comment create() => PublicPostResponse_Comment._();
  static $pb.GeneratedMessage $_createMessage() =>
      PublicPostResponse_Comment._();
  @$core.override
  PublicPostResponse_Comment createEmptyInstance() =>
      PublicPostResponse_Comment._();
  @$core.pragma('dart2js:noInline')
  static PublicPostResponse_Comment getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PublicPostResponse_Comment>(
          PublicPostResponse_Comment.$_createMessage);
  static PublicPostResponse_Comment? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get body => $_getSZ(1);
  @$pb.TagNumber(2)
  set body($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBody() => $_has(1);
  @$pb.TagNumber(2)
  void clearBody() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get createdAt => $_getSZ(2);
  @$pb.TagNumber(3)
  set createdAt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCreatedAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearCreatedAt() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get authorName => $_getSZ(3);
  @$pb.TagNumber(4)
  set authorName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAuthorName() => $_has(3);
  @$pb.TagNumber(4)
  void clearAuthorName() => $_clearField(4);

  /// Empty unless the commenter's profile is visible to everyone.
  @$pb.TagNumber(5)
  $core.String get authorAvatarPath => $_getSZ(4);
  @$pb.TagNumber(5)
  set authorAvatarPath($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAuthorAvatarPath() => $_has(4);
  @$pb.TagNumber(5)
  void clearAuthorAvatarPath() => $_clearField(5);
}

class PublicPostResponse extends $pb.GeneratedMessage {
  factory PublicPostResponse({
    PostCard? card,
    $core.Iterable<SurveyForPostsResponse_PublicPart>? publicLine,
    PublicPostResponse_Teaser? teaser,
    $core.Iterable<PublicPostResponse_Comment>? comments,
  }) {
    final result = PublicPostResponse._();
    if (card != null) result.card = card;
    if (publicLine != null) result.publicLine.addAll(publicLine);
    if (teaser != null) result.teaser = teaser;
    if (comments != null) result.comments.addAll(comments);
    return result;
  }

  PublicPostResponse._();

  factory PublicPostResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublicPostResponse()..mergeFromBuffer(data, registry);
  factory PublicPostResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublicPostResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PublicPostResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PublicPostResponse.$_createMessage)
    ..aOM<PostCard>(1, _omitFieldNames ? '' : 'card',
        subBuilder: PostCard.$_createMessage)
    ..pPM<SurveyForPostsResponse_PublicPart>(
        2, _omitFieldNames ? '' : 'publicLine',
        subBuilder: SurveyForPostsResponse_PublicPart.$_createMessage)
    ..aOM<PublicPostResponse_Teaser>(3, _omitFieldNames ? '' : 'teaser',
        subBuilder: PublicPostResponse_Teaser.$_createMessage)
    ..pPM<PublicPostResponse_Comment>(4, _omitFieldNames ? '' : 'comments',
        subBuilder: PublicPostResponse_Comment.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicPostResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublicPostResponse copyWith(void Function(PublicPostResponse) updates) =>
      super.copyWith((message) => updates(message as PublicPostResponse))
          as PublicPostResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PublicPostResponse() / PublicPostResponse.new instead')
  static PublicPostResponse create() => PublicPostResponse._();
  static $pb.GeneratedMessage $_createMessage() => PublicPostResponse._();
  @$core.override
  PublicPostResponse createEmptyInstance() => PublicPostResponse._();
  @$core.pragma('dart2js:noInline')
  static PublicPostResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PublicPostResponse>(
          PublicPostResponse.$_createMessage);
  static PublicPostResponse? _defaultInstance;

  /// A global post, sanitized for a signed-out visitor. Absent for a university-only post (see teaser), and when the
  /// post does not exist or can't be previewed.
  @$pb.TagNumber(1)
  PostCard get card => $_getN(0);
  @$pb.TagNumber(1)
  set card(PostCard value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasCard() => $_has(0);
  @$pb.TagNumber(1)
  void clearCard() => $_clearField(1);
  @$pb.TagNumber(1)
  PostCard ensureCard() => $_ensure(0);

  /// Public micro-survey summary lines (3+ positive ticks), if any (global posts only).
  @$pb.TagNumber(2)
  $pb.PbList<SurveyForPostsResponse_PublicPart> get publicLine => $_getList(1);

  /// Set instead of card for a university-only post.
  @$pb.TagNumber(3)
  PublicPostResponse_Teaser get teaser => $_getN(2);
  @$pb.TagNumber(3)
  set teaser(PublicPostResponse_Teaser value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasTeaser() => $_has(2);
  @$pb.TagNumber(3)
  void clearTeaser() => $_clearField(3);
  @$pb.TagNumber(3)
  PublicPostResponse_Teaser ensureTeaser() => $_ensure(2);

  /// A global post's first three top-level comments (pinned first, then oldest), read-only.
  @$pb.TagNumber(4)
  $pb.PbList<PublicPostResponse_Comment> get comments => $_getList(3);
}

class ListPostsRequest extends $pb.GeneratedMessage {
  factory ListPostsRequest({
    $core.String? scope,
    $core.String? filter,
    $core.String? before,
    $core.String? beforeId,
    $core.String? authorId,
    $core.int? limit,
  }) {
    final result = ListPostsRequest._();
    if (scope != null) result.scope = scope;
    if (filter != null) result.filter = filter;
    if (before != null) result.before = before;
    if (beforeId != null) result.beforeId = beforeId;
    if (authorId != null) result.authorId = authorId;
    if (limit != null) result.limit = limit;
    return result;
  }

  ListPostsRequest._();

  factory ListPostsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListPostsRequest()..mergeFromBuffer(data, registry);
  factory ListPostsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListPostsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListPostsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: ListPostsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'scope')
    ..aOS(2, _omitFieldNames ? '' : 'filter')
    ..aOS(3, _omitFieldNames ? '' : 'before')
    ..aOS(4, _omitFieldNames ? '' : 'beforeId')
    ..aOS(5, _omitFieldNames ? '' : 'authorId')
    ..aI(6, _omitFieldNames ? '' : 'limit')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPostsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPostsRequest copyWith(void Function(ListPostsRequest) updates) =>
      super.copyWith((message) => updates(message as ListPostsRequest))
          as ListPostsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListPostsRequest() / ListPostsRequest.new instead')
  static ListPostsRequest create() => ListPostsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListPostsRequest._();
  @$core.override
  ListPostsRequest createEmptyInstance() => ListPostsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListPostsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListPostsRequest>(
          ListPostsRequest.$_createMessage);
  static ListPostsRequest? _defaultInstance;

  /// university | global | author.
  @$pb.TagNumber(1)
  $core.String get scope => $_getSZ(0);
  @$pb.TagNumber(1)
  set scope($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasScope() => $_has(0);
  @$pb.TagNumber(1)
  void clearScope() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get filter => $_getSZ(1);
  @$pb.TagNumber(2)
  set filter($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFilter() => $_has(1);
  @$pb.TagNumber(2)
  void clearFilter() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get before => $_getSZ(2);
  @$pb.TagNumber(3)
  set before($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBefore() => $_has(2);
  @$pb.TagNumber(3)
  void clearBefore() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get beforeId => $_getSZ(3);
  @$pb.TagNumber(4)
  set beforeId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasBeforeId() => $_has(3);
  @$pb.TagNumber(4)
  void clearBeforeId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get authorId => $_getSZ(4);
  @$pb.TagNumber(5)
  set authorId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAuthorId() => $_has(4);
  @$pb.TagNumber(5)
  void clearAuthorId() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get limit => $_getIZ(5);
  @$pb.TagNumber(6)
  set limit($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasLimit() => $_has(5);
  @$pb.TagNumber(6)
  void clearLimit() => $_clearField(6);
}

class ListPostsResponse_Entry extends $pb.GeneratedMessage {
  factory ListPostsResponse_Entry({
    $core.String? id,
    $core.String? createdAt,
  }) {
    final result = ListPostsResponse_Entry._();
    if (id != null) result.id = id;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  ListPostsResponse_Entry._();

  factory ListPostsResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListPostsResponse_Entry()..mergeFromBuffer(data, registry);
  factory ListPostsResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListPostsResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListPostsResponse.Entry',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: ListPostsResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPostsResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPostsResponse_Entry copyWith(
          void Function(ListPostsResponse_Entry) updates) =>
      super.copyWith((message) => updates(message as ListPostsResponse_Entry))
          as ListPostsResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListPostsResponse_Entry() / ListPostsResponse_Entry.new instead')
  static ListPostsResponse_Entry create() => ListPostsResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() => ListPostsResponse_Entry._();
  @$core.override
  ListPostsResponse_Entry createEmptyInstance() => ListPostsResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static ListPostsResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListPostsResponse_Entry>(
          ListPostsResponse_Entry.$_createMessage);
  static ListPostsResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get createdAt => $_getSZ(1);
  @$pb.TagNumber(2)
  set createdAt($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCreatedAt() => $_has(1);
  @$pb.TagNumber(2)
  void clearCreatedAt() => $_clearField(2);
}

class ListPostsResponse extends $pb.GeneratedMessage {
  factory ListPostsResponse({
    $core.Iterable<ListPostsResponse_Entry>? posts,
  }) {
    final result = ListPostsResponse._();
    if (posts != null) result.posts.addAll(posts);
    return result;
  }

  ListPostsResponse._();

  factory ListPostsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListPostsResponse()..mergeFromBuffer(data, registry);
  factory ListPostsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListPostsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListPostsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: ListPostsResponse.$_createMessage)
    ..pPM<ListPostsResponse_Entry>(1, _omitFieldNames ? '' : 'posts',
        subBuilder: ListPostsResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPostsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPostsResponse copyWith(void Function(ListPostsResponse) updates) =>
      super.copyWith((message) => updates(message as ListPostsResponse))
          as ListPostsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListPostsResponse() / ListPostsResponse.new instead')
  static ListPostsResponse create() => ListPostsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListPostsResponse._();
  @$core.override
  ListPostsResponse createEmptyInstance() => ListPostsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListPostsResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListPostsResponse>(
          ListPostsResponse.$_createMessage);
  static ListPostsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ListPostsResponse_Entry> get posts => $_getList(0);
}

class PinnedAnnouncementRequest extends $pb.GeneratedMessage {
  factory PinnedAnnouncementRequest() => PinnedAnnouncementRequest._();

  PinnedAnnouncementRequest._();

  factory PinnedAnnouncementRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinnedAnnouncementRequest()..mergeFromBuffer(data, registry);
  factory PinnedAnnouncementRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinnedAnnouncementRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PinnedAnnouncementRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PinnedAnnouncementRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinnedAnnouncementRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinnedAnnouncementRequest copyWith(
          void Function(PinnedAnnouncementRequest) updates) =>
      super.copyWith((message) => updates(message as PinnedAnnouncementRequest))
          as PinnedAnnouncementRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PinnedAnnouncementRequest() / PinnedAnnouncementRequest.new instead')
  static PinnedAnnouncementRequest create() => PinnedAnnouncementRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      PinnedAnnouncementRequest._();
  @$core.override
  PinnedAnnouncementRequest createEmptyInstance() =>
      PinnedAnnouncementRequest._();
  @$core.pragma('dart2js:noInline')
  static PinnedAnnouncementRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PinnedAnnouncementRequest>(
          PinnedAnnouncementRequest.$_createMessage);
  static PinnedAnnouncementRequest? _defaultInstance;
}

class PinnedAnnouncementResponse extends $pb.GeneratedMessage {
  factory PinnedAnnouncementResponse({
    $core.String? postId,
  }) {
    final result = PinnedAnnouncementResponse._();
    if (postId != null) result.postId = postId;
    return result;
  }

  PinnedAnnouncementResponse._();

  factory PinnedAnnouncementResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinnedAnnouncementResponse()..mergeFromBuffer(data, registry);
  factory PinnedAnnouncementResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinnedAnnouncementResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PinnedAnnouncementResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PinnedAnnouncementResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinnedAnnouncementResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinnedAnnouncementResponse copyWith(
          void Function(PinnedAnnouncementResponse) updates) =>
      super.copyWith(
              (message) => updates(message as PinnedAnnouncementResponse))
          as PinnedAnnouncementResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PinnedAnnouncementResponse() / PinnedAnnouncementResponse.new instead')
  static PinnedAnnouncementResponse create() => PinnedAnnouncementResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      PinnedAnnouncementResponse._();
  @$core.override
  PinnedAnnouncementResponse createEmptyInstance() =>
      PinnedAnnouncementResponse._();
  @$core.pragma('dart2js:noInline')
  static PinnedAnnouncementResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PinnedAnnouncementResponse>(
          PinnedAnnouncementResponse.$_createMessage);
  static PinnedAnnouncementResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);
}

class PinnedUniversityAnnouncementRequest extends $pb.GeneratedMessage {
  factory PinnedUniversityAnnouncementRequest() =>
      PinnedUniversityAnnouncementRequest._();

  PinnedUniversityAnnouncementRequest._();

  factory PinnedUniversityAnnouncementRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinnedUniversityAnnouncementRequest()..mergeFromBuffer(data, registry);
  factory PinnedUniversityAnnouncementRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinnedUniversityAnnouncementRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PinnedUniversityAnnouncementRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PinnedUniversityAnnouncementRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinnedUniversityAnnouncementRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinnedUniversityAnnouncementRequest copyWith(
          void Function(PinnedUniversityAnnouncementRequest) updates) =>
      super.copyWith((message) =>
              updates(message as PinnedUniversityAnnouncementRequest))
          as PinnedUniversityAnnouncementRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PinnedUniversityAnnouncementRequest() / PinnedUniversityAnnouncementRequest.new instead')
  static PinnedUniversityAnnouncementRequest create() =>
      PinnedUniversityAnnouncementRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      PinnedUniversityAnnouncementRequest._();
  @$core.override
  PinnedUniversityAnnouncementRequest createEmptyInstance() =>
      PinnedUniversityAnnouncementRequest._();
  @$core.pragma('dart2js:noInline')
  static PinnedUniversityAnnouncementRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              PinnedUniversityAnnouncementRequest>(
          PinnedUniversityAnnouncementRequest.$_createMessage);
  static PinnedUniversityAnnouncementRequest? _defaultInstance;
}

class PinnedUniversityAnnouncementResponse extends $pb.GeneratedMessage {
  factory PinnedUniversityAnnouncementResponse({
    $core.String? postId,
  }) {
    final result = PinnedUniversityAnnouncementResponse._();
    if (postId != null) result.postId = postId;
    return result;
  }

  PinnedUniversityAnnouncementResponse._();

  factory PinnedUniversityAnnouncementResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinnedUniversityAnnouncementResponse()..mergeFromBuffer(data, registry);
  factory PinnedUniversityAnnouncementResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinnedUniversityAnnouncementResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PinnedUniversityAnnouncementResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PinnedUniversityAnnouncementResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinnedUniversityAnnouncementResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinnedUniversityAnnouncementResponse copyWith(
          void Function(PinnedUniversityAnnouncementResponse) updates) =>
      super.copyWith((message) =>
              updates(message as PinnedUniversityAnnouncementResponse))
          as PinnedUniversityAnnouncementResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PinnedUniversityAnnouncementResponse() / PinnedUniversityAnnouncementResponse.new instead')
  static PinnedUniversityAnnouncementResponse create() =>
      PinnedUniversityAnnouncementResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      PinnedUniversityAnnouncementResponse._();
  @$core.override
  PinnedUniversityAnnouncementResponse createEmptyInstance() =>
      PinnedUniversityAnnouncementResponse._();
  @$core.pragma('dart2js:noInline')
  static PinnedUniversityAnnouncementResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              PinnedUniversityAnnouncementResponse>(
          PinnedUniversityAnnouncementResponse.$_createMessage);
  static PinnedUniversityAnnouncementResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);
}

class AddCommentRequest extends $pb.GeneratedMessage {
  factory AddCommentRequest({
    $core.String? postId,
    $core.String? parentId,
    $core.String? body,
  }) {
    final result = AddCommentRequest._();
    if (postId != null) result.postId = postId;
    if (parentId != null) result.parentId = parentId;
    if (body != null) result.body = body;
    return result;
  }

  AddCommentRequest._();

  factory AddCommentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddCommentRequest()..mergeFromBuffer(data, registry);
  factory AddCommentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddCommentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddCommentRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: AddCommentRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..aOS(2, _omitFieldNames ? '' : 'parentId')
    ..aOS(3, _omitFieldNames ? '' : 'body')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddCommentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddCommentRequest copyWith(void Function(AddCommentRequest) updates) =>
      super.copyWith((message) => updates(message as AddCommentRequest))
          as AddCommentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AddCommentRequest() / AddCommentRequest.new instead')
  static AddCommentRequest create() => AddCommentRequest._();
  static $pb.GeneratedMessage $_createMessage() => AddCommentRequest._();
  @$core.override
  AddCommentRequest createEmptyInstance() => AddCommentRequest._();
  @$core.pragma('dart2js:noInline')
  static AddCommentRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AddCommentRequest>(
          AddCommentRequest.$_createMessage);
  static AddCommentRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);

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

class AddCommentResponse extends $pb.GeneratedMessage {
  factory AddCommentResponse({
    $core.String? commentId,
  }) {
    final result = AddCommentResponse._();
    if (commentId != null) result.commentId = commentId;
    return result;
  }

  AddCommentResponse._();

  factory AddCommentResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddCommentResponse()..mergeFromBuffer(data, registry);
  factory AddCommentResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddCommentResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddCommentResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: AddCommentResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'commentId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddCommentResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddCommentResponse copyWith(void Function(AddCommentResponse) updates) =>
      super.copyWith((message) => updates(message as AddCommentResponse))
          as AddCommentResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AddCommentResponse() / AddCommentResponse.new instead')
  static AddCommentResponse create() => AddCommentResponse._();
  static $pb.GeneratedMessage $_createMessage() => AddCommentResponse._();
  @$core.override
  AddCommentResponse createEmptyInstance() => AddCommentResponse._();
  @$core.pragma('dart2js:noInline')
  static AddCommentResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddCommentResponse>(
          AddCommentResponse.$_createMessage);
  static AddCommentResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get commentId => $_getSZ(0);
  @$pb.TagNumber(1)
  set commentId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCommentId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCommentId() => $_clearField(1);
}

class DeleteCommentRequest extends $pb.GeneratedMessage {
  factory DeleteCommentRequest({
    $core.String? commentId,
  }) {
    final result = DeleteCommentRequest._();
    if (commentId != null) result.commentId = commentId;
    return result;
  }

  DeleteCommentRequest._();

  factory DeleteCommentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteCommentRequest()..mergeFromBuffer(data, registry);
  factory DeleteCommentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteCommentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteCommentRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: DeleteCommentRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'commentId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteCommentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteCommentRequest copyWith(void Function(DeleteCommentRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteCommentRequest))
          as DeleteCommentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteCommentRequest() / DeleteCommentRequest.new instead')
  static DeleteCommentRequest create() => DeleteCommentRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteCommentRequest._();
  @$core.override
  DeleteCommentRequest createEmptyInstance() => DeleteCommentRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteCommentRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteCommentRequest>(
          DeleteCommentRequest.$_createMessage);
  static DeleteCommentRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get commentId => $_getSZ(0);
  @$pb.TagNumber(1)
  set commentId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCommentId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCommentId() => $_clearField(1);
}

class DeleteCommentResponse extends $pb.GeneratedMessage {
  factory DeleteCommentResponse() => DeleteCommentResponse._();

  DeleteCommentResponse._();

  factory DeleteCommentResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteCommentResponse()..mergeFromBuffer(data, registry);
  factory DeleteCommentResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteCommentResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteCommentResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: DeleteCommentResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteCommentResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteCommentResponse copyWith(
          void Function(DeleteCommentResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteCommentResponse))
          as DeleteCommentResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteCommentResponse() / DeleteCommentResponse.new instead')
  static DeleteCommentResponse create() => DeleteCommentResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteCommentResponse._();
  @$core.override
  DeleteCommentResponse createEmptyInstance() => DeleteCommentResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteCommentResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteCommentResponse>(
          DeleteCommentResponse.$_createMessage);
  static DeleteCommentResponse? _defaultInstance;
}

class PinCommentRequest extends $pb.GeneratedMessage {
  factory PinCommentRequest({
    $core.String? commentId,
    $core.bool? pin,
  }) {
    final result = PinCommentRequest._();
    if (commentId != null) result.commentId = commentId;
    if (pin != null) result.pin = pin;
    return result;
  }

  PinCommentRequest._();

  factory PinCommentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinCommentRequest()..mergeFromBuffer(data, registry);
  factory PinCommentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinCommentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PinCommentRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PinCommentRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'commentId')
    ..aOB(2, _omitFieldNames ? '' : 'pin')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinCommentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinCommentRequest copyWith(void Function(PinCommentRequest) updates) =>
      super.copyWith((message) => updates(message as PinCommentRequest))
          as PinCommentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PinCommentRequest() / PinCommentRequest.new instead')
  static PinCommentRequest create() => PinCommentRequest._();
  static $pb.GeneratedMessage $_createMessage() => PinCommentRequest._();
  @$core.override
  PinCommentRequest createEmptyInstance() => PinCommentRequest._();
  @$core.pragma('dart2js:noInline')
  static PinCommentRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PinCommentRequest>(
          PinCommentRequest.$_createMessage);
  static PinCommentRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get commentId => $_getSZ(0);
  @$pb.TagNumber(1)
  set commentId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCommentId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCommentId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get pin => $_getBF(1);
  @$pb.TagNumber(2)
  set pin($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPin() => $_has(1);
  @$pb.TagNumber(2)
  void clearPin() => $_clearField(2);
}

class PinCommentResponse extends $pb.GeneratedMessage {
  factory PinCommentResponse() => PinCommentResponse._();

  PinCommentResponse._();

  factory PinCommentResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinCommentResponse()..mergeFromBuffer(data, registry);
  factory PinCommentResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PinCommentResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PinCommentResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PinCommentResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinCommentResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PinCommentResponse copyWith(void Function(PinCommentResponse) updates) =>
      super.copyWith((message) => updates(message as PinCommentResponse))
          as PinCommentResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PinCommentResponse() / PinCommentResponse.new instead')
  static PinCommentResponse create() => PinCommentResponse._();
  static $pb.GeneratedMessage $_createMessage() => PinCommentResponse._();
  @$core.override
  PinCommentResponse createEmptyInstance() => PinCommentResponse._();
  @$core.pragma('dart2js:noInline')
  static PinCommentResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PinCommentResponse>(
          PinCommentResponse.$_createMessage);
  static PinCommentResponse? _defaultInstance;
}

class HidePostRequest extends $pb.GeneratedMessage {
  factory HidePostRequest({
    $core.String? postId,
    $core.bool? hide,
  }) {
    final result = HidePostRequest._();
    if (postId != null) result.postId = postId;
    if (hide != null) result.hide = hide;
    return result;
  }

  HidePostRequest._();

  factory HidePostRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HidePostRequest()..mergeFromBuffer(data, registry);
  factory HidePostRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HidePostRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HidePostRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: HidePostRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..aOB(2, _omitFieldNames ? '' : 'hide')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HidePostRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HidePostRequest copyWith(void Function(HidePostRequest) updates) =>
      super.copyWith((message) => updates(message as HidePostRequest))
          as HidePostRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use HidePostRequest() / HidePostRequest.new instead')
  static HidePostRequest create() => HidePostRequest._();
  static $pb.GeneratedMessage $_createMessage() => HidePostRequest._();
  @$core.override
  HidePostRequest createEmptyInstance() => HidePostRequest._();
  @$core.pragma('dart2js:noInline')
  static HidePostRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<HidePostRequest>(
          HidePostRequest.$_createMessage);
  static HidePostRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get hide => $_getBF(1);
  @$pb.TagNumber(2)
  set hide($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHide() => $_has(1);
  @$pb.TagNumber(2)
  void clearHide() => $_clearField(2);
}

class HidePostResponse extends $pb.GeneratedMessage {
  factory HidePostResponse() => HidePostResponse._();

  HidePostResponse._();

  factory HidePostResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HidePostResponse()..mergeFromBuffer(data, registry);
  factory HidePostResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HidePostResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HidePostResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: HidePostResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HidePostResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HidePostResponse copyWith(void Function(HidePostResponse) updates) =>
      super.copyWith((message) => updates(message as HidePostResponse))
          as HidePostResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use HidePostResponse() / HidePostResponse.new instead')
  static HidePostResponse create() => HidePostResponse._();
  static $pb.GeneratedMessage $_createMessage() => HidePostResponse._();
  @$core.override
  HidePostResponse createEmptyInstance() => HidePostResponse._();
  @$core.pragma('dart2js:noInline')
  static HidePostResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<HidePostResponse>(
          HidePostResponse.$_createMessage);
  static HidePostResponse? _defaultInstance;
}

class PostCommentsRequest extends $pb.GeneratedMessage {
  factory PostCommentsRequest({
    $core.String? postId,
  }) {
    final result = PostCommentsRequest._();
    if (postId != null) result.postId = postId;
    return result;
  }

  PostCommentsRequest._();

  factory PostCommentsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCommentsRequest()..mergeFromBuffer(data, registry);
  factory PostCommentsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCommentsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PostCommentsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PostCommentsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCommentsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCommentsRequest copyWith(void Function(PostCommentsRequest) updates) =>
      super.copyWith((message) => updates(message as PostCommentsRequest))
          as PostCommentsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use PostCommentsRequest() / PostCommentsRequest.new instead')
  static PostCommentsRequest create() => PostCommentsRequest._();
  static $pb.GeneratedMessage $_createMessage() => PostCommentsRequest._();
  @$core.override
  PostCommentsRequest createEmptyInstance() => PostCommentsRequest._();
  @$core.pragma('dart2js:noInline')
  static PostCommentsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PostCommentsRequest>(
          PostCommentsRequest.$_createMessage);
  static PostCommentsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);
}

class PostCommentsResponse_Comment extends $pb.GeneratedMessage {
  factory PostCommentsResponse_Comment({
    $core.String? id,
    $core.String? parentId,
    $core.String? body,
    $core.bool? pinned,
    $core.bool? deleted,
    $core.String? createdAt,
    $core.String? authorUsername,
    $core.String? authorName,
    $core.String? authorAvatarPath,
    $core.bool? isMine,
    $core.bool? canDelete,
  }) {
    final result = PostCommentsResponse_Comment._();
    if (id != null) result.id = id;
    if (parentId != null) result.parentId = parentId;
    if (body != null) result.body = body;
    if (pinned != null) result.pinned = pinned;
    if (deleted != null) result.deleted = deleted;
    if (createdAt != null) result.createdAt = createdAt;
    if (authorUsername != null) result.authorUsername = authorUsername;
    if (authorName != null) result.authorName = authorName;
    if (authorAvatarPath != null) result.authorAvatarPath = authorAvatarPath;
    if (isMine != null) result.isMine = isMine;
    if (canDelete != null) result.canDelete = canDelete;
    return result;
  }

  PostCommentsResponse_Comment._();

  factory PostCommentsResponse_Comment.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCommentsResponse_Comment()..mergeFromBuffer(data, registry);
  factory PostCommentsResponse_Comment.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCommentsResponse_Comment()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PostCommentsResponse.Comment',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PostCommentsResponse_Comment.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'parentId')
    ..aOS(3, _omitFieldNames ? '' : 'body')
    ..aOB(4, _omitFieldNames ? '' : 'pinned')
    ..aOB(5, _omitFieldNames ? '' : 'deleted')
    ..aOS(6, _omitFieldNames ? '' : 'createdAt')
    ..aOS(7, _omitFieldNames ? '' : 'authorUsername')
    ..aOS(8, _omitFieldNames ? '' : 'authorName')
    ..aOS(9, _omitFieldNames ? '' : 'authorAvatarPath')
    ..aOB(10, _omitFieldNames ? '' : 'isMine')
    ..aOB(11, _omitFieldNames ? '' : 'canDelete')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCommentsResponse_Comment clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCommentsResponse_Comment copyWith(
          void Function(PostCommentsResponse_Comment) updates) =>
      super.copyWith(
              (message) => updates(message as PostCommentsResponse_Comment))
          as PostCommentsResponse_Comment;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PostCommentsResponse_Comment() / PostCommentsResponse_Comment.new instead')
  static PostCommentsResponse_Comment create() =>
      PostCommentsResponse_Comment._();
  static $pb.GeneratedMessage $_createMessage() =>
      PostCommentsResponse_Comment._();
  @$core.override
  PostCommentsResponse_Comment createEmptyInstance() =>
      PostCommentsResponse_Comment._();
  @$core.pragma('dart2js:noInline')
  static PostCommentsResponse_Comment getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PostCommentsResponse_Comment>(
          PostCommentsResponse_Comment.$_createMessage);
  static PostCommentsResponse_Comment? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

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

  @$pb.TagNumber(4)
  $core.bool get pinned => $_getBF(3);
  @$pb.TagNumber(4)
  set pinned($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPinned() => $_has(3);
  @$pb.TagNumber(4)
  void clearPinned() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get deleted => $_getBF(4);
  @$pb.TagNumber(5)
  set deleted($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDeleted() => $_has(4);
  @$pb.TagNumber(5)
  void clearDeleted() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get createdAt => $_getSZ(5);
  @$pb.TagNumber(6)
  set createdAt($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCreatedAt() => $_has(5);
  @$pb.TagNumber(6)
  void clearCreatedAt() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get authorUsername => $_getSZ(6);
  @$pb.TagNumber(7)
  set authorUsername($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasAuthorUsername() => $_has(6);
  @$pb.TagNumber(7)
  void clearAuthorUsername() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get authorName => $_getSZ(7);
  @$pb.TagNumber(8)
  set authorName($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasAuthorName() => $_has(7);
  @$pb.TagNumber(8)
  void clearAuthorName() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get authorAvatarPath => $_getSZ(8);
  @$pb.TagNumber(9)
  set authorAvatarPath($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasAuthorAvatarPath() => $_has(8);
  @$pb.TagNumber(9)
  void clearAuthorAvatarPath() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get isMine => $_getBF(9);
  @$pb.TagNumber(10)
  set isMine($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasIsMine() => $_has(9);
  @$pb.TagNumber(10)
  void clearIsMine() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.bool get canDelete => $_getBF(10);
  @$pb.TagNumber(11)
  set canDelete($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasCanDelete() => $_has(10);
  @$pb.TagNumber(11)
  void clearCanDelete() => $_clearField(11);
}

class PostCommentsResponse extends $pb.GeneratedMessage {
  factory PostCommentsResponse({
    $core.Iterable<PostCommentsResponse_Comment>? comments,
  }) {
    final result = PostCommentsResponse._();
    if (comments != null) result.comments.addAll(comments);
    return result;
  }

  PostCommentsResponse._();

  factory PostCommentsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCommentsResponse()..mergeFromBuffer(data, registry);
  factory PostCommentsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostCommentsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PostCommentsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PostCommentsResponse.$_createMessage)
    ..pPM<PostCommentsResponse_Comment>(1, _omitFieldNames ? '' : 'comments',
        subBuilder: PostCommentsResponse_Comment.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCommentsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostCommentsResponse copyWith(void Function(PostCommentsResponse) updates) =>
      super.copyWith((message) => updates(message as PostCommentsResponse))
          as PostCommentsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PostCommentsResponse() / PostCommentsResponse.new instead')
  static PostCommentsResponse create() => PostCommentsResponse._();
  static $pb.GeneratedMessage $_createMessage() => PostCommentsResponse._();
  @$core.override
  PostCommentsResponse createEmptyInstance() => PostCommentsResponse._();
  @$core.pragma('dart2js:noInline')
  static PostCommentsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PostCommentsResponse>(
          PostCommentsResponse.$_createMessage);
  static PostCommentsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<PostCommentsResponse_Comment> get comments => $_getList(0);
}

class SurveyForPostsRequest extends $pb.GeneratedMessage {
  factory SurveyForPostsRequest({
    $core.Iterable<$core.String>? postIds,
  }) {
    final result = SurveyForPostsRequest._();
    if (postIds != null) result.postIds.addAll(postIds);
    return result;
  }

  SurveyForPostsRequest._();

  factory SurveyForPostsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SurveyForPostsRequest()..mergeFromBuffer(data, registry);
  factory SurveyForPostsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SurveyForPostsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SurveyForPostsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: SurveyForPostsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'postIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SurveyForPostsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SurveyForPostsRequest copyWith(
          void Function(SurveyForPostsRequest) updates) =>
      super.copyWith((message) => updates(message as SurveyForPostsRequest))
          as SurveyForPostsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SurveyForPostsRequest() / SurveyForPostsRequest.new instead')
  static SurveyForPostsRequest create() => SurveyForPostsRequest._();
  static $pb.GeneratedMessage $_createMessage() => SurveyForPostsRequest._();
  @$core.override
  SurveyForPostsRequest createEmptyInstance() => SurveyForPostsRequest._();
  @$core.pragma('dart2js:noInline')
  static SurveyForPostsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SurveyForPostsRequest>(
          SurveyForPostsRequest.$_createMessage);
  static SurveyForPostsRequest? _defaultInstance;

  /// At most 50.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get postIds => $_getList(0);
}

class SurveyForPostsResponse_PublicPart extends $pb.GeneratedMessage {
  factory SurveyForPostsResponse_PublicPart({
    $core.String? dimension,
    $core.int? count,
    $core.String? phrase,
  }) {
    final result = SurveyForPostsResponse_PublicPart._();
    if (dimension != null) result.dimension = dimension;
    if (count != null) result.count = count;
    if (phrase != null) result.phrase = phrase;
    return result;
  }

  SurveyForPostsResponse_PublicPart._();

  factory SurveyForPostsResponse_PublicPart.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SurveyForPostsResponse_PublicPart()..mergeFromBuffer(data, registry);
  factory SurveyForPostsResponse_PublicPart.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SurveyForPostsResponse_PublicPart()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SurveyForPostsResponse.PublicPart',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: SurveyForPostsResponse_PublicPart.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'dimension')
    ..aI(2, _omitFieldNames ? '' : 'count')
    ..aOS(3, _omitFieldNames ? '' : 'phrase')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SurveyForPostsResponse_PublicPart clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SurveyForPostsResponse_PublicPart copyWith(
          void Function(SurveyForPostsResponse_PublicPart) updates) =>
      super.copyWith((message) =>
              updates(message as SurveyForPostsResponse_PublicPart))
          as SurveyForPostsResponse_PublicPart;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SurveyForPostsResponse_PublicPart() / SurveyForPostsResponse_PublicPart.new instead')
  static SurveyForPostsResponse_PublicPart create() =>
      SurveyForPostsResponse_PublicPart._();
  static $pb.GeneratedMessage $_createMessage() =>
      SurveyForPostsResponse_PublicPart._();
  @$core.override
  SurveyForPostsResponse_PublicPart createEmptyInstance() =>
      SurveyForPostsResponse_PublicPart._();
  @$core.pragma('dart2js:noInline')
  static SurveyForPostsResponse_PublicPart getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SurveyForPostsResponse_PublicPart>(
          SurveyForPostsResponse_PublicPart.$_createMessage);
  static SurveyForPostsResponse_PublicPart? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get dimension => $_getSZ(0);
  @$pb.TagNumber(1)
  set dimension($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDimension() => $_has(0);
  @$pb.TagNumber(1)
  void clearDimension() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get count => $_getIZ(1);
  @$pb.TagNumber(2)
  set count($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get phrase => $_getSZ(2);
  @$pb.TagNumber(3)
  set phrase($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPhrase() => $_has(2);
  @$pb.TagNumber(3)
  void clearPhrase() => $_clearField(3);
}

class SurveyForPostsResponse_Entry extends $pb.GeneratedMessage {
  factory SurveyForPostsResponse_Entry({
    $core.String? postId,
    $core.int? questionId,
    $core.String? question,
    $core.String? dimension,
    $core.String? myAnswer,
    $core.String? answeredAt,
    $core.bool? canChange,
    $core.Iterable<SurveyForPostsResponse_PublicPart>? publicLine,
  }) {
    final result = SurveyForPostsResponse_Entry._();
    if (postId != null) result.postId = postId;
    if (questionId != null) result.questionId = questionId;
    if (question != null) result.question = question;
    if (dimension != null) result.dimension = dimension;
    if (myAnswer != null) result.myAnswer = myAnswer;
    if (answeredAt != null) result.answeredAt = answeredAt;
    if (canChange != null) result.canChange = canChange;
    if (publicLine != null) result.publicLine.addAll(publicLine);
    return result;
  }

  SurveyForPostsResponse_Entry._();

  factory SurveyForPostsResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SurveyForPostsResponse_Entry()..mergeFromBuffer(data, registry);
  factory SurveyForPostsResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SurveyForPostsResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SurveyForPostsResponse.Entry',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: SurveyForPostsResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..aI(2, _omitFieldNames ? '' : 'questionId')
    ..aOS(3, _omitFieldNames ? '' : 'question')
    ..aOS(4, _omitFieldNames ? '' : 'dimension')
    ..aOS(5, _omitFieldNames ? '' : 'myAnswer')
    ..aOS(6, _omitFieldNames ? '' : 'answeredAt')
    ..aOB(7, _omitFieldNames ? '' : 'canChange')
    ..pPM<SurveyForPostsResponse_PublicPart>(
        8, _omitFieldNames ? '' : 'publicLine',
        subBuilder: SurveyForPostsResponse_PublicPart.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SurveyForPostsResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SurveyForPostsResponse_Entry copyWith(
          void Function(SurveyForPostsResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as SurveyForPostsResponse_Entry))
          as SurveyForPostsResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SurveyForPostsResponse_Entry() / SurveyForPostsResponse_Entry.new instead')
  static SurveyForPostsResponse_Entry create() =>
      SurveyForPostsResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      SurveyForPostsResponse_Entry._();
  @$core.override
  SurveyForPostsResponse_Entry createEmptyInstance() =>
      SurveyForPostsResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static SurveyForPostsResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SurveyForPostsResponse_Entry>(
          SurveyForPostsResponse_Entry.$_createMessage);
  static SurveyForPostsResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);

  /// 0 when the viewer has no question on the post.
  @$pb.TagNumber(2)
  $core.int get questionId => $_getIZ(1);
  @$pb.TagNumber(2)
  set questionId($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQuestionId() => $_has(1);
  @$pb.TagNumber(2)
  void clearQuestionId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get question => $_getSZ(2);
  @$pb.TagNumber(3)
  set question($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasQuestion() => $_has(2);
  @$pb.TagNumber(3)
  void clearQuestion() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get dimension => $_getSZ(3);
  @$pb.TagNumber(4)
  set dimension($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDimension() => $_has(3);
  @$pb.TagNumber(4)
  void clearDimension() => $_clearField(4);

  /// yes | no | "" (not answered).
  @$pb.TagNumber(5)
  $core.String get myAnswer => $_getSZ(4);
  @$pb.TagNumber(5)
  set myAnswer($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasMyAnswer() => $_has(4);
  @$pb.TagNumber(5)
  void clearMyAnswer() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get answeredAt => $_getSZ(5);
  @$pb.TagNumber(6)
  set answeredAt($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAnsweredAt() => $_has(5);
  @$pb.TagNumber(6)
  void clearAnsweredAt() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get canChange => $_getBF(6);
  @$pb.TagNumber(7)
  set canChange($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCanChange() => $_has(6);
  @$pb.TagNumber(7)
  void clearCanChange() => $_clearField(7);

  @$pb.TagNumber(8)
  $pb.PbList<SurveyForPostsResponse_PublicPart> get publicLine => $_getList(7);
}

class SurveyForPostsResponse extends $pb.GeneratedMessage {
  factory SurveyForPostsResponse({
    $core.Iterable<SurveyForPostsResponse_Entry>? entries,
  }) {
    final result = SurveyForPostsResponse._();
    if (entries != null) result.entries.addAll(entries);
    return result;
  }

  SurveyForPostsResponse._();

  factory SurveyForPostsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SurveyForPostsResponse()..mergeFromBuffer(data, registry);
  factory SurveyForPostsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SurveyForPostsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SurveyForPostsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: SurveyForPostsResponse.$_createMessage)
    ..pPM<SurveyForPostsResponse_Entry>(1, _omitFieldNames ? '' : 'entries',
        subBuilder: SurveyForPostsResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SurveyForPostsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SurveyForPostsResponse copyWith(
          void Function(SurveyForPostsResponse) updates) =>
      super.copyWith((message) => updates(message as SurveyForPostsResponse))
          as SurveyForPostsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SurveyForPostsResponse() / SurveyForPostsResponse.new instead')
  static SurveyForPostsResponse create() => SurveyForPostsResponse._();
  static $pb.GeneratedMessage $_createMessage() => SurveyForPostsResponse._();
  @$core.override
  SurveyForPostsResponse createEmptyInstance() => SurveyForPostsResponse._();
  @$core.pragma('dart2js:noInline')
  static SurveyForPostsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SurveyForPostsResponse>(
          SurveyForPostsResponse.$_createMessage);
  static SurveyForPostsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SurveyForPostsResponse_Entry> get entries => $_getList(0);
}

class AnswerSurveyRequest extends $pb.GeneratedMessage {
  factory AnswerSurveyRequest({
    $core.String? postId,
    $core.bool? answer,
    $core.int? latencyMs,
  }) {
    final result = AnswerSurveyRequest._();
    if (postId != null) result.postId = postId;
    if (answer != null) result.answer = answer;
    if (latencyMs != null) result.latencyMs = latencyMs;
    return result;
  }

  AnswerSurveyRequest._();

  factory AnswerSurveyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerSurveyRequest()..mergeFromBuffer(data, registry);
  factory AnswerSurveyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerSurveyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AnswerSurveyRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: AnswerSurveyRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..aOB(2, _omitFieldNames ? '' : 'answer')
    ..aI(3, _omitFieldNames ? '' : 'latencyMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerSurveyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerSurveyRequest copyWith(void Function(AnswerSurveyRequest) updates) =>
      super.copyWith((message) => updates(message as AnswerSurveyRequest))
          as AnswerSurveyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use AnswerSurveyRequest() / AnswerSurveyRequest.new instead')
  static AnswerSurveyRequest create() => AnswerSurveyRequest._();
  static $pb.GeneratedMessage $_createMessage() => AnswerSurveyRequest._();
  @$core.override
  AnswerSurveyRequest createEmptyInstance() => AnswerSurveyRequest._();
  @$core.pragma('dart2js:noInline')
  static AnswerSurveyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AnswerSurveyRequest>(
          AnswerSurveyRequest.$_createMessage);
  static AnswerSurveyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get answer => $_getBF(1);
  @$pb.TagNumber(2)
  set answer($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAnswer() => $_has(1);
  @$pb.TagNumber(2)
  void clearAnswer() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get latencyMs => $_getIZ(2);
  @$pb.TagNumber(3)
  set latencyMs($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLatencyMs() => $_has(2);
  @$pb.TagNumber(3)
  void clearLatencyMs() => $_clearField(3);
}

class AnswerSurveyResponse extends $pb.GeneratedMessage {
  factory AnswerSurveyResponse() => AnswerSurveyResponse._();

  AnswerSurveyResponse._();

  factory AnswerSurveyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerSurveyResponse()..mergeFromBuffer(data, registry);
  factory AnswerSurveyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AnswerSurveyResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AnswerSurveyResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: AnswerSurveyResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerSurveyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AnswerSurveyResponse copyWith(void Function(AnswerSurveyResponse) updates) =>
      super.copyWith((message) => updates(message as AnswerSurveyResponse))
          as AnswerSurveyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AnswerSurveyResponse() / AnswerSurveyResponse.new instead')
  static AnswerSurveyResponse create() => AnswerSurveyResponse._();
  static $pb.GeneratedMessage $_createMessage() => AnswerSurveyResponse._();
  @$core.override
  AnswerSurveyResponse createEmptyInstance() => AnswerSurveyResponse._();
  @$core.pragma('dart2js:noInline')
  static AnswerSurveyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AnswerSurveyResponse>(
          AnswerSurveyResponse.$_createMessage);
  static AnswerSurveyResponse? _defaultInstance;
}

class RecordViewsRequest extends $pb.GeneratedMessage {
  factory RecordViewsRequest({
    $core.Iterable<$core.String>? postIds,
  }) {
    final result = RecordViewsRequest._();
    if (postIds != null) result.postIds.addAll(postIds);
    return result;
  }

  RecordViewsRequest._();

  factory RecordViewsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordViewsRequest()..mergeFromBuffer(data, registry);
  factory RecordViewsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordViewsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordViewsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: RecordViewsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'postIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordViewsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordViewsRequest copyWith(void Function(RecordViewsRequest) updates) =>
      super.copyWith((message) => updates(message as RecordViewsRequest))
          as RecordViewsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RecordViewsRequest() / RecordViewsRequest.new instead')
  static RecordViewsRequest create() => RecordViewsRequest._();
  static $pb.GeneratedMessage $_createMessage() => RecordViewsRequest._();
  @$core.override
  RecordViewsRequest createEmptyInstance() => RecordViewsRequest._();
  @$core.pragma('dart2js:noInline')
  static RecordViewsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordViewsRequest>(
          RecordViewsRequest.$_createMessage);
  static RecordViewsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get postIds => $_getList(0);
}

class RecordViewsResponse extends $pb.GeneratedMessage {
  factory RecordViewsResponse({
    $core.int? recorded,
  }) {
    final result = RecordViewsResponse._();
    if (recorded != null) result.recorded = recorded;
    return result;
  }

  RecordViewsResponse._();

  factory RecordViewsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordViewsResponse()..mergeFromBuffer(data, registry);
  factory RecordViewsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordViewsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordViewsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: RecordViewsResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'recorded')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordViewsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordViewsResponse copyWith(void Function(RecordViewsResponse) updates) =>
      super.copyWith((message) => updates(message as RecordViewsResponse))
          as RecordViewsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use RecordViewsResponse() / RecordViewsResponse.new instead')
  static RecordViewsResponse create() => RecordViewsResponse._();
  static $pb.GeneratedMessage $_createMessage() => RecordViewsResponse._();
  @$core.override
  RecordViewsResponse createEmptyInstance() => RecordViewsResponse._();
  @$core.pragma('dart2js:noInline')
  static RecordViewsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecordViewsResponse>(
          RecordViewsResponse.$_createMessage);
  static RecordViewsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get recorded => $_getIZ(0);
  @$pb.TagNumber(1)
  set recorded($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRecorded() => $_has(0);
  @$pb.TagNumber(1)
  void clearRecorded() => $_clearField(1);
}

class PostInsightsRequest extends $pb.GeneratedMessage {
  factory PostInsightsRequest({
    $core.String? postId,
  }) {
    final result = PostInsightsRequest._();
    if (postId != null) result.postId = postId;
    return result;
  }

  PostInsightsRequest._();

  factory PostInsightsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostInsightsRequest()..mergeFromBuffer(data, registry);
  factory PostInsightsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostInsightsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PostInsightsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PostInsightsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostInsightsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostInsightsRequest copyWith(void Function(PostInsightsRequest) updates) =>
      super.copyWith((message) => updates(message as PostInsightsRequest))
          as PostInsightsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use PostInsightsRequest() / PostInsightsRequest.new instead')
  static PostInsightsRequest create() => PostInsightsRequest._();
  static $pb.GeneratedMessage $_createMessage() => PostInsightsRequest._();
  @$core.override
  PostInsightsRequest createEmptyInstance() => PostInsightsRequest._();
  @$core.pragma('dart2js:noInline')
  static PostInsightsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PostInsightsRequest>(
          PostInsightsRequest.$_createMessage);
  static PostInsightsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);
}

class PostInsightsResponse_Row extends $pb.GeneratedMessage {
  factory PostInsightsResponse_Row({
    $core.String? dimension,
    $core.String? label,
    $core.int? ticks,
    $core.int? crosses,
    $core.double? weightedRate,
    $core.int? views,
    $core.int? commenters,
  }) {
    final result = PostInsightsResponse_Row._();
    if (dimension != null) result.dimension = dimension;
    if (label != null) result.label = label;
    if (ticks != null) result.ticks = ticks;
    if (crosses != null) result.crosses = crosses;
    if (weightedRate != null) result.weightedRate = weightedRate;
    if (views != null) result.views = views;
    if (commenters != null) result.commenters = commenters;
    return result;
  }

  PostInsightsResponse_Row._();

  factory PostInsightsResponse_Row.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostInsightsResponse_Row()..mergeFromBuffer(data, registry);
  factory PostInsightsResponse_Row.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostInsightsResponse_Row()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PostInsightsResponse.Row',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PostInsightsResponse_Row.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'dimension')
    ..aOS(2, _omitFieldNames ? '' : 'label')
    ..aI(3, _omitFieldNames ? '' : 'ticks')
    ..aI(4, _omitFieldNames ? '' : 'crosses')
    ..aD(5, _omitFieldNames ? '' : 'weightedRate')
    ..aI(6, _omitFieldNames ? '' : 'views')
    ..aI(7, _omitFieldNames ? '' : 'commenters')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostInsightsResponse_Row clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostInsightsResponse_Row copyWith(
          void Function(PostInsightsResponse_Row) updates) =>
      super.copyWith((message) => updates(message as PostInsightsResponse_Row))
          as PostInsightsResponse_Row;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PostInsightsResponse_Row() / PostInsightsResponse_Row.new instead')
  static PostInsightsResponse_Row create() => PostInsightsResponse_Row._();
  static $pb.GeneratedMessage $_createMessage() => PostInsightsResponse_Row._();
  @$core.override
  PostInsightsResponse_Row createEmptyInstance() =>
      PostInsightsResponse_Row._();
  @$core.pragma('dart2js:noInline')
  static PostInsightsResponse_Row getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PostInsightsResponse_Row>(
          PostInsightsResponse_Row.$_createMessage);
  static PostInsightsResponse_Row? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get dimension => $_getSZ(0);
  @$pb.TagNumber(1)
  set dimension($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDimension() => $_has(0);
  @$pb.TagNumber(1)
  void clearDimension() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get label => $_getSZ(1);
  @$pb.TagNumber(2)
  set label($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLabel() => $_has(1);
  @$pb.TagNumber(2)
  void clearLabel() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get ticks => $_getIZ(2);
  @$pb.TagNumber(3)
  set ticks($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTicks() => $_has(2);
  @$pb.TagNumber(3)
  void clearTicks() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get crosses => $_getIZ(3);
  @$pb.TagNumber(4)
  set crosses($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCrosses() => $_has(3);
  @$pb.TagNumber(4)
  void clearCrosses() => $_clearField(4);

  /// -1 when nobody answered.
  @$pb.TagNumber(5)
  $core.double get weightedRate => $_getN(4);
  @$pb.TagNumber(5)
  set weightedRate($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasWeightedRate() => $_has(4);
  @$pb.TagNumber(5)
  void clearWeightedRate() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get views => $_getIZ(5);
  @$pb.TagNumber(6)
  set views($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasViews() => $_has(5);
  @$pb.TagNumber(6)
  void clearViews() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get commenters => $_getIZ(6);
  @$pb.TagNumber(7)
  set commenters($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCommenters() => $_has(6);
  @$pb.TagNumber(7)
  void clearCommenters() => $_clearField(7);
}

class PostInsightsResponse extends $pb.GeneratedMessage {
  factory PostInsightsResponse({
    $core.Iterable<PostInsightsResponse_Row>? rows,
  }) {
    final result = PostInsightsResponse._();
    if (rows != null) result.rows.addAll(rows);
    return result;
  }

  PostInsightsResponse._();

  factory PostInsightsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostInsightsResponse()..mergeFromBuffer(data, registry);
  factory PostInsightsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostInsightsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PostInsightsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PostInsightsResponse.$_createMessage)
    ..pPM<PostInsightsResponse_Row>(1, _omitFieldNames ? '' : 'rows',
        subBuilder: PostInsightsResponse_Row.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostInsightsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostInsightsResponse copyWith(void Function(PostInsightsResponse) updates) =>
      super.copyWith((message) => updates(message as PostInsightsResponse))
          as PostInsightsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PostInsightsResponse() / PostInsightsResponse.new instead')
  static PostInsightsResponse create() => PostInsightsResponse._();
  static $pb.GeneratedMessage $_createMessage() => PostInsightsResponse._();
  @$core.override
  PostInsightsResponse createEmptyInstance() => PostInsightsResponse._();
  @$core.pragma('dart2js:noInline')
  static PostInsightsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PostInsightsResponse>(
          PostInsightsResponse.$_createMessage);
  static PostInsightsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<PostInsightsResponse_Row> get rows => $_getList(0);
}

class FeedPageRequest extends $pb.GeneratedMessage {
  factory FeedPageRequest({
    $core.String? audience,
    $core.String? filter,
    $core.String? cursor,
    $core.int? limit,
    $core.bool? withCards,
  }) {
    final result = FeedPageRequest._();
    if (audience != null) result.audience = audience;
    if (filter != null) result.filter = filter;
    if (cursor != null) result.cursor = cursor;
    if (limit != null) result.limit = limit;
    if (withCards != null) result.withCards = withCards;
    return result;
  }

  FeedPageRequest._();

  factory FeedPageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FeedPageRequest()..mergeFromBuffer(data, registry);
  factory FeedPageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FeedPageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FeedPageRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: FeedPageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'audience')
    ..aOS(2, _omitFieldNames ? '' : 'filter')
    ..aOS(3, _omitFieldNames ? '' : 'cursor')
    ..aI(4, _omitFieldNames ? '' : 'limit')
    ..aOB(5, _omitFieldNames ? '' : 'withCards')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FeedPageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FeedPageRequest copyWith(void Function(FeedPageRequest) updates) =>
      super.copyWith((message) => updates(message as FeedPageRequest))
          as FeedPageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FeedPageRequest() / FeedPageRequest.new instead')
  static FeedPageRequest create() => FeedPageRequest._();
  static $pb.GeneratedMessage $_createMessage() => FeedPageRequest._();
  @$core.override
  FeedPageRequest createEmptyInstance() => FeedPageRequest._();
  @$core.pragma('dart2js:noInline')
  static FeedPageRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FeedPageRequest>(
          FeedPageRequest.$_createMessage);
  static FeedPageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get audience => $_getSZ(0);
  @$pb.TagNumber(1)
  set audience($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAudience() => $_has(0);
  @$pb.TagNumber(1)
  void clearAudience() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get filter => $_getSZ(1);
  @$pb.TagNumber(2)
  set filter($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFilter() => $_has(1);
  @$pb.TagNumber(2)
  void clearFilter() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get cursor => $_getSZ(2);
  @$pb.TagNumber(3)
  set cursor($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCursor() => $_has(2);
  @$pb.TagNumber(3)
  void clearCursor() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get limit => $_getIZ(3);
  @$pb.TagNumber(4)
  set limit($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLimit() => $_has(3);
  @$pb.TagNumber(4)
  void clearLimit() => $_clearField(4);

  /// Also return the cards for the page (one call for the feed's data).
  @$pb.TagNumber(5)
  $core.bool get withCards => $_getBF(4);
  @$pb.TagNumber(5)
  set withCards($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasWithCards() => $_has(4);
  @$pb.TagNumber(5)
  void clearWithCards() => $_clearField(5);
}

class FeedPageResponse_Item extends $pb.GeneratedMessage {
  factory FeedPageResponse_Item({
    $core.String? postId,
    $core.int? rank,
  }) {
    final result = FeedPageResponse_Item._();
    if (postId != null) result.postId = postId;
    if (rank != null) result.rank = rank;
    return result;
  }

  FeedPageResponse_Item._();

  factory FeedPageResponse_Item.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FeedPageResponse_Item()..mergeFromBuffer(data, registry);
  factory FeedPageResponse_Item.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FeedPageResponse_Item()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FeedPageResponse.Item',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: FeedPageResponse_Item.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..aI(2, _omitFieldNames ? '' : 'rank')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FeedPageResponse_Item clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FeedPageResponse_Item copyWith(
          void Function(FeedPageResponse_Item) updates) =>
      super.copyWith((message) => updates(message as FeedPageResponse_Item))
          as FeedPageResponse_Item;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use FeedPageResponse_Item() / FeedPageResponse_Item.new instead')
  static FeedPageResponse_Item create() => FeedPageResponse_Item._();
  static $pb.GeneratedMessage $_createMessage() => FeedPageResponse_Item._();
  @$core.override
  FeedPageResponse_Item createEmptyInstance() => FeedPageResponse_Item._();
  @$core.pragma('dart2js:noInline')
  static FeedPageResponse_Item getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FeedPageResponse_Item>(
          FeedPageResponse_Item.$_createMessage);
  static FeedPageResponse_Item? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get rank => $_getIZ(1);
  @$pb.TagNumber(2)
  set rank($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRank() => $_has(1);
  @$pb.TagNumber(2)
  void clearRank() => $_clearField(2);
}

class FeedPageResponse extends $pb.GeneratedMessage {
  factory FeedPageResponse({
    $core.Iterable<FeedPageResponse_Item>? items,
    $core.String? nextCursor,
    $core.Iterable<PostCard>? cards,
  }) {
    final result = FeedPageResponse._();
    if (items != null) result.items.addAll(items);
    if (nextCursor != null) result.nextCursor = nextCursor;
    if (cards != null) result.cards.addAll(cards);
    return result;
  }

  FeedPageResponse._();

  factory FeedPageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FeedPageResponse()..mergeFromBuffer(data, registry);
  factory FeedPageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FeedPageResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FeedPageResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: FeedPageResponse.$_createMessage)
    ..pPM<FeedPageResponse_Item>(1, _omitFieldNames ? '' : 'items',
        subBuilder: FeedPageResponse_Item.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'nextCursor')
    ..pPM<PostCard>(3, _omitFieldNames ? '' : 'cards',
        subBuilder: PostCard.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FeedPageResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FeedPageResponse copyWith(void Function(FeedPageResponse) updates) =>
      super.copyWith((message) => updates(message as FeedPageResponse))
          as FeedPageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FeedPageResponse() / FeedPageResponse.new instead')
  static FeedPageResponse create() => FeedPageResponse._();
  static $pb.GeneratedMessage $_createMessage() => FeedPageResponse._();
  @$core.override
  FeedPageResponse createEmptyInstance() => FeedPageResponse._();
  @$core.pragma('dart2js:noInline')
  static FeedPageResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FeedPageResponse>(
          FeedPageResponse.$_createMessage);
  static FeedPageResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<FeedPageResponse_Item> get items => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get nextCursor => $_getSZ(1);
  @$pb.TagNumber(2)
  set nextCursor($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNextCursor() => $_has(1);
  @$pb.TagNumber(2)
  void clearNextCursor() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<PostCard> get cards => $_getList(2);
}

class VisiblePostsRequest extends $pb.GeneratedMessage {
  factory VisiblePostsRequest({
    $core.String? viewerId,
    $core.Iterable<$core.String>? postIds,
  }) {
    final result = VisiblePostsRequest._();
    if (viewerId != null) result.viewerId = viewerId;
    if (postIds != null) result.postIds.addAll(postIds);
    return result;
  }

  VisiblePostsRequest._();

  factory VisiblePostsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VisiblePostsRequest()..mergeFromBuffer(data, registry);
  factory VisiblePostsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VisiblePostsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VisiblePostsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: VisiblePostsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'viewerId')
    ..pPS(2, _omitFieldNames ? '' : 'postIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VisiblePostsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VisiblePostsRequest copyWith(void Function(VisiblePostsRequest) updates) =>
      super.copyWith((message) => updates(message as VisiblePostsRequest))
          as VisiblePostsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use VisiblePostsRequest() / VisiblePostsRequest.new instead')
  static VisiblePostsRequest create() => VisiblePostsRequest._();
  static $pb.GeneratedMessage $_createMessage() => VisiblePostsRequest._();
  @$core.override
  VisiblePostsRequest createEmptyInstance() => VisiblePostsRequest._();
  @$core.pragma('dart2js:noInline')
  static VisiblePostsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VisiblePostsRequest>(
          VisiblePostsRequest.$_createMessage);
  static VisiblePostsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get viewerId => $_getSZ(0);
  @$pb.TagNumber(1)
  set viewerId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasViewerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearViewerId() => $_clearField(1);

  /// At most 100.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get postIds => $_getList(1);
}

class LinkPreviewsRequest extends $pb.GeneratedMessage {
  factory LinkPreviewsRequest({
    $core.Iterable<$core.String>? urls,
  }) {
    final result = LinkPreviewsRequest._();
    if (urls != null) result.urls.addAll(urls);
    return result;
  }

  LinkPreviewsRequest._();

  factory LinkPreviewsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LinkPreviewsRequest()..mergeFromBuffer(data, registry);
  factory LinkPreviewsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LinkPreviewsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LinkPreviewsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: LinkPreviewsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'urls')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LinkPreviewsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LinkPreviewsRequest copyWith(void Function(LinkPreviewsRequest) updates) =>
      super.copyWith((message) => updates(message as LinkPreviewsRequest))
          as LinkPreviewsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use LinkPreviewsRequest() / LinkPreviewsRequest.new instead')
  static LinkPreviewsRequest create() => LinkPreviewsRequest._();
  static $pb.GeneratedMessage $_createMessage() => LinkPreviewsRequest._();
  @$core.override
  LinkPreviewsRequest createEmptyInstance() => LinkPreviewsRequest._();
  @$core.pragma('dart2js:noInline')
  static LinkPreviewsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LinkPreviewsRequest>(
          LinkPreviewsRequest.$_createMessage);
  static LinkPreviewsRequest? _defaultInstance;

  /// At most 100.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get urls => $_getList(0);
}

class LinkPreviewsResponse_Preview extends $pb.GeneratedMessage {
  factory LinkPreviewsResponse_Preview({
    $core.String? url,
    $core.String? title,
    $core.String? description,
    $core.String? imageUrl,
    $core.String? siteName,
  }) {
    final result = LinkPreviewsResponse_Preview._();
    if (url != null) result.url = url;
    if (title != null) result.title = title;
    if (description != null) result.description = description;
    if (imageUrl != null) result.imageUrl = imageUrl;
    if (siteName != null) result.siteName = siteName;
    return result;
  }

  LinkPreviewsResponse_Preview._();

  factory LinkPreviewsResponse_Preview.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LinkPreviewsResponse_Preview()..mergeFromBuffer(data, registry);
  factory LinkPreviewsResponse_Preview.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LinkPreviewsResponse_Preview()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LinkPreviewsResponse.Preview',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: LinkPreviewsResponse_Preview.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'url')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..aOS(4, _omitFieldNames ? '' : 'imageUrl')
    ..aOS(5, _omitFieldNames ? '' : 'siteName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LinkPreviewsResponse_Preview clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LinkPreviewsResponse_Preview copyWith(
          void Function(LinkPreviewsResponse_Preview) updates) =>
      super.copyWith(
              (message) => updates(message as LinkPreviewsResponse_Preview))
          as LinkPreviewsResponse_Preview;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LinkPreviewsResponse_Preview() / LinkPreviewsResponse_Preview.new instead')
  static LinkPreviewsResponse_Preview create() =>
      LinkPreviewsResponse_Preview._();
  static $pb.GeneratedMessage $_createMessage() =>
      LinkPreviewsResponse_Preview._();
  @$core.override
  LinkPreviewsResponse_Preview createEmptyInstance() =>
      LinkPreviewsResponse_Preview._();
  @$core.pragma('dart2js:noInline')
  static LinkPreviewsResponse_Preview getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LinkPreviewsResponse_Preview>(
          LinkPreviewsResponse_Preview.$_createMessage);
  static LinkPreviewsResponse_Preview? _defaultInstance;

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
  $core.String get imageUrl => $_getSZ(3);
  @$pb.TagNumber(4)
  set imageUrl($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasImageUrl() => $_has(3);
  @$pb.TagNumber(4)
  void clearImageUrl() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get siteName => $_getSZ(4);
  @$pb.TagNumber(5)
  set siteName($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSiteName() => $_has(4);
  @$pb.TagNumber(5)
  void clearSiteName() => $_clearField(5);
}

class LinkPreviewsResponse extends $pb.GeneratedMessage {
  factory LinkPreviewsResponse({
    $core.Iterable<LinkPreviewsResponse_Preview>? previews,
  }) {
    final result = LinkPreviewsResponse._();
    if (previews != null) result.previews.addAll(previews);
    return result;
  }

  LinkPreviewsResponse._();

  factory LinkPreviewsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LinkPreviewsResponse()..mergeFromBuffer(data, registry);
  factory LinkPreviewsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LinkPreviewsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LinkPreviewsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: LinkPreviewsResponse.$_createMessage)
    ..pPM<LinkPreviewsResponse_Preview>(1, _omitFieldNames ? '' : 'previews',
        subBuilder: LinkPreviewsResponse_Preview.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LinkPreviewsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LinkPreviewsResponse copyWith(void Function(LinkPreviewsResponse) updates) =>
      super.copyWith((message) => updates(message as LinkPreviewsResponse))
          as LinkPreviewsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LinkPreviewsResponse() / LinkPreviewsResponse.new instead')
  static LinkPreviewsResponse create() => LinkPreviewsResponse._();
  static $pb.GeneratedMessage $_createMessage() => LinkPreviewsResponse._();
  @$core.override
  LinkPreviewsResponse createEmptyInstance() => LinkPreviewsResponse._();
  @$core.pragma('dart2js:noInline')
  static LinkPreviewsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LinkPreviewsResponse>(
          LinkPreviewsResponse.$_createMessage);
  static LinkPreviewsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<LinkPreviewsResponse_Preview> get previews => $_getList(0);
}

class QueueLinkPreviewsRequest extends $pb.GeneratedMessage {
  factory QueueLinkPreviewsRequest({
    $core.Iterable<$core.String>? urls,
  }) {
    final result = QueueLinkPreviewsRequest._();
    if (urls != null) result.urls.addAll(urls);
    return result;
  }

  QueueLinkPreviewsRequest._();

  factory QueueLinkPreviewsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      QueueLinkPreviewsRequest()..mergeFromBuffer(data, registry);
  factory QueueLinkPreviewsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      QueueLinkPreviewsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'QueueLinkPreviewsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: QueueLinkPreviewsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'urls')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QueueLinkPreviewsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QueueLinkPreviewsRequest copyWith(
          void Function(QueueLinkPreviewsRequest) updates) =>
      super.copyWith((message) => updates(message as QueueLinkPreviewsRequest))
          as QueueLinkPreviewsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use QueueLinkPreviewsRequest() / QueueLinkPreviewsRequest.new instead')
  static QueueLinkPreviewsRequest create() => QueueLinkPreviewsRequest._();
  static $pb.GeneratedMessage $_createMessage() => QueueLinkPreviewsRequest._();
  @$core.override
  QueueLinkPreviewsRequest createEmptyInstance() =>
      QueueLinkPreviewsRequest._();
  @$core.pragma('dart2js:noInline')
  static QueueLinkPreviewsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<QueueLinkPreviewsRequest>(
          QueueLinkPreviewsRequest.$_createMessage);
  static QueueLinkPreviewsRequest? _defaultInstance;

  /// At most 10.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get urls => $_getList(0);
}

class QueueLinkPreviewsResponse extends $pb.GeneratedMessage {
  factory QueueLinkPreviewsResponse() => QueueLinkPreviewsResponse._();

  QueueLinkPreviewsResponse._();

  factory QueueLinkPreviewsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      QueueLinkPreviewsResponse()..mergeFromBuffer(data, registry);
  factory QueueLinkPreviewsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      QueueLinkPreviewsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'QueueLinkPreviewsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: QueueLinkPreviewsResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QueueLinkPreviewsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QueueLinkPreviewsResponse copyWith(
          void Function(QueueLinkPreviewsResponse) updates) =>
      super.copyWith((message) => updates(message as QueueLinkPreviewsResponse))
          as QueueLinkPreviewsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use QueueLinkPreviewsResponse() / QueueLinkPreviewsResponse.new instead')
  static QueueLinkPreviewsResponse create() => QueueLinkPreviewsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      QueueLinkPreviewsResponse._();
  @$core.override
  QueueLinkPreviewsResponse createEmptyInstance() =>
      QueueLinkPreviewsResponse._();
  @$core.pragma('dart2js:noInline')
  static QueueLinkPreviewsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<QueueLinkPreviewsResponse>(
          QueueLinkPreviewsResponse.$_createMessage);
  static QueueLinkPreviewsResponse? _defaultInstance;
}

class CanListenFeedRequest extends $pb.GeneratedMessage {
  factory CanListenFeedRequest({
    $core.String? userId,
    $core.String? feedId,
  }) {
    final result = CanListenFeedRequest._();
    if (userId != null) result.userId = userId;
    if (feedId != null) result.feedId = feedId;
    return result;
  }

  CanListenFeedRequest._();

  factory CanListenFeedRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CanListenFeedRequest()..mergeFromBuffer(data, registry);
  factory CanListenFeedRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CanListenFeedRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CanListenFeedRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: CanListenFeedRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'feedId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CanListenFeedRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CanListenFeedRequest copyWith(void Function(CanListenFeedRequest) updates) =>
      super.copyWith((message) => updates(message as CanListenFeedRequest))
          as CanListenFeedRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CanListenFeedRequest() / CanListenFeedRequest.new instead')
  static CanListenFeedRequest create() => CanListenFeedRequest._();
  static $pb.GeneratedMessage $_createMessage() => CanListenFeedRequest._();
  @$core.override
  CanListenFeedRequest createEmptyInstance() => CanListenFeedRequest._();
  @$core.pragma('dart2js:noInline')
  static CanListenFeedRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CanListenFeedRequest>(
          CanListenFeedRequest.$_createMessage);
  static CanListenFeedRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get feedId => $_getSZ(1);
  @$pb.TagNumber(2)
  set feedId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFeedId() => $_has(1);
  @$pb.TagNumber(2)
  void clearFeedId() => $_clearField(2);
}

class CanListenFeedResponse extends $pb.GeneratedMessage {
  factory CanListenFeedResponse({
    $core.bool? allowed,
  }) {
    final result = CanListenFeedResponse._();
    if (allowed != null) result.allowed = allowed;
    return result;
  }

  CanListenFeedResponse._();

  factory CanListenFeedResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CanListenFeedResponse()..mergeFromBuffer(data, registry);
  factory CanListenFeedResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CanListenFeedResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CanListenFeedResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: CanListenFeedResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'allowed')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CanListenFeedResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CanListenFeedResponse copyWith(
          void Function(CanListenFeedResponse) updates) =>
      super.copyWith((message) => updates(message as CanListenFeedResponse))
          as CanListenFeedResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CanListenFeedResponse() / CanListenFeedResponse.new instead')
  static CanListenFeedResponse create() => CanListenFeedResponse._();
  static $pb.GeneratedMessage $_createMessage() => CanListenFeedResponse._();
  @$core.override
  CanListenFeedResponse createEmptyInstance() => CanListenFeedResponse._();
  @$core.pragma('dart2js:noInline')
  static CanListenFeedResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CanListenFeedResponse>(
          CanListenFeedResponse.$_createMessage);
  static CanListenFeedResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get allowed => $_getBF(0);
  @$pb.TagNumber(1)
  set allowed($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAllowed() => $_has(0);
  @$pb.TagNumber(1)
  void clearAllowed() => $_clearField(1);
}

class VisiblePostsResponse_Entry extends $pb.GeneratedMessage {
  factory VisiblePostsResponse_Entry({
    $core.String? postId,
    $core.String? authorId,
    $core.bool? visible,
  }) {
    final result = VisiblePostsResponse_Entry._();
    if (postId != null) result.postId = postId;
    if (authorId != null) result.authorId = authorId;
    if (visible != null) result.visible = visible;
    return result;
  }

  VisiblePostsResponse_Entry._();

  factory VisiblePostsResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VisiblePostsResponse_Entry()..mergeFromBuffer(data, registry);
  factory VisiblePostsResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VisiblePostsResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VisiblePostsResponse.Entry',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: VisiblePostsResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..aOS(2, _omitFieldNames ? '' : 'authorId')
    ..aOB(3, _omitFieldNames ? '' : 'visible')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VisiblePostsResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VisiblePostsResponse_Entry copyWith(
          void Function(VisiblePostsResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as VisiblePostsResponse_Entry))
          as VisiblePostsResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VisiblePostsResponse_Entry() / VisiblePostsResponse_Entry.new instead')
  static VisiblePostsResponse_Entry create() => VisiblePostsResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      VisiblePostsResponse_Entry._();
  @$core.override
  VisiblePostsResponse_Entry createEmptyInstance() =>
      VisiblePostsResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static VisiblePostsResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VisiblePostsResponse_Entry>(
          VisiblePostsResponse_Entry.$_createMessage);
  static VisiblePostsResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get authorId => $_getSZ(1);
  @$pb.TagNumber(2)
  set authorId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAuthorId() => $_has(1);
  @$pb.TagNumber(2)
  void clearAuthorId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get visible => $_getBF(2);
  @$pb.TagNumber(3)
  set visible($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasVisible() => $_has(2);
  @$pb.TagNumber(3)
  void clearVisible() => $_clearField(3);
}

class VisiblePostsResponse extends $pb.GeneratedMessage {
  factory VisiblePostsResponse({
    $core.Iterable<VisiblePostsResponse_Entry>? posts,
  }) {
    final result = VisiblePostsResponse._();
    if (posts != null) result.posts.addAll(posts);
    return result;
  }

  VisiblePostsResponse._();

  factory VisiblePostsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VisiblePostsResponse()..mergeFromBuffer(data, registry);
  factory VisiblePostsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VisiblePostsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VisiblePostsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: VisiblePostsResponse.$_createMessage)
    ..pPM<VisiblePostsResponse_Entry>(1, _omitFieldNames ? '' : 'posts',
        subBuilder: VisiblePostsResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VisiblePostsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VisiblePostsResponse copyWith(void Function(VisiblePostsResponse) updates) =>
      super.copyWith((message) => updates(message as VisiblePostsResponse))
          as VisiblePostsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VisiblePostsResponse() / VisiblePostsResponse.new instead')
  static VisiblePostsResponse create() => VisiblePostsResponse._();
  static $pb.GeneratedMessage $_createMessage() => VisiblePostsResponse._();
  @$core.override
  VisiblePostsResponse createEmptyInstance() => VisiblePostsResponse._();
  @$core.pragma('dart2js:noInline')
  static VisiblePostsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VisiblePostsResponse>(
          VisiblePostsResponse.$_createMessage);
  static VisiblePostsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<VisiblePostsResponse_Entry> get posts => $_getList(0);
}

class CommentExcerptsRequest extends $pb.GeneratedMessage {
  factory CommentExcerptsRequest({
    $core.Iterable<$core.String>? commentIds,
  }) {
    final result = CommentExcerptsRequest._();
    if (commentIds != null) result.commentIds.addAll(commentIds);
    return result;
  }

  CommentExcerptsRequest._();

  factory CommentExcerptsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CommentExcerptsRequest()..mergeFromBuffer(data, registry);
  factory CommentExcerptsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CommentExcerptsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CommentExcerptsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: CommentExcerptsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'commentIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CommentExcerptsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CommentExcerptsRequest copyWith(
          void Function(CommentExcerptsRequest) updates) =>
      super.copyWith((message) => updates(message as CommentExcerptsRequest))
          as CommentExcerptsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CommentExcerptsRequest() / CommentExcerptsRequest.new instead')
  static CommentExcerptsRequest create() => CommentExcerptsRequest._();
  static $pb.GeneratedMessage $_createMessage() => CommentExcerptsRequest._();
  @$core.override
  CommentExcerptsRequest createEmptyInstance() => CommentExcerptsRequest._();
  @$core.pragma('dart2js:noInline')
  static CommentExcerptsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CommentExcerptsRequest>(
          CommentExcerptsRequest.$_createMessage);
  static CommentExcerptsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get commentIds => $_getList(0);
}

class CommentExcerptsResponse_Entry extends $pb.GeneratedMessage {
  factory CommentExcerptsResponse_Entry({
    $core.String? commentId,
    $core.String? postId,
    $core.String? excerpt,
  }) {
    final result = CommentExcerptsResponse_Entry._();
    if (commentId != null) result.commentId = commentId;
    if (postId != null) result.postId = postId;
    if (excerpt != null) result.excerpt = excerpt;
    return result;
  }

  CommentExcerptsResponse_Entry._();

  factory CommentExcerptsResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CommentExcerptsResponse_Entry()..mergeFromBuffer(data, registry);
  factory CommentExcerptsResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CommentExcerptsResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CommentExcerptsResponse.Entry',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: CommentExcerptsResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'commentId')
    ..aOS(2, _omitFieldNames ? '' : 'postId')
    ..aOS(3, _omitFieldNames ? '' : 'excerpt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CommentExcerptsResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CommentExcerptsResponse_Entry copyWith(
          void Function(CommentExcerptsResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as CommentExcerptsResponse_Entry))
          as CommentExcerptsResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CommentExcerptsResponse_Entry() / CommentExcerptsResponse_Entry.new instead')
  static CommentExcerptsResponse_Entry create() =>
      CommentExcerptsResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      CommentExcerptsResponse_Entry._();
  @$core.override
  CommentExcerptsResponse_Entry createEmptyInstance() =>
      CommentExcerptsResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static CommentExcerptsResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CommentExcerptsResponse_Entry>(
          CommentExcerptsResponse_Entry.$_createMessage);
  static CommentExcerptsResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get commentId => $_getSZ(0);
  @$pb.TagNumber(1)
  set commentId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCommentId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCommentId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get postId => $_getSZ(1);
  @$pb.TagNumber(2)
  set postId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPostId() => $_has(1);
  @$pb.TagNumber(2)
  void clearPostId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get excerpt => $_getSZ(2);
  @$pb.TagNumber(3)
  set excerpt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasExcerpt() => $_has(2);
  @$pb.TagNumber(3)
  void clearExcerpt() => $_clearField(3);
}

class CommentExcerptsResponse extends $pb.GeneratedMessage {
  factory CommentExcerptsResponse({
    $core.Iterable<CommentExcerptsResponse_Entry>? comments,
  }) {
    final result = CommentExcerptsResponse._();
    if (comments != null) result.comments.addAll(comments);
    return result;
  }

  CommentExcerptsResponse._();

  factory CommentExcerptsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CommentExcerptsResponse()..mergeFromBuffer(data, registry);
  factory CommentExcerptsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CommentExcerptsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CommentExcerptsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: CommentExcerptsResponse.$_createMessage)
    ..pPM<CommentExcerptsResponse_Entry>(1, _omitFieldNames ? '' : 'comments',
        subBuilder: CommentExcerptsResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CommentExcerptsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CommentExcerptsResponse copyWith(
          void Function(CommentExcerptsResponse) updates) =>
      super.copyWith((message) => updates(message as CommentExcerptsResponse))
          as CommentExcerptsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CommentExcerptsResponse() / CommentExcerptsResponse.new instead')
  static CommentExcerptsResponse create() => CommentExcerptsResponse._();
  static $pb.GeneratedMessage $_createMessage() => CommentExcerptsResponse._();
  @$core.override
  CommentExcerptsResponse createEmptyInstance() => CommentExcerptsResponse._();
  @$core.pragma('dart2js:noInline')
  static CommentExcerptsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CommentExcerptsResponse>(
          CommentExcerptsResponse.$_createMessage);
  static CommentExcerptsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<CommentExcerptsResponse_Entry> get comments => $_getList(0);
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
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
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

  /// post | comment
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
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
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
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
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
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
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

class PostUniversityAnnouncementRequest extends $pb.GeneratedMessage {
  factory PostUniversityAnnouncementRequest({
    $core.String? authorId,
    $core.String? universityId,
    $core.String? body,
    $core.String? category,
    $core.int? expiresDays,
    $core.int? pinDays,
    $core.Iterable<$core.String>? departmentIds,
    $core.Iterable<$core.int>? batches,
  }) {
    final result = PostUniversityAnnouncementRequest._();
    if (authorId != null) result.authorId = authorId;
    if (universityId != null) result.universityId = universityId;
    if (body != null) result.body = body;
    if (category != null) result.category = category;
    if (expiresDays != null) result.expiresDays = expiresDays;
    if (pinDays != null) result.pinDays = pinDays;
    if (departmentIds != null) result.departmentIds.addAll(departmentIds);
    if (batches != null) result.batches.addAll(batches);
    return result;
  }

  PostUniversityAnnouncementRequest._();

  factory PostUniversityAnnouncementRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostUniversityAnnouncementRequest()..mergeFromBuffer(data, registry);
  factory PostUniversityAnnouncementRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostUniversityAnnouncementRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PostUniversityAnnouncementRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PostUniversityAnnouncementRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'authorId')
    ..aOS(2, _omitFieldNames ? '' : 'universityId')
    ..aOS(3, _omitFieldNames ? '' : 'body')
    ..aOS(4, _omitFieldNames ? '' : 'category')
    ..aI(5, _omitFieldNames ? '' : 'expiresDays')
    ..aI(6, _omitFieldNames ? '' : 'pinDays')
    ..pPS(7, _omitFieldNames ? '' : 'departmentIds')
    ..p<$core.int>(8, _omitFieldNames ? '' : 'batches', $pb.PbFieldType.K3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostUniversityAnnouncementRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostUniversityAnnouncementRequest copyWith(
          void Function(PostUniversityAnnouncementRequest) updates) =>
      super.copyWith((message) =>
              updates(message as PostUniversityAnnouncementRequest))
          as PostUniversityAnnouncementRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PostUniversityAnnouncementRequest() / PostUniversityAnnouncementRequest.new instead')
  static PostUniversityAnnouncementRequest create() =>
      PostUniversityAnnouncementRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      PostUniversityAnnouncementRequest._();
  @$core.override
  PostUniversityAnnouncementRequest createEmptyInstance() =>
      PostUniversityAnnouncementRequest._();
  @$core.pragma('dart2js:noInline')
  static PostUniversityAnnouncementRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PostUniversityAnnouncementRequest>(
          PostUniversityAnnouncementRequest.$_createMessage);
  static PostUniversityAnnouncementRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get authorId => $_getSZ(0);
  @$pb.TagNumber(1)
  set authorId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAuthorId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAuthorId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get universityId => $_getSZ(1);
  @$pb.TagNumber(2)
  set universityId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUniversityId() => $_has(1);
  @$pb.TagNumber(2)
  void clearUniversityId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get body => $_getSZ(2);
  @$pb.TagNumber(3)
  set body($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBody() => $_has(2);
  @$pb.TagNumber(3)
  void clearBody() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get category => $_getSZ(3);
  @$pb.TagNumber(4)
  set category($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCategory() => $_has(3);
  @$pb.TagNumber(4)
  void clearCategory() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get expiresDays => $_getIZ(4);
  @$pb.TagNumber(5)
  set expiresDays($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasExpiresDays() => $_has(4);
  @$pb.TagNumber(5)
  void clearExpiresDays() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get pinDays => $_getIZ(5);
  @$pb.TagNumber(6)
  set pinDays($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPinDays() => $_has(5);
  @$pb.TagNumber(6)
  void clearPinDays() => $_clearField(6);

  @$pb.TagNumber(7)
  $pb.PbList<$core.String> get departmentIds => $_getList(6);

  @$pb.TagNumber(8)
  $pb.PbList<$core.int> get batches => $_getList(7);
}

class PostUniversityAnnouncementResponse extends $pb.GeneratedMessage {
  factory PostUniversityAnnouncementResponse({
    $core.String? postId,
  }) {
    final result = PostUniversityAnnouncementResponse._();
    if (postId != null) result.postId = postId;
    return result;
  }

  PostUniversityAnnouncementResponse._();

  factory PostUniversityAnnouncementResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostUniversityAnnouncementResponse()..mergeFromBuffer(data, registry);
  factory PostUniversityAnnouncementResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PostUniversityAnnouncementResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PostUniversityAnnouncementResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: PostUniversityAnnouncementResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'postId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostUniversityAnnouncementResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PostUniversityAnnouncementResponse copyWith(
          void Function(PostUniversityAnnouncementResponse) updates) =>
      super.copyWith((message) =>
              updates(message as PostUniversityAnnouncementResponse))
          as PostUniversityAnnouncementResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PostUniversityAnnouncementResponse() / PostUniversityAnnouncementResponse.new instead')
  static PostUniversityAnnouncementResponse create() =>
      PostUniversityAnnouncementResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      PostUniversityAnnouncementResponse._();
  @$core.override
  PostUniversityAnnouncementResponse createEmptyInstance() =>
      PostUniversityAnnouncementResponse._();
  @$core.pragma('dart2js:noInline')
  static PostUniversityAnnouncementResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PostUniversityAnnouncementResponse>(
          PostUniversityAnnouncementResponse.$_createMessage);
  static PostUniversityAnnouncementResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get postId => $_getSZ(0);
  @$pb.TagNumber(1)
  set postId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPostId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPostId() => $_clearField(1);
}

class EndUniversityAnnouncementRequest extends $pb.GeneratedMessage {
  factory EndUniversityAnnouncementRequest({
    $core.String? universityId,
    $core.String? postId,
  }) {
    final result = EndUniversityAnnouncementRequest._();
    if (universityId != null) result.universityId = universityId;
    if (postId != null) result.postId = postId;
    return result;
  }

  EndUniversityAnnouncementRequest._();

  factory EndUniversityAnnouncementRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndUniversityAnnouncementRequest()..mergeFromBuffer(data, registry);
  factory EndUniversityAnnouncementRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndUniversityAnnouncementRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EndUniversityAnnouncementRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: EndUniversityAnnouncementRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..aOS(2, _omitFieldNames ? '' : 'postId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndUniversityAnnouncementRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndUniversityAnnouncementRequest copyWith(
          void Function(EndUniversityAnnouncementRequest) updates) =>
      super.copyWith(
              (message) => updates(message as EndUniversityAnnouncementRequest))
          as EndUniversityAnnouncementRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use EndUniversityAnnouncementRequest() / EndUniversityAnnouncementRequest.new instead')
  static EndUniversityAnnouncementRequest create() =>
      EndUniversityAnnouncementRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      EndUniversityAnnouncementRequest._();
  @$core.override
  EndUniversityAnnouncementRequest createEmptyInstance() =>
      EndUniversityAnnouncementRequest._();
  @$core.pragma('dart2js:noInline')
  static EndUniversityAnnouncementRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EndUniversityAnnouncementRequest>(
          EndUniversityAnnouncementRequest.$_createMessage);
  static EndUniversityAnnouncementRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get universityId => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get postId => $_getSZ(1);
  @$pb.TagNumber(2)
  set postId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPostId() => $_has(1);
  @$pb.TagNumber(2)
  void clearPostId() => $_clearField(2);
}

class EndUniversityAnnouncementResponse extends $pb.GeneratedMessage {
  factory EndUniversityAnnouncementResponse() =>
      EndUniversityAnnouncementResponse._();

  EndUniversityAnnouncementResponse._();

  factory EndUniversityAnnouncementResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndUniversityAnnouncementResponse()..mergeFromBuffer(data, registry);
  factory EndUniversityAnnouncementResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EndUniversityAnnouncementResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EndUniversityAnnouncementResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: EndUniversityAnnouncementResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndUniversityAnnouncementResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EndUniversityAnnouncementResponse copyWith(
          void Function(EndUniversityAnnouncementResponse) updates) =>
      super.copyWith((message) =>
              updates(message as EndUniversityAnnouncementResponse))
          as EndUniversityAnnouncementResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use EndUniversityAnnouncementResponse() / EndUniversityAnnouncementResponse.new instead')
  static EndUniversityAnnouncementResponse create() =>
      EndUniversityAnnouncementResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      EndUniversityAnnouncementResponse._();
  @$core.override
  EndUniversityAnnouncementResponse createEmptyInstance() =>
      EndUniversityAnnouncementResponse._();
  @$core.pragma('dart2js:noInline')
  static EndUniversityAnnouncementResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EndUniversityAnnouncementResponse>(
          EndUniversityAnnouncementResponse.$_createMessage);
  static EndUniversityAnnouncementResponse? _defaultInstance;
}

class UniversityAnnouncementsRequest extends $pb.GeneratedMessage {
  factory UniversityAnnouncementsRequest({
    $core.String? universityId,
    $core.Iterable<$core.String>? postIds,
  }) {
    final result = UniversityAnnouncementsRequest._();
    if (universityId != null) result.universityId = universityId;
    if (postIds != null) result.postIds.addAll(postIds);
    return result;
  }

  UniversityAnnouncementsRequest._();

  factory UniversityAnnouncementsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityAnnouncementsRequest()..mergeFromBuffer(data, registry);
  factory UniversityAnnouncementsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityAnnouncementsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UniversityAnnouncementsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: UniversityAnnouncementsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..pPS(2, _omitFieldNames ? '' : 'postIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityAnnouncementsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityAnnouncementsRequest copyWith(
          void Function(UniversityAnnouncementsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as UniversityAnnouncementsRequest))
          as UniversityAnnouncementsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UniversityAnnouncementsRequest() / UniversityAnnouncementsRequest.new instead')
  static UniversityAnnouncementsRequest create() =>
      UniversityAnnouncementsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UniversityAnnouncementsRequest._();
  @$core.override
  UniversityAnnouncementsRequest createEmptyInstance() =>
      UniversityAnnouncementsRequest._();
  @$core.pragma('dart2js:noInline')
  static UniversityAnnouncementsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UniversityAnnouncementsRequest>(
          UniversityAnnouncementsRequest.$_createMessage);
  static UniversityAnnouncementsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get universityId => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityId() => $_clearField(1);

  /// Only these posts (market's log); empty: the university's last 100.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get postIds => $_getList(1);
}

class UniversityAnnouncementsResponse extends $pb.GeneratedMessage {
  factory UniversityAnnouncementsResponse({
    $core.String? json,
  }) {
    final result = UniversityAnnouncementsResponse._();
    if (json != null) result.json = json;
    return result;
  }

  UniversityAnnouncementsResponse._();

  factory UniversityAnnouncementsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityAnnouncementsResponse()..mergeFromBuffer(data, registry);
  factory UniversityAnnouncementsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityAnnouncementsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UniversityAnnouncementsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: UniversityAnnouncementsResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'json')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityAnnouncementsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityAnnouncementsResponse copyWith(
          void Function(UniversityAnnouncementsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as UniversityAnnouncementsResponse))
          as UniversityAnnouncementsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UniversityAnnouncementsResponse() / UniversityAnnouncementsResponse.new instead')
  static UniversityAnnouncementsResponse create() =>
      UniversityAnnouncementsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UniversityAnnouncementsResponse._();
  @$core.override
  UniversityAnnouncementsResponse createEmptyInstance() =>
      UniversityAnnouncementsResponse._();
  @$core.pragma('dart2js:noInline')
  static UniversityAnnouncementsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UniversityAnnouncementsResponse>(
          UniversityAnnouncementsResponse.$_createMessage);
  static UniversityAnnouncementsResponse? _defaultInstance;

  /// [{id, body, category, created_at, expires_at, pinned_until, author_id, hidden, department_ids, batches}]
  @$pb.TagNumber(1)
  $core.String get json => $_getSZ(0);
  @$pb.TagNumber(1)
  set json($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearJson() => $_clearField(1);
}

class UniversityHideTargetRequest extends $pb.GeneratedMessage {
  factory UniversityHideTargetRequest({
    $core.String? universityId,
    $core.String? targetType,
    $core.String? targetId,
  }) {
    final result = UniversityHideTargetRequest._();
    if (universityId != null) result.universityId = universityId;
    if (targetType != null) result.targetType = targetType;
    if (targetId != null) result.targetId = targetId;
    return result;
  }

  UniversityHideTargetRequest._();

  factory UniversityHideTargetRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityHideTargetRequest()..mergeFromBuffer(data, registry);
  factory UniversityHideTargetRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityHideTargetRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UniversityHideTargetRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: UniversityHideTargetRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..aOS(2, _omitFieldNames ? '' : 'targetType')
    ..aOS(3, _omitFieldNames ? '' : 'targetId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityHideTargetRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityHideTargetRequest copyWith(
          void Function(UniversityHideTargetRequest) updates) =>
      super.copyWith(
              (message) => updates(message as UniversityHideTargetRequest))
          as UniversityHideTargetRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UniversityHideTargetRequest() / UniversityHideTargetRequest.new instead')
  static UniversityHideTargetRequest create() =>
      UniversityHideTargetRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UniversityHideTargetRequest._();
  @$core.override
  UniversityHideTargetRequest createEmptyInstance() =>
      UniversityHideTargetRequest._();
  @$core.pragma('dart2js:noInline')
  static UniversityHideTargetRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UniversityHideTargetRequest>(
          UniversityHideTargetRequest.$_createMessage);
  static UniversityHideTargetRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get universityId => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityId() => $_clearField(1);

  /// post | comment
  @$pb.TagNumber(2)
  $core.String get targetType => $_getSZ(1);
  @$pb.TagNumber(2)
  set targetType($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTargetType() => $_has(1);
  @$pb.TagNumber(2)
  void clearTargetType() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get targetId => $_getSZ(2);
  @$pb.TagNumber(3)
  set targetId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTargetId() => $_has(2);
  @$pb.TagNumber(3)
  void clearTargetId() => $_clearField(3);
}

class UniversityHideTargetResponse extends $pb.GeneratedMessage {
  factory UniversityHideTargetResponse({
    $core.bool? found,
    $core.bool? inFeed,
    $core.bool? alreadyHidden,
    $core.String? authorId,
    $core.String? postId,
    $core.String? snapshotJson,
  }) {
    final result = UniversityHideTargetResponse._();
    if (found != null) result.found = found;
    if (inFeed != null) result.inFeed = inFeed;
    if (alreadyHidden != null) result.alreadyHidden = alreadyHidden;
    if (authorId != null) result.authorId = authorId;
    if (postId != null) result.postId = postId;
    if (snapshotJson != null) result.snapshotJson = snapshotJson;
    return result;
  }

  UniversityHideTargetResponse._();

  factory UniversityHideTargetResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityHideTargetResponse()..mergeFromBuffer(data, registry);
  factory UniversityHideTargetResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniversityHideTargetResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UniversityHideTargetResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.content.v1'),
      createEmptyInstance: UniversityHideTargetResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'found')
    ..aOB(2, _omitFieldNames ? '' : 'inFeed')
    ..aOB(3, _omitFieldNames ? '' : 'alreadyHidden')
    ..aOS(4, _omitFieldNames ? '' : 'authorId')
    ..aOS(5, _omitFieldNames ? '' : 'postId')
    ..aOS(6, _omitFieldNames ? '' : 'snapshotJson')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityHideTargetResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniversityHideTargetResponse copyWith(
          void Function(UniversityHideTargetResponse) updates) =>
      super.copyWith(
              (message) => updates(message as UniversityHideTargetResponse))
          as UniversityHideTargetResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UniversityHideTargetResponse() / UniversityHideTargetResponse.new instead')
  static UniversityHideTargetResponse create() =>
      UniversityHideTargetResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UniversityHideTargetResponse._();
  @$core.override
  UniversityHideTargetResponse createEmptyInstance() =>
      UniversityHideTargetResponse._();
  @$core.pragma('dart2js:noInline')
  static UniversityHideTargetResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UniversityHideTargetResponse>(
          UniversityHideTargetResponse.$_createMessage);
  static UniversityHideTargetResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get found => $_getBF(0);
  @$pb.TagNumber(1)
  set found($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFound() => $_has(0);
  @$pb.TagNumber(1)
  void clearFound() => $_clearField(1);

  /// In the university's own feed, not removed, not an announcement.
  @$pb.TagNumber(2)
  $core.bool get inFeed => $_getBF(1);
  @$pb.TagNumber(2)
  set inFeed($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasInFeed() => $_has(1);
  @$pb.TagNumber(2)
  void clearInFeed() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get alreadyHidden => $_getBF(2);
  @$pb.TagNumber(3)
  set alreadyHidden($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAlreadyHidden() => $_has(2);
  @$pb.TagNumber(3)
  void clearAlreadyHidden() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get authorId => $_getSZ(3);
  @$pb.TagNumber(4)
  set authorId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAuthorId() => $_has(3);
  @$pb.TagNumber(4)
  void clearAuthorId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get postId => $_getSZ(4);
  @$pb.TagNumber(5)
  set postId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPostId() => $_has(4);
  @$pb.TagNumber(5)
  void clearPostId() => $_clearField(5);

  /// What a report case quotes (as ReportTargets).
  @$pb.TagNumber(6)
  $core.String get snapshotJson => $_getSZ(5);
  @$pb.TagNumber(6)
  set snapshotJson($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSnapshotJson() => $_has(5);
  @$pb.TagNumber(6)
  void clearSnapshotJson() => $_clearField(6);
}

/// content: posts, comments, polls, post RSVPs, hides, link previews, the micro-survey, views and stats, the
/// ranked feed, and the post side of sharing (docs/azure/prd.md, service catalogue;
/// docs/azure/content-function-bins.md maps every ported SQL function to a method here).
///
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/content/src/refusals.ts lists
/// each with today's wording for web). Times are RFC 3339 strings; an empty string means none.
/// Post types: general | invite | announcement | event | poll | shipped. Audiences: university | global.
/// Stages: seed | limited | full | global_boost | demoted | held. Feed filters: all | ventures | events |
/// announcements | shipped | societies.
class ContentServiceApi {
  final $pb.RpcClient _client;

  ContentServiceApi(this._client);

  /// CreatePost writes a post with its images, event or poll (create_post). Returns the new id.
  $async.Future<CreatePostResponse> createPost(
          $pb.ClientContext? ctx, CreatePostRequest request) =>
      _client.invoke<CreatePostResponse>(
          ctx, 'ContentService', 'CreatePost', request, CreatePostResponse());

  /// EditPost changes a post's text within 15 minutes of posting.
  $async.Future<EditPostResponse> editPost(
          $pb.ClientContext? ctx, EditPostRequest request) =>
      _client.invoke<EditPostResponse>(
          ctx, 'ContentService', 'EditPost', request, EditPostResponse());

  /// DeletePost removes the viewer's own post; returns its image paths for the browser's cache.
  $async.Future<DeletePostResponse> deletePost(
          $pb.ClientContext? ctx, DeletePostRequest request) =>
      _client.invoke<DeletePostResponse>(
          ctx, 'ContentService', 'DeletePost', request, DeletePostResponse());

  /// VotePoll records the viewer's one vote on an open poll.
  $async.Future<VotePollResponse> votePoll(
          $pb.ClientContext? ctx, VotePollRequest request) =>
      _client.invoke<VotePollResponse>(
          ctx, 'ContentService', 'VotePoll', request, VotePollResponse());

  /// RsvpEvent sets or clears the viewer's RSVP on an event post.
  $async.Future<RsvpEventResponse> rsvpEvent(
          $pb.ClientContext? ctx, RsvpEventRequest request) =>
      _client.invoke<RsvpEventResponse>(
          ctx, 'ContentService', 'RsvpEvent', request, RsvpEventResponse());

  /// PostCards is everything a card needs for the ids given, in their order, skipping any the viewer can't see.
  $async.Future<PostCardsResponse> postCards(
          $pb.ClientContext? ctx, PostCardsRequest request) =>
      _client.invoke<PostCardsResponse>(
          ctx, 'ContentService', 'PostCards', request, PostCardsResponse());

  /// PublicPost returns a post for a signed-out share preview: a global post in full with its first three comments, a
  /// university-only post as a teaser, or nothing when it is hidden or missing.
  $async.Future<PublicPostResponse> publicPost(
          $pb.ClientContext? ctx, PublicPostRequest request) =>
      _client.invoke<PublicPostResponse>(
          ctx, 'ContentService', 'PublicPost', request, PublicPostResponse());

  /// ListPosts is the newest-first list for a profile's Activity tab (scope author) or a chronological feed.
  $async.Future<ListPostsResponse> listPosts(
          $pb.ClientContext? ctx, ListPostsRequest request) =>
      _client.invoke<ListPostsResponse>(
          ctx, 'ContentService', 'ListPosts', request, ListPostsResponse());

  /// PinnedAnnouncement is the platform announcement pinned above the feed, if any.
  $async.Future<PinnedAnnouncementResponse> pinnedAnnouncement(
          $pb.ClientContext? ctx, PinnedAnnouncementRequest request) =>
      _client.invoke<PinnedAnnouncementResponse>(ctx, 'ContentService',
          'PinnedAnnouncement', request, PinnedAnnouncementResponse());

  /// PinnedUniversityAnnouncement is the viewer's university's pinned announcement, if any.
  $async.Future<PinnedUniversityAnnouncementResponse>
      pinnedUniversityAnnouncement($pb.ClientContext? ctx,
              PinnedUniversityAnnouncementRequest request) =>
          _client.invoke<PinnedUniversityAnnouncementResponse>(
              ctx,
              'ContentService',
              'PinnedUniversityAnnouncement',
              request,
              PinnedUniversityAnnouncementResponse());

  /// AddComment comments on a post, or replies one level deep. Returns the new id.
  $async.Future<AddCommentResponse> addComment(
          $pb.ClientContext? ctx, AddCommentRequest request) =>
      _client.invoke<AddCommentResponse>(
          ctx, 'ContentService', 'AddComment', request, AddCommentResponse());

  /// DeleteComment blanks a comment: its author or the post's author.
  $async.Future<DeleteCommentResponse> deleteComment(
          $pb.ClientContext? ctx, DeleteCommentRequest request) =>
      _client.invoke<DeleteCommentResponse>(ctx, 'ContentService',
          'DeleteComment', request, DeleteCommentResponse());

  /// PinComment pins (or unpins) one top-level comment; the post's author only.
  $async.Future<PinCommentResponse> pinComment(
          $pb.ClientContext? ctx, PinCommentRequest request) =>
      _client.invoke<PinCommentResponse>(
          ctx, 'ContentService', 'PinComment', request, PinCommentResponse());

  /// HidePost hides (or shows again) a post from the viewer's feed.
  $async.Future<HidePostResponse> hidePost(
          $pb.ClientContext? ctx, HidePostRequest request) =>
      _client.invoke<HidePostResponse>(
          ctx, 'ContentService', 'HidePost', request, HidePostResponse());

  /// PostComments is a post's comments in display order.
  $async.Future<PostCommentsResponse> postComments(
          $pb.ClientContext? ctx, PostCommentsRequest request) =>
      _client.invoke<PostCommentsResponse>(ctx, 'ContentService',
          'PostComments', request, PostCommentsResponse());

  /// SurveyForPosts assigns (once) and returns the viewer's question on each post. Assigning writes, so this
  /// is not side-effect free.
  $async.Future<SurveyForPostsResponse> surveyForPosts(
          $pb.ClientContext? ctx, SurveyForPostsRequest request) =>
      _client.invoke<SurveyForPostsResponse>(ctx, 'ContentService',
          'SurveyForPosts', request, SurveyForPostsResponse());

  /// AnswerSurvey records a tick or a cross; it can change for 10 minutes.
  $async.Future<AnswerSurveyResponse> answerSurvey(
          $pb.ClientContext? ctx, AnswerSurveyRequest request) =>
      _client.invoke<AnswerSurveyResponse>(ctx, 'ContentService',
          'AnswerSurvey', request, AnswerSurveyResponse());

  /// RecordViews records qualified views, batched by the browser (at most 100 ids).
  $async.Future<RecordViewsResponse> recordViews(
          $pb.ClientContext? ctx, RecordViewsRequest request) =>
      _client.invoke<RecordViewsResponse>(
          ctx, 'ContentService', 'RecordViews', request, RecordViewsResponse());

  /// PostInsights is the author's per-dimension results (a paid feature).
  $async.Future<PostInsightsResponse> postInsights(
          $pb.ClientContext? ctx, PostInsightsRequest request) =>
      _client.invoke<PostInsightsResponse>(ctx, 'ContentService',
          'PostInsights', request, PostInsightsResponse());

  /// FeedPage is one page of the viewer's ranked feed and its cards. The first page builds and keeps the
  /// session's ranked list (feed_sessions), so this is not side-effect free.
  $async.Future<FeedPageResponse> feedPage(
          $pb.ClientContext? ctx, FeedPageRequest request) =>
      _client.invoke<FeedPageResponse>(
          ctx, 'ContentService', 'FeedPage', request, FeedPageResponse());

  /// VisiblePosts says which posts a user may see, with each post's author (share, notifications, reports).
  $async.Future<VisiblePostsResponse> visiblePosts(
          $pb.ClientContext? ctx, VisiblePostsRequest request) =>
      _client.invoke<VisiblePostsResponse>(ctx, 'ContentService',
          'VisiblePosts', request, VisiblePostsResponse());

  /// LinkPreviews is the cached preview for each URL that has one (links in chat messages; W4).
  $async.Future<LinkPreviewsResponse> linkPreviews(
          $pb.ClientContext? ctx, LinkPreviewsRequest request) =>
      _client.invoke<LinkPreviewsResponse>(ctx, 'ContentService',
          'LinkPreviews', request, LinkPreviewsResponse());

  /// QueueLinkPreviews asks for previews of links not fetched in the last 7 days (links in chat messages; W4).
  $async.Future<QueueLinkPreviewsResponse> queueLinkPreviews(
          $pb.ClientContext? ctx, QueueLinkPreviewsRequest request) =>
      _client.invoke<QueueLinkPreviewsResponse>(ctx, 'ContentService',
          'QueueLinkPreviews', request, QueueLinkPreviewsResponse());

  /// CanListenFeed says whether a user may listen to a feed's live topic: their university's, or the Global
  /// Feed (the all-zero id) for anyone signed in (realtime asks; the new-posts pill; W4).
  $async.Future<CanListenFeedResponse> canListenFeed(
          $pb.ClientContext? ctx, CanListenFeedRequest request) =>
      _client.invoke<CanListenFeedResponse>(ctx, 'ContentService',
          'CanListenFeed', request, CanListenFeedResponse());

  /// CommentExcerpts: the first 120 characters of comments, for notify's comment, reply and mention notices (W9).
  /// At most 200.
  $async.Future<CommentExcerptsResponse> commentExcerpts(
          $pb.ClientContext? ctx, CommentExcerptsRequest request) =>
      _client.invoke<CommentExcerptsResponse>(ctx, 'ContentService',
          'CommentExcerpts', request, CommentExcerptsResponse());

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  $async.Future<ReportTargetsResponse> reportTargets(
          $pb.ClientContext? ctx, ReportTargetsRequest request) =>
      _client.invoke<ReportTargetsResponse>(ctx, 'ContentService',
          'ReportTargets', request, ReportTargetsResponse());
  $async.Future<PostUniversityAnnouncementResponse> postUniversityAnnouncement(
          $pb.ClientContext? ctx, PostUniversityAnnouncementRequest request) =>
      _client.invoke<PostUniversityAnnouncementResponse>(
          ctx,
          'ContentService',
          'PostUniversityAnnouncement',
          request,
          PostUniversityAnnouncementResponse());
  $async.Future<EndUniversityAnnouncementResponse> endUniversityAnnouncement(
          $pb.ClientContext? ctx, EndUniversityAnnouncementRequest request) =>
      _client.invoke<EndUniversityAnnouncementResponse>(
          ctx,
          'ContentService',
          'EndUniversityAnnouncement',
          request,
          EndUniversityAnnouncementResponse());
  $async.Future<UniversityAnnouncementsResponse> universityAnnouncements(
          $pb.ClientContext? ctx, UniversityAnnouncementsRequest request) =>
      _client.invoke<UniversityAnnouncementsResponse>(
          ctx,
          'ContentService',
          'UniversityAnnouncements',
          request,
          UniversityAnnouncementsResponse());
  $async.Future<UniversityHideTargetResponse> universityHideTarget(
          $pb.ClientContext? ctx, UniversityHideTargetRequest request) =>
      _client.invoke<UniversityHideTargetResponse>(ctx, 'ContentService',
          'UniversityHideTarget', request, UniversityHideTargetResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
