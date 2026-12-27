// This is a generated file - do not edit.
//
// Generated from skilient/ranking/v1/ranking.proto.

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

/// scope: university | global.
class LeaderboardRequest extends $pb.GeneratedMessage {
  factory LeaderboardRequest({
    $core.String? scope,
    $core.String? department,
    $core.int? batch,
    $core.int? after,
  }) {
    final result = LeaderboardRequest._();
    if (scope != null) result.scope = scope;
    if (department != null) result.department = department;
    if (batch != null) result.batch = batch;
    if (after != null) result.after = after;
    return result;
  }

  LeaderboardRequest._();

  factory LeaderboardRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaderboardRequest()..mergeFromBuffer(data, registry);
  factory LeaderboardRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaderboardRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LeaderboardRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: LeaderboardRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'scope')
    ..aOS(2, _omitFieldNames ? '' : 'department')
    ..aI(3, _omitFieldNames ? '' : 'batch')
    ..aI(4, _omitFieldNames ? '' : 'after')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaderboardRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaderboardRequest copyWith(void Function(LeaderboardRequest) updates) =>
      super.copyWith((message) => updates(message as LeaderboardRequest))
          as LeaderboardRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LeaderboardRequest() / LeaderboardRequest.new instead')
  static LeaderboardRequest create() => LeaderboardRequest._();
  static $pb.GeneratedMessage $_createMessage() => LeaderboardRequest._();
  @$core.override
  LeaderboardRequest createEmptyInstance() => LeaderboardRequest._();
  @$core.pragma('dart2js:noInline')
  static LeaderboardRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LeaderboardRequest>(
          LeaderboardRequest.$_createMessage);
  static LeaderboardRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get scope => $_getSZ(0);
  @$pb.TagNumber(1)
  set scope($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasScope() => $_has(0);
  @$pb.TagNumber(1)
  void clearScope() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get department => $_getSZ(1);
  @$pb.TagNumber(2)
  set department($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDepartment() => $_has(1);
  @$pb.TagNumber(2)
  void clearDepartment() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get batch => $_getIZ(2);
  @$pb.TagNumber(3)
  set batch($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBatch() => $_has(2);
  @$pb.TagNumber(3)
  void clearBatch() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get after => $_getIZ(3);
  @$pb.TagNumber(4)
  set after($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAfter() => $_has(3);
  @$pb.TagNumber(4)
  void clearAfter() => $_clearField(4);
}

class BoardRow extends $pb.GeneratedMessage {
  factory BoardRow({
    $fixnum.Int64? place,
    $fixnum.Int64? rank,
    $fixnum.Int64? weeklyChange,
    $core.String? userId,
    $core.String? universityId,
    $core.String? tier,
    $core.bool? isMe,
  }) {
    final result = BoardRow._();
    if (place != null) result.place = place;
    if (rank != null) result.rank = rank;
    if (weeklyChange != null) result.weeklyChange = weeklyChange;
    if (userId != null) result.userId = userId;
    if (universityId != null) result.universityId = universityId;
    if (tier != null) result.tier = tier;
    if (isMe != null) result.isMe = isMe;
    return result;
  }

  BoardRow._();

  factory BoardRow.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BoardRow()..mergeFromBuffer(data, registry);
  factory BoardRow.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BoardRow()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BoardRow',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: BoardRow.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'place')
    ..aInt64(2, _omitFieldNames ? '' : 'rank')
    ..aInt64(3, _omitFieldNames ? '' : 'weeklyChange')
    ..aOS(4, _omitFieldNames ? '' : 'userId')
    ..aOS(5, _omitFieldNames ? '' : 'universityId')
    ..aOS(6, _omitFieldNames ? '' : 'tier')
    ..aOB(7, _omitFieldNames ? '' : 'isMe')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BoardRow clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BoardRow copyWith(void Function(BoardRow) updates) =>
      super.copyWith((message) => updates(message as BoardRow)) as BoardRow;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BoardRow() / BoardRow.new instead')
  static BoardRow create() => BoardRow._();
  static $pb.GeneratedMessage $_createMessage() => BoardRow._();
  @$core.override
  BoardRow createEmptyInstance() => BoardRow._();
  @$core.pragma('dart2js:noInline')
  static BoardRow getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BoardRow>(BoardRow.$_createMessage);
  static BoardRow? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get place => $_getI64(0);
  @$pb.TagNumber(1)
  set place($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPlace() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlace() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get rank => $_getI64(1);
  @$pb.TagNumber(2)
  set rank($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRank() => $_has(1);
  @$pb.TagNumber(2)
  void clearRank() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get weeklyChange => $_getI64(2);
  @$pb.TagNumber(3)
  set weeklyChange($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasWeeklyChange() => $_has(2);
  @$pb.TagNumber(3)
  void clearWeeklyChange() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get userId => $_getSZ(3);
  @$pb.TagNumber(4)
  set userId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUserId() => $_has(3);
  @$pb.TagNumber(4)
  void clearUserId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get universityId => $_getSZ(4);
  @$pb.TagNumber(5)
  set universityId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasUniversityId() => $_has(4);
  @$pb.TagNumber(5)
  void clearUniversityId() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get tier => $_getSZ(5);
  @$pb.TagNumber(6)
  set tier($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTier() => $_has(5);
  @$pb.TagNumber(6)
  void clearTier() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get isMe => $_getBF(6);
  @$pb.TagNumber(7)
  set isMe($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasIsMe() => $_has(6);
  @$pb.TagNumber(7)
  void clearIsMe() => $_clearField(7);
}

class LeaderboardResponse extends $pb.GeneratedMessage {
  factory LeaderboardResponse({
    $core.Iterable<BoardRow>? rows,
  }) {
    final result = LeaderboardResponse._();
    if (rows != null) result.rows.addAll(rows);
    return result;
  }

  LeaderboardResponse._();

  factory LeaderboardResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaderboardResponse()..mergeFromBuffer(data, registry);
  factory LeaderboardResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaderboardResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LeaderboardResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: LeaderboardResponse.$_createMessage)
    ..pPM<BoardRow>(1, _omitFieldNames ? '' : 'rows',
        subBuilder: BoardRow.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaderboardResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaderboardResponse copyWith(void Function(LeaderboardResponse) updates) =>
      super.copyWith((message) => updates(message as LeaderboardResponse))
          as LeaderboardResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use LeaderboardResponse() / LeaderboardResponse.new instead')
  static LeaderboardResponse create() => LeaderboardResponse._();
  static $pb.GeneratedMessage $_createMessage() => LeaderboardResponse._();
  @$core.override
  LeaderboardResponse createEmptyInstance() => LeaderboardResponse._();
  @$core.pragma('dart2js:noInline')
  static LeaderboardResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LeaderboardResponse>(
          LeaderboardResponse.$_createMessage);
  static LeaderboardResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<BoardRow> get rows => $_getList(0);
}

class LeaderboardMeRequest extends $pb.GeneratedMessage {
  factory LeaderboardMeRequest({
    $core.String? scope,
    $core.String? department,
    $core.int? batch,
  }) {
    final result = LeaderboardMeRequest._();
    if (scope != null) result.scope = scope;
    if (department != null) result.department = department;
    if (batch != null) result.batch = batch;
    return result;
  }

  LeaderboardMeRequest._();

  factory LeaderboardMeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaderboardMeRequest()..mergeFromBuffer(data, registry);
  factory LeaderboardMeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaderboardMeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LeaderboardMeRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: LeaderboardMeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'scope')
    ..aOS(2, _omitFieldNames ? '' : 'department')
    ..aI(3, _omitFieldNames ? '' : 'batch')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaderboardMeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaderboardMeRequest copyWith(void Function(LeaderboardMeRequest) updates) =>
      super.copyWith((message) => updates(message as LeaderboardMeRequest))
          as LeaderboardMeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LeaderboardMeRequest() / LeaderboardMeRequest.new instead')
  static LeaderboardMeRequest create() => LeaderboardMeRequest._();
  static $pb.GeneratedMessage $_createMessage() => LeaderboardMeRequest._();
  @$core.override
  LeaderboardMeRequest createEmptyInstance() => LeaderboardMeRequest._();
  @$core.pragma('dart2js:noInline')
  static LeaderboardMeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LeaderboardMeRequest>(
          LeaderboardMeRequest.$_createMessage);
  static LeaderboardMeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get scope => $_getSZ(0);
  @$pb.TagNumber(1)
  set scope($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasScope() => $_has(0);
  @$pb.TagNumber(1)
  void clearScope() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get department => $_getSZ(1);
  @$pb.TagNumber(2)
  set department($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDepartment() => $_has(1);
  @$pb.TagNumber(2)
  void clearDepartment() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get batch => $_getIZ(2);
  @$pb.TagNumber(3)
  set batch($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBatch() => $_has(2);
  @$pb.TagNumber(3)
  void clearBatch() => $_clearField(3);
}

class LeaderboardMeResponse extends $pb.GeneratedMessage {
  factory LeaderboardMeResponse({
    $core.bool? optedOut,
    $core.bool? ranked,
    $core.bool? scored,
    $core.double? total,
    $core.String? tier,
    $core.bool? held,
    $fixnum.Int64? rank,
    $fixnum.Int64? place,
    $fixnum.Int64? weeklyChange,
    $fixnum.Int64? size,
  }) {
    final result = LeaderboardMeResponse._();
    if (optedOut != null) result.optedOut = optedOut;
    if (ranked != null) result.ranked = ranked;
    if (scored != null) result.scored = scored;
    if (total != null) result.total = total;
    if (tier != null) result.tier = tier;
    if (held != null) result.held = held;
    if (rank != null) result.rank = rank;
    if (place != null) result.place = place;
    if (weeklyChange != null) result.weeklyChange = weeklyChange;
    if (size != null) result.size = size;
    return result;
  }

  LeaderboardMeResponse._();

  factory LeaderboardMeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaderboardMeResponse()..mergeFromBuffer(data, registry);
  factory LeaderboardMeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaderboardMeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LeaderboardMeResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: LeaderboardMeResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'optedOut')
    ..aOB(2, _omitFieldNames ? '' : 'ranked')
    ..aOB(3, _omitFieldNames ? '' : 'scored')
    ..aD(4, _omitFieldNames ? '' : 'total')
    ..aOS(5, _omitFieldNames ? '' : 'tier')
    ..aOB(6, _omitFieldNames ? '' : 'held')
    ..aInt64(7, _omitFieldNames ? '' : 'rank')
    ..aInt64(8, _omitFieldNames ? '' : 'place')
    ..aInt64(9, _omitFieldNames ? '' : 'weeklyChange')
    ..aInt64(10, _omitFieldNames ? '' : 'size')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaderboardMeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaderboardMeResponse copyWith(
          void Function(LeaderboardMeResponse) updates) =>
      super.copyWith((message) => updates(message as LeaderboardMeResponse))
          as LeaderboardMeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LeaderboardMeResponse() / LeaderboardMeResponse.new instead')
  static LeaderboardMeResponse create() => LeaderboardMeResponse._();
  static $pb.GeneratedMessage $_createMessage() => LeaderboardMeResponse._();
  @$core.override
  LeaderboardMeResponse createEmptyInstance() => LeaderboardMeResponse._();
  @$core.pragma('dart2js:noInline')
  static LeaderboardMeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LeaderboardMeResponse>(
          LeaderboardMeResponse.$_createMessage);
  static LeaderboardMeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get optedOut => $_getBF(0);
  @$pb.TagNumber(1)
  set optedOut($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOptedOut() => $_has(0);
  @$pb.TagNumber(1)
  void clearOptedOut() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get ranked => $_getBF(1);
  @$pb.TagNumber(2)
  set ranked($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRanked() => $_has(1);
  @$pb.TagNumber(2)
  void clearRanked() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get scored => $_getBF(2);
  @$pb.TagNumber(3)
  set scored($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasScored() => $_has(2);
  @$pb.TagNumber(3)
  void clearScored() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get total => $_getN(3);
  @$pb.TagNumber(4)
  set total($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTotal() => $_has(3);
  @$pb.TagNumber(4)
  void clearTotal() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get tier => $_getSZ(4);
  @$pb.TagNumber(5)
  set tier($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTier() => $_has(4);
  @$pb.TagNumber(5)
  void clearTier() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get held => $_getBF(5);
  @$pb.TagNumber(6)
  set held($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasHeld() => $_has(5);
  @$pb.TagNumber(6)
  void clearHeld() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get rank => $_getI64(6);
  @$pb.TagNumber(7)
  set rank($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasRank() => $_has(6);
  @$pb.TagNumber(7)
  void clearRank() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get place => $_getI64(7);
  @$pb.TagNumber(8)
  set place($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasPlace() => $_has(7);
  @$pb.TagNumber(8)
  void clearPlace() => $_clearField(8);

  @$pb.TagNumber(9)
  $fixnum.Int64 get weeklyChange => $_getI64(8);
  @$pb.TagNumber(9)
  set weeklyChange($fixnum.Int64 value) => $_setInt64(8, value);
  @$pb.TagNumber(9)
  $core.bool hasWeeklyChange() => $_has(8);
  @$pb.TagNumber(9)
  void clearWeeklyChange() => $_clearField(9);

  @$pb.TagNumber(10)
  $fixnum.Int64 get size => $_getI64(9);
  @$pb.TagNumber(10)
  set size($fixnum.Int64 value) => $_setInt64(9, value);
  @$pb.TagNumber(10)
  $core.bool hasSize() => $_has(9);
  @$pb.TagNumber(10)
  void clearSize() => $_clearField(10);
}

class LeaderboardFiltersRequest extends $pb.GeneratedMessage {
  factory LeaderboardFiltersRequest() => LeaderboardFiltersRequest._();

  LeaderboardFiltersRequest._();

  factory LeaderboardFiltersRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaderboardFiltersRequest()..mergeFromBuffer(data, registry);
  factory LeaderboardFiltersRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaderboardFiltersRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LeaderboardFiltersRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: LeaderboardFiltersRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaderboardFiltersRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaderboardFiltersRequest copyWith(
          void Function(LeaderboardFiltersRequest) updates) =>
      super.copyWith((message) => updates(message as LeaderboardFiltersRequest))
          as LeaderboardFiltersRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LeaderboardFiltersRequest() / LeaderboardFiltersRequest.new instead')
  static LeaderboardFiltersRequest create() => LeaderboardFiltersRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      LeaderboardFiltersRequest._();
  @$core.override
  LeaderboardFiltersRequest createEmptyInstance() =>
      LeaderboardFiltersRequest._();
  @$core.pragma('dart2js:noInline')
  static LeaderboardFiltersRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LeaderboardFiltersRequest>(
          LeaderboardFiltersRequest.$_createMessage);
  static LeaderboardFiltersRequest? _defaultInstance;
}

class LeaderboardFiltersResponse extends $pb.GeneratedMessage {
  factory LeaderboardFiltersResponse({
    $core.Iterable<$core.String>? departmentHashes,
    $core.Iterable<$core.int>? batches,
  }) {
    final result = LeaderboardFiltersResponse._();
    if (departmentHashes != null)
      result.departmentHashes.addAll(departmentHashes);
    if (batches != null) result.batches.addAll(batches);
    return result;
  }

  LeaderboardFiltersResponse._();

  factory LeaderboardFiltersResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaderboardFiltersResponse()..mergeFromBuffer(data, registry);
  factory LeaderboardFiltersResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LeaderboardFiltersResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LeaderboardFiltersResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: LeaderboardFiltersResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'departmentHashes')
    ..p<$core.int>(2, _omitFieldNames ? '' : 'batches', $pb.PbFieldType.K3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaderboardFiltersResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LeaderboardFiltersResponse copyWith(
          void Function(LeaderboardFiltersResponse) updates) =>
      super.copyWith(
              (message) => updates(message as LeaderboardFiltersResponse))
          as LeaderboardFiltersResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LeaderboardFiltersResponse() / LeaderboardFiltersResponse.new instead')
  static LeaderboardFiltersResponse create() => LeaderboardFiltersResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      LeaderboardFiltersResponse._();
  @$core.override
  LeaderboardFiltersResponse createEmptyInstance() =>
      LeaderboardFiltersResponse._();
  @$core.pragma('dart2js:noInline')
  static LeaderboardFiltersResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LeaderboardFiltersResponse>(
          LeaderboardFiltersResponse.$_createMessage);
  static LeaderboardFiltersResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get departmentHashes => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.int> get batches => $_getList(1);
}

class MyScoreRequest extends $pb.GeneratedMessage {
  factory MyScoreRequest() => MyScoreRequest._();

  MyScoreRequest._();

  factory MyScoreRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyScoreRequest()..mergeFromBuffer(data, registry);
  factory MyScoreRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyScoreRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyScoreRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: MyScoreRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyScoreRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyScoreRequest copyWith(void Function(MyScoreRequest) updates) =>
      super.copyWith((message) => updates(message as MyScoreRequest))
          as MyScoreRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyScoreRequest() / MyScoreRequest.new instead')
  static MyScoreRequest create() => MyScoreRequest._();
  static $pb.GeneratedMessage $_createMessage() => MyScoreRequest._();
  @$core.override
  MyScoreRequest createEmptyInstance() => MyScoreRequest._();
  @$core.pragma('dart2js:noInline')
  static MyScoreRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyScoreRequest>(
          MyScoreRequest.$_createMessage);
  static MyScoreRequest? _defaultInstance;
}

/// score_json: {scored, formula_version, components, total, proof, momentum, adjustments, ranked, tier, tier_met,
/// percentile, below_since, held, held_total, published_at, last_week, exam, next, names: {skills},
/// evidence: {ventures, people, credentials, record, posts}} (ids web resolves with their owners), or
/// {scored: false, next, formula_version}.
class MyScoreResponse extends $pb.GeneratedMessage {
  factory MyScoreResponse({
    $core.String? scoreJson,
  }) {
    final result = MyScoreResponse._();
    if (scoreJson != null) result.scoreJson = scoreJson;
    return result;
  }

  MyScoreResponse._();

  factory MyScoreResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyScoreResponse()..mergeFromBuffer(data, registry);
  factory MyScoreResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyScoreResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyScoreResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: MyScoreResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'scoreJson')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyScoreResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyScoreResponse copyWith(void Function(MyScoreResponse) updates) =>
      super.copyWith((message) => updates(message as MyScoreResponse))
          as MyScoreResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyScoreResponse() / MyScoreResponse.new instead')
  static MyScoreResponse create() => MyScoreResponse._();
  static $pb.GeneratedMessage $_createMessage() => MyScoreResponse._();
  @$core.override
  MyScoreResponse createEmptyInstance() => MyScoreResponse._();
  @$core.pragma('dart2js:noInline')
  static MyScoreResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyScoreResponse>(
          MyScoreResponse.$_createMessage);
  static MyScoreResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get scoreJson => $_getSZ(0);
  @$pb.TagNumber(1)
  set scoreJson($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasScoreJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearScoreJson() => $_clearField(1);
}

class TiersForRequest extends $pb.GeneratedMessage {
  factory TiersForRequest({
    $core.Iterable<$core.String>? userIds,
  }) {
    final result = TiersForRequest._();
    if (userIds != null) result.userIds.addAll(userIds);
    return result;
  }

  TiersForRequest._();

  factory TiersForRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TiersForRequest()..mergeFromBuffer(data, registry);
  factory TiersForRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TiersForRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TiersForRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: TiersForRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'userIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TiersForRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TiersForRequest copyWith(void Function(TiersForRequest) updates) =>
      super.copyWith((message) => updates(message as TiersForRequest))
          as TiersForRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TiersForRequest() / TiersForRequest.new instead')
  static TiersForRequest create() => TiersForRequest._();
  static $pb.GeneratedMessage $_createMessage() => TiersForRequest._();
  @$core.override
  TiersForRequest createEmptyInstance() => TiersForRequest._();
  @$core.pragma('dart2js:noInline')
  static TiersForRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TiersForRequest>(
          TiersForRequest.$_createMessage);
  static TiersForRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get userIds => $_getList(0);
}

class UserTier extends $pb.GeneratedMessage {
  factory UserTier({
    $core.String? userId,
    $core.String? tier,
  }) {
    final result = UserTier._();
    if (userId != null) result.userId = userId;
    if (tier != null) result.tier = tier;
    return result;
  }

  UserTier._();

  factory UserTier.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserTier()..mergeFromBuffer(data, registry);
  factory UserTier.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserTier()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UserTier',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: UserTier.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'tier')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserTier clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserTier copyWith(void Function(UserTier) updates) =>
      super.copyWith((message) => updates(message as UserTier)) as UserTier;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UserTier() / UserTier.new instead')
  static UserTier create() => UserTier._();
  static $pb.GeneratedMessage $_createMessage() => UserTier._();
  @$core.override
  UserTier createEmptyInstance() => UserTier._();
  @$core.pragma('dart2js:noInline')
  static UserTier getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UserTier>(UserTier.$_createMessage);
  static UserTier? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get tier => $_getSZ(1);
  @$pb.TagNumber(2)
  set tier($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTier() => $_has(1);
  @$pb.TagNumber(2)
  void clearTier() => $_clearField(2);
}

class TiersForResponse extends $pb.GeneratedMessage {
  factory TiersForResponse({
    $core.Iterable<UserTier>? tiers,
  }) {
    final result = TiersForResponse._();
    if (tiers != null) result.tiers.addAll(tiers);
    return result;
  }

  TiersForResponse._();

  factory TiersForResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TiersForResponse()..mergeFromBuffer(data, registry);
  factory TiersForResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TiersForResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TiersForResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: TiersForResponse.$_createMessage)
    ..pPM<UserTier>(1, _omitFieldNames ? '' : 'tiers',
        subBuilder: UserTier.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TiersForResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TiersForResponse copyWith(void Function(TiersForResponse) updates) =>
      super.copyWith((message) => updates(message as TiersForResponse))
          as TiersForResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TiersForResponse() / TiersForResponse.new instead')
  static TiersForResponse create() => TiersForResponse._();
  static $pb.GeneratedMessage $_createMessage() => TiersForResponse._();
  @$core.override
  TiersForResponse createEmptyInstance() => TiersForResponse._();
  @$core.pragma('dart2js:noInline')
  static TiersForResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TiersForResponse>(
          TiersForResponse.$_createMessage);
  static TiersForResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<UserTier> get tiers => $_getList(0);
}

class TiersOfRequest extends $pb.GeneratedMessage {
  factory TiersOfRequest({
    $core.Iterable<$core.String>? userIds,
  }) {
    final result = TiersOfRequest._();
    if (userIds != null) result.userIds.addAll(userIds);
    return result;
  }

  TiersOfRequest._();

  factory TiersOfRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TiersOfRequest()..mergeFromBuffer(data, registry);
  factory TiersOfRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TiersOfRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TiersOfRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: TiersOfRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'userIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TiersOfRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TiersOfRequest copyWith(void Function(TiersOfRequest) updates) =>
      super.copyWith((message) => updates(message as TiersOfRequest))
          as TiersOfRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TiersOfRequest() / TiersOfRequest.new instead')
  static TiersOfRequest create() => TiersOfRequest._();
  static $pb.GeneratedMessage $_createMessage() => TiersOfRequest._();
  @$core.override
  TiersOfRequest createEmptyInstance() => TiersOfRequest._();
  @$core.pragma('dart2js:noInline')
  static TiersOfRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TiersOfRequest>(
          TiersOfRequest.$_createMessage);
  static TiersOfRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get userIds => $_getList(0);
}

class PublishedTier extends $pb.GeneratedMessage {
  factory PublishedTier({
    $core.String? userId,
    $core.String? tier,
    $core.bool? ranked,
    $core.double? percentile,
  }) {
    final result = PublishedTier._();
    if (userId != null) result.userId = userId;
    if (tier != null) result.tier = tier;
    if (ranked != null) result.ranked = ranked;
    if (percentile != null) result.percentile = percentile;
    return result;
  }

  PublishedTier._();

  factory PublishedTier.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublishedTier()..mergeFromBuffer(data, registry);
  factory PublishedTier.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PublishedTier()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PublishedTier',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: PublishedTier.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'tier')
    ..aOB(3, _omitFieldNames ? '' : 'ranked')
    ..aD(4, _omitFieldNames ? '' : 'percentile')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublishedTier clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PublishedTier copyWith(void Function(PublishedTier) updates) =>
      super.copyWith((message) => updates(message as PublishedTier))
          as PublishedTier;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PublishedTier() / PublishedTier.new instead')
  static PublishedTier create() => PublishedTier._();
  static $pb.GeneratedMessage $_createMessage() => PublishedTier._();
  @$core.override
  PublishedTier createEmptyInstance() => PublishedTier._();
  @$core.pragma('dart2js:noInline')
  static PublishedTier getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PublishedTier>(
          PublishedTier.$_createMessage);
  static PublishedTier? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get tier => $_getSZ(1);
  @$pb.TagNumber(2)
  set tier($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTier() => $_has(1);
  @$pb.TagNumber(2)
  void clearTier() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get ranked => $_getBF(2);
  @$pb.TagNumber(3)
  set ranked($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRanked() => $_has(2);
  @$pb.TagNumber(3)
  void clearRanked() => $_clearField(3);

  /// The published percentile (0 to 1) when ranked (the CV's "top N%", credentials).
  @$pb.TagNumber(4)
  $core.double get percentile => $_getN(3);
  @$pb.TagNumber(4)
  set percentile($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPercentile() => $_has(3);
  @$pb.TagNumber(4)
  void clearPercentile() => $_clearField(4);
}

class TiersOfResponse extends $pb.GeneratedMessage {
  factory TiersOfResponse({
    $core.Iterable<PublishedTier>? tiers,
  }) {
    final result = TiersOfResponse._();
    if (tiers != null) result.tiers.addAll(tiers);
    return result;
  }

  TiersOfResponse._();

  factory TiersOfResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TiersOfResponse()..mergeFromBuffer(data, registry);
  factory TiersOfResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TiersOfResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TiersOfResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: TiersOfResponse.$_createMessage)
    ..pPM<PublishedTier>(1, _omitFieldNames ? '' : 'tiers',
        subBuilder: PublishedTier.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TiersOfResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TiersOfResponse copyWith(void Function(TiersOfResponse) updates) =>
      super.copyWith((message) => updates(message as TiersOfResponse))
          as TiersOfResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TiersOfResponse() / TiersOfResponse.new instead')
  static TiersOfResponse create() => TiersOfResponse._();
  static $pb.GeneratedMessage $_createMessage() => TiersOfResponse._();
  @$core.override
  TiersOfResponse createEmptyInstance() => TiersOfResponse._();
  @$core.pragma('dart2js:noInline')
  static TiersOfResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TiersOfResponse>(
          TiersOfResponse.$_createMessage);
  static TiersOfResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<PublishedTier> get tiers => $_getList(0);
}

/// status: open | reviewed.
class RankingFlagQueueRequest extends $pb.GeneratedMessage {
  factory RankingFlagQueueRequest({
    $core.String? status,
  }) {
    final result = RankingFlagQueueRequest._();
    if (status != null) result.status = status;
    return result;
  }

  RankingFlagQueueRequest._();

  factory RankingFlagQueueRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RankingFlagQueueRequest()..mergeFromBuffer(data, registry);
  factory RankingFlagQueueRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RankingFlagQueueRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RankingFlagQueueRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: RankingFlagQueueRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RankingFlagQueueRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RankingFlagQueueRequest copyWith(
          void Function(RankingFlagQueueRequest) updates) =>
      super.copyWith((message) => updates(message as RankingFlagQueueRequest))
          as RankingFlagQueueRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RankingFlagQueueRequest() / RankingFlagQueueRequest.new instead')
  static RankingFlagQueueRequest create() => RankingFlagQueueRequest._();
  static $pb.GeneratedMessage $_createMessage() => RankingFlagQueueRequest._();
  @$core.override
  RankingFlagQueueRequest createEmptyInstance() => RankingFlagQueueRequest._();
  @$core.pragma('dart2js:noInline')
  static RankingFlagQueueRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RankingFlagQueueRequest>(
          RankingFlagQueueRequest.$_createMessage);
  static RankingFlagQueueRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

/// kind: ring | rapid_gain | swap_ring | swap_repeat. status: open | cleared | upheld.
class RankingFlag extends $pb.GeneratedMessage {
  factory RankingFlag({
    $core.String? id,
    $core.String? kind,
    $core.Iterable<$core.String>? memberIds,
    $core.double? gain,
    $core.double? fromTotal,
    $core.double? toTotal,
    $core.int? endorsements,
    $core.String? status,
    $core.String? claimedBy,
    $core.bool? claimedByMe,
    $core.String? createdAt,
    $core.String? reviewedAt,
  }) {
    final result = RankingFlag._();
    if (id != null) result.id = id;
    if (kind != null) result.kind = kind;
    if (memberIds != null) result.memberIds.addAll(memberIds);
    if (gain != null) result.gain = gain;
    if (fromTotal != null) result.fromTotal = fromTotal;
    if (toTotal != null) result.toTotal = toTotal;
    if (endorsements != null) result.endorsements = endorsements;
    if (status != null) result.status = status;
    if (claimedBy != null) result.claimedBy = claimedBy;
    if (claimedByMe != null) result.claimedByMe = claimedByMe;
    if (createdAt != null) result.createdAt = createdAt;
    if (reviewedAt != null) result.reviewedAt = reviewedAt;
    return result;
  }

  RankingFlag._();

  factory RankingFlag.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RankingFlag()..mergeFromBuffer(data, registry);
  factory RankingFlag.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RankingFlag()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RankingFlag',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: RankingFlag.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'kind')
    ..pPS(3, _omitFieldNames ? '' : 'memberIds')
    ..aD(4, _omitFieldNames ? '' : 'gain')
    ..aD(5, _omitFieldNames ? '' : 'fromTotal')
    ..aD(6, _omitFieldNames ? '' : 'toTotal')
    ..aI(7, _omitFieldNames ? '' : 'endorsements')
    ..aOS(8, _omitFieldNames ? '' : 'status')
    ..aOS(9, _omitFieldNames ? '' : 'claimedBy')
    ..aOB(10, _omitFieldNames ? '' : 'claimedByMe')
    ..aOS(11, _omitFieldNames ? '' : 'createdAt')
    ..aOS(12, _omitFieldNames ? '' : 'reviewedAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RankingFlag clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RankingFlag copyWith(void Function(RankingFlag) updates) =>
      super.copyWith((message) => updates(message as RankingFlag))
          as RankingFlag;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RankingFlag() / RankingFlag.new instead')
  static RankingFlag create() => RankingFlag._();
  static $pb.GeneratedMessage $_createMessage() => RankingFlag._();
  @$core.override
  RankingFlag createEmptyInstance() => RankingFlag._();
  @$core.pragma('dart2js:noInline')
  static RankingFlag getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RankingFlag>(
          RankingFlag.$_createMessage);
  static RankingFlag? _defaultInstance;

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
  $pb.PbList<$core.String> get memberIds => $_getList(2);

  @$pb.TagNumber(4)
  $core.double get gain => $_getN(3);
  @$pb.TagNumber(4)
  set gain($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasGain() => $_has(3);
  @$pb.TagNumber(4)
  void clearGain() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.double get fromTotal => $_getN(4);
  @$pb.TagNumber(5)
  set fromTotal($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasFromTotal() => $_has(4);
  @$pb.TagNumber(5)
  void clearFromTotal() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.double get toTotal => $_getN(5);
  @$pb.TagNumber(6)
  set toTotal($core.double value) => $_setDouble(5, value);
  @$pb.TagNumber(6)
  $core.bool hasToTotal() => $_has(5);
  @$pb.TagNumber(6)
  void clearToTotal() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get endorsements => $_getIZ(6);
  @$pb.TagNumber(7)
  set endorsements($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasEndorsements() => $_has(6);
  @$pb.TagNumber(7)
  void clearEndorsements() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get status => $_getSZ(7);
  @$pb.TagNumber(8)
  set status($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasStatus() => $_has(7);
  @$pb.TagNumber(8)
  void clearStatus() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get claimedBy => $_getSZ(8);
  @$pb.TagNumber(9)
  set claimedBy($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasClaimedBy() => $_has(8);
  @$pb.TagNumber(9)
  void clearClaimedBy() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get claimedByMe => $_getBF(9);
  @$pb.TagNumber(10)
  set claimedByMe($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasClaimedByMe() => $_has(9);
  @$pb.TagNumber(10)
  void clearClaimedByMe() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get createdAt => $_getSZ(10);
  @$pb.TagNumber(11)
  set createdAt($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasCreatedAt() => $_has(10);
  @$pb.TagNumber(11)
  void clearCreatedAt() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get reviewedAt => $_getSZ(11);
  @$pb.TagNumber(12)
  set reviewedAt($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasReviewedAt() => $_has(11);
  @$pb.TagNumber(12)
  void clearReviewedAt() => $_clearField(12);
}

class RankingFlagQueueResponse extends $pb.GeneratedMessage {
  factory RankingFlagQueueResponse({
    $core.Iterable<RankingFlag>? flags,
  }) {
    final result = RankingFlagQueueResponse._();
    if (flags != null) result.flags.addAll(flags);
    return result;
  }

  RankingFlagQueueResponse._();

  factory RankingFlagQueueResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RankingFlagQueueResponse()..mergeFromBuffer(data, registry);
  factory RankingFlagQueueResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RankingFlagQueueResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RankingFlagQueueResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: RankingFlagQueueResponse.$_createMessage)
    ..pPM<RankingFlag>(1, _omitFieldNames ? '' : 'flags',
        subBuilder: RankingFlag.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RankingFlagQueueResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RankingFlagQueueResponse copyWith(
          void Function(RankingFlagQueueResponse) updates) =>
      super.copyWith((message) => updates(message as RankingFlagQueueResponse))
          as RankingFlagQueueResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RankingFlagQueueResponse() / RankingFlagQueueResponse.new instead')
  static RankingFlagQueueResponse create() => RankingFlagQueueResponse._();
  static $pb.GeneratedMessage $_createMessage() => RankingFlagQueueResponse._();
  @$core.override
  RankingFlagQueueResponse createEmptyInstance() =>
      RankingFlagQueueResponse._();
  @$core.pragma('dart2js:noInline')
  static RankingFlagQueueResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RankingFlagQueueResponse>(
          RankingFlagQueueResponse.$_createMessage);
  static RankingFlagQueueResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<RankingFlag> get flags => $_getList(0);
}

class RankingFlagCaseRequest extends $pb.GeneratedMessage {
  factory RankingFlagCaseRequest({
    $core.String? id,
  }) {
    final result = RankingFlagCaseRequest._();
    if (id != null) result.id = id;
    return result;
  }

  RankingFlagCaseRequest._();

  factory RankingFlagCaseRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RankingFlagCaseRequest()..mergeFromBuffer(data, registry);
  factory RankingFlagCaseRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RankingFlagCaseRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RankingFlagCaseRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: RankingFlagCaseRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RankingFlagCaseRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RankingFlagCaseRequest copyWith(
          void Function(RankingFlagCaseRequest) updates) =>
      super.copyWith((message) => updates(message as RankingFlagCaseRequest))
          as RankingFlagCaseRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RankingFlagCaseRequest() / RankingFlagCaseRequest.new instead')
  static RankingFlagCaseRequest create() => RankingFlagCaseRequest._();
  static $pb.GeneratedMessage $_createMessage() => RankingFlagCaseRequest._();
  @$core.override
  RankingFlagCaseRequest createEmptyInstance() => RankingFlagCaseRequest._();
  @$core.pragma('dart2js:noInline')
  static RankingFlagCaseRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RankingFlagCaseRequest>(
          RankingFlagCaseRequest.$_createMessage);
  static RankingFlagCaseRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

/// case_json: {id, kind, status, detail, reason, created_at, reviewed_at, claimed_by, claimed_by_me, is_member,
/// reviewed_by, members: [{user_id, university_id, total, tier}], endorsements: [{id, endorser_id, endorsee_id,
/// skill_id, skill_label, venture_id, venture_status, deliverables, hidden, created_at}]}; empty when unknown.
class RankingFlagCaseResponse extends $pb.GeneratedMessage {
  factory RankingFlagCaseResponse({
    $core.bool? found,
    $core.String? caseJson,
  }) {
    final result = RankingFlagCaseResponse._();
    if (found != null) result.found = found;
    if (caseJson != null) result.caseJson = caseJson;
    return result;
  }

  RankingFlagCaseResponse._();

  factory RankingFlagCaseResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RankingFlagCaseResponse()..mergeFromBuffer(data, registry);
  factory RankingFlagCaseResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RankingFlagCaseResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RankingFlagCaseResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: RankingFlagCaseResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'found')
    ..aOS(2, _omitFieldNames ? '' : 'caseJson')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RankingFlagCaseResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RankingFlagCaseResponse copyWith(
          void Function(RankingFlagCaseResponse) updates) =>
      super.copyWith((message) => updates(message as RankingFlagCaseResponse))
          as RankingFlagCaseResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RankingFlagCaseResponse() / RankingFlagCaseResponse.new instead')
  static RankingFlagCaseResponse create() => RankingFlagCaseResponse._();
  static $pb.GeneratedMessage $_createMessage() => RankingFlagCaseResponse._();
  @$core.override
  RankingFlagCaseResponse createEmptyInstance() => RankingFlagCaseResponse._();
  @$core.pragma('dart2js:noInline')
  static RankingFlagCaseResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RankingFlagCaseResponse>(
          RankingFlagCaseResponse.$_createMessage);
  static RankingFlagCaseResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get found => $_getBF(0);
  @$pb.TagNumber(1)
  set found($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFound() => $_has(0);
  @$pb.TagNumber(1)
  void clearFound() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get caseJson => $_getSZ(1);
  @$pb.TagNumber(2)
  set caseJson($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCaseJson() => $_has(1);
  @$pb.TagNumber(2)
  void clearCaseJson() => $_clearField(2);
}

class ClaimRankingFlagRequest extends $pb.GeneratedMessage {
  factory ClaimRankingFlagRequest({
    $core.String? id,
    $core.bool? claim,
  }) {
    final result = ClaimRankingFlagRequest._();
    if (id != null) result.id = id;
    if (claim != null) result.claim = claim;
    return result;
  }

  ClaimRankingFlagRequest._();

  factory ClaimRankingFlagRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimRankingFlagRequest()..mergeFromBuffer(data, registry);
  factory ClaimRankingFlagRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimRankingFlagRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClaimRankingFlagRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: ClaimRankingFlagRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOB(2, _omitFieldNames ? '' : 'claim')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimRankingFlagRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimRankingFlagRequest copyWith(
          void Function(ClaimRankingFlagRequest) updates) =>
      super.copyWith((message) => updates(message as ClaimRankingFlagRequest))
          as ClaimRankingFlagRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ClaimRankingFlagRequest() / ClaimRankingFlagRequest.new instead')
  static ClaimRankingFlagRequest create() => ClaimRankingFlagRequest._();
  static $pb.GeneratedMessage $_createMessage() => ClaimRankingFlagRequest._();
  @$core.override
  ClaimRankingFlagRequest createEmptyInstance() => ClaimRankingFlagRequest._();
  @$core.pragma('dart2js:noInline')
  static ClaimRankingFlagRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClaimRankingFlagRequest>(
          ClaimRankingFlagRequest.$_createMessage);
  static ClaimRankingFlagRequest? _defaultInstance;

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

class ClaimRankingFlagResponse extends $pb.GeneratedMessage {
  factory ClaimRankingFlagResponse() => ClaimRankingFlagResponse._();

  ClaimRankingFlagResponse._();

  factory ClaimRankingFlagResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimRankingFlagResponse()..mergeFromBuffer(data, registry);
  factory ClaimRankingFlagResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClaimRankingFlagResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClaimRankingFlagResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: ClaimRankingFlagResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimRankingFlagResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClaimRankingFlagResponse copyWith(
          void Function(ClaimRankingFlagResponse) updates) =>
      super.copyWith((message) => updates(message as ClaimRankingFlagResponse))
          as ClaimRankingFlagResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ClaimRankingFlagResponse() / ClaimRankingFlagResponse.new instead')
  static ClaimRankingFlagResponse create() => ClaimRankingFlagResponse._();
  static $pb.GeneratedMessage $_createMessage() => ClaimRankingFlagResponse._();
  @$core.override
  ClaimRankingFlagResponse createEmptyInstance() =>
      ClaimRankingFlagResponse._();
  @$core.pragma('dart2js:noInline')
  static ClaimRankingFlagResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClaimRankingFlagResponse>(
          ClaimRankingFlagResponse.$_createMessage);
  static ClaimRankingFlagResponse? _defaultInstance;
}

class ReviewRankingFlagRequest extends $pb.GeneratedMessage {
  factory ReviewRankingFlagRequest({
    $core.String? id,
    $core.bool? uphold,
    $core.String? reason,
  }) {
    final result = ReviewRankingFlagRequest._();
    if (id != null) result.id = id;
    if (uphold != null) result.uphold = uphold;
    if (reason != null) result.reason = reason;
    return result;
  }

  ReviewRankingFlagRequest._();

  factory ReviewRankingFlagRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReviewRankingFlagRequest()..mergeFromBuffer(data, registry);
  factory ReviewRankingFlagRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReviewRankingFlagRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReviewRankingFlagRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: ReviewRankingFlagRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOB(2, _omitFieldNames ? '' : 'uphold')
    ..aOS(3, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReviewRankingFlagRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReviewRankingFlagRequest copyWith(
          void Function(ReviewRankingFlagRequest) updates) =>
      super.copyWith((message) => updates(message as ReviewRankingFlagRequest))
          as ReviewRankingFlagRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReviewRankingFlagRequest() / ReviewRankingFlagRequest.new instead')
  static ReviewRankingFlagRequest create() => ReviewRankingFlagRequest._();
  static $pb.GeneratedMessage $_createMessage() => ReviewRankingFlagRequest._();
  @$core.override
  ReviewRankingFlagRequest createEmptyInstance() =>
      ReviewRankingFlagRequest._();
  @$core.pragma('dart2js:noInline')
  static ReviewRankingFlagRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReviewRankingFlagRequest>(
          ReviewRankingFlagRequest.$_createMessage);
  static ReviewRankingFlagRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get uphold => $_getBF(1);
  @$pb.TagNumber(2)
  set uphold($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUphold() => $_has(1);
  @$pb.TagNumber(2)
  void clearUphold() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get reason => $_getSZ(2);
  @$pb.TagNumber(3)
  set reason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearReason() => $_clearField(3);
}

class ReviewRankingFlagResponse extends $pb.GeneratedMessage {
  factory ReviewRankingFlagResponse() => ReviewRankingFlagResponse._();

  ReviewRankingFlagResponse._();

  factory ReviewRankingFlagResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReviewRankingFlagResponse()..mergeFromBuffer(data, registry);
  factory ReviewRankingFlagResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReviewRankingFlagResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReviewRankingFlagResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: ReviewRankingFlagResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReviewRankingFlagResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReviewRankingFlagResponse copyWith(
          void Function(ReviewRankingFlagResponse) updates) =>
      super.copyWith((message) => updates(message as ReviewRankingFlagResponse))
          as ReviewRankingFlagResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReviewRankingFlagResponse() / ReviewRankingFlagResponse.new instead')
  static ReviewRankingFlagResponse create() => ReviewRankingFlagResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ReviewRankingFlagResponse._();
  @$core.override
  ReviewRankingFlagResponse createEmptyInstance() =>
      ReviewRankingFlagResponse._();
  @$core.pragma('dart2js:noInline')
  static ReviewRankingFlagResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReviewRankingFlagResponse>(
          ReviewRankingFlagResponse.$_createMessage);
  static ReviewRankingFlagResponse? _defaultInstance;
}

class ExamPeriod extends $pb.GeneratedMessage {
  factory ExamPeriod({
    $core.String? id,
    $core.String? universityId,
    $core.String? startsOn,
    $core.String? endsOn,
    $core.String? reason,
    $core.String? createdBy,
    $core.String? createdAt,
  }) {
    final result = ExamPeriod._();
    if (id != null) result.id = id;
    if (universityId != null) result.universityId = universityId;
    if (startsOn != null) result.startsOn = startsOn;
    if (endsOn != null) result.endsOn = endsOn;
    if (reason != null) result.reason = reason;
    if (createdBy != null) result.createdBy = createdBy;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  ExamPeriod._();

  factory ExamPeriod.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExamPeriod()..mergeFromBuffer(data, registry);
  factory ExamPeriod.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExamPeriod()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExamPeriod',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: ExamPeriod.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'universityId')
    ..aOS(3, _omitFieldNames ? '' : 'startsOn')
    ..aOS(4, _omitFieldNames ? '' : 'endsOn')
    ..aOS(5, _omitFieldNames ? '' : 'reason')
    ..aOS(6, _omitFieldNames ? '' : 'createdBy')
    ..aOS(7, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExamPeriod clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExamPeriod copyWith(void Function(ExamPeriod) updates) =>
      super.copyWith((message) => updates(message as ExamPeriod)) as ExamPeriod;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ExamPeriod() / ExamPeriod.new instead')
  static ExamPeriod create() => ExamPeriod._();
  static $pb.GeneratedMessage $_createMessage() => ExamPeriod._();
  @$core.override
  ExamPeriod createEmptyInstance() => ExamPeriod._();
  @$core.pragma('dart2js:noInline')
  static ExamPeriod getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ExamPeriod>(ExamPeriod.$_createMessage);
  static ExamPeriod? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get universityId => $_getSZ(1);
  @$pb.TagNumber(2)
  set universityId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUniversityId() => $_has(1);
  @$pb.TagNumber(2)
  void clearUniversityId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get startsOn => $_getSZ(2);
  @$pb.TagNumber(3)
  set startsOn($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStartsOn() => $_has(2);
  @$pb.TagNumber(3)
  void clearStartsOn() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get endsOn => $_getSZ(3);
  @$pb.TagNumber(4)
  set endsOn($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasEndsOn() => $_has(3);
  @$pb.TagNumber(4)
  void clearEndsOn() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get reason => $_getSZ(4);
  @$pb.TagNumber(5)
  set reason($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasReason() => $_has(4);
  @$pb.TagNumber(5)
  void clearReason() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get createdBy => $_getSZ(5);
  @$pb.TagNumber(6)
  set createdBy($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCreatedBy() => $_has(5);
  @$pb.TagNumber(6)
  void clearCreatedBy() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get createdAt => $_getSZ(6);
  @$pb.TagNumber(7)
  set createdAt($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCreatedAt() => $_has(6);
  @$pb.TagNumber(7)
  void clearCreatedAt() => $_clearField(7);
}

class ExamPeriodListRequest extends $pb.GeneratedMessage {
  factory ExamPeriodListRequest() => ExamPeriodListRequest._();

  ExamPeriodListRequest._();

  factory ExamPeriodListRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExamPeriodListRequest()..mergeFromBuffer(data, registry);
  factory ExamPeriodListRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExamPeriodListRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExamPeriodListRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: ExamPeriodListRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExamPeriodListRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExamPeriodListRequest copyWith(
          void Function(ExamPeriodListRequest) updates) =>
      super.copyWith((message) => updates(message as ExamPeriodListRequest))
          as ExamPeriodListRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ExamPeriodListRequest() / ExamPeriodListRequest.new instead')
  static ExamPeriodListRequest create() => ExamPeriodListRequest._();
  static $pb.GeneratedMessage $_createMessage() => ExamPeriodListRequest._();
  @$core.override
  ExamPeriodListRequest createEmptyInstance() => ExamPeriodListRequest._();
  @$core.pragma('dart2js:noInline')
  static ExamPeriodListRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ExamPeriodListRequest>(
          ExamPeriodListRequest.$_createMessage);
  static ExamPeriodListRequest? _defaultInstance;
}

class ExamPeriodListResponse extends $pb.GeneratedMessage {
  factory ExamPeriodListResponse({
    $core.Iterable<ExamPeriod>? periods,
  }) {
    final result = ExamPeriodListResponse._();
    if (periods != null) result.periods.addAll(periods);
    return result;
  }

  ExamPeriodListResponse._();

  factory ExamPeriodListResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExamPeriodListResponse()..mergeFromBuffer(data, registry);
  factory ExamPeriodListResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExamPeriodListResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExamPeriodListResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: ExamPeriodListResponse.$_createMessage)
    ..pPM<ExamPeriod>(1, _omitFieldNames ? '' : 'periods',
        subBuilder: ExamPeriod.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExamPeriodListResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExamPeriodListResponse copyWith(
          void Function(ExamPeriodListResponse) updates) =>
      super.copyWith((message) => updates(message as ExamPeriodListResponse))
          as ExamPeriodListResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ExamPeriodListResponse() / ExamPeriodListResponse.new instead')
  static ExamPeriodListResponse create() => ExamPeriodListResponse._();
  static $pb.GeneratedMessage $_createMessage() => ExamPeriodListResponse._();
  @$core.override
  ExamPeriodListResponse createEmptyInstance() => ExamPeriodListResponse._();
  @$core.pragma('dart2js:noInline')
  static ExamPeriodListResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ExamPeriodListResponse>(
          ExamPeriodListResponse.$_createMessage);
  static ExamPeriodListResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ExamPeriod> get periods => $_getList(0);
}

class AddExamPeriodRequest extends $pb.GeneratedMessage {
  factory AddExamPeriodRequest({
    $core.String? universityId,
    $core.String? startsOn,
    $core.String? endsOn,
    $core.String? reason,
  }) {
    final result = AddExamPeriodRequest._();
    if (universityId != null) result.universityId = universityId;
    if (startsOn != null) result.startsOn = startsOn;
    if (endsOn != null) result.endsOn = endsOn;
    if (reason != null) result.reason = reason;
    return result;
  }

  AddExamPeriodRequest._();

  factory AddExamPeriodRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddExamPeriodRequest()..mergeFromBuffer(data, registry);
  factory AddExamPeriodRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddExamPeriodRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddExamPeriodRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: AddExamPeriodRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..aOS(2, _omitFieldNames ? '' : 'startsOn')
    ..aOS(3, _omitFieldNames ? '' : 'endsOn')
    ..aOS(4, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddExamPeriodRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddExamPeriodRequest copyWith(void Function(AddExamPeriodRequest) updates) =>
      super.copyWith((message) => updates(message as AddExamPeriodRequest))
          as AddExamPeriodRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AddExamPeriodRequest() / AddExamPeriodRequest.new instead')
  static AddExamPeriodRequest create() => AddExamPeriodRequest._();
  static $pb.GeneratedMessage $_createMessage() => AddExamPeriodRequest._();
  @$core.override
  AddExamPeriodRequest createEmptyInstance() => AddExamPeriodRequest._();
  @$core.pragma('dart2js:noInline')
  static AddExamPeriodRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddExamPeriodRequest>(
          AddExamPeriodRequest.$_createMessage);
  static AddExamPeriodRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get universityId => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get startsOn => $_getSZ(1);
  @$pb.TagNumber(2)
  set startsOn($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStartsOn() => $_has(1);
  @$pb.TagNumber(2)
  void clearStartsOn() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get endsOn => $_getSZ(2);
  @$pb.TagNumber(3)
  set endsOn($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasEndsOn() => $_has(2);
  @$pb.TagNumber(3)
  void clearEndsOn() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get reason => $_getSZ(3);
  @$pb.TagNumber(4)
  set reason($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasReason() => $_has(3);
  @$pb.TagNumber(4)
  void clearReason() => $_clearField(4);
}

class AddExamPeriodResponse extends $pb.GeneratedMessage {
  factory AddExamPeriodResponse({
    $core.String? id,
  }) {
    final result = AddExamPeriodResponse._();
    if (id != null) result.id = id;
    return result;
  }

  AddExamPeriodResponse._();

  factory AddExamPeriodResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddExamPeriodResponse()..mergeFromBuffer(data, registry);
  factory AddExamPeriodResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddExamPeriodResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddExamPeriodResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: AddExamPeriodResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddExamPeriodResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddExamPeriodResponse copyWith(
          void Function(AddExamPeriodResponse) updates) =>
      super.copyWith((message) => updates(message as AddExamPeriodResponse))
          as AddExamPeriodResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AddExamPeriodResponse() / AddExamPeriodResponse.new instead')
  static AddExamPeriodResponse create() => AddExamPeriodResponse._();
  static $pb.GeneratedMessage $_createMessage() => AddExamPeriodResponse._();
  @$core.override
  AddExamPeriodResponse createEmptyInstance() => AddExamPeriodResponse._();
  @$core.pragma('dart2js:noInline')
  static AddExamPeriodResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddExamPeriodResponse>(
          AddExamPeriodResponse.$_createMessage);
  static AddExamPeriodResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class RemoveExamPeriodRequest extends $pb.GeneratedMessage {
  factory RemoveExamPeriodRequest({
    $core.String? id,
    $core.String? reason,
  }) {
    final result = RemoveExamPeriodRequest._();
    if (id != null) result.id = id;
    if (reason != null) result.reason = reason;
    return result;
  }

  RemoveExamPeriodRequest._();

  factory RemoveExamPeriodRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveExamPeriodRequest()..mergeFromBuffer(data, registry);
  factory RemoveExamPeriodRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveExamPeriodRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveExamPeriodRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: RemoveExamPeriodRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveExamPeriodRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveExamPeriodRequest copyWith(
          void Function(RemoveExamPeriodRequest) updates) =>
      super.copyWith((message) => updates(message as RemoveExamPeriodRequest))
          as RemoveExamPeriodRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveExamPeriodRequest() / RemoveExamPeriodRequest.new instead')
  static RemoveExamPeriodRequest create() => RemoveExamPeriodRequest._();
  static $pb.GeneratedMessage $_createMessage() => RemoveExamPeriodRequest._();
  @$core.override
  RemoveExamPeriodRequest createEmptyInstance() => RemoveExamPeriodRequest._();
  @$core.pragma('dart2js:noInline')
  static RemoveExamPeriodRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveExamPeriodRequest>(
          RemoveExamPeriodRequest.$_createMessage);
  static RemoveExamPeriodRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get reason => $_getSZ(1);
  @$pb.TagNumber(2)
  set reason($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReason() => $_has(1);
  @$pb.TagNumber(2)
  void clearReason() => $_clearField(2);
}

class RemoveExamPeriodResponse extends $pb.GeneratedMessage {
  factory RemoveExamPeriodResponse() => RemoveExamPeriodResponse._();

  RemoveExamPeriodResponse._();

  factory RemoveExamPeriodResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveExamPeriodResponse()..mergeFromBuffer(data, registry);
  factory RemoveExamPeriodResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveExamPeriodResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveExamPeriodResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: RemoveExamPeriodResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveExamPeriodResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveExamPeriodResponse copyWith(
          void Function(RemoveExamPeriodResponse) updates) =>
      super.copyWith((message) => updates(message as RemoveExamPeriodResponse))
          as RemoveExamPeriodResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RemoveExamPeriodResponse() / RemoveExamPeriodResponse.new instead')
  static RemoveExamPeriodResponse create() => RemoveExamPeriodResponse._();
  static $pb.GeneratedMessage $_createMessage() => RemoveExamPeriodResponse._();
  @$core.override
  RemoveExamPeriodResponse createEmptyInstance() =>
      RemoveExamPeriodResponse._();
  @$core.pragma('dart2js:noInline')
  static RemoveExamPeriodResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveExamPeriodResponse>(
          RemoveExamPeriodResponse.$_createMessage);
  static RemoveExamPeriodResponse? _defaultInstance;
}

class UniExamPeriodsRequest extends $pb.GeneratedMessage {
  factory UniExamPeriodsRequest({
    $core.String? universityId,
  }) {
    final result = UniExamPeriodsRequest._();
    if (universityId != null) result.universityId = universityId;
    return result;
  }

  UniExamPeriodsRequest._();

  factory UniExamPeriodsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniExamPeriodsRequest()..mergeFromBuffer(data, registry);
  factory UniExamPeriodsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniExamPeriodsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UniExamPeriodsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: UniExamPeriodsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniExamPeriodsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniExamPeriodsRequest copyWith(
          void Function(UniExamPeriodsRequest) updates) =>
      super.copyWith((message) => updates(message as UniExamPeriodsRequest))
          as UniExamPeriodsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UniExamPeriodsRequest() / UniExamPeriodsRequest.new instead')
  static UniExamPeriodsRequest create() => UniExamPeriodsRequest._();
  static $pb.GeneratedMessage $_createMessage() => UniExamPeriodsRequest._();
  @$core.override
  UniExamPeriodsRequest createEmptyInstance() => UniExamPeriodsRequest._();
  @$core.pragma('dart2js:noInline')
  static UniExamPeriodsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UniExamPeriodsRequest>(
          UniExamPeriodsRequest.$_createMessage);
  static UniExamPeriodsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get universityId => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityId() => $_clearField(1);
}

class UniExamPeriodsResponse extends $pb.GeneratedMessage {
  factory UniExamPeriodsResponse({
    $core.Iterable<ExamPeriod>? periods,
  }) {
    final result = UniExamPeriodsResponse._();
    if (periods != null) result.periods.addAll(periods);
    return result;
  }

  UniExamPeriodsResponse._();

  factory UniExamPeriodsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniExamPeriodsResponse()..mergeFromBuffer(data, registry);
  factory UniExamPeriodsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniExamPeriodsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UniExamPeriodsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: UniExamPeriodsResponse.$_createMessage)
    ..pPM<ExamPeriod>(1, _omitFieldNames ? '' : 'periods',
        subBuilder: ExamPeriod.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniExamPeriodsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniExamPeriodsResponse copyWith(
          void Function(UniExamPeriodsResponse) updates) =>
      super.copyWith((message) => updates(message as UniExamPeriodsResponse))
          as UniExamPeriodsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UniExamPeriodsResponse() / UniExamPeriodsResponse.new instead')
  static UniExamPeriodsResponse create() => UniExamPeriodsResponse._();
  static $pb.GeneratedMessage $_createMessage() => UniExamPeriodsResponse._();
  @$core.override
  UniExamPeriodsResponse createEmptyInstance() => UniExamPeriodsResponse._();
  @$core.pragma('dart2js:noInline')
  static UniExamPeriodsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UniExamPeriodsResponse>(
          UniExamPeriodsResponse.$_createMessage);
  static UniExamPeriodsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ExamPeriod> get periods => $_getList(0);
}

/// actor_id: the university admin market checked.
class UniAddExamPeriodRequest extends $pb.GeneratedMessage {
  factory UniAddExamPeriodRequest({
    $core.String? universityId,
    $core.String? actorId,
    $core.String? startsOn,
    $core.String? endsOn,
    $core.String? reason,
  }) {
    final result = UniAddExamPeriodRequest._();
    if (universityId != null) result.universityId = universityId;
    if (actorId != null) result.actorId = actorId;
    if (startsOn != null) result.startsOn = startsOn;
    if (endsOn != null) result.endsOn = endsOn;
    if (reason != null) result.reason = reason;
    return result;
  }

  UniAddExamPeriodRequest._();

  factory UniAddExamPeriodRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniAddExamPeriodRequest()..mergeFromBuffer(data, registry);
  factory UniAddExamPeriodRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniAddExamPeriodRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UniAddExamPeriodRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: UniAddExamPeriodRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..aOS(2, _omitFieldNames ? '' : 'actorId')
    ..aOS(3, _omitFieldNames ? '' : 'startsOn')
    ..aOS(4, _omitFieldNames ? '' : 'endsOn')
    ..aOS(5, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniAddExamPeriodRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniAddExamPeriodRequest copyWith(
          void Function(UniAddExamPeriodRequest) updates) =>
      super.copyWith((message) => updates(message as UniAddExamPeriodRequest))
          as UniAddExamPeriodRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UniAddExamPeriodRequest() / UniAddExamPeriodRequest.new instead')
  static UniAddExamPeriodRequest create() => UniAddExamPeriodRequest._();
  static $pb.GeneratedMessage $_createMessage() => UniAddExamPeriodRequest._();
  @$core.override
  UniAddExamPeriodRequest createEmptyInstance() => UniAddExamPeriodRequest._();
  @$core.pragma('dart2js:noInline')
  static UniAddExamPeriodRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UniAddExamPeriodRequest>(
          UniAddExamPeriodRequest.$_createMessage);
  static UniAddExamPeriodRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get universityId => $_getSZ(0);
  @$pb.TagNumber(1)
  set universityId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUniversityId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUniversityId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get actorId => $_getSZ(1);
  @$pb.TagNumber(2)
  set actorId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasActorId() => $_has(1);
  @$pb.TagNumber(2)
  void clearActorId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get startsOn => $_getSZ(2);
  @$pb.TagNumber(3)
  set startsOn($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStartsOn() => $_has(2);
  @$pb.TagNumber(3)
  void clearStartsOn() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get endsOn => $_getSZ(3);
  @$pb.TagNumber(4)
  set endsOn($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasEndsOn() => $_has(3);
  @$pb.TagNumber(4)
  void clearEndsOn() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get reason => $_getSZ(4);
  @$pb.TagNumber(5)
  set reason($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasReason() => $_has(4);
  @$pb.TagNumber(5)
  void clearReason() => $_clearField(5);
}

class UniAddExamPeriodResponse extends $pb.GeneratedMessage {
  factory UniAddExamPeriodResponse({
    $core.String? id,
  }) {
    final result = UniAddExamPeriodResponse._();
    if (id != null) result.id = id;
    return result;
  }

  UniAddExamPeriodResponse._();

  factory UniAddExamPeriodResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniAddExamPeriodResponse()..mergeFromBuffer(data, registry);
  factory UniAddExamPeriodResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniAddExamPeriodResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UniAddExamPeriodResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: UniAddExamPeriodResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniAddExamPeriodResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniAddExamPeriodResponse copyWith(
          void Function(UniAddExamPeriodResponse) updates) =>
      super.copyWith((message) => updates(message as UniAddExamPeriodResponse))
          as UniAddExamPeriodResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UniAddExamPeriodResponse() / UniAddExamPeriodResponse.new instead')
  static UniAddExamPeriodResponse create() => UniAddExamPeriodResponse._();
  static $pb.GeneratedMessage $_createMessage() => UniAddExamPeriodResponse._();
  @$core.override
  UniAddExamPeriodResponse createEmptyInstance() =>
      UniAddExamPeriodResponse._();
  @$core.pragma('dart2js:noInline')
  static UniAddExamPeriodResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UniAddExamPeriodResponse>(
          UniAddExamPeriodResponse.$_createMessage);
  static UniAddExamPeriodResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class UniRemoveExamPeriodRequest extends $pb.GeneratedMessage {
  factory UniRemoveExamPeriodRequest({
    $core.String? universityId,
    $core.String? id,
    $core.String? reason,
  }) {
    final result = UniRemoveExamPeriodRequest._();
    if (universityId != null) result.universityId = universityId;
    if (id != null) result.id = id;
    if (reason != null) result.reason = reason;
    return result;
  }

  UniRemoveExamPeriodRequest._();

  factory UniRemoveExamPeriodRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniRemoveExamPeriodRequest()..mergeFromBuffer(data, registry);
  factory UniRemoveExamPeriodRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniRemoveExamPeriodRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UniRemoveExamPeriodRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: UniRemoveExamPeriodRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'universityId')
    ..aOS(2, _omitFieldNames ? '' : 'id')
    ..aOS(3, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniRemoveExamPeriodRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniRemoveExamPeriodRequest copyWith(
          void Function(UniRemoveExamPeriodRequest) updates) =>
      super.copyWith(
              (message) => updates(message as UniRemoveExamPeriodRequest))
          as UniRemoveExamPeriodRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UniRemoveExamPeriodRequest() / UniRemoveExamPeriodRequest.new instead')
  static UniRemoveExamPeriodRequest create() => UniRemoveExamPeriodRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UniRemoveExamPeriodRequest._();
  @$core.override
  UniRemoveExamPeriodRequest createEmptyInstance() =>
      UniRemoveExamPeriodRequest._();
  @$core.pragma('dart2js:noInline')
  static UniRemoveExamPeriodRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UniRemoveExamPeriodRequest>(
          UniRemoveExamPeriodRequest.$_createMessage);
  static UniRemoveExamPeriodRequest? _defaultInstance;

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

  @$pb.TagNumber(3)
  $core.String get reason => $_getSZ(2);
  @$pb.TagNumber(3)
  set reason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearReason() => $_clearField(3);
}

class UniRemoveExamPeriodResponse extends $pb.GeneratedMessage {
  factory UniRemoveExamPeriodResponse({
    $core.String? startsOn,
    $core.String? endsOn,
  }) {
    final result = UniRemoveExamPeriodResponse._();
    if (startsOn != null) result.startsOn = startsOn;
    if (endsOn != null) result.endsOn = endsOn;
    return result;
  }

  UniRemoveExamPeriodResponse._();

  factory UniRemoveExamPeriodResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniRemoveExamPeriodResponse()..mergeFromBuffer(data, registry);
  factory UniRemoveExamPeriodResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UniRemoveExamPeriodResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UniRemoveExamPeriodResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: UniRemoveExamPeriodResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'startsOn')
    ..aOS(2, _omitFieldNames ? '' : 'endsOn')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniRemoveExamPeriodResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UniRemoveExamPeriodResponse copyWith(
          void Function(UniRemoveExamPeriodResponse) updates) =>
      super.copyWith(
              (message) => updates(message as UniRemoveExamPeriodResponse))
          as UniRemoveExamPeriodResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UniRemoveExamPeriodResponse() / UniRemoveExamPeriodResponse.new instead')
  static UniRemoveExamPeriodResponse create() =>
      UniRemoveExamPeriodResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UniRemoveExamPeriodResponse._();
  @$core.override
  UniRemoveExamPeriodResponse createEmptyInstance() =>
      UniRemoveExamPeriodResponse._();
  @$core.pragma('dart2js:noInline')
  static UniRemoveExamPeriodResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UniRemoveExamPeriodResponse>(
          UniRemoveExamPeriodResponse.$_createMessage);
  static UniRemoveExamPeriodResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get startsOn => $_getSZ(0);
  @$pb.TagNumber(1)
  set startsOn($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStartsOn() => $_has(0);
  @$pb.TagNumber(1)
  void clearStartsOn() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get endsOn => $_getSZ(1);
  @$pb.TagNumber(2)
  set endsOn($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEndsOn() => $_has(1);
  @$pb.TagNumber(2)
  void clearEndsOn() => $_clearField(2);
}

class ScoredStudentsRequest extends $pb.GeneratedMessage {
  factory ScoredStudentsRequest({
    $core.String? afterUserId,
    $core.int? limit,
  }) {
    final result = ScoredStudentsRequest._();
    if (afterUserId != null) result.afterUserId = afterUserId;
    if (limit != null) result.limit = limit;
    return result;
  }

  ScoredStudentsRequest._();

  factory ScoredStudentsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ScoredStudentsRequest()..mergeFromBuffer(data, registry);
  factory ScoredStudentsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ScoredStudentsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ScoredStudentsRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: ScoredStudentsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'afterUserId')
    ..aI(2, _omitFieldNames ? '' : 'limit')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScoredStudentsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScoredStudentsRequest copyWith(
          void Function(ScoredStudentsRequest) updates) =>
      super.copyWith((message) => updates(message as ScoredStudentsRequest))
          as ScoredStudentsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ScoredStudentsRequest() / ScoredStudentsRequest.new instead')
  static ScoredStudentsRequest create() => ScoredStudentsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ScoredStudentsRequest._();
  @$core.override
  ScoredStudentsRequest createEmptyInstance() => ScoredStudentsRequest._();
  @$core.pragma('dart2js:noInline')
  static ScoredStudentsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ScoredStudentsRequest>(
          ScoredStudentsRequest.$_createMessage);
  static ScoredStudentsRequest? _defaultInstance;

  /// Ids after this one (empty: from the start).
  @$pb.TagNumber(1)
  $core.String get afterUserId => $_getSZ(0);
  @$pb.TagNumber(1)
  set afterUserId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAfterUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearAfterUserId() => $_clearField(1);

  /// 1 to 1000; 0 means 500.
  @$pb.TagNumber(2)
  $core.int get limit => $_getIZ(1);
  @$pb.TagNumber(2)
  set limit($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLimit() => $_has(1);
  @$pb.TagNumber(2)
  void clearLimit() => $_clearField(2);
}

class ScoredStudentsResponse extends $pb.GeneratedMessage {
  factory ScoredStudentsResponse({
    $core.Iterable<$core.String>? userIds,
  }) {
    final result = ScoredStudentsResponse._();
    if (userIds != null) result.userIds.addAll(userIds);
    return result;
  }

  ScoredStudentsResponse._();

  factory ScoredStudentsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ScoredStudentsResponse()..mergeFromBuffer(data, registry);
  factory ScoredStudentsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ScoredStudentsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ScoredStudentsResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'skilient.ranking.v1'),
      createEmptyInstance: ScoredStudentsResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'userIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScoredStudentsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScoredStudentsResponse copyWith(
          void Function(ScoredStudentsResponse) updates) =>
      super.copyWith((message) => updates(message as ScoredStudentsResponse))
          as ScoredStudentsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ScoredStudentsResponse() / ScoredStudentsResponse.new instead')
  static ScoredStudentsResponse create() => ScoredStudentsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ScoredStudentsResponse._();
  @$core.override
  ScoredStudentsResponse createEmptyInstance() => ScoredStudentsResponse._();
  @$core.pragma('dart2js:noInline')
  static ScoredStudentsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ScoredStudentsResponse>(
          ScoredStudentsResponse.$_createMessage);
  static ScoredStudentsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get userIds => $_getList(0);
}

/// ranking: the score formula, the nightly run, tiers, leaderboards, the score page, anti-gaming flags,
/// adjustments, snapshots and exam periods (docs/azure/prd.md, service catalogue; docs/azure/ranking-function-bins.md
/// maps every ported SQL function to a method here).
///
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/ranking/src/refusals.ts lists each
/// with today's wording for web). Times are RFC 3339 strings and dates YYYY-MM-DD; an empty string means none.
/// Names, usernames, avatars and university names are people's: methods return ids, and web asks people's
/// ProfileCards for the faces. Tiers: raw | spark | flare | shine | radiant | luminary ("" for none).
/// Others see rank, tier and weekly change, never points; the owner sees every component on the score page.
class RankingServiceApi {
  final $pb.RpcClient _client;

  RankingServiceApi(this._client);

  /// Leaderboard is one page of a board (50 after a position): the reader's university (optionally one
  /// department and one batch) or global. Opted-out, unranked and deleting students are left out, and blocked
  /// people skipped (ranks keep their gaps).
  $async.Future<LeaderboardResponse> leaderboard(
          $pb.ClientContext? ctx, LeaderboardRequest request) =>
      _client.invoke<LeaderboardResponse>(
          ctx, 'RankingService', 'Leaderboard', request, LeaderboardResponse());

  /// LeaderboardMe is the reader's own place on a board, pinned above it.
  $async.Future<LeaderboardMeResponse> leaderboardMe(
          $pb.ClientContext? ctx, LeaderboardMeRequest request) =>
      _client.invoke<LeaderboardMeResponse>(ctx, 'RankingService',
          'LeaderboardMe', request, LeaderboardMeResponse());

  /// LeaderboardFilters lists the departments (as people's department hashes) and batches of the reader's
  /// university, for the board's filters.
  $async.Future<LeaderboardFiltersResponse> leaderboardFilters(
          $pb.ClientContext? ctx, LeaderboardFiltersRequest request) =>
      _client.invoke<LeaderboardFiltersResponse>(ctx, 'RankingService',
          'LeaderboardFilters', request, LeaderboardFiltersResponse());

  /// MyScore is the score page: the published components (JSON), the change since the last snapshot, decay, the
  /// exam pause, a held gain and what the next tier needs.
  $async.Future<MyScoreResponse> myScore(
          $pb.ClientContext? ctx, MyScoreRequest request) =>
      _client.invoke<MyScoreResponse>(
          ctx, 'RankingService', 'MyScore', request, MyScoreResponse());

  /// TiersFor is the tier of each person on a page of cards (at most 200), for a signed-in reader; blocked people
  /// and those without a tier are left out. One call per page.
  $async.Future<TiersForResponse> tiersFor(
          $pb.ClientContext? ctx, TiersForRequest request) =>
      _client.invoke<TiersForResponse>(
          ctx, 'RankingService', 'TiersFor', request, TiersForResponse());

  /// TiersOf is the published tier of each person for services that show it without a reader (the CV, talent
  /// search, /ops). At most 500.
  $async.Future<TiersOfResponse> tiersOf(
          $pb.ClientContext? ctx, TiersOfRequest request) =>
      _client.invoke<TiersOfResponse>(
          ctx, 'RankingService', 'TiersOf', request, TiersOfResponse());

  /// RankingFlagQueue lists open flags, oldest first, or those reviewed in the last 30 days ("reviewed").
  $async.Future<RankingFlagQueueResponse> rankingFlagQueue(
          $pb.ClientContext? ctx, RankingFlagQueueRequest request) =>
      _client.invoke<RankingFlagQueueResponse>(ctx, 'RankingService',
          'RankingFlagQueue', request, RankingFlagQueueResponse());

  /// RankingFlagCase is one flag with its members' published scores and the endorsements behind it.
  $async.Future<RankingFlagCaseResponse> rankingFlagCase(
          $pb.ClientContext? ctx, RankingFlagCaseRequest request) =>
      _client.invoke<RankingFlagCaseResponse>(ctx, 'RankingService',
          'RankingFlagCase', request, RankingFlagCaseResponse());

  /// ClaimRankingFlag claims (or releases) a flag to review; never one about yourself.
  $async.Future<ClaimRankingFlagResponse> claimRankingFlag(
          $pb.ClientContext? ctx, ClaimRankingFlagRequest request) =>
      _client.invoke<ClaimRankingFlagResponse>(ctx, 'RankingService',
          'ClaimRankingFlag', request, ClaimRankingFlagResponse());

  /// ReviewRankingFlag clears or upholds a claimed flag. An upheld rapid gain becomes a negative adjustment.
  $async.Future<ReviewRankingFlagResponse> reviewRankingFlag(
          $pb.ClientContext? ctx, ReviewRankingFlagRequest request) =>
      _client.invoke<ReviewRankingFlagResponse>(ctx, 'RankingService',
          'ReviewRankingFlag', request, ReviewRankingFlagResponse());
  $async.Future<ExamPeriodListResponse> examPeriodList(
          $pb.ClientContext? ctx, ExamPeriodListRequest request) =>
      _client.invoke<ExamPeriodListResponse>(ctx, 'RankingService',
          'ExamPeriodList', request, ExamPeriodListResponse());

  /// AddExamPeriod adds a university's exam period: at most 45 days, no overlap.
  $async.Future<AddExamPeriodResponse> addExamPeriod(
          $pb.ClientContext? ctx, AddExamPeriodRequest request) =>
      _client.invoke<AddExamPeriodResponse>(ctx, 'RankingService',
          'AddExamPeriod', request, AddExamPeriodResponse());
  $async.Future<RemoveExamPeriodResponse> removeExamPeriod(
          $pb.ClientContext? ctx, RemoveExamPeriodRequest request) =>
      _client.invoke<RemoveExamPeriodResponse>(ctx, 'RankingService',
          'RemoveExamPeriod', request, RemoveExamPeriodResponse());
  $async.Future<UniExamPeriodsResponse> uniExamPeriods(
          $pb.ClientContext? ctx, UniExamPeriodsRequest request) =>
      _client.invoke<UniExamPeriodsResponse>(ctx, 'RankingService',
          'UniExamPeriods', request, UniExamPeriodsResponse());

  /// UniAddExamPeriod: at most 45 days, no overlap, at most 90 exam days a calendar year.
  $async.Future<UniAddExamPeriodResponse> uniAddExamPeriod(
          $pb.ClientContext? ctx, UniAddExamPeriodRequest request) =>
      _client.invoke<UniAddExamPeriodResponse>(ctx, 'RankingService',
          'UniAddExamPeriod', request, UniAddExamPeriodResponse());
  $async.Future<UniRemoveExamPeriodResponse> uniRemoveExamPeriod(
          $pb.ClientContext? ctx, UniRemoveExamPeriodRequest request) =>
      _client.invoke<UniRemoveExamPeriodResponse>(ctx, 'RankingService',
          'UniRemoveExamPeriod', request, UniRemoveExamPeriodResponse());

  /// ScoredStudents: students with a published score, by user id, a page at a time (notify's formula notice, W9).
  $async.Future<ScoredStudentsResponse> scoredStudents(
          $pb.ClientContext? ctx, ScoredStudentsRequest request) =>
      _client.invoke<ScoredStudentsResponse>(ctx, 'RankingService',
          'ScoredStudents', request, ScoredStudentsResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
