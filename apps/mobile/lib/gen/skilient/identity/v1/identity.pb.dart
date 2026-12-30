// This is a generated file - do not edit.
//
// Generated from skilient/identity/v1/identity.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'identity.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'identity.pbenum.dart';

/// Portals switched on (the portals.enabled flag).
class Portals extends $pb.GeneratedMessage {
  factory Portals({
    $core.bool? recruiter,
    $core.bool? university,
  }) {
    final result = Portals._();
    if (recruiter != null) result.recruiter = recruiter;
    if (university != null) result.university = university;
    return result;
  }

  Portals._();

  factory Portals.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Portals()..mergeFromBuffer(data, registry);
  factory Portals.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Portals()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Portals',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: Portals.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'recruiter')
    ..aOB(2, _omitFieldNames ? '' : 'university')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Portals clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Portals copyWith(void Function(Portals) updates) =>
      super.copyWith((message) => updates(message as Portals)) as Portals;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Portals() / Portals.new instead')
  static Portals create() => Portals._();
  static $pb.GeneratedMessage $_createMessage() => Portals._();
  @$core.override
  Portals createEmptyInstance() => Portals._();
  @$core.pragma('dart2js:noInline')
  static Portals getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Portals>(Portals.$_createMessage);
  static Portals? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get recruiter => $_getBF(0);
  @$pb.TagNumber(1)
  set recruiter($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRecruiter() => $_has(0);
  @$pb.TagNumber(1)
  void clearRecruiter() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get university => $_getBF(1);
  @$pb.TagNumber(2)
  set university($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUniversity() => $_has(1);
  @$pb.TagNumber(2)
  void clearUniversity() => $_clearField(2);
}

/// A signed-in session. The access token lives 10 minutes; the refresh token rotates on every use.
class Session extends $pb.GeneratedMessage {
  factory Session({
    $core.String? accessToken,
    $core.String? refreshToken,
    $core.int? expiresInSeconds,
    $core.String? sessionId,
    $core.String? aal,
  }) {
    final result = Session._();
    if (accessToken != null) result.accessToken = accessToken;
    if (refreshToken != null) result.refreshToken = refreshToken;
    if (expiresInSeconds != null) result.expiresInSeconds = expiresInSeconds;
    if (sessionId != null) result.sessionId = sessionId;
    if (aal != null) result.aal = aal;
    return result;
  }

  Session._();

  factory Session.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Session()..mergeFromBuffer(data, registry);
  factory Session.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Session()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Session',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: Session.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'accessToken')
    ..aOS(2, _omitFieldNames ? '' : 'refreshToken')
    ..aI(3, _omitFieldNames ? '' : 'expiresInSeconds',
        fieldType: $pb.PbFieldType.OU3)
    ..aOS(4, _omitFieldNames ? '' : 'sessionId')
    ..aOS(5, _omitFieldNames ? '' : 'aal')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Session clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Session copyWith(void Function(Session) updates) =>
      super.copyWith((message) => updates(message as Session)) as Session;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Session() / Session.new instead')
  static Session create() => Session._();
  static $pb.GeneratedMessage $_createMessage() => Session._();
  @$core.override
  Session createEmptyInstance() => Session._();
  @$core.pragma('dart2js:noInline')
  static Session getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Session>(Session.$_createMessage);
  static Session? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get accessToken => $_getSZ(0);
  @$pb.TagNumber(1)
  set accessToken($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAccessToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearAccessToken() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get refreshToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set refreshToken($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRefreshToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearRefreshToken() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get expiresInSeconds => $_getIZ(2);
  @$pb.TagNumber(3)
  set expiresInSeconds($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasExpiresInSeconds() => $_has(2);
  @$pb.TagNumber(3)
  void clearExpiresInSeconds() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get sessionId => $_getSZ(3);
  @$pb.TagNumber(4)
  set sessionId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSessionId() => $_has(3);
  @$pb.TagNumber(4)
  void clearSessionId() => $_clearField(4);

  /// aal1, or aal2 after two-factor.
  @$pb.TagNumber(5)
  $core.String get aal => $_getSZ(4);
  @$pb.TagNumber(5)
  set aal($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAal() => $_has(4);
  @$pb.TagNumber(5)
  void clearAal() => $_clearField(5);
}

class MyAccountRequest extends $pb.GeneratedMessage {
  factory MyAccountRequest() => MyAccountRequest._();

  MyAccountRequest._();

  factory MyAccountRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyAccountRequest()..mergeFromBuffer(data, registry);
  factory MyAccountRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyAccountRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyAccountRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: MyAccountRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyAccountRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyAccountRequest copyWith(void Function(MyAccountRequest) updates) =>
      super.copyWith((message) => updates(message as MyAccountRequest))
          as MyAccountRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyAccountRequest() / MyAccountRequest.new instead')
  static MyAccountRequest create() => MyAccountRequest._();
  static $pb.GeneratedMessage $_createMessage() => MyAccountRequest._();
  @$core.override
  MyAccountRequest createEmptyInstance() => MyAccountRequest._();
  @$core.pragma('dart2js:noInline')
  static MyAccountRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyAccountRequest>(
          MyAccountRequest.$_createMessage);
  static MyAccountRequest? _defaultInstance;
}

class MyAccountResponse extends $pb.GeneratedMessage {
  factory MyAccountResponse({
    $core.String? userId,
    $core.String? email,
    $core.bool? hasPassword,
  }) {
    final result = MyAccountResponse._();
    if (userId != null) result.userId = userId;
    if (email != null) result.email = email;
    if (hasPassword != null) result.hasPassword = hasPassword;
    return result;
  }

  MyAccountResponse._();

  factory MyAccountResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyAccountResponse()..mergeFromBuffer(data, registry);
  factory MyAccountResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MyAccountResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MyAccountResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: MyAccountResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'email')
    ..aOB(3, _omitFieldNames ? '' : 'hasPassword')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyAccountResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MyAccountResponse copyWith(void Function(MyAccountResponse) updates) =>
      super.copyWith((message) => updates(message as MyAccountResponse))
          as MyAccountResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MyAccountResponse() / MyAccountResponse.new instead')
  static MyAccountResponse create() => MyAccountResponse._();
  static $pb.GeneratedMessage $_createMessage() => MyAccountResponse._();
  @$core.override
  MyAccountResponse createEmptyInstance() => MyAccountResponse._();
  @$core.pragma('dart2js:noInline')
  static MyAccountResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MyAccountResponse>(
          MyAccountResponse.$_createMessage);
  static MyAccountResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get email => $_getSZ(1);
  @$pb.TagNumber(2)
  set email($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmail() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmail() => $_clearField(2);

  /// True once a password is set (accounts made with Google may have none).
  @$pb.TagNumber(3)
  $core.bool get hasPassword => $_getBF(2);
  @$pb.TagNumber(3)
  set hasPassword($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHasPassword() => $_has(2);
  @$pb.TagNumber(3)
  void clearHasPassword() => $_clearField(3);
}

class OpsAccountFactsRequest extends $pb.GeneratedMessage {
  factory OpsAccountFactsRequest({
    $core.String? userId,
  }) {
    final result = OpsAccountFactsRequest._();
    if (userId != null) result.userId = userId;
    return result;
  }

  OpsAccountFactsRequest._();

  factory OpsAccountFactsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAccountFactsRequest()..mergeFromBuffer(data, registry);
  factory OpsAccountFactsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAccountFactsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsAccountFactsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: OpsAccountFactsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAccountFactsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAccountFactsRequest copyWith(
          void Function(OpsAccountFactsRequest) updates) =>
      super.copyWith((message) => updates(message as OpsAccountFactsRequest))
          as OpsAccountFactsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsAccountFactsRequest() / OpsAccountFactsRequest.new instead')
  static OpsAccountFactsRequest create() => OpsAccountFactsRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsAccountFactsRequest._();
  @$core.override
  OpsAccountFactsRequest createEmptyInstance() => OpsAccountFactsRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsAccountFactsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsAccountFactsRequest>(
          OpsAccountFactsRequest.$_createMessage);
  static OpsAccountFactsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class OpsAccountFactsResponse extends $pb.GeneratedMessage {
  factory OpsAccountFactsResponse({
    $core.bool? emailConfirmed,
    $core.bool? twoFactor,
    $core.int? backupCodes,
    $core.String? lastSignInAt,
    $core.Iterable<$core.String>? staffRoles,
  }) {
    final result = OpsAccountFactsResponse._();
    if (emailConfirmed != null) result.emailConfirmed = emailConfirmed;
    if (twoFactor != null) result.twoFactor = twoFactor;
    if (backupCodes != null) result.backupCodes = backupCodes;
    if (lastSignInAt != null) result.lastSignInAt = lastSignInAt;
    if (staffRoles != null) result.staffRoles.addAll(staffRoles);
    return result;
  }

  OpsAccountFactsResponse._();

  factory OpsAccountFactsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAccountFactsResponse()..mergeFromBuffer(data, registry);
  factory OpsAccountFactsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsAccountFactsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsAccountFactsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: OpsAccountFactsResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'emailConfirmed')
    ..aOB(2, _omitFieldNames ? '' : 'twoFactor')
    ..aI(3, _omitFieldNames ? '' : 'backupCodes')
    ..aOS(4, _omitFieldNames ? '' : 'lastSignInAt')
    ..pPS(5, _omitFieldNames ? '' : 'staffRoles')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAccountFactsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsAccountFactsResponse copyWith(
          void Function(OpsAccountFactsResponse) updates) =>
      super.copyWith((message) => updates(message as OpsAccountFactsResponse))
          as OpsAccountFactsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsAccountFactsResponse() / OpsAccountFactsResponse.new instead')
  static OpsAccountFactsResponse create() => OpsAccountFactsResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsAccountFactsResponse._();
  @$core.override
  OpsAccountFactsResponse createEmptyInstance() => OpsAccountFactsResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsAccountFactsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsAccountFactsResponse>(
          OpsAccountFactsResponse.$_createMessage);
  static OpsAccountFactsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get emailConfirmed => $_getBF(0);
  @$pb.TagNumber(1)
  set emailConfirmed($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmailConfirmed() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmailConfirmed() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get twoFactor => $_getBF(1);
  @$pb.TagNumber(2)
  set twoFactor($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTwoFactor() => $_has(1);
  @$pb.TagNumber(2)
  void clearTwoFactor() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get backupCodes => $_getIZ(2);
  @$pb.TagNumber(3)
  set backupCodes($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBackupCodes() => $_has(2);
  @$pb.TagNumber(3)
  void clearBackupCodes() => $_clearField(3);

  /// RFC 3339, or "" when the account never signed in.
  @$pb.TagNumber(4)
  $core.String get lastSignInAt => $_getSZ(3);
  @$pb.TagNumber(4)
  set lastSignInAt($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLastSignInAt() => $_has(3);
  @$pb.TagNumber(4)
  void clearLastSignInAt() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get staffRoles => $_getList(4);
}

class PersonalEmailDomainsRequest extends $pb.GeneratedMessage {
  factory PersonalEmailDomainsRequest() => PersonalEmailDomainsRequest._();

  PersonalEmailDomainsRequest._();

  factory PersonalEmailDomainsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PersonalEmailDomainsRequest()..mergeFromBuffer(data, registry);
  factory PersonalEmailDomainsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PersonalEmailDomainsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PersonalEmailDomainsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: PersonalEmailDomainsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PersonalEmailDomainsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PersonalEmailDomainsRequest copyWith(
          void Function(PersonalEmailDomainsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as PersonalEmailDomainsRequest))
          as PersonalEmailDomainsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PersonalEmailDomainsRequest() / PersonalEmailDomainsRequest.new instead')
  static PersonalEmailDomainsRequest create() =>
      PersonalEmailDomainsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      PersonalEmailDomainsRequest._();
  @$core.override
  PersonalEmailDomainsRequest createEmptyInstance() =>
      PersonalEmailDomainsRequest._();
  @$core.pragma('dart2js:noInline')
  static PersonalEmailDomainsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PersonalEmailDomainsRequest>(
          PersonalEmailDomainsRequest.$_createMessage);
  static PersonalEmailDomainsRequest? _defaultInstance;
}

class PersonalEmailDomainsResponse extends $pb.GeneratedMessage {
  factory PersonalEmailDomainsResponse({
    $core.Iterable<$core.String>? domains,
  }) {
    final result = PersonalEmailDomainsResponse._();
    if (domains != null) result.domains.addAll(domains);
    return result;
  }

  PersonalEmailDomainsResponse._();

  factory PersonalEmailDomainsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PersonalEmailDomainsResponse()..mergeFromBuffer(data, registry);
  factory PersonalEmailDomainsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PersonalEmailDomainsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PersonalEmailDomainsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: PersonalEmailDomainsResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'domains')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PersonalEmailDomainsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PersonalEmailDomainsResponse copyWith(
          void Function(PersonalEmailDomainsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as PersonalEmailDomainsResponse))
          as PersonalEmailDomainsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PersonalEmailDomainsResponse() / PersonalEmailDomainsResponse.new instead')
  static PersonalEmailDomainsResponse create() =>
      PersonalEmailDomainsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      PersonalEmailDomainsResponse._();
  @$core.override
  PersonalEmailDomainsResponse createEmptyInstance() =>
      PersonalEmailDomainsResponse._();
  @$core.pragma('dart2js:noInline')
  static PersonalEmailDomainsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PersonalEmailDomainsResponse>(
          PersonalEmailDomainsResponse.$_createMessage);
  static PersonalEmailDomainsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get domains => $_getList(0);
}

class GetGateStateRequest extends $pb.GeneratedMessage {
  factory GetGateStateRequest() => GetGateStateRequest._();

  GetGateStateRequest._();

  factory GetGateStateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetGateStateRequest()..mergeFromBuffer(data, registry);
  factory GetGateStateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetGateStateRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetGateStateRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: GetGateStateRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetGateStateRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetGateStateRequest copyWith(void Function(GetGateStateRequest) updates) =>
      super.copyWith((message) => updates(message as GetGateStateRequest))
          as GetGateStateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use GetGateStateRequest() / GetGateStateRequest.new instead')
  static GetGateStateRequest create() => GetGateStateRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetGateStateRequest._();
  @$core.override
  GetGateStateRequest createEmptyInstance() => GetGateStateRequest._();
  @$core.pragma('dart2js:noInline')
  static GetGateStateRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetGateStateRequest>(
          GetGateStateRequest.$_createMessage);
  static GetGateStateRequest? _defaultInstance;
}

class GetGateStateResponse extends $pb.GeneratedMessage {
  factory GetGateStateResponse({
    $core.bool? hasProfile,
    AccountRole? role,
    $core.String? universityId,
    $core.bool? onboardingComplete,
    $core.int? onboardingStep,
    $core.int? agreementVersion,
    $core.bool? agreementAccepted,
    $core.bool? emailAllowed,
    $core.String? status,
    Portals? portals,
    $core.bool? hasAcceptedBefore,
  }) {
    final result = GetGateStateResponse._();
    if (hasProfile != null) result.hasProfile = hasProfile;
    if (role != null) result.role = role;
    if (universityId != null) result.universityId = universityId;
    if (onboardingComplete != null)
      result.onboardingComplete = onboardingComplete;
    if (onboardingStep != null) result.onboardingStep = onboardingStep;
    if (agreementVersion != null) result.agreementVersion = agreementVersion;
    if (agreementAccepted != null) result.agreementAccepted = agreementAccepted;
    if (emailAllowed != null) result.emailAllowed = emailAllowed;
    if (status != null) result.status = status;
    if (portals != null) result.portals = portals;
    if (hasAcceptedBefore != null) result.hasAcceptedBefore = hasAcceptedBefore;
    return result;
  }

  GetGateStateResponse._();

  factory GetGateStateResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetGateStateResponse()..mergeFromBuffer(data, registry);
  factory GetGateStateResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetGateStateResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetGateStateResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: GetGateStateResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'hasProfile')
    ..aE<AccountRole>(2, _omitFieldNames ? '' : 'role',
        enumValues: AccountRole.values)
    ..aOS(3, _omitFieldNames ? '' : 'universityId')
    ..aOB(4, _omitFieldNames ? '' : 'onboardingComplete')
    ..aI(5, _omitFieldNames ? '' : 'onboardingStep',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(6, _omitFieldNames ? '' : 'agreementVersion',
        fieldType: $pb.PbFieldType.OU3)
    ..aOB(7, _omitFieldNames ? '' : 'agreementAccepted')
    ..aOB(8, _omitFieldNames ? '' : 'emailAllowed')
    ..aOS(9, _omitFieldNames ? '' : 'status')
    ..aOM<Portals>(10, _omitFieldNames ? '' : 'portals',
        subBuilder: Portals.$_createMessage)
    ..aOB(11, _omitFieldNames ? '' : 'hasAcceptedBefore')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetGateStateResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetGateStateResponse copyWith(void Function(GetGateStateResponse) updates) =>
      super.copyWith((message) => updates(message as GetGateStateResponse))
          as GetGateStateResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetGateStateResponse() / GetGateStateResponse.new instead')
  static GetGateStateResponse create() => GetGateStateResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetGateStateResponse._();
  @$core.override
  GetGateStateResponse createEmptyInstance() => GetGateStateResponse._();
  @$core.pragma('dart2js:noInline')
  static GetGateStateResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetGateStateResponse>(
          GetGateStateResponse.$_createMessage);
  static GetGateStateResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get hasProfile => $_getBF(0);
  @$pb.TagNumber(1)
  set hasProfile($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasHasProfile() => $_has(0);
  @$pb.TagNumber(1)
  void clearHasProfile() => $_clearField(1);

  @$pb.TagNumber(2)
  AccountRole get role => $_getN(1);
  @$pb.TagNumber(2)
  set role(AccountRole value) => $_setField(2, value);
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
  $core.bool get onboardingComplete => $_getBF(3);
  @$pb.TagNumber(4)
  set onboardingComplete($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasOnboardingComplete() => $_has(3);
  @$pb.TagNumber(4)
  void clearOnboardingComplete() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get onboardingStep => $_getIZ(4);
  @$pb.TagNumber(5)
  set onboardingStep($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasOnboardingStep() => $_has(4);
  @$pb.TagNumber(5)
  void clearOnboardingStep() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get agreementVersion => $_getIZ(5);
  @$pb.TagNumber(6)
  set agreementVersion($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAgreementVersion() => $_has(5);
  @$pb.TagNumber(6)
  void clearAgreementVersion() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get agreementAccepted => $_getBF(6);
  @$pb.TagNumber(7)
  set agreementAccepted($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasAgreementAccepted() => $_has(6);
  @$pb.TagNumber(7)
  void clearAgreementAccepted() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.bool get emailAllowed => $_getBF(7);
  @$pb.TagNumber(8)
  set emailAllowed($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasEmailAllowed() => $_has(7);
  @$pb.TagNumber(8)
  void clearEmailAllowed() => $_clearField(8);

  /// active, graduate or deleting.
  @$pb.TagNumber(9)
  $core.String get status => $_getSZ(8);
  @$pb.TagNumber(9)
  set status($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasStatus() => $_has(8);
  @$pb.TagNumber(9)
  void clearStatus() => $_clearField(9);

  @$pb.TagNumber(10)
  Portals get portals => $_getN(9);
  @$pb.TagNumber(10)
  set portals(Portals value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasPortals() => $_has(9);
  @$pb.TagNumber(10)
  void clearPortals() => $_clearField(10);
  @$pb.TagNumber(10)
  Portals ensurePortals() => $_ensure(9);

  /// True when the account has accepted at least one earlier version of the User Agreement (W13 Q4).
  @$pb.TagNumber(11)
  $core.bool get hasAcceptedBefore => $_getBF(10);
  @$pb.TagNumber(11)
  set hasAcceptedBefore($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasHasAcceptedBefore() => $_has(10);
  @$pb.TagNumber(11)
  void clearHasAcceptedBefore() => $_clearField(11);
}

class SigninStatusRequest extends $pb.GeneratedMessage {
  factory SigninStatusRequest({
    $core.String? email,
    $core.String? ipHash,
  }) {
    final result = SigninStatusRequest._();
    if (email != null) result.email = email;
    if (ipHash != null) result.ipHash = ipHash;
    return result;
  }

  SigninStatusRequest._();

  factory SigninStatusRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SigninStatusRequest()..mergeFromBuffer(data, registry);
  factory SigninStatusRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SigninStatusRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SigninStatusRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SigninStatusRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOS(2, _omitFieldNames ? '' : 'ipHash')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SigninStatusRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SigninStatusRequest copyWith(void Function(SigninStatusRequest) updates) =>
      super.copyWith((message) => updates(message as SigninStatusRequest))
          as SigninStatusRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use SigninStatusRequest() / SigninStatusRequest.new instead')
  static SigninStatusRequest create() => SigninStatusRequest._();
  static $pb.GeneratedMessage $_createMessage() => SigninStatusRequest._();
  @$core.override
  SigninStatusRequest createEmptyInstance() => SigninStatusRequest._();
  @$core.pragma('dart2js:noInline')
  static SigninStatusRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SigninStatusRequest>(
          SigninStatusRequest.$_createMessage);
  static SigninStatusRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  /// HMAC of the client IP, hex; never the IP itself.
  @$pb.TagNumber(2)
  $core.String get ipHash => $_getSZ(1);
  @$pb.TagNumber(2)
  set ipHash($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIpHash() => $_has(1);
  @$pb.TagNumber(2)
  void clearIpHash() => $_clearField(2);
}

class SigninStatusResponse extends $pb.GeneratedMessage {
  factory SigninStatusResponse({
    $core.int? failures,
    $core.bool? captchaRequired,
    $core.int? retryAfterSeconds,
  }) {
    final result = SigninStatusResponse._();
    if (failures != null) result.failures = failures;
    if (captchaRequired != null) result.captchaRequired = captchaRequired;
    if (retryAfterSeconds != null) result.retryAfterSeconds = retryAfterSeconds;
    return result;
  }

  SigninStatusResponse._();

  factory SigninStatusResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SigninStatusResponse()..mergeFromBuffer(data, registry);
  factory SigninStatusResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SigninStatusResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SigninStatusResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SigninStatusResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'failures', fieldType: $pb.PbFieldType.OU3)
    ..aOB(2, _omitFieldNames ? '' : 'captchaRequired')
    ..aI(3, _omitFieldNames ? '' : 'retryAfterSeconds',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SigninStatusResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SigninStatusResponse copyWith(void Function(SigninStatusResponse) updates) =>
      super.copyWith((message) => updates(message as SigninStatusResponse))
          as SigninStatusResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SigninStatusResponse() / SigninStatusResponse.new instead')
  static SigninStatusResponse create() => SigninStatusResponse._();
  static $pb.GeneratedMessage $_createMessage() => SigninStatusResponse._();
  @$core.override
  SigninStatusResponse createEmptyInstance() => SigninStatusResponse._();
  @$core.pragma('dart2js:noInline')
  static SigninStatusResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SigninStatusResponse>(
          SigninStatusResponse.$_createMessage);
  static SigninStatusResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get failures => $_getIZ(0);
  @$pb.TagNumber(1)
  set failures($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFailures() => $_has(0);
  @$pb.TagNumber(1)
  void clearFailures() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get captchaRequired => $_getBF(1);
  @$pb.TagNumber(2)
  set captchaRequired($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCaptchaRequired() => $_has(1);
  @$pb.TagNumber(2)
  void clearCaptchaRequired() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get retryAfterSeconds => $_getIZ(2);
  @$pb.TagNumber(3)
  set retryAfterSeconds($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRetryAfterSeconds() => $_has(2);
  @$pb.TagNumber(3)
  void clearRetryAfterSeconds() => $_clearField(3);
}

class BackupCodesRemainingRequest extends $pb.GeneratedMessage {
  factory BackupCodesRemainingRequest() => BackupCodesRemainingRequest._();

  BackupCodesRemainingRequest._();

  factory BackupCodesRemainingRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupCodesRemainingRequest()..mergeFromBuffer(data, registry);
  factory BackupCodesRemainingRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupCodesRemainingRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BackupCodesRemainingRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: BackupCodesRemainingRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupCodesRemainingRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupCodesRemainingRequest copyWith(
          void Function(BackupCodesRemainingRequest) updates) =>
      super.copyWith(
              (message) => updates(message as BackupCodesRemainingRequest))
          as BackupCodesRemainingRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use BackupCodesRemainingRequest() / BackupCodesRemainingRequest.new instead')
  static BackupCodesRemainingRequest create() =>
      BackupCodesRemainingRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      BackupCodesRemainingRequest._();
  @$core.override
  BackupCodesRemainingRequest createEmptyInstance() =>
      BackupCodesRemainingRequest._();
  @$core.pragma('dart2js:noInline')
  static BackupCodesRemainingRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BackupCodesRemainingRequest>(
          BackupCodesRemainingRequest.$_createMessage);
  static BackupCodesRemainingRequest? _defaultInstance;
}

class BackupCodesRemainingResponse extends $pb.GeneratedMessage {
  factory BackupCodesRemainingResponse({
    $core.int? remaining,
  }) {
    final result = BackupCodesRemainingResponse._();
    if (remaining != null) result.remaining = remaining;
    return result;
  }

  BackupCodesRemainingResponse._();

  factory BackupCodesRemainingResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupCodesRemainingResponse()..mergeFromBuffer(data, registry);
  factory BackupCodesRemainingResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BackupCodesRemainingResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BackupCodesRemainingResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: BackupCodesRemainingResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'remaining', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupCodesRemainingResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BackupCodesRemainingResponse copyWith(
          void Function(BackupCodesRemainingResponse) updates) =>
      super.copyWith(
              (message) => updates(message as BackupCodesRemainingResponse))
          as BackupCodesRemainingResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use BackupCodesRemainingResponse() / BackupCodesRemainingResponse.new instead')
  static BackupCodesRemainingResponse create() =>
      BackupCodesRemainingResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      BackupCodesRemainingResponse._();
  @$core.override
  BackupCodesRemainingResponse createEmptyInstance() =>
      BackupCodesRemainingResponse._();
  @$core.pragma('dart2js:noInline')
  static BackupCodesRemainingResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BackupCodesRemainingResponse>(
          BackupCodesRemainingResponse.$_createMessage);
  static BackupCodesRemainingResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get remaining => $_getIZ(0);
  @$pb.TagNumber(1)
  set remaining($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRemaining() => $_has(0);
  @$pb.TagNumber(1)
  void clearRemaining() => $_clearField(1);
}

class StaffRolesOfRequest extends $pb.GeneratedMessage {
  factory StaffRolesOfRequest({
    $core.Iterable<$core.String>? userIds,
  }) {
    final result = StaffRolesOfRequest._();
    if (userIds != null) result.userIds.addAll(userIds);
    return result;
  }

  StaffRolesOfRequest._();

  factory StaffRolesOfRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StaffRolesOfRequest()..mergeFromBuffer(data, registry);
  factory StaffRolesOfRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StaffRolesOfRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StaffRolesOfRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: StaffRolesOfRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'userIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StaffRolesOfRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StaffRolesOfRequest copyWith(void Function(StaffRolesOfRequest) updates) =>
      super.copyWith((message) => updates(message as StaffRolesOfRequest))
          as StaffRolesOfRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use StaffRolesOfRequest() / StaffRolesOfRequest.new instead')
  static StaffRolesOfRequest create() => StaffRolesOfRequest._();
  static $pb.GeneratedMessage $_createMessage() => StaffRolesOfRequest._();
  @$core.override
  StaffRolesOfRequest createEmptyInstance() => StaffRolesOfRequest._();
  @$core.pragma('dart2js:noInline')
  static StaffRolesOfRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StaffRolesOfRequest>(
          StaffRolesOfRequest.$_createMessage);
  static StaffRolesOfRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get userIds => $_getList(0);
}

class StaffRolesOfResponse_Entry extends $pb.GeneratedMessage {
  factory StaffRolesOfResponse_Entry({
    $core.String? userId,
    $core.Iterable<StaffRole>? roles,
  }) {
    final result = StaffRolesOfResponse_Entry._();
    if (userId != null) result.userId = userId;
    if (roles != null) result.roles.addAll(roles);
    return result;
  }

  StaffRolesOfResponse_Entry._();

  factory StaffRolesOfResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StaffRolesOfResponse_Entry()..mergeFromBuffer(data, registry);
  factory StaffRolesOfResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StaffRolesOfResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StaffRolesOfResponse.Entry',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: StaffRolesOfResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..pc<StaffRole>(2, _omitFieldNames ? '' : 'roles', $pb.PbFieldType.KE,
        valueOf: StaffRole.valueOf,
        enumValues: StaffRole.values,
        defaultEnumValue: StaffRole.STAFF_ROLE_UNSPECIFIED)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StaffRolesOfResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StaffRolesOfResponse_Entry copyWith(
          void Function(StaffRolesOfResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as StaffRolesOfResponse_Entry))
          as StaffRolesOfResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StaffRolesOfResponse_Entry() / StaffRolesOfResponse_Entry.new instead')
  static StaffRolesOfResponse_Entry create() => StaffRolesOfResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      StaffRolesOfResponse_Entry._();
  @$core.override
  StaffRolesOfResponse_Entry createEmptyInstance() =>
      StaffRolesOfResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static StaffRolesOfResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StaffRolesOfResponse_Entry>(
          StaffRolesOfResponse_Entry.$_createMessage);
  static StaffRolesOfResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<StaffRole> get roles => $_getList(1);
}

class StaffRolesOfResponse extends $pb.GeneratedMessage {
  factory StaffRolesOfResponse({
    $core.Iterable<StaffRolesOfResponse_Entry>? users,
  }) {
    final result = StaffRolesOfResponse._();
    if (users != null) result.users.addAll(users);
    return result;
  }

  StaffRolesOfResponse._();

  factory StaffRolesOfResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StaffRolesOfResponse()..mergeFromBuffer(data, registry);
  factory StaffRolesOfResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StaffRolesOfResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StaffRolesOfResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: StaffRolesOfResponse.$_createMessage)
    ..pPM<StaffRolesOfResponse_Entry>(1, _omitFieldNames ? '' : 'users',
        subBuilder: StaffRolesOfResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StaffRolesOfResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StaffRolesOfResponse copyWith(void Function(StaffRolesOfResponse) updates) =>
      super.copyWith((message) => updates(message as StaffRolesOfResponse))
          as StaffRolesOfResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StaffRolesOfResponse() / StaffRolesOfResponse.new instead')
  static StaffRolesOfResponse create() => StaffRolesOfResponse._();
  static $pb.GeneratedMessage $_createMessage() => StaffRolesOfResponse._();
  @$core.override
  StaffRolesOfResponse createEmptyInstance() => StaffRolesOfResponse._();
  @$core.pragma('dart2js:noInline')
  static StaffRolesOfResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StaffRolesOfResponse>(
          StaffRolesOfResponse.$_createMessage);
  static StaffRolesOfResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<StaffRolesOfResponse_Entry> get users => $_getList(0);
}

class CurrentAgreementVersionRequest extends $pb.GeneratedMessage {
  factory CurrentAgreementVersionRequest({
    $core.bool? withText,
  }) {
    final result = CurrentAgreementVersionRequest._();
    if (withText != null) result.withText = withText;
    return result;
  }

  CurrentAgreementVersionRequest._();

  factory CurrentAgreementVersionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CurrentAgreementVersionRequest()..mergeFromBuffer(data, registry);
  factory CurrentAgreementVersionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CurrentAgreementVersionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CurrentAgreementVersionRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: CurrentAgreementVersionRequest.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'withText')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CurrentAgreementVersionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CurrentAgreementVersionRequest copyWith(
          void Function(CurrentAgreementVersionRequest) updates) =>
      super.copyWith(
              (message) => updates(message as CurrentAgreementVersionRequest))
          as CurrentAgreementVersionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CurrentAgreementVersionRequest() / CurrentAgreementVersionRequest.new instead')
  static CurrentAgreementVersionRequest create() =>
      CurrentAgreementVersionRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CurrentAgreementVersionRequest._();
  @$core.override
  CurrentAgreementVersionRequest createEmptyInstance() =>
      CurrentAgreementVersionRequest._();
  @$core.pragma('dart2js:noInline')
  static CurrentAgreementVersionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CurrentAgreementVersionRequest>(
          CurrentAgreementVersionRequest.$_createMessage);
  static CurrentAgreementVersionRequest? _defaultInstance;

  /// True to return the agreement's title, summary and text too (the agreement and terms pages).
  @$pb.TagNumber(1)
  $core.bool get withText => $_getBF(0);
  @$pb.TagNumber(1)
  set withText($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWithText() => $_has(0);
  @$pb.TagNumber(1)
  void clearWithText() => $_clearField(1);
}

class CurrentAgreementVersionResponse extends $pb.GeneratedMessage {
  factory CurrentAgreementVersionResponse({
    $core.int? version,
    $core.String? title,
    $core.String? summaryMd,
    $core.String? bodyMd,
  }) {
    final result = CurrentAgreementVersionResponse._();
    if (version != null) result.version = version;
    if (title != null) result.title = title;
    if (summaryMd != null) result.summaryMd = summaryMd;
    if (bodyMd != null) result.bodyMd = bodyMd;
    return result;
  }

  CurrentAgreementVersionResponse._();

  factory CurrentAgreementVersionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CurrentAgreementVersionResponse()..mergeFromBuffer(data, registry);
  factory CurrentAgreementVersionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CurrentAgreementVersionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CurrentAgreementVersionResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: CurrentAgreementVersionResponse.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'version', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'summaryMd')
    ..aOS(4, _omitFieldNames ? '' : 'bodyMd')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CurrentAgreementVersionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CurrentAgreementVersionResponse copyWith(
          void Function(CurrentAgreementVersionResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CurrentAgreementVersionResponse))
          as CurrentAgreementVersionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CurrentAgreementVersionResponse() / CurrentAgreementVersionResponse.new instead')
  static CurrentAgreementVersionResponse create() =>
      CurrentAgreementVersionResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CurrentAgreementVersionResponse._();
  @$core.override
  CurrentAgreementVersionResponse createEmptyInstance() =>
      CurrentAgreementVersionResponse._();
  @$core.pragma('dart2js:noInline')
  static CurrentAgreementVersionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CurrentAgreementVersionResponse>(
          CurrentAgreementVersionResponse.$_createMessage);
  static CurrentAgreementVersionResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get version => $_getIZ(0);
  @$pb.TagNumber(1)
  set version($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);

  /// Only with with_text.
  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get summaryMd => $_getSZ(2);
  @$pb.TagNumber(3)
  set summaryMd($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSummaryMd() => $_has(2);
  @$pb.TagNumber(3)
  void clearSummaryMd() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get bodyMd => $_getSZ(3);
  @$pb.TagNumber(4)
  set bodyMd($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasBodyMd() => $_has(3);
  @$pb.TagNumber(4)
  void clearBodyMd() => $_clearField(4);
}

class OpsStaffRequest extends $pb.GeneratedMessage {
  factory OpsStaffRequest() => OpsStaffRequest._();

  OpsStaffRequest._();

  factory OpsStaffRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsStaffRequest()..mergeFromBuffer(data, registry);
  factory OpsStaffRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsStaffRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsStaffRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: OpsStaffRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsStaffRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsStaffRequest copyWith(void Function(OpsStaffRequest) updates) =>
      super.copyWith((message) => updates(message as OpsStaffRequest))
          as OpsStaffRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsStaffRequest() / OpsStaffRequest.new instead')
  static OpsStaffRequest create() => OpsStaffRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsStaffRequest._();
  @$core.override
  OpsStaffRequest createEmptyInstance() => OpsStaffRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsStaffRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OpsStaffRequest>(
          OpsStaffRequest.$_createMessage);
  static OpsStaffRequest? _defaultInstance;
}

class OpsStaffResponse_Member extends $pb.GeneratedMessage {
  factory OpsStaffResponse_Member({
    $core.String? userId,
    $core.String? email,
    $core.Iterable<StaffRole>? roles,
    $core.String? since,
    $core.bool? isMe,
    $core.bool? twoFactor,
    $core.String? name,
  }) {
    final result = OpsStaffResponse_Member._();
    if (userId != null) result.userId = userId;
    if (email != null) result.email = email;
    if (roles != null) result.roles.addAll(roles);
    if (since != null) result.since = since;
    if (isMe != null) result.isMe = isMe;
    if (twoFactor != null) result.twoFactor = twoFactor;
    if (name != null) result.name = name;
    return result;
  }

  OpsStaffResponse_Member._();

  factory OpsStaffResponse_Member.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsStaffResponse_Member()..mergeFromBuffer(data, registry);
  factory OpsStaffResponse_Member.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsStaffResponse_Member()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsStaffResponse.Member',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: OpsStaffResponse_Member.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'email')
    ..pc<StaffRole>(3, _omitFieldNames ? '' : 'roles', $pb.PbFieldType.KE,
        valueOf: StaffRole.valueOf,
        enumValues: StaffRole.values,
        defaultEnumValue: StaffRole.STAFF_ROLE_UNSPECIFIED)
    ..aOS(4, _omitFieldNames ? '' : 'since')
    ..aOB(5, _omitFieldNames ? '' : 'isMe')
    ..aOB(6, _omitFieldNames ? '' : 'twoFactor')
    ..aOS(7, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsStaffResponse_Member clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsStaffResponse_Member copyWith(
          void Function(OpsStaffResponse_Member) updates) =>
      super.copyWith((message) => updates(message as OpsStaffResponse_Member))
          as OpsStaffResponse_Member;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OpsStaffResponse_Member() / OpsStaffResponse_Member.new instead')
  static OpsStaffResponse_Member create() => OpsStaffResponse_Member._();
  static $pb.GeneratedMessage $_createMessage() => OpsStaffResponse_Member._();
  @$core.override
  OpsStaffResponse_Member createEmptyInstance() => OpsStaffResponse_Member._();
  @$core.pragma('dart2js:noInline')
  static OpsStaffResponse_Member getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsStaffResponse_Member>(
          OpsStaffResponse_Member.$_createMessage);
  static OpsStaffResponse_Member? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get email => $_getSZ(1);
  @$pb.TagNumber(2)
  set email($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmail() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmail() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<StaffRole> get roles => $_getList(2);

  @$pb.TagNumber(4)
  $core.String get since => $_getSZ(3);
  @$pb.TagNumber(4)
  set since($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSince() => $_has(3);
  @$pb.TagNumber(4)
  void clearSince() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get isMe => $_getBF(4);
  @$pb.TagNumber(5)
  set isMe($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIsMe() => $_has(4);
  @$pb.TagNumber(5)
  void clearIsMe() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get twoFactor => $_getBF(5);
  @$pb.TagNumber(6)
  set twoFactor($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTwoFactor() => $_has(5);
  @$pb.TagNumber(6)
  void clearTwoFactor() => $_clearField(6);

  /// From people's batch method; empty when people has no name for the account.
  @$pb.TagNumber(7)
  $core.String get name => $_getSZ(6);
  @$pb.TagNumber(7)
  set name($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasName() => $_has(6);
  @$pb.TagNumber(7)
  void clearName() => $_clearField(7);
}

class OpsStaffResponse extends $pb.GeneratedMessage {
  factory OpsStaffResponse({
    $core.Iterable<OpsStaffResponse_Member>? members,
  }) {
    final result = OpsStaffResponse._();
    if (members != null) result.members.addAll(members);
    return result;
  }

  OpsStaffResponse._();

  factory OpsStaffResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsStaffResponse()..mergeFromBuffer(data, registry);
  factory OpsStaffResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsStaffResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsStaffResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: OpsStaffResponse.$_createMessage)
    ..pPM<OpsStaffResponse_Member>(1, _omitFieldNames ? '' : 'members',
        subBuilder: OpsStaffResponse_Member.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsStaffResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsStaffResponse copyWith(void Function(OpsStaffResponse) updates) =>
      super.copyWith((message) => updates(message as OpsStaffResponse))
          as OpsStaffResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsStaffResponse() / OpsStaffResponse.new instead')
  static OpsStaffResponse create() => OpsStaffResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsStaffResponse._();
  @$core.override
  OpsStaffResponse createEmptyInstance() => OpsStaffResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsStaffResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OpsStaffResponse>(
          OpsStaffResponse.$_createMessage);
  static OpsStaffResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<OpsStaffResponse_Member> get members => $_getList(0);
}

class ListSecurityEventsRequest extends $pb.GeneratedMessage {
  factory ListSecurityEventsRequest() => ListSecurityEventsRequest._();

  ListSecurityEventsRequest._();

  factory ListSecurityEventsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSecurityEventsRequest()..mergeFromBuffer(data, registry);
  factory ListSecurityEventsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSecurityEventsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSecurityEventsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: ListSecurityEventsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSecurityEventsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSecurityEventsRequest copyWith(
          void Function(ListSecurityEventsRequest) updates) =>
      super.copyWith((message) => updates(message as ListSecurityEventsRequest))
          as ListSecurityEventsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListSecurityEventsRequest() / ListSecurityEventsRequest.new instead')
  static ListSecurityEventsRequest create() => ListSecurityEventsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListSecurityEventsRequest._();
  @$core.override
  ListSecurityEventsRequest createEmptyInstance() =>
      ListSecurityEventsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListSecurityEventsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSecurityEventsRequest>(
          ListSecurityEventsRequest.$_createMessage);
  static ListSecurityEventsRequest? _defaultInstance;
}

class ListSecurityEventsResponse_Event extends $pb.GeneratedMessage {
  factory ListSecurityEventsResponse_Event({
    $core.String? kind,
    $core.String? at,
    $core.String? userAgent,
    $core.String? method,
    $core.bool? newDevice,
  }) {
    final result = ListSecurityEventsResponse_Event._();
    if (kind != null) result.kind = kind;
    if (at != null) result.at = at;
    if (userAgent != null) result.userAgent = userAgent;
    if (method != null) result.method = method;
    if (newDevice != null) result.newDevice = newDevice;
    return result;
  }

  ListSecurityEventsResponse_Event._();

  factory ListSecurityEventsResponse_Event.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSecurityEventsResponse_Event()..mergeFromBuffer(data, registry);
  factory ListSecurityEventsResponse_Event.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSecurityEventsResponse_Event()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSecurityEventsResponse.Event',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: ListSecurityEventsResponse_Event.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'kind')
    ..aOS(2, _omitFieldNames ? '' : 'at')
    ..aOS(3, _omitFieldNames ? '' : 'userAgent')
    ..aOS(4, _omitFieldNames ? '' : 'method')
    ..aOB(5, _omitFieldNames ? '' : 'newDevice')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSecurityEventsResponse_Event clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSecurityEventsResponse_Event copyWith(
          void Function(ListSecurityEventsResponse_Event) updates) =>
      super.copyWith(
              (message) => updates(message as ListSecurityEventsResponse_Event))
          as ListSecurityEventsResponse_Event;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListSecurityEventsResponse_Event() / ListSecurityEventsResponse_Event.new instead')
  static ListSecurityEventsResponse_Event create() =>
      ListSecurityEventsResponse_Event._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListSecurityEventsResponse_Event._();
  @$core.override
  ListSecurityEventsResponse_Event createEmptyInstance() =>
      ListSecurityEventsResponse_Event._();
  @$core.pragma('dart2js:noInline')
  static ListSecurityEventsResponse_Event getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSecurityEventsResponse_Event>(
          ListSecurityEventsResponse_Event.$_createMessage);
  static ListSecurityEventsResponse_Event? _defaultInstance;

  /// sign_in, new_device, sign_in_failed, sign_in_alert, password_changed, mfa_enrolled, mfa_unenrolled, not_me, ...
  @$pb.TagNumber(1)
  $core.String get kind => $_getSZ(0);
  @$pb.TagNumber(1)
  set kind($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get at => $_getSZ(1);
  @$pb.TagNumber(2)
  set at($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAt() => $_has(1);
  @$pb.TagNumber(2)
  void clearAt() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get userAgent => $_getSZ(2);
  @$pb.TagNumber(3)
  set userAgent($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUserAgent() => $_has(2);
  @$pb.TagNumber(3)
  void clearUserAgent() => $_clearField(3);

  /// For sign_in: password, otp, google, ...
  @$pb.TagNumber(4)
  $core.String get method => $_getSZ(3);
  @$pb.TagNumber(4)
  set method($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMethod() => $_has(3);
  @$pb.TagNumber(4)
  void clearMethod() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get newDevice => $_getBF(4);
  @$pb.TagNumber(5)
  set newDevice($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasNewDevice() => $_has(4);
  @$pb.TagNumber(5)
  void clearNewDevice() => $_clearField(5);
}

class ListSecurityEventsResponse extends $pb.GeneratedMessage {
  factory ListSecurityEventsResponse({
    $core.Iterable<ListSecurityEventsResponse_Event>? events,
  }) {
    final result = ListSecurityEventsResponse._();
    if (events != null) result.events.addAll(events);
    return result;
  }

  ListSecurityEventsResponse._();

  factory ListSecurityEventsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSecurityEventsResponse()..mergeFromBuffer(data, registry);
  factory ListSecurityEventsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSecurityEventsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSecurityEventsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: ListSecurityEventsResponse.$_createMessage)
    ..pPM<ListSecurityEventsResponse_Event>(1, _omitFieldNames ? '' : 'events',
        subBuilder: ListSecurityEventsResponse_Event.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSecurityEventsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSecurityEventsResponse copyWith(
          void Function(ListSecurityEventsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListSecurityEventsResponse))
          as ListSecurityEventsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListSecurityEventsResponse() / ListSecurityEventsResponse.new instead')
  static ListSecurityEventsResponse create() => ListSecurityEventsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListSecurityEventsResponse._();
  @$core.override
  ListSecurityEventsResponse createEmptyInstance() =>
      ListSecurityEventsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListSecurityEventsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSecurityEventsResponse>(
          ListSecurityEventsResponse.$_createMessage);
  static ListSecurityEventsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ListSecurityEventsResponse_Event> get events => $_getList(0);
}

class ListAuthenticatorsRequest extends $pb.GeneratedMessage {
  factory ListAuthenticatorsRequest() => ListAuthenticatorsRequest._();

  ListAuthenticatorsRequest._();

  factory ListAuthenticatorsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListAuthenticatorsRequest()..mergeFromBuffer(data, registry);
  factory ListAuthenticatorsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListAuthenticatorsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListAuthenticatorsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: ListAuthenticatorsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListAuthenticatorsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListAuthenticatorsRequest copyWith(
          void Function(ListAuthenticatorsRequest) updates) =>
      super.copyWith((message) => updates(message as ListAuthenticatorsRequest))
          as ListAuthenticatorsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListAuthenticatorsRequest() / ListAuthenticatorsRequest.new instead')
  static ListAuthenticatorsRequest create() => ListAuthenticatorsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListAuthenticatorsRequest._();
  @$core.override
  ListAuthenticatorsRequest createEmptyInstance() =>
      ListAuthenticatorsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListAuthenticatorsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListAuthenticatorsRequest>(
          ListAuthenticatorsRequest.$_createMessage);
  static ListAuthenticatorsRequest? _defaultInstance;
}

class ListAuthenticatorsResponse_Authenticator extends $pb.GeneratedMessage {
  factory ListAuthenticatorsResponse_Authenticator({
    $core.String? factorId,
    $core.String? createdAt,
    $core.String? verifiedAt,
  }) {
    final result = ListAuthenticatorsResponse_Authenticator._();
    if (factorId != null) result.factorId = factorId;
    if (createdAt != null) result.createdAt = createdAt;
    if (verifiedAt != null) result.verifiedAt = verifiedAt;
    return result;
  }

  ListAuthenticatorsResponse_Authenticator._();

  factory ListAuthenticatorsResponse_Authenticator.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListAuthenticatorsResponse_Authenticator()
        ..mergeFromBuffer(data, registry);
  factory ListAuthenticatorsResponse_Authenticator.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListAuthenticatorsResponse_Authenticator()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListAuthenticatorsResponse.Authenticator',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance:
          ListAuthenticatorsResponse_Authenticator.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'factorId')
    ..aOS(2, _omitFieldNames ? '' : 'createdAt')
    ..aOS(3, _omitFieldNames ? '' : 'verifiedAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListAuthenticatorsResponse_Authenticator clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListAuthenticatorsResponse_Authenticator copyWith(
          void Function(ListAuthenticatorsResponse_Authenticator) updates) =>
      super.copyWith((message) =>
              updates(message as ListAuthenticatorsResponse_Authenticator))
          as ListAuthenticatorsResponse_Authenticator;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListAuthenticatorsResponse_Authenticator() / ListAuthenticatorsResponse_Authenticator.new instead')
  static ListAuthenticatorsResponse_Authenticator create() =>
      ListAuthenticatorsResponse_Authenticator._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListAuthenticatorsResponse_Authenticator._();
  @$core.override
  ListAuthenticatorsResponse_Authenticator createEmptyInstance() =>
      ListAuthenticatorsResponse_Authenticator._();
  @$core.pragma('dart2js:noInline')
  static ListAuthenticatorsResponse_Authenticator getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              ListAuthenticatorsResponse_Authenticator>(
          ListAuthenticatorsResponse_Authenticator.$_createMessage);
  static ListAuthenticatorsResponse_Authenticator? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get factorId => $_getSZ(0);
  @$pb.TagNumber(1)
  set factorId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFactorId() => $_has(0);
  @$pb.TagNumber(1)
  void clearFactorId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get createdAt => $_getSZ(1);
  @$pb.TagNumber(2)
  set createdAt($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCreatedAt() => $_has(1);
  @$pb.TagNumber(2)
  void clearCreatedAt() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get verifiedAt => $_getSZ(2);
  @$pb.TagNumber(3)
  set verifiedAt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasVerifiedAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearVerifiedAt() => $_clearField(3);
}

class ListAuthenticatorsResponse extends $pb.GeneratedMessage {
  factory ListAuthenticatorsResponse({
    $core.Iterable<ListAuthenticatorsResponse_Authenticator>? authenticators,
  }) {
    final result = ListAuthenticatorsResponse._();
    if (authenticators != null) result.authenticators.addAll(authenticators);
    return result;
  }

  ListAuthenticatorsResponse._();

  factory ListAuthenticatorsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListAuthenticatorsResponse()..mergeFromBuffer(data, registry);
  factory ListAuthenticatorsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListAuthenticatorsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListAuthenticatorsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: ListAuthenticatorsResponse.$_createMessage)
    ..pPM<ListAuthenticatorsResponse_Authenticator>(
        1, _omitFieldNames ? '' : 'authenticators',
        subBuilder: ListAuthenticatorsResponse_Authenticator.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListAuthenticatorsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListAuthenticatorsResponse copyWith(
          void Function(ListAuthenticatorsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListAuthenticatorsResponse))
          as ListAuthenticatorsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListAuthenticatorsResponse() / ListAuthenticatorsResponse.new instead')
  static ListAuthenticatorsResponse create() => ListAuthenticatorsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListAuthenticatorsResponse._();
  @$core.override
  ListAuthenticatorsResponse createEmptyInstance() =>
      ListAuthenticatorsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListAuthenticatorsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListAuthenticatorsResponse>(
          ListAuthenticatorsResponse.$_createMessage);
  static ListAuthenticatorsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ListAuthenticatorsResponse_Authenticator> get authenticators =>
      $_getList(0);
}

class ListSessionsRequest extends $pb.GeneratedMessage {
  factory ListSessionsRequest() => ListSessionsRequest._();

  ListSessionsRequest._();

  factory ListSessionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSessionsRequest()..mergeFromBuffer(data, registry);
  factory ListSessionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSessionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSessionsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: ListSessionsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSessionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSessionsRequest copyWith(void Function(ListSessionsRequest) updates) =>
      super.copyWith((message) => updates(message as ListSessionsRequest))
          as ListSessionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListSessionsRequest() / ListSessionsRequest.new instead')
  static ListSessionsRequest create() => ListSessionsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListSessionsRequest._();
  @$core.override
  ListSessionsRequest createEmptyInstance() => ListSessionsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListSessionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSessionsRequest>(
          ListSessionsRequest.$_createMessage);
  static ListSessionsRequest? _defaultInstance;
}

class ListSessionsResponse_ActiveSession extends $pb.GeneratedMessage {
  factory ListSessionsResponse_ActiveSession({
    $core.String? sessionId,
    $core.String? userAgent,
    $core.String? createdAt,
    $core.String? lastSeenAt,
    $core.bool? current,
  }) {
    final result = ListSessionsResponse_ActiveSession._();
    if (sessionId != null) result.sessionId = sessionId;
    if (userAgent != null) result.userAgent = userAgent;
    if (createdAt != null) result.createdAt = createdAt;
    if (lastSeenAt != null) result.lastSeenAt = lastSeenAt;
    if (current != null) result.current = current;
    return result;
  }

  ListSessionsResponse_ActiveSession._();

  factory ListSessionsResponse_ActiveSession.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSessionsResponse_ActiveSession()..mergeFromBuffer(data, registry);
  factory ListSessionsResponse_ActiveSession.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSessionsResponse_ActiveSession()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSessionsResponse.ActiveSession',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: ListSessionsResponse_ActiveSession.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..aOS(2, _omitFieldNames ? '' : 'userAgent')
    ..aOS(3, _omitFieldNames ? '' : 'createdAt')
    ..aOS(4, _omitFieldNames ? '' : 'lastSeenAt')
    ..aOB(5, _omitFieldNames ? '' : 'current')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSessionsResponse_ActiveSession clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSessionsResponse_ActiveSession copyWith(
          void Function(ListSessionsResponse_ActiveSession) updates) =>
      super.copyWith((message) =>
              updates(message as ListSessionsResponse_ActiveSession))
          as ListSessionsResponse_ActiveSession;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListSessionsResponse_ActiveSession() / ListSessionsResponse_ActiveSession.new instead')
  static ListSessionsResponse_ActiveSession create() =>
      ListSessionsResponse_ActiveSession._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListSessionsResponse_ActiveSession._();
  @$core.override
  ListSessionsResponse_ActiveSession createEmptyInstance() =>
      ListSessionsResponse_ActiveSession._();
  @$core.pragma('dart2js:noInline')
  static ListSessionsResponse_ActiveSession getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSessionsResponse_ActiveSession>(
          ListSessionsResponse_ActiveSession.$_createMessage);
  static ListSessionsResponse_ActiveSession? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get userAgent => $_getSZ(1);
  @$pb.TagNumber(2)
  set userAgent($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUserAgent() => $_has(1);
  @$pb.TagNumber(2)
  void clearUserAgent() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get createdAt => $_getSZ(2);
  @$pb.TagNumber(3)
  set createdAt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCreatedAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearCreatedAt() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get lastSeenAt => $_getSZ(3);
  @$pb.TagNumber(4)
  set lastSeenAt($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLastSeenAt() => $_has(3);
  @$pb.TagNumber(4)
  void clearLastSeenAt() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get current => $_getBF(4);
  @$pb.TagNumber(5)
  set current($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCurrent() => $_has(4);
  @$pb.TagNumber(5)
  void clearCurrent() => $_clearField(5);
}

class ListSessionsResponse extends $pb.GeneratedMessage {
  factory ListSessionsResponse({
    $core.Iterable<ListSessionsResponse_ActiveSession>? sessions,
  }) {
    final result = ListSessionsResponse._();
    if (sessions != null) result.sessions.addAll(sessions);
    return result;
  }

  ListSessionsResponse._();

  factory ListSessionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSessionsResponse()..mergeFromBuffer(data, registry);
  factory ListSessionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSessionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSessionsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: ListSessionsResponse.$_createMessage)
    ..pPM<ListSessionsResponse_ActiveSession>(
        1, _omitFieldNames ? '' : 'sessions',
        subBuilder: ListSessionsResponse_ActiveSession.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSessionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSessionsResponse copyWith(void Function(ListSessionsResponse) updates) =>
      super.copyWith((message) => updates(message as ListSessionsResponse))
          as ListSessionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListSessionsResponse() / ListSessionsResponse.new instead')
  static ListSessionsResponse create() => ListSessionsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListSessionsResponse._();
  @$core.override
  ListSessionsResponse createEmptyInstance() => ListSessionsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListSessionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListSessionsResponse>(
          ListSessionsResponse.$_createMessage);
  static ListSessionsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ListSessionsResponse_ActiveSession> get sessions => $_getList(0);
}

class GetSignupDetailsRequest extends $pb.GeneratedMessage {
  factory GetSignupDetailsRequest({
    $core.Iterable<$core.String>? userIds,
  }) {
    final result = GetSignupDetailsRequest._();
    if (userIds != null) result.userIds.addAll(userIds);
    return result;
  }

  GetSignupDetailsRequest._();

  factory GetSignupDetailsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSignupDetailsRequest()..mergeFromBuffer(data, registry);
  factory GetSignupDetailsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSignupDetailsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSignupDetailsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: GetSignupDetailsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'userIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSignupDetailsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSignupDetailsRequest copyWith(
          void Function(GetSignupDetailsRequest) updates) =>
      super.copyWith((message) => updates(message as GetSignupDetailsRequest))
          as GetSignupDetailsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetSignupDetailsRequest() / GetSignupDetailsRequest.new instead')
  static GetSignupDetailsRequest create() => GetSignupDetailsRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetSignupDetailsRequest._();
  @$core.override
  GetSignupDetailsRequest createEmptyInstance() => GetSignupDetailsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetSignupDetailsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSignupDetailsRequest>(
          GetSignupDetailsRequest.$_createMessage);
  static GetSignupDetailsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get userIds => $_getList(0);
}

class GetSignupDetailsResponse_Entry extends $pb.GeneratedMessage {
  factory GetSignupDetailsResponse_Entry({
    $core.String? userId,
    $core.String? fullName,
    AccountRole? role,
    $core.String? universityId,
    $core.String? emailDomain,
  }) {
    final result = GetSignupDetailsResponse_Entry._();
    if (userId != null) result.userId = userId;
    if (fullName != null) result.fullName = fullName;
    if (role != null) result.role = role;
    if (universityId != null) result.universityId = universityId;
    if (emailDomain != null) result.emailDomain = emailDomain;
    return result;
  }

  GetSignupDetailsResponse_Entry._();

  factory GetSignupDetailsResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSignupDetailsResponse_Entry()..mergeFromBuffer(data, registry);
  factory GetSignupDetailsResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSignupDetailsResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSignupDetailsResponse.Entry',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: GetSignupDetailsResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'fullName')
    ..aE<AccountRole>(3, _omitFieldNames ? '' : 'role',
        enumValues: AccountRole.values)
    ..aOS(4, _omitFieldNames ? '' : 'universityId')
    ..aOS(5, _omitFieldNames ? '' : 'emailDomain')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSignupDetailsResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSignupDetailsResponse_Entry copyWith(
          void Function(GetSignupDetailsResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as GetSignupDetailsResponse_Entry))
          as GetSignupDetailsResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetSignupDetailsResponse_Entry() / GetSignupDetailsResponse_Entry.new instead')
  static GetSignupDetailsResponse_Entry create() =>
      GetSignupDetailsResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetSignupDetailsResponse_Entry._();
  @$core.override
  GetSignupDetailsResponse_Entry createEmptyInstance() =>
      GetSignupDetailsResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static GetSignupDetailsResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSignupDetailsResponse_Entry>(
          GetSignupDetailsResponse_Entry.$_createMessage);
  static GetSignupDetailsResponse_Entry? _defaultInstance;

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
  AccountRole get role => $_getN(2);
  @$pb.TagNumber(3)
  set role(AccountRole value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasRole() => $_has(2);
  @$pb.TagNumber(3)
  void clearRole() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get universityId => $_getSZ(3);
  @$pb.TagNumber(4)
  set universityId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUniversityId() => $_has(3);
  @$pb.TagNumber(4)
  void clearUniversityId() => $_clearField(4);

  /// The domain of the account's email address (not personal data), so people can offer the universities
  /// that own it during onboarding (decision 2026-11-25, W2 Q9).
  @$pb.TagNumber(5)
  $core.String get emailDomain => $_getSZ(4);
  @$pb.TagNumber(5)
  set emailDomain($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasEmailDomain() => $_has(4);
  @$pb.TagNumber(5)
  void clearEmailDomain() => $_clearField(5);
}

class GetSignupDetailsResponse extends $pb.GeneratedMessage {
  factory GetSignupDetailsResponse({
    $core.Iterable<GetSignupDetailsResponse_Entry>? users,
  }) {
    final result = GetSignupDetailsResponse._();
    if (users != null) result.users.addAll(users);
    return result;
  }

  GetSignupDetailsResponse._();

  factory GetSignupDetailsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSignupDetailsResponse()..mergeFromBuffer(data, registry);
  factory GetSignupDetailsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSignupDetailsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSignupDetailsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: GetSignupDetailsResponse.$_createMessage)
    ..pPM<GetSignupDetailsResponse_Entry>(1, _omitFieldNames ? '' : 'users',
        subBuilder: GetSignupDetailsResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSignupDetailsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSignupDetailsResponse copyWith(
          void Function(GetSignupDetailsResponse) updates) =>
      super.copyWith((message) => updates(message as GetSignupDetailsResponse))
          as GetSignupDetailsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetSignupDetailsResponse() / GetSignupDetailsResponse.new instead')
  static GetSignupDetailsResponse create() => GetSignupDetailsResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetSignupDetailsResponse._();
  @$core.override
  GetSignupDetailsResponse createEmptyInstance() =>
      GetSignupDetailsResponse._();
  @$core.pragma('dart2js:noInline')
  static GetSignupDetailsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSignupDetailsResponse>(
          GetSignupDetailsResponse.$_createMessage);
  static GetSignupDetailsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<GetSignupDetailsResponse_Entry> get users => $_getList(0);
}

class CheckEmailDomainsRequest extends $pb.GeneratedMessage {
  factory CheckEmailDomainsRequest({
    $core.Iterable<$core.String>? domains,
  }) {
    final result = CheckEmailDomainsRequest._();
    if (domains != null) result.domains.addAll(domains);
    return result;
  }

  CheckEmailDomainsRequest._();

  factory CheckEmailDomainsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckEmailDomainsRequest()..mergeFromBuffer(data, registry);
  factory CheckEmailDomainsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckEmailDomainsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckEmailDomainsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: CheckEmailDomainsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'domains')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckEmailDomainsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckEmailDomainsRequest copyWith(
          void Function(CheckEmailDomainsRequest) updates) =>
      super.copyWith((message) => updates(message as CheckEmailDomainsRequest))
          as CheckEmailDomainsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckEmailDomainsRequest() / CheckEmailDomainsRequest.new instead')
  static CheckEmailDomainsRequest create() => CheckEmailDomainsRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckEmailDomainsRequest._();
  @$core.override
  CheckEmailDomainsRequest createEmptyInstance() =>
      CheckEmailDomainsRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckEmailDomainsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckEmailDomainsRequest>(
          CheckEmailDomainsRequest.$_createMessage);
  static CheckEmailDomainsRequest? _defaultInstance;

  /// At most 50 domains, lower case.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get domains => $_getList(0);
}

class CheckEmailDomainsResponse_Entry extends $pb.GeneratedMessage {
  factory CheckEmailDomainsResponse_Entry({
    $core.String? domain,
    $core.bool? personal,
  }) {
    final result = CheckEmailDomainsResponse_Entry._();
    if (domain != null) result.domain = domain;
    if (personal != null) result.personal = personal;
    return result;
  }

  CheckEmailDomainsResponse_Entry._();

  factory CheckEmailDomainsResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckEmailDomainsResponse_Entry()..mergeFromBuffer(data, registry);
  factory CheckEmailDomainsResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckEmailDomainsResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckEmailDomainsResponse.Entry',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: CheckEmailDomainsResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'domain')
    ..aOB(2, _omitFieldNames ? '' : 'personal')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckEmailDomainsResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckEmailDomainsResponse_Entry copyWith(
          void Function(CheckEmailDomainsResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as CheckEmailDomainsResponse_Entry))
          as CheckEmailDomainsResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckEmailDomainsResponse_Entry() / CheckEmailDomainsResponse_Entry.new instead')
  static CheckEmailDomainsResponse_Entry create() =>
      CheckEmailDomainsResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      CheckEmailDomainsResponse_Entry._();
  @$core.override
  CheckEmailDomainsResponse_Entry createEmptyInstance() =>
      CheckEmailDomainsResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static CheckEmailDomainsResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckEmailDomainsResponse_Entry>(
          CheckEmailDomainsResponse_Entry.$_createMessage);
  static CheckEmailDomainsResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get domain => $_getSZ(0);
  @$pb.TagNumber(1)
  set domain($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDomain() => $_has(0);
  @$pb.TagNumber(1)
  void clearDomain() => $_clearField(1);

  /// A public email provider's domain (gmail.com, ...), which can never be a university domain.
  @$pb.TagNumber(2)
  $core.bool get personal => $_getBF(1);
  @$pb.TagNumber(2)
  set personal($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPersonal() => $_has(1);
  @$pb.TagNumber(2)
  void clearPersonal() => $_clearField(2);
}

class CheckEmailDomainsResponse extends $pb.GeneratedMessage {
  factory CheckEmailDomainsResponse({
    $core.Iterable<CheckEmailDomainsResponse_Entry>? domains,
  }) {
    final result = CheckEmailDomainsResponse._();
    if (domains != null) result.domains.addAll(domains);
    return result;
  }

  CheckEmailDomainsResponse._();

  factory CheckEmailDomainsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckEmailDomainsResponse()..mergeFromBuffer(data, registry);
  factory CheckEmailDomainsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckEmailDomainsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckEmailDomainsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: CheckEmailDomainsResponse.$_createMessage)
    ..pPM<CheckEmailDomainsResponse_Entry>(1, _omitFieldNames ? '' : 'domains',
        subBuilder: CheckEmailDomainsResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckEmailDomainsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckEmailDomainsResponse copyWith(
          void Function(CheckEmailDomainsResponse) updates) =>
      super.copyWith((message) => updates(message as CheckEmailDomainsResponse))
          as CheckEmailDomainsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckEmailDomainsResponse() / CheckEmailDomainsResponse.new instead')
  static CheckEmailDomainsResponse create() => CheckEmailDomainsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CheckEmailDomainsResponse._();
  @$core.override
  CheckEmailDomainsResponse createEmptyInstance() =>
      CheckEmailDomainsResponse._();
  @$core.pragma('dart2js:noInline')
  static CheckEmailDomainsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckEmailDomainsResponse>(
          CheckEmailDomainsResponse.$_createMessage);
  static CheckEmailDomainsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<CheckEmailDomainsResponse_Entry> get domains => $_getList(0);
}

class ResolveEmailsRequest extends $pb.GeneratedMessage {
  factory ResolveEmailsRequest({
    $core.Iterable<$core.String>? emails,
  }) {
    final result = ResolveEmailsRequest._();
    if (emails != null) result.emails.addAll(emails);
    return result;
  }

  ResolveEmailsRequest._();

  factory ResolveEmailsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveEmailsRequest()..mergeFromBuffer(data, registry);
  factory ResolveEmailsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveEmailsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResolveEmailsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: ResolveEmailsRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'emails')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveEmailsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveEmailsRequest copyWith(void Function(ResolveEmailsRequest) updates) =>
      super.copyWith((message) => updates(message as ResolveEmailsRequest))
          as ResolveEmailsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResolveEmailsRequest() / ResolveEmailsRequest.new instead')
  static ResolveEmailsRequest create() => ResolveEmailsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ResolveEmailsRequest._();
  @$core.override
  ResolveEmailsRequest createEmptyInstance() => ResolveEmailsRequest._();
  @$core.pragma('dart2js:noInline')
  static ResolveEmailsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResolveEmailsRequest>(
          ResolveEmailsRequest.$_createMessage);
  static ResolveEmailsRequest? _defaultInstance;

  /// Lower case; at most 50.
  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get emails => $_getList(0);
}

class ResolveEmailsResponse_Entry extends $pb.GeneratedMessage {
  factory ResolveEmailsResponse_Entry({
    $core.String? email,
    $core.String? userId,
    $core.Iterable<$core.String>? universityIds,
  }) {
    final result = ResolveEmailsResponse_Entry._();
    if (email != null) result.email = email;
    if (userId != null) result.userId = userId;
    if (universityIds != null) result.universityIds.addAll(universityIds);
    return result;
  }

  ResolveEmailsResponse_Entry._();

  factory ResolveEmailsResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveEmailsResponse_Entry()..mergeFromBuffer(data, registry);
  factory ResolveEmailsResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveEmailsResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResolveEmailsResponse.Entry',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: ResolveEmailsResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOS(2, _omitFieldNames ? '' : 'userId')
    ..pPS(3, _omitFieldNames ? '' : 'universityIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveEmailsResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveEmailsResponse_Entry copyWith(
          void Function(ResolveEmailsResponse_Entry) updates) =>
      super.copyWith(
              (message) => updates(message as ResolveEmailsResponse_Entry))
          as ResolveEmailsResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResolveEmailsResponse_Entry() / ResolveEmailsResponse_Entry.new instead')
  static ResolveEmailsResponse_Entry create() =>
      ResolveEmailsResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() =>
      ResolveEmailsResponse_Entry._();
  @$core.override
  ResolveEmailsResponse_Entry createEmptyInstance() =>
      ResolveEmailsResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static ResolveEmailsResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResolveEmailsResponse_Entry>(
          ResolveEmailsResponse_Entry.$_createMessage);
  static ResolveEmailsResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  /// The confirmed account with this address; empty for none.
  @$pb.TagNumber(2)
  $core.String get userId => $_getSZ(1);
  @$pb.TagNumber(2)
  set userId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUserId() => $_has(1);
  @$pb.TagNumber(2)
  void clearUserId() => $_clearField(2);

  /// Universities whose email domains include this address's domain.
  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get universityIds => $_getList(2);
}

class ResolveEmailsResponse extends $pb.GeneratedMessage {
  factory ResolveEmailsResponse({
    $core.Iterable<ResolveEmailsResponse_Entry>? emails,
  }) {
    final result = ResolveEmailsResponse._();
    if (emails != null) result.emails.addAll(emails);
    return result;
  }

  ResolveEmailsResponse._();

  factory ResolveEmailsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveEmailsResponse()..mergeFromBuffer(data, registry);
  factory ResolveEmailsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResolveEmailsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResolveEmailsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: ResolveEmailsResponse.$_createMessage)
    ..pPM<ResolveEmailsResponse_Entry>(1, _omitFieldNames ? '' : 'emails',
        subBuilder: ResolveEmailsResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveEmailsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResolveEmailsResponse copyWith(
          void Function(ResolveEmailsResponse) updates) =>
      super.copyWith((message) => updates(message as ResolveEmailsResponse))
          as ResolveEmailsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResolveEmailsResponse() / ResolveEmailsResponse.new instead')
  static ResolveEmailsResponse create() => ResolveEmailsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ResolveEmailsResponse._();
  @$core.override
  ResolveEmailsResponse createEmptyInstance() => ResolveEmailsResponse._();
  @$core.pragma('dart2js:noInline')
  static ResolveEmailsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResolveEmailsResponse>(
          ResolveEmailsResponse.$_createMessage);
  static ResolveEmailsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ResolveEmailsResponse_Entry> get emails => $_getList(0);
}

class EmailsOfRequest extends $pb.GeneratedMessage {
  factory EmailsOfRequest({
    $core.Iterable<$core.String>? userIds,
  }) {
    final result = EmailsOfRequest._();
    if (userIds != null) result.userIds.addAll(userIds);
    return result;
  }

  EmailsOfRequest._();

  factory EmailsOfRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EmailsOfRequest()..mergeFromBuffer(data, registry);
  factory EmailsOfRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EmailsOfRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EmailsOfRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: EmailsOfRequest.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'userIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EmailsOfRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EmailsOfRequest copyWith(void Function(EmailsOfRequest) updates) =>
      super.copyWith((message) => updates(message as EmailsOfRequest))
          as EmailsOfRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EmailsOfRequest() / EmailsOfRequest.new instead')
  static EmailsOfRequest create() => EmailsOfRequest._();
  static $pb.GeneratedMessage $_createMessage() => EmailsOfRequest._();
  @$core.override
  EmailsOfRequest createEmptyInstance() => EmailsOfRequest._();
  @$core.pragma('dart2js:noInline')
  static EmailsOfRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EmailsOfRequest>(
          EmailsOfRequest.$_createMessage);
  static EmailsOfRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get userIds => $_getList(0);
}

class EmailsOfResponse_Entry extends $pb.GeneratedMessage {
  factory EmailsOfResponse_Entry({
    $core.String? userId,
    $core.String? email,
    $core.bool? confirmed,
    $core.bool? banned,
    $core.bool? twoFactor,
  }) {
    final result = EmailsOfResponse_Entry._();
    if (userId != null) result.userId = userId;
    if (email != null) result.email = email;
    if (confirmed != null) result.confirmed = confirmed;
    if (banned != null) result.banned = banned;
    if (twoFactor != null) result.twoFactor = twoFactor;
    return result;
  }

  EmailsOfResponse_Entry._();

  factory EmailsOfResponse_Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EmailsOfResponse_Entry()..mergeFromBuffer(data, registry);
  factory EmailsOfResponse_Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EmailsOfResponse_Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EmailsOfResponse.Entry',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: EmailsOfResponse_Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'email')
    ..aOB(3, _omitFieldNames ? '' : 'confirmed')
    ..aOB(4, _omitFieldNames ? '' : 'banned')
    ..aOB(5, _omitFieldNames ? '' : 'twoFactor')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EmailsOfResponse_Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EmailsOfResponse_Entry copyWith(
          void Function(EmailsOfResponse_Entry) updates) =>
      super.copyWith((message) => updates(message as EmailsOfResponse_Entry))
          as EmailsOfResponse_Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use EmailsOfResponse_Entry() / EmailsOfResponse_Entry.new instead')
  static EmailsOfResponse_Entry create() => EmailsOfResponse_Entry._();
  static $pb.GeneratedMessage $_createMessage() => EmailsOfResponse_Entry._();
  @$core.override
  EmailsOfResponse_Entry createEmptyInstance() => EmailsOfResponse_Entry._();
  @$core.pragma('dart2js:noInline')
  static EmailsOfResponse_Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EmailsOfResponse_Entry>(
          EmailsOfResponse_Entry.$_createMessage);
  static EmailsOfResponse_Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get email => $_getSZ(1);
  @$pb.TagNumber(2)
  set email($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmail() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmail() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get confirmed => $_getBF(2);
  @$pb.TagNumber(3)
  set confirmed($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasConfirmed() => $_has(2);
  @$pb.TagNumber(3)
  void clearConfirmed() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get banned => $_getBF(3);
  @$pb.TagNumber(4)
  set banned($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasBanned() => $_has(3);
  @$pb.TagNumber(4)
  void clearBanned() => $_clearField(4);

  /// A verified authenticator (market's owner assignment, W11).
  @$pb.TagNumber(5)
  $core.bool get twoFactor => $_getBF(4);
  @$pb.TagNumber(5)
  set twoFactor($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTwoFactor() => $_has(4);
  @$pb.TagNumber(5)
  void clearTwoFactor() => $_clearField(5);
}

class EmailsOfResponse extends $pb.GeneratedMessage {
  factory EmailsOfResponse({
    $core.Iterable<EmailsOfResponse_Entry>? users,
  }) {
    final result = EmailsOfResponse._();
    if (users != null) result.users.addAll(users);
    return result;
  }

  EmailsOfResponse._();

  factory EmailsOfResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EmailsOfResponse()..mergeFromBuffer(data, registry);
  factory EmailsOfResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EmailsOfResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EmailsOfResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: EmailsOfResponse.$_createMessage)
    ..pPM<EmailsOfResponse_Entry>(1, _omitFieldNames ? '' : 'users',
        subBuilder: EmailsOfResponse_Entry.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EmailsOfResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EmailsOfResponse copyWith(void Function(EmailsOfResponse) updates) =>
      super.copyWith((message) => updates(message as EmailsOfResponse))
          as EmailsOfResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EmailsOfResponse() / EmailsOfResponse.new instead')
  static EmailsOfResponse create() => EmailsOfResponse._();
  static $pb.GeneratedMessage $_createMessage() => EmailsOfResponse._();
  @$core.override
  EmailsOfResponse createEmptyInstance() => EmailsOfResponse._();
  @$core.pragma('dart2js:noInline')
  static EmailsOfResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EmailsOfResponse>(
          EmailsOfResponse.$_createMessage);
  static EmailsOfResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<EmailsOfResponse_Entry> get users => $_getList(0);
}

class SendAddressCodeRequest extends $pb.GeneratedMessage {
  factory SendAddressCodeRequest({
    $core.String? email,
    $core.String? purpose,
    $core.String? about,
  }) {
    final result = SendAddressCodeRequest._();
    if (email != null) result.email = email;
    if (purpose != null) result.purpose = purpose;
    if (about != null) result.about = about;
    return result;
  }

  SendAddressCodeRequest._();

  factory SendAddressCodeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendAddressCodeRequest()..mergeFromBuffer(data, registry);
  factory SendAddressCodeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendAddressCodeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendAddressCodeRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SendAddressCodeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOS(2, _omitFieldNames ? '' : 'purpose')
    ..aOS(3, _omitFieldNames ? '' : 'about')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendAddressCodeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendAddressCodeRequest copyWith(
          void Function(SendAddressCodeRequest) updates) =>
      super.copyWith((message) => updates(message as SendAddressCodeRequest))
          as SendAddressCodeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SendAddressCodeRequest() / SendAddressCodeRequest.new instead')
  static SendAddressCodeRequest create() => SendAddressCodeRequest._();
  static $pb.GeneratedMessage $_createMessage() => SendAddressCodeRequest._();
  @$core.override
  SendAddressCodeRequest createEmptyInstance() => SendAddressCodeRequest._();
  @$core.pragma('dart2js:noInline')
  static SendAddressCodeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SendAddressCodeRequest>(
          SendAddressCodeRequest.$_createMessage);
  static SendAddressCodeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  /// event_guest
  @$pb.TagNumber(2)
  $core.String get purpose => $_getSZ(1);
  @$pb.TagNumber(2)
  set purpose($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPurpose() => $_has(1);
  @$pb.TagNumber(2)
  void clearPurpose() => $_clearField(2);

  /// What the code is for, shown in the email (the event's title).
  @$pb.TagNumber(3)
  $core.String get about => $_getSZ(2);
  @$pb.TagNumber(3)
  set about($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAbout() => $_has(2);
  @$pb.TagNumber(3)
  void clearAbout() => $_clearField(3);
}

class SendAddressCodeResponse extends $pb.GeneratedMessage {
  factory SendAddressCodeResponse({
    $core.String? challengeId,
  }) {
    final result = SendAddressCodeResponse._();
    if (challengeId != null) result.challengeId = challengeId;
    return result;
  }

  SendAddressCodeResponse._();

  factory SendAddressCodeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendAddressCodeResponse()..mergeFromBuffer(data, registry);
  factory SendAddressCodeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendAddressCodeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendAddressCodeResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SendAddressCodeResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'challengeId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendAddressCodeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendAddressCodeResponse copyWith(
          void Function(SendAddressCodeResponse) updates) =>
      super.copyWith((message) => updates(message as SendAddressCodeResponse))
          as SendAddressCodeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SendAddressCodeResponse() / SendAddressCodeResponse.new instead')
  static SendAddressCodeResponse create() => SendAddressCodeResponse._();
  static $pb.GeneratedMessage $_createMessage() => SendAddressCodeResponse._();
  @$core.override
  SendAddressCodeResponse createEmptyInstance() => SendAddressCodeResponse._();
  @$core.pragma('dart2js:noInline')
  static SendAddressCodeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SendAddressCodeResponse>(
          SendAddressCodeResponse.$_createMessage);
  static SendAddressCodeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get challengeId => $_getSZ(0);
  @$pb.TagNumber(1)
  set challengeId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasChallengeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearChallengeId() => $_clearField(1);
}

class CheckAddressCodeRequest extends $pb.GeneratedMessage {
  factory CheckAddressCodeRequest({
    $core.String? challengeId,
    $core.String? email,
    $core.String? purpose,
    $core.String? code,
  }) {
    final result = CheckAddressCodeRequest._();
    if (challengeId != null) result.challengeId = challengeId;
    if (email != null) result.email = email;
    if (purpose != null) result.purpose = purpose;
    if (code != null) result.code = code;
    return result;
  }

  CheckAddressCodeRequest._();

  factory CheckAddressCodeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckAddressCodeRequest()..mergeFromBuffer(data, registry);
  factory CheckAddressCodeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckAddressCodeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckAddressCodeRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: CheckAddressCodeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'challengeId')
    ..aOS(2, _omitFieldNames ? '' : 'email')
    ..aOS(3, _omitFieldNames ? '' : 'purpose')
    ..aOS(4, _omitFieldNames ? '' : 'code')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckAddressCodeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckAddressCodeRequest copyWith(
          void Function(CheckAddressCodeRequest) updates) =>
      super.copyWith((message) => updates(message as CheckAddressCodeRequest))
          as CheckAddressCodeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckAddressCodeRequest() / CheckAddressCodeRequest.new instead')
  static CheckAddressCodeRequest create() => CheckAddressCodeRequest._();
  static $pb.GeneratedMessage $_createMessage() => CheckAddressCodeRequest._();
  @$core.override
  CheckAddressCodeRequest createEmptyInstance() => CheckAddressCodeRequest._();
  @$core.pragma('dart2js:noInline')
  static CheckAddressCodeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckAddressCodeRequest>(
          CheckAddressCodeRequest.$_createMessage);
  static CheckAddressCodeRequest? _defaultInstance;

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
  $core.String get purpose => $_getSZ(2);
  @$pb.TagNumber(3)
  set purpose($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPurpose() => $_has(2);
  @$pb.TagNumber(3)
  void clearPurpose() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get code => $_getSZ(3);
  @$pb.TagNumber(4)
  set code($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCode() => $_has(3);
  @$pb.TagNumber(4)
  void clearCode() => $_clearField(4);
}

class CheckAddressCodeResponse extends $pb.GeneratedMessage {
  factory CheckAddressCodeResponse({
    $core.String? result,
  }) {
    final result$ = CheckAddressCodeResponse._();
    if (result != null) result$.result = result;
    return result$;
  }

  CheckAddressCodeResponse._();

  factory CheckAddressCodeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckAddressCodeResponse()..mergeFromBuffer(data, registry);
  factory CheckAddressCodeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CheckAddressCodeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CheckAddressCodeResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: CheckAddressCodeResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'result')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckAddressCodeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CheckAddressCodeResponse copyWith(
          void Function(CheckAddressCodeResponse) updates) =>
      super.copyWith((message) => updates(message as CheckAddressCodeResponse))
          as CheckAddressCodeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CheckAddressCodeResponse() / CheckAddressCodeResponse.new instead')
  static CheckAddressCodeResponse create() => CheckAddressCodeResponse._();
  static $pb.GeneratedMessage $_createMessage() => CheckAddressCodeResponse._();
  @$core.override
  CheckAddressCodeResponse createEmptyInstance() =>
      CheckAddressCodeResponse._();
  @$core.pragma('dart2js:noInline')
  static CheckAddressCodeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CheckAddressCodeResponse>(
          CheckAddressCodeResponse.$_createMessage);
  static CheckAddressCodeResponse? _defaultInstance;

  /// ok | wrong | expired
  @$pb.TagNumber(1)
  $core.String get result => $_getSZ(0);
  @$pb.TagNumber(1)
  set result($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasResult() => $_has(0);
  @$pb.TagNumber(1)
  void clearResult() => $_clearField(1);
}

class SignUpRequest extends $pb.GeneratedMessage {
  factory SignUpRequest({
    $core.String? email,
    $core.String? password,
    AccountRole? role,
    $core.String? universityId,
    $core.String? fullName,
    $core.int? agreementVersion,
    $core.String? captchaToken,
  }) {
    final result = SignUpRequest._();
    if (email != null) result.email = email;
    if (password != null) result.password = password;
    if (role != null) result.role = role;
    if (universityId != null) result.universityId = universityId;
    if (fullName != null) result.fullName = fullName;
    if (agreementVersion != null) result.agreementVersion = agreementVersion;
    if (captchaToken != null) result.captchaToken = captchaToken;
    return result;
  }

  SignUpRequest._();

  factory SignUpRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignUpRequest()..mergeFromBuffer(data, registry);
  factory SignUpRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignUpRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SignUpRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SignUpRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOS(2, _omitFieldNames ? '' : 'password')
    ..aE<AccountRole>(3, _omitFieldNames ? '' : 'role',
        enumValues: AccountRole.values)
    ..aOS(4, _omitFieldNames ? '' : 'universityId')
    ..aOS(5, _omitFieldNames ? '' : 'fullName')
    ..aI(6, _omitFieldNames ? '' : 'agreementVersion',
        fieldType: $pb.PbFieldType.OU3)
    ..aOS(7, _omitFieldNames ? '' : 'captchaToken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignUpRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignUpRequest copyWith(void Function(SignUpRequest) updates) =>
      super.copyWith((message) => updates(message as SignUpRequest))
          as SignUpRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SignUpRequest() / SignUpRequest.new instead')
  static SignUpRequest create() => SignUpRequest._();
  static $pb.GeneratedMessage $_createMessage() => SignUpRequest._();
  @$core.override
  SignUpRequest createEmptyInstance() => SignUpRequest._();
  @$core.pragma('dart2js:noInline')
  static SignUpRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SignUpRequest>(
          SignUpRequest.$_createMessage);
  static SignUpRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get password => $_getSZ(1);
  @$pb.TagNumber(2)
  set password($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearPassword() => $_clearField(2);

  @$pb.TagNumber(3)
  AccountRole get role => $_getN(2);
  @$pb.TagNumber(3)
  set role(AccountRole value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasRole() => $_has(2);
  @$pb.TagNumber(3)
  void clearRole() => $_clearField(3);

  /// Chosen when one email domain belongs to several universities.
  @$pb.TagNumber(4)
  $core.String get universityId => $_getSZ(3);
  @$pb.TagNumber(4)
  set universityId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUniversityId() => $_has(3);
  @$pb.TagNumber(4)
  void clearUniversityId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get fullName => $_getSZ(4);
  @$pb.TagNumber(5)
  set fullName($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasFullName() => $_has(4);
  @$pb.TagNumber(5)
  void clearFullName() => $_clearField(5);

  /// The agreement version the user ticked on the signup page.
  @$pb.TagNumber(6)
  $core.int get agreementVersion => $_getIZ(5);
  @$pb.TagNumber(6)
  set agreementVersion($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAgreementVersion() => $_has(5);
  @$pb.TagNumber(6)
  void clearAgreementVersion() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get captchaToken => $_getSZ(6);
  @$pb.TagNumber(7)
  set captchaToken($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCaptchaToken() => $_has(6);
  @$pb.TagNumber(7)
  void clearCaptchaToken() => $_clearField(7);
}

class SignUpResponse extends $pb.GeneratedMessage {
  factory SignUpResponse({
    $core.String? userId,
    $core.bool? verificationSent,
  }) {
    final result = SignUpResponse._();
    if (userId != null) result.userId = userId;
    if (verificationSent != null) result.verificationSent = verificationSent;
    return result;
  }

  SignUpResponse._();

  factory SignUpResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignUpResponse()..mergeFromBuffer(data, registry);
  factory SignUpResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignUpResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SignUpResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SignUpResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOB(2, _omitFieldNames ? '' : 'verificationSent')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignUpResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignUpResponse copyWith(void Function(SignUpResponse) updates) =>
      super.copyWith((message) => updates(message as SignUpResponse))
          as SignUpResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SignUpResponse() / SignUpResponse.new instead')
  static SignUpResponse create() => SignUpResponse._();
  static $pb.GeneratedMessage $_createMessage() => SignUpResponse._();
  @$core.override
  SignUpResponse createEmptyInstance() => SignUpResponse._();
  @$core.pragma('dart2js:noInline')
  static SignUpResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SignUpResponse>(
          SignUpResponse.$_createMessage);
  static SignUpResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  /// True when an email code was sent to confirm the address.
  @$pb.TagNumber(2)
  $core.bool get verificationSent => $_getBF(1);
  @$pb.TagNumber(2)
  set verificationSent($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasVerificationSent() => $_has(1);
  @$pb.TagNumber(2)
  void clearVerificationSent() => $_clearField(2);
}

class VerifyEmailRequest extends $pb.GeneratedMessage {
  factory VerifyEmailRequest({
    $core.String? email,
    $core.String? code,
  }) {
    final result = VerifyEmailRequest._();
    if (email != null) result.email = email;
    if (code != null) result.code = code;
    return result;
  }

  VerifyEmailRequest._();

  factory VerifyEmailRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyEmailRequest()..mergeFromBuffer(data, registry);
  factory VerifyEmailRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyEmailRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifyEmailRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: VerifyEmailRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOS(2, _omitFieldNames ? '' : 'code')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyEmailRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyEmailRequest copyWith(void Function(VerifyEmailRequest) updates) =>
      super.copyWith((message) => updates(message as VerifyEmailRequest))
          as VerifyEmailRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VerifyEmailRequest() / VerifyEmailRequest.new instead')
  static VerifyEmailRequest create() => VerifyEmailRequest._();
  static $pb.GeneratedMessage $_createMessage() => VerifyEmailRequest._();
  @$core.override
  VerifyEmailRequest createEmptyInstance() => VerifyEmailRequest._();
  @$core.pragma('dart2js:noInline')
  static VerifyEmailRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VerifyEmailRequest>(
          VerifyEmailRequest.$_createMessage);
  static VerifyEmailRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get code => $_getSZ(1);
  @$pb.TagNumber(2)
  set code($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearCode() => $_clearField(2);
}

class VerifyEmailResponse extends $pb.GeneratedMessage {
  factory VerifyEmailResponse({
    Session? session,
  }) {
    final result = VerifyEmailResponse._();
    if (session != null) result.session = session;
    return result;
  }

  VerifyEmailResponse._();

  factory VerifyEmailResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyEmailResponse()..mergeFromBuffer(data, registry);
  factory VerifyEmailResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyEmailResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifyEmailResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: VerifyEmailResponse.$_createMessage)
    ..aOM<Session>(1, _omitFieldNames ? '' : 'session',
        subBuilder: Session.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyEmailResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyEmailResponse copyWith(void Function(VerifyEmailResponse) updates) =>
      super.copyWith((message) => updates(message as VerifyEmailResponse))
          as VerifyEmailResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use VerifyEmailResponse() / VerifyEmailResponse.new instead')
  static VerifyEmailResponse create() => VerifyEmailResponse._();
  static $pb.GeneratedMessage $_createMessage() => VerifyEmailResponse._();
  @$core.override
  VerifyEmailResponse createEmptyInstance() => VerifyEmailResponse._();
  @$core.pragma('dart2js:noInline')
  static VerifyEmailResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VerifyEmailResponse>(
          VerifyEmailResponse.$_createMessage);
  static VerifyEmailResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Session get session => $_getN(0);
  @$pb.TagNumber(1)
  set session(Session value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSession() => $_has(0);
  @$pb.TagNumber(1)
  void clearSession() => $_clearField(1);
  @$pb.TagNumber(1)
  Session ensureSession() => $_ensure(0);
}

class RequestEmailCodeRequest extends $pb.GeneratedMessage {
  factory RequestEmailCodeRequest({
    $core.String? email,
    $core.String? captchaToken,
    $core.bool? verify,
  }) {
    final result = RequestEmailCodeRequest._();
    if (email != null) result.email = email;
    if (captchaToken != null) result.captchaToken = captchaToken;
    if (verify != null) result.verify = verify;
    return result;
  }

  RequestEmailCodeRequest._();

  factory RequestEmailCodeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestEmailCodeRequest()..mergeFromBuffer(data, registry);
  factory RequestEmailCodeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestEmailCodeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestEmailCodeRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: RequestEmailCodeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOS(2, _omitFieldNames ? '' : 'captchaToken')
    ..aOB(3, _omitFieldNames ? '' : 'verify')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestEmailCodeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestEmailCodeRequest copyWith(
          void Function(RequestEmailCodeRequest) updates) =>
      super.copyWith((message) => updates(message as RequestEmailCodeRequest))
          as RequestEmailCodeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RequestEmailCodeRequest() / RequestEmailCodeRequest.new instead')
  static RequestEmailCodeRequest create() => RequestEmailCodeRequest._();
  static $pb.GeneratedMessage $_createMessage() => RequestEmailCodeRequest._();
  @$core.override
  RequestEmailCodeRequest createEmptyInstance() => RequestEmailCodeRequest._();
  @$core.pragma('dart2js:noInline')
  static RequestEmailCodeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestEmailCodeRequest>(
          RequestEmailCodeRequest.$_createMessage);
  static RequestEmailCodeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get captchaToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set captchaToken($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCaptchaToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearCaptchaToken() => $_clearField(2);

  /// True to resend the sign-up confirmation code to an unconfirmed account (3 an hour), instead of a sign-in code.
  @$pb.TagNumber(3)
  $core.bool get verify => $_getBF(2);
  @$pb.TagNumber(3)
  set verify($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasVerify() => $_has(2);
  @$pb.TagNumber(3)
  void clearVerify() => $_clearField(3);
}

class RequestEmailCodeResponse extends $pb.GeneratedMessage {
  factory RequestEmailCodeResponse() => RequestEmailCodeResponse._();

  RequestEmailCodeResponse._();

  factory RequestEmailCodeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestEmailCodeResponse()..mergeFromBuffer(data, registry);
  factory RequestEmailCodeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestEmailCodeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestEmailCodeResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: RequestEmailCodeResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestEmailCodeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestEmailCodeResponse copyWith(
          void Function(RequestEmailCodeResponse) updates) =>
      super.copyWith((message) => updates(message as RequestEmailCodeResponse))
          as RequestEmailCodeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RequestEmailCodeResponse() / RequestEmailCodeResponse.new instead')
  static RequestEmailCodeResponse create() => RequestEmailCodeResponse._();
  static $pb.GeneratedMessage $_createMessage() => RequestEmailCodeResponse._();
  @$core.override
  RequestEmailCodeResponse createEmptyInstance() =>
      RequestEmailCodeResponse._();
  @$core.pragma('dart2js:noInline')
  static RequestEmailCodeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestEmailCodeResponse>(
          RequestEmailCodeResponse.$_createMessage);
  static RequestEmailCodeResponse? _defaultInstance;
}

class SignInWithCodeRequest extends $pb.GeneratedMessage {
  factory SignInWithCodeRequest({
    $core.String? email,
    $core.String? code,
    $core.String? deviceHash,
    $core.String? ipHash,
    $core.String? userAgent,
  }) {
    final result = SignInWithCodeRequest._();
    if (email != null) result.email = email;
    if (code != null) result.code = code;
    if (deviceHash != null) result.deviceHash = deviceHash;
    if (ipHash != null) result.ipHash = ipHash;
    if (userAgent != null) result.userAgent = userAgent;
    return result;
  }

  SignInWithCodeRequest._();

  factory SignInWithCodeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignInWithCodeRequest()..mergeFromBuffer(data, registry);
  factory SignInWithCodeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignInWithCodeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SignInWithCodeRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SignInWithCodeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOS(2, _omitFieldNames ? '' : 'code')
    ..aOS(3, _omitFieldNames ? '' : 'deviceHash')
    ..aOS(4, _omitFieldNames ? '' : 'ipHash')
    ..aOS(5, _omitFieldNames ? '' : 'userAgent')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignInWithCodeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignInWithCodeRequest copyWith(
          void Function(SignInWithCodeRequest) updates) =>
      super.copyWith((message) => updates(message as SignInWithCodeRequest))
          as SignInWithCodeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SignInWithCodeRequest() / SignInWithCodeRequest.new instead')
  static SignInWithCodeRequest create() => SignInWithCodeRequest._();
  static $pb.GeneratedMessage $_createMessage() => SignInWithCodeRequest._();
  @$core.override
  SignInWithCodeRequest createEmptyInstance() => SignInWithCodeRequest._();
  @$core.pragma('dart2js:noInline')
  static SignInWithCodeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SignInWithCodeRequest>(
          SignInWithCodeRequest.$_createMessage);
  static SignInWithCodeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get code => $_getSZ(1);
  @$pb.TagNumber(2)
  set code($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearCode() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get deviceHash => $_getSZ(2);
  @$pb.TagNumber(3)
  set deviceHash($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDeviceHash() => $_has(2);
  @$pb.TagNumber(3)
  void clearDeviceHash() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get ipHash => $_getSZ(3);
  @$pb.TagNumber(4)
  set ipHash($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIpHash() => $_has(3);
  @$pb.TagNumber(4)
  void clearIpHash() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get userAgent => $_getSZ(4);
  @$pb.TagNumber(5)
  set userAgent($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasUserAgent() => $_has(4);
  @$pb.TagNumber(5)
  void clearUserAgent() => $_clearField(5);
}

class SignInWithCodeResponse extends $pb.GeneratedMessage {
  factory SignInWithCodeResponse({
    Session? session,
  }) {
    final result = SignInWithCodeResponse._();
    if (session != null) result.session = session;
    return result;
  }

  SignInWithCodeResponse._();

  factory SignInWithCodeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignInWithCodeResponse()..mergeFromBuffer(data, registry);
  factory SignInWithCodeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignInWithCodeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SignInWithCodeResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SignInWithCodeResponse.$_createMessage)
    ..aOM<Session>(1, _omitFieldNames ? '' : 'session',
        subBuilder: Session.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignInWithCodeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignInWithCodeResponse copyWith(
          void Function(SignInWithCodeResponse) updates) =>
      super.copyWith((message) => updates(message as SignInWithCodeResponse))
          as SignInWithCodeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SignInWithCodeResponse() / SignInWithCodeResponse.new instead')
  static SignInWithCodeResponse create() => SignInWithCodeResponse._();
  static $pb.GeneratedMessage $_createMessage() => SignInWithCodeResponse._();
  @$core.override
  SignInWithCodeResponse createEmptyInstance() => SignInWithCodeResponse._();
  @$core.pragma('dart2js:noInline')
  static SignInWithCodeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SignInWithCodeResponse>(
          SignInWithCodeResponse.$_createMessage);
  static SignInWithCodeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Session get session => $_getN(0);
  @$pb.TagNumber(1)
  set session(Session value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSession() => $_has(0);
  @$pb.TagNumber(1)
  void clearSession() => $_clearField(1);
  @$pb.TagNumber(1)
  Session ensureSession() => $_ensure(0);
}

class SignInPasswordRequest extends $pb.GeneratedMessage {
  factory SignInPasswordRequest({
    $core.String? email,
    $core.String? password,
    $core.String? deviceHash,
    $core.String? ipHash,
    $core.String? userAgent,
    $core.String? captchaToken,
  }) {
    final result = SignInPasswordRequest._();
    if (email != null) result.email = email;
    if (password != null) result.password = password;
    if (deviceHash != null) result.deviceHash = deviceHash;
    if (ipHash != null) result.ipHash = ipHash;
    if (userAgent != null) result.userAgent = userAgent;
    if (captchaToken != null) result.captchaToken = captchaToken;
    return result;
  }

  SignInPasswordRequest._();

  factory SignInPasswordRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignInPasswordRequest()..mergeFromBuffer(data, registry);
  factory SignInPasswordRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignInPasswordRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SignInPasswordRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SignInPasswordRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOS(2, _omitFieldNames ? '' : 'password')
    ..aOS(3, _omitFieldNames ? '' : 'deviceHash')
    ..aOS(4, _omitFieldNames ? '' : 'ipHash')
    ..aOS(5, _omitFieldNames ? '' : 'userAgent')
    ..aOS(6, _omitFieldNames ? '' : 'captchaToken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignInPasswordRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignInPasswordRequest copyWith(
          void Function(SignInPasswordRequest) updates) =>
      super.copyWith((message) => updates(message as SignInPasswordRequest))
          as SignInPasswordRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SignInPasswordRequest() / SignInPasswordRequest.new instead')
  static SignInPasswordRequest create() => SignInPasswordRequest._();
  static $pb.GeneratedMessage $_createMessage() => SignInPasswordRequest._();
  @$core.override
  SignInPasswordRequest createEmptyInstance() => SignInPasswordRequest._();
  @$core.pragma('dart2js:noInline')
  static SignInPasswordRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SignInPasswordRequest>(
          SignInPasswordRequest.$_createMessage);
  static SignInPasswordRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get password => $_getSZ(1);
  @$pb.TagNumber(2)
  set password($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearPassword() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get deviceHash => $_getSZ(2);
  @$pb.TagNumber(3)
  set deviceHash($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDeviceHash() => $_has(2);
  @$pb.TagNumber(3)
  void clearDeviceHash() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get ipHash => $_getSZ(3);
  @$pb.TagNumber(4)
  set ipHash($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIpHash() => $_has(3);
  @$pb.TagNumber(4)
  void clearIpHash() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get userAgent => $_getSZ(4);
  @$pb.TagNumber(5)
  set userAgent($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasUserAgent() => $_has(4);
  @$pb.TagNumber(5)
  void clearUserAgent() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get captchaToken => $_getSZ(5);
  @$pb.TagNumber(6)
  set captchaToken($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCaptchaToken() => $_has(5);
  @$pb.TagNumber(6)
  void clearCaptchaToken() => $_clearField(6);
}

class SignInPasswordResponse extends $pb.GeneratedMessage {
  factory SignInPasswordResponse({
    Session? session,
    $core.bool? twoFactorRequired,
  }) {
    final result = SignInPasswordResponse._();
    if (session != null) result.session = session;
    if (twoFactorRequired != null) result.twoFactorRequired = twoFactorRequired;
    return result;
  }

  SignInPasswordResponse._();

  factory SignInPasswordResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignInPasswordResponse()..mergeFromBuffer(data, registry);
  factory SignInPasswordResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignInPasswordResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SignInPasswordResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SignInPasswordResponse.$_createMessage)
    ..aOM<Session>(1, _omitFieldNames ? '' : 'session',
        subBuilder: Session.$_createMessage)
    ..aOB(2, _omitFieldNames ? '' : 'twoFactorRequired')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignInPasswordResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignInPasswordResponse copyWith(
          void Function(SignInPasswordResponse) updates) =>
      super.copyWith((message) => updates(message as SignInPasswordResponse))
          as SignInPasswordResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SignInPasswordResponse() / SignInPasswordResponse.new instead')
  static SignInPasswordResponse create() => SignInPasswordResponse._();
  static $pb.GeneratedMessage $_createMessage() => SignInPasswordResponse._();
  @$core.override
  SignInPasswordResponse createEmptyInstance() => SignInPasswordResponse._();
  @$core.pragma('dart2js:noInline')
  static SignInPasswordResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SignInPasswordResponse>(
          SignInPasswordResponse.$_createMessage);
  static SignInPasswordResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Session get session => $_getN(0);
  @$pb.TagNumber(1)
  set session(Session value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSession() => $_has(0);
  @$pb.TagNumber(1)
  void clearSession() => $_clearField(1);
  @$pb.TagNumber(1)
  Session ensureSession() => $_ensure(0);

  /// True when the session needs a two-factor step before staff or portal areas.
  @$pb.TagNumber(2)
  $core.bool get twoFactorRequired => $_getBF(1);
  @$pb.TagNumber(2)
  set twoFactorRequired($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTwoFactorRequired() => $_has(1);
  @$pb.TagNumber(2)
  void clearTwoFactorRequired() => $_clearField(2);
}

class SignInWithGoogleRequest extends $pb.GeneratedMessage {
  factory SignInWithGoogleRequest({
    $core.String? code,
    $core.String? codeVerifier,
    $core.String? redirectUri,
    $core.String? deviceHash,
    $core.String? ipHash,
    $core.String? userAgent,
    $core.int? agreementVersion,
  }) {
    final result = SignInWithGoogleRequest._();
    if (code != null) result.code = code;
    if (codeVerifier != null) result.codeVerifier = codeVerifier;
    if (redirectUri != null) result.redirectUri = redirectUri;
    if (deviceHash != null) result.deviceHash = deviceHash;
    if (ipHash != null) result.ipHash = ipHash;
    if (userAgent != null) result.userAgent = userAgent;
    if (agreementVersion != null) result.agreementVersion = agreementVersion;
    return result;
  }

  SignInWithGoogleRequest._();

  factory SignInWithGoogleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignInWithGoogleRequest()..mergeFromBuffer(data, registry);
  factory SignInWithGoogleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignInWithGoogleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SignInWithGoogleRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SignInWithGoogleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'codeVerifier')
    ..aOS(3, _omitFieldNames ? '' : 'redirectUri')
    ..aOS(4, _omitFieldNames ? '' : 'deviceHash')
    ..aOS(5, _omitFieldNames ? '' : 'ipHash')
    ..aOS(6, _omitFieldNames ? '' : 'userAgent')
    ..aI(7, _omitFieldNames ? '' : 'agreementVersion',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignInWithGoogleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignInWithGoogleRequest copyWith(
          void Function(SignInWithGoogleRequest) updates) =>
      super.copyWith((message) => updates(message as SignInWithGoogleRequest))
          as SignInWithGoogleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SignInWithGoogleRequest() / SignInWithGoogleRequest.new instead')
  static SignInWithGoogleRequest create() => SignInWithGoogleRequest._();
  static $pb.GeneratedMessage $_createMessage() => SignInWithGoogleRequest._();
  @$core.override
  SignInWithGoogleRequest createEmptyInstance() => SignInWithGoogleRequest._();
  @$core.pragma('dart2js:noInline')
  static SignInWithGoogleRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SignInWithGoogleRequest>(
          SignInWithGoogleRequest.$_createMessage);
  static SignInWithGoogleRequest? _defaultInstance;

  /// The OAuth authorization code and the PKCE verifier from the web app's callback.
  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get codeVerifier => $_getSZ(1);
  @$pb.TagNumber(2)
  set codeVerifier($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCodeVerifier() => $_has(1);
  @$pb.TagNumber(2)
  void clearCodeVerifier() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get redirectUri => $_getSZ(2);
  @$pb.TagNumber(3)
  set redirectUri($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRedirectUri() => $_has(2);
  @$pb.TagNumber(3)
  void clearRedirectUri() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get deviceHash => $_getSZ(3);
  @$pb.TagNumber(4)
  set deviceHash($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDeviceHash() => $_has(3);
  @$pb.TagNumber(4)
  void clearDeviceHash() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get ipHash => $_getSZ(4);
  @$pb.TagNumber(5)
  set ipHash($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIpHash() => $_has(4);
  @$pb.TagNumber(5)
  void clearIpHash() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get userAgent => $_getSZ(5);
  @$pb.TagNumber(6)
  set userAgent($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasUserAgent() => $_has(5);
  @$pb.TagNumber(6)
  void clearUserAgent() => $_clearField(6);

  /// The agreement version ticked before choosing Google, if any.
  @$pb.TagNumber(7)
  $core.int get agreementVersion => $_getIZ(6);
  @$pb.TagNumber(7)
  set agreementVersion($core.int value) => $_setUnsignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasAgreementVersion() => $_has(6);
  @$pb.TagNumber(7)
  void clearAgreementVersion() => $_clearField(7);
}

class SignInWithGoogleResponse extends $pb.GeneratedMessage {
  factory SignInWithGoogleResponse({
    Session? session,
    $core.bool? newAccount,
  }) {
    final result = SignInWithGoogleResponse._();
    if (session != null) result.session = session;
    if (newAccount != null) result.newAccount = newAccount;
    return result;
  }

  SignInWithGoogleResponse._();

  factory SignInWithGoogleResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignInWithGoogleResponse()..mergeFromBuffer(data, registry);
  factory SignInWithGoogleResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignInWithGoogleResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SignInWithGoogleResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SignInWithGoogleResponse.$_createMessage)
    ..aOM<Session>(1, _omitFieldNames ? '' : 'session',
        subBuilder: Session.$_createMessage)
    ..aOB(2, _omitFieldNames ? '' : 'newAccount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignInWithGoogleResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignInWithGoogleResponse copyWith(
          void Function(SignInWithGoogleResponse) updates) =>
      super.copyWith((message) => updates(message as SignInWithGoogleResponse))
          as SignInWithGoogleResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SignInWithGoogleResponse() / SignInWithGoogleResponse.new instead')
  static SignInWithGoogleResponse create() => SignInWithGoogleResponse._();
  static $pb.GeneratedMessage $_createMessage() => SignInWithGoogleResponse._();
  @$core.override
  SignInWithGoogleResponse createEmptyInstance() =>
      SignInWithGoogleResponse._();
  @$core.pragma('dart2js:noInline')
  static SignInWithGoogleResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SignInWithGoogleResponse>(
          SignInWithGoogleResponse.$_createMessage);
  static SignInWithGoogleResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Session get session => $_getN(0);
  @$pb.TagNumber(1)
  set session(Session value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSession() => $_has(0);
  @$pb.TagNumber(1)
  void clearSession() => $_clearField(1);
  @$pb.TagNumber(1)
  Session ensureSession() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.bool get newAccount => $_getBF(1);
  @$pb.TagNumber(2)
  set newAccount($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNewAccount() => $_has(1);
  @$pb.TagNumber(2)
  void clearNewAccount() => $_clearField(2);
}

class SignInWithGoogleIdTokenRequest extends $pb.GeneratedMessage {
  factory SignInWithGoogleIdTokenRequest({
    $core.String? idToken,
    $core.String? nonce,
    $core.String? deviceHash,
    $core.String? ipHash,
    $core.String? userAgent,
    $core.int? agreementVersion,
  }) {
    final result = SignInWithGoogleIdTokenRequest._();
    if (idToken != null) result.idToken = idToken;
    if (nonce != null) result.nonce = nonce;
    if (deviceHash != null) result.deviceHash = deviceHash;
    if (ipHash != null) result.ipHash = ipHash;
    if (userAgent != null) result.userAgent = userAgent;
    if (agreementVersion != null) result.agreementVersion = agreementVersion;
    return result;
  }

  SignInWithGoogleIdTokenRequest._();

  factory SignInWithGoogleIdTokenRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignInWithGoogleIdTokenRequest()..mergeFromBuffer(data, registry);
  factory SignInWithGoogleIdTokenRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignInWithGoogleIdTokenRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SignInWithGoogleIdTokenRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SignInWithGoogleIdTokenRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'idToken')
    ..aOS(2, _omitFieldNames ? '' : 'nonce')
    ..aOS(3, _omitFieldNames ? '' : 'deviceHash')
    ..aOS(4, _omitFieldNames ? '' : 'ipHash')
    ..aOS(5, _omitFieldNames ? '' : 'userAgent')
    ..aI(6, _omitFieldNames ? '' : 'agreementVersion',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignInWithGoogleIdTokenRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignInWithGoogleIdTokenRequest copyWith(
          void Function(SignInWithGoogleIdTokenRequest) updates) =>
      super.copyWith(
              (message) => updates(message as SignInWithGoogleIdTokenRequest))
          as SignInWithGoogleIdTokenRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SignInWithGoogleIdTokenRequest() / SignInWithGoogleIdTokenRequest.new instead')
  static SignInWithGoogleIdTokenRequest create() =>
      SignInWithGoogleIdTokenRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SignInWithGoogleIdTokenRequest._();
  @$core.override
  SignInWithGoogleIdTokenRequest createEmptyInstance() =>
      SignInWithGoogleIdTokenRequest._();
  @$core.pragma('dart2js:noInline')
  static SignInWithGoogleIdTokenRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SignInWithGoogleIdTokenRequest>(
          SignInWithGoogleIdTokenRequest.$_createMessage);
  static SignInWithGoogleIdTokenRequest? _defaultInstance;

  /// The ID token from Android Credential Manager; its audience is the web client id.
  @$pb.TagNumber(1)
  $core.String get idToken => $_getSZ(0);
  @$pb.TagNumber(1)
  set idToken($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIdToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearIdToken() => $_clearField(1);

  /// The app's one-time random value. Google is given its SHA-256 in lower-case hex, which the token must carry, so
  /// a token seen on its own can't be used.
  @$pb.TagNumber(2)
  $core.String get nonce => $_getSZ(1);
  @$pb.TagNumber(2)
  set nonce($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNonce() => $_has(1);
  @$pb.TagNumber(2)
  void clearNonce() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get deviceHash => $_getSZ(2);
  @$pb.TagNumber(3)
  set deviceHash($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDeviceHash() => $_has(2);
  @$pb.TagNumber(3)
  void clearDeviceHash() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get ipHash => $_getSZ(3);
  @$pb.TagNumber(4)
  set ipHash($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIpHash() => $_has(3);
  @$pb.TagNumber(4)
  void clearIpHash() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get userAgent => $_getSZ(4);
  @$pb.TagNumber(5)
  set userAgent($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasUserAgent() => $_has(4);
  @$pb.TagNumber(5)
  void clearUserAgent() => $_clearField(5);

  /// The agreement version ticked before choosing Google, if any.
  @$pb.TagNumber(6)
  $core.int get agreementVersion => $_getIZ(5);
  @$pb.TagNumber(6)
  set agreementVersion($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAgreementVersion() => $_has(5);
  @$pb.TagNumber(6)
  void clearAgreementVersion() => $_clearField(6);
}

class SignInWithGoogleIdTokenResponse extends $pb.GeneratedMessage {
  factory SignInWithGoogleIdTokenResponse({
    Session? session,
    $core.bool? newAccount,
  }) {
    final result = SignInWithGoogleIdTokenResponse._();
    if (session != null) result.session = session;
    if (newAccount != null) result.newAccount = newAccount;
    return result;
  }

  SignInWithGoogleIdTokenResponse._();

  factory SignInWithGoogleIdTokenResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignInWithGoogleIdTokenResponse()..mergeFromBuffer(data, registry);
  factory SignInWithGoogleIdTokenResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignInWithGoogleIdTokenResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SignInWithGoogleIdTokenResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SignInWithGoogleIdTokenResponse.$_createMessage)
    ..aOM<Session>(1, _omitFieldNames ? '' : 'session',
        subBuilder: Session.$_createMessage)
    ..aOB(2, _omitFieldNames ? '' : 'newAccount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignInWithGoogleIdTokenResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignInWithGoogleIdTokenResponse copyWith(
          void Function(SignInWithGoogleIdTokenResponse) updates) =>
      super.copyWith(
              (message) => updates(message as SignInWithGoogleIdTokenResponse))
          as SignInWithGoogleIdTokenResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SignInWithGoogleIdTokenResponse() / SignInWithGoogleIdTokenResponse.new instead')
  static SignInWithGoogleIdTokenResponse create() =>
      SignInWithGoogleIdTokenResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SignInWithGoogleIdTokenResponse._();
  @$core.override
  SignInWithGoogleIdTokenResponse createEmptyInstance() =>
      SignInWithGoogleIdTokenResponse._();
  @$core.pragma('dart2js:noInline')
  static SignInWithGoogleIdTokenResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SignInWithGoogleIdTokenResponse>(
          SignInWithGoogleIdTokenResponse.$_createMessage);
  static SignInWithGoogleIdTokenResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Session get session => $_getN(0);
  @$pb.TagNumber(1)
  set session(Session value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSession() => $_has(0);
  @$pb.TagNumber(1)
  void clearSession() => $_clearField(1);
  @$pb.TagNumber(1)
  Session ensureSession() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.bool get newAccount => $_getBF(1);
  @$pb.TagNumber(2)
  set newAccount($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNewAccount() => $_has(1);
  @$pb.TagNumber(2)
  void clearNewAccount() => $_clearField(2);
}

class RefreshRequest extends $pb.GeneratedMessage {
  factory RefreshRequest({
    $core.String? refreshToken,
  }) {
    final result = RefreshRequest._();
    if (refreshToken != null) result.refreshToken = refreshToken;
    return result;
  }

  RefreshRequest._();

  factory RefreshRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RefreshRequest()..mergeFromBuffer(data, registry);
  factory RefreshRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RefreshRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RefreshRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: RefreshRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'refreshToken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshRequest copyWith(void Function(RefreshRequest) updates) =>
      super.copyWith((message) => updates(message as RefreshRequest))
          as RefreshRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RefreshRequest() / RefreshRequest.new instead')
  static RefreshRequest create() => RefreshRequest._();
  static $pb.GeneratedMessage $_createMessage() => RefreshRequest._();
  @$core.override
  RefreshRequest createEmptyInstance() => RefreshRequest._();
  @$core.pragma('dart2js:noInline')
  static RefreshRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RefreshRequest>(
          RefreshRequest.$_createMessage);
  static RefreshRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get refreshToken => $_getSZ(0);
  @$pb.TagNumber(1)
  set refreshToken($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRefreshToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearRefreshToken() => $_clearField(1);
}

class RefreshResponse extends $pb.GeneratedMessage {
  factory RefreshResponse({
    Session? session,
  }) {
    final result = RefreshResponse._();
    if (session != null) result.session = session;
    return result;
  }

  RefreshResponse._();

  factory RefreshResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RefreshResponse()..mergeFromBuffer(data, registry);
  factory RefreshResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RefreshResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RefreshResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: RefreshResponse.$_createMessage)
    ..aOM<Session>(1, _omitFieldNames ? '' : 'session',
        subBuilder: Session.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RefreshResponse copyWith(void Function(RefreshResponse) updates) =>
      super.copyWith((message) => updates(message as RefreshResponse))
          as RefreshResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RefreshResponse() / RefreshResponse.new instead')
  static RefreshResponse create() => RefreshResponse._();
  static $pb.GeneratedMessage $_createMessage() => RefreshResponse._();
  @$core.override
  RefreshResponse createEmptyInstance() => RefreshResponse._();
  @$core.pragma('dart2js:noInline')
  static RefreshResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RefreshResponse>(
          RefreshResponse.$_createMessage);
  static RefreshResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Session get session => $_getN(0);
  @$pb.TagNumber(1)
  set session(Session value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSession() => $_has(0);
  @$pb.TagNumber(1)
  void clearSession() => $_clearField(1);
  @$pb.TagNumber(1)
  Session ensureSession() => $_ensure(0);
}

class SignOutRequest extends $pb.GeneratedMessage {
  factory SignOutRequest({
    SignOutScope? scope,
  }) {
    final result = SignOutRequest._();
    if (scope != null) result.scope = scope;
    return result;
  }

  SignOutRequest._();

  factory SignOutRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignOutRequest()..mergeFromBuffer(data, registry);
  factory SignOutRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignOutRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SignOutRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SignOutRequest.$_createMessage)
    ..aE<SignOutScope>(1, _omitFieldNames ? '' : 'scope',
        enumValues: SignOutScope.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignOutRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignOutRequest copyWith(void Function(SignOutRequest) updates) =>
      super.copyWith((message) => updates(message as SignOutRequest))
          as SignOutRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SignOutRequest() / SignOutRequest.new instead')
  static SignOutRequest create() => SignOutRequest._();
  static $pb.GeneratedMessage $_createMessage() => SignOutRequest._();
  @$core.override
  SignOutRequest createEmptyInstance() => SignOutRequest._();
  @$core.pragma('dart2js:noInline')
  static SignOutRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SignOutRequest>(
          SignOutRequest.$_createMessage);
  static SignOutRequest? _defaultInstance;

  @$pb.TagNumber(1)
  SignOutScope get scope => $_getN(0);
  @$pb.TagNumber(1)
  set scope(SignOutScope value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasScope() => $_has(0);
  @$pb.TagNumber(1)
  void clearScope() => $_clearField(1);
}

class SignOutResponse extends $pb.GeneratedMessage {
  factory SignOutResponse() => SignOutResponse._();

  SignOutResponse._();

  factory SignOutResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignOutResponse()..mergeFromBuffer(data, registry);
  factory SignOutResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SignOutResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SignOutResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SignOutResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignOutResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SignOutResponse copyWith(void Function(SignOutResponse) updates) =>
      super.copyWith((message) => updates(message as SignOutResponse))
          as SignOutResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SignOutResponse() / SignOutResponse.new instead')
  static SignOutResponse create() => SignOutResponse._();
  static $pb.GeneratedMessage $_createMessage() => SignOutResponse._();
  @$core.override
  SignOutResponse createEmptyInstance() => SignOutResponse._();
  @$core.pragma('dart2js:noInline')
  static SignOutResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SignOutResponse>(
          SignOutResponse.$_createMessage);
  static SignOutResponse? _defaultInstance;
}

class SecurityNotMeRequest extends $pb.GeneratedMessage {
  factory SecurityNotMeRequest({
    $core.String? token,
  }) {
    final result = SecurityNotMeRequest._();
    if (token != null) result.token = token;
    return result;
  }

  SecurityNotMeRequest._();

  factory SecurityNotMeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SecurityNotMeRequest()..mergeFromBuffer(data, registry);
  factory SecurityNotMeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SecurityNotMeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SecurityNotMeRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SecurityNotMeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'token')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SecurityNotMeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SecurityNotMeRequest copyWith(void Function(SecurityNotMeRequest) updates) =>
      super.copyWith((message) => updates(message as SecurityNotMeRequest))
          as SecurityNotMeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SecurityNotMeRequest() / SecurityNotMeRequest.new instead')
  static SecurityNotMeRequest create() => SecurityNotMeRequest._();
  static $pb.GeneratedMessage $_createMessage() => SecurityNotMeRequest._();
  @$core.override
  SecurityNotMeRequest createEmptyInstance() => SecurityNotMeRequest._();
  @$core.pragma('dart2js:noInline')
  static SecurityNotMeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SecurityNotMeRequest>(
          SecurityNotMeRequest.$_createMessage);
  static SecurityNotMeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get token => $_getSZ(0);
  @$pb.TagNumber(1)
  set token($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearToken() => $_clearField(1);
}

class SecurityNotMeResponse extends $pb.GeneratedMessage {
  factory SecurityNotMeResponse({
    $core.bool? ok,
    $core.String? email,
  }) {
    final result = SecurityNotMeResponse._();
    if (ok != null) result.ok = ok;
    if (email != null) result.email = email;
    return result;
  }

  SecurityNotMeResponse._();

  factory SecurityNotMeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SecurityNotMeResponse()..mergeFromBuffer(data, registry);
  factory SecurityNotMeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SecurityNotMeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SecurityNotMeResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SecurityNotMeResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'ok')
    ..aOS(2, _omitFieldNames ? '' : 'email')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SecurityNotMeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SecurityNotMeResponse copyWith(
          void Function(SecurityNotMeResponse) updates) =>
      super.copyWith((message) => updates(message as SecurityNotMeResponse))
          as SecurityNotMeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SecurityNotMeResponse() / SecurityNotMeResponse.new instead')
  static SecurityNotMeResponse create() => SecurityNotMeResponse._();
  static $pb.GeneratedMessage $_createMessage() => SecurityNotMeResponse._();
  @$core.override
  SecurityNotMeResponse createEmptyInstance() => SecurityNotMeResponse._();
  @$core.pragma('dart2js:noInline')
  static SecurityNotMeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SecurityNotMeResponse>(
          SecurityNotMeResponse.$_createMessage);
  static SecurityNotMeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get ok => $_getBF(0);
  @$pb.TagNumber(1)
  set ok($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOk() => $_has(0);
  @$pb.TagNumber(1)
  void clearOk() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get email => $_getSZ(1);
  @$pb.TagNumber(2)
  set email($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmail() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmail() => $_clearField(2);
}

class LogSecurityEventRequest extends $pb.GeneratedMessage {
  factory LogSecurityEventRequest({
    $core.String? kind,
    $core.String? ipHash,
    $core.String? userAgent,
  }) {
    final result = LogSecurityEventRequest._();
    if (kind != null) result.kind = kind;
    if (ipHash != null) result.ipHash = ipHash;
    if (userAgent != null) result.userAgent = userAgent;
    return result;
  }

  LogSecurityEventRequest._();

  factory LogSecurityEventRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogSecurityEventRequest()..mergeFromBuffer(data, registry);
  factory LogSecurityEventRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogSecurityEventRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LogSecurityEventRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: LogSecurityEventRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'kind')
    ..aOS(2, _omitFieldNames ? '' : 'ipHash')
    ..aOS(3, _omitFieldNames ? '' : 'userAgent')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogSecurityEventRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogSecurityEventRequest copyWith(
          void Function(LogSecurityEventRequest) updates) =>
      super.copyWith((message) => updates(message as LogSecurityEventRequest))
          as LogSecurityEventRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LogSecurityEventRequest() / LogSecurityEventRequest.new instead')
  static LogSecurityEventRequest create() => LogSecurityEventRequest._();
  static $pb.GeneratedMessage $_createMessage() => LogSecurityEventRequest._();
  @$core.override
  LogSecurityEventRequest createEmptyInstance() => LogSecurityEventRequest._();
  @$core.pragma('dart2js:noInline')
  static LogSecurityEventRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LogSecurityEventRequest>(
          LogSecurityEventRequest.$_createMessage);
  static LogSecurityEventRequest? _defaultInstance;

  /// password_changed, mfa_enrolled, mfa_unenrolled or signed_out_everywhere.
  @$pb.TagNumber(1)
  $core.String get kind => $_getSZ(0);
  @$pb.TagNumber(1)
  set kind($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get ipHash => $_getSZ(1);
  @$pb.TagNumber(2)
  set ipHash($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIpHash() => $_has(1);
  @$pb.TagNumber(2)
  void clearIpHash() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get userAgent => $_getSZ(2);
  @$pb.TagNumber(3)
  set userAgent($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUserAgent() => $_has(2);
  @$pb.TagNumber(3)
  void clearUserAgent() => $_clearField(3);
}

class LogSecurityEventResponse extends $pb.GeneratedMessage {
  factory LogSecurityEventResponse() => LogSecurityEventResponse._();

  LogSecurityEventResponse._();

  factory LogSecurityEventResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogSecurityEventResponse()..mergeFromBuffer(data, registry);
  factory LogSecurityEventResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogSecurityEventResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LogSecurityEventResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: LogSecurityEventResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogSecurityEventResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogSecurityEventResponse copyWith(
          void Function(LogSecurityEventResponse) updates) =>
      super.copyWith((message) => updates(message as LogSecurityEventResponse))
          as LogSecurityEventResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use LogSecurityEventResponse() / LogSecurityEventResponse.new instead')
  static LogSecurityEventResponse create() => LogSecurityEventResponse._();
  static $pb.GeneratedMessage $_createMessage() => LogSecurityEventResponse._();
  @$core.override
  LogSecurityEventResponse createEmptyInstance() =>
      LogSecurityEventResponse._();
  @$core.pragma('dart2js:noInline')
  static LogSecurityEventResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LogSecurityEventResponse>(
          LogSecurityEventResponse.$_createMessage);
  static LogSecurityEventResponse? _defaultInstance;
}

class ChangePasswordRequest extends $pb.GeneratedMessage {
  factory ChangePasswordRequest({
    $core.String? currentPassword,
    $core.String? newPassword,
  }) {
    final result = ChangePasswordRequest._();
    if (currentPassword != null) result.currentPassword = currentPassword;
    if (newPassword != null) result.newPassword = newPassword;
    return result;
  }

  ChangePasswordRequest._();

  factory ChangePasswordRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ChangePasswordRequest()..mergeFromBuffer(data, registry);
  factory ChangePasswordRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ChangePasswordRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ChangePasswordRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: ChangePasswordRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'currentPassword')
    ..aOS(2, _omitFieldNames ? '' : 'newPassword')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ChangePasswordRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ChangePasswordRequest copyWith(
          void Function(ChangePasswordRequest) updates) =>
      super.copyWith((message) => updates(message as ChangePasswordRequest))
          as ChangePasswordRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ChangePasswordRequest() / ChangePasswordRequest.new instead')
  static ChangePasswordRequest create() => ChangePasswordRequest._();
  static $pb.GeneratedMessage $_createMessage() => ChangePasswordRequest._();
  @$core.override
  ChangePasswordRequest createEmptyInstance() => ChangePasswordRequest._();
  @$core.pragma('dart2js:noInline')
  static ChangePasswordRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ChangePasswordRequest>(
          ChangePasswordRequest.$_createMessage);
  static ChangePasswordRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get currentPassword => $_getSZ(0);
  @$pb.TagNumber(1)
  set currentPassword($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCurrentPassword() => $_has(0);
  @$pb.TagNumber(1)
  void clearCurrentPassword() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get newPassword => $_getSZ(1);
  @$pb.TagNumber(2)
  set newPassword($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNewPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearNewPassword() => $_clearField(2);
}

class ChangePasswordResponse extends $pb.GeneratedMessage {
  factory ChangePasswordResponse({
    Session? session,
  }) {
    final result = ChangePasswordResponse._();
    if (session != null) result.session = session;
    return result;
  }

  ChangePasswordResponse._();

  factory ChangePasswordResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ChangePasswordResponse()..mergeFromBuffer(data, registry);
  factory ChangePasswordResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ChangePasswordResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ChangePasswordResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: ChangePasswordResponse.$_createMessage)
    ..aOM<Session>(1, _omitFieldNames ? '' : 'session',
        subBuilder: Session.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ChangePasswordResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ChangePasswordResponse copyWith(
          void Function(ChangePasswordResponse) updates) =>
      super.copyWith((message) => updates(message as ChangePasswordResponse))
          as ChangePasswordResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ChangePasswordResponse() / ChangePasswordResponse.new instead')
  static ChangePasswordResponse create() => ChangePasswordResponse._();
  static $pb.GeneratedMessage $_createMessage() => ChangePasswordResponse._();
  @$core.override
  ChangePasswordResponse createEmptyInstance() => ChangePasswordResponse._();
  @$core.pragma('dart2js:noInline')
  static ChangePasswordResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ChangePasswordResponse>(
          ChangePasswordResponse.$_createMessage);
  static ChangePasswordResponse? _defaultInstance;

  /// A fresh session for this device; every other session has ended.
  @$pb.TagNumber(1)
  Session get session => $_getN(0);
  @$pb.TagNumber(1)
  set session(Session value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSession() => $_has(0);
  @$pb.TagNumber(1)
  void clearSession() => $_clearField(1);
  @$pb.TagNumber(1)
  Session ensureSession() => $_ensure(0);
}

class RequestPasswordResetRequest extends $pb.GeneratedMessage {
  factory RequestPasswordResetRequest({
    $core.String? email,
    $core.String? captchaToken,
  }) {
    final result = RequestPasswordResetRequest._();
    if (email != null) result.email = email;
    if (captchaToken != null) result.captchaToken = captchaToken;
    return result;
  }

  RequestPasswordResetRequest._();

  factory RequestPasswordResetRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestPasswordResetRequest()..mergeFromBuffer(data, registry);
  factory RequestPasswordResetRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestPasswordResetRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestPasswordResetRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: RequestPasswordResetRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOS(2, _omitFieldNames ? '' : 'captchaToken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestPasswordResetRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestPasswordResetRequest copyWith(
          void Function(RequestPasswordResetRequest) updates) =>
      super.copyWith(
              (message) => updates(message as RequestPasswordResetRequest))
          as RequestPasswordResetRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RequestPasswordResetRequest() / RequestPasswordResetRequest.new instead')
  static RequestPasswordResetRequest create() =>
      RequestPasswordResetRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      RequestPasswordResetRequest._();
  @$core.override
  RequestPasswordResetRequest createEmptyInstance() =>
      RequestPasswordResetRequest._();
  @$core.pragma('dart2js:noInline')
  static RequestPasswordResetRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestPasswordResetRequest>(
          RequestPasswordResetRequest.$_createMessage);
  static RequestPasswordResetRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get captchaToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set captchaToken($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCaptchaToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearCaptchaToken() => $_clearField(2);
}

class RequestPasswordResetResponse extends $pb.GeneratedMessage {
  factory RequestPasswordResetResponse() => RequestPasswordResetResponse._();

  RequestPasswordResetResponse._();

  factory RequestPasswordResetResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestPasswordResetResponse()..mergeFromBuffer(data, registry);
  factory RequestPasswordResetResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestPasswordResetResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestPasswordResetResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: RequestPasswordResetResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestPasswordResetResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestPasswordResetResponse copyWith(
          void Function(RequestPasswordResetResponse) updates) =>
      super.copyWith(
              (message) => updates(message as RequestPasswordResetResponse))
          as RequestPasswordResetResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RequestPasswordResetResponse() / RequestPasswordResetResponse.new instead')
  static RequestPasswordResetResponse create() =>
      RequestPasswordResetResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RequestPasswordResetResponse._();
  @$core.override
  RequestPasswordResetResponse createEmptyInstance() =>
      RequestPasswordResetResponse._();
  @$core.pragma('dart2js:noInline')
  static RequestPasswordResetResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestPasswordResetResponse>(
          RequestPasswordResetResponse.$_createMessage);
  static RequestPasswordResetResponse? _defaultInstance;
}

class ResetPasswordRequest extends $pb.GeneratedMessage {
  factory ResetPasswordRequest({
    $core.String? token,
    $core.String? newPassword,
  }) {
    final result = ResetPasswordRequest._();
    if (token != null) result.token = token;
    if (newPassword != null) result.newPassword = newPassword;
    return result;
  }

  ResetPasswordRequest._();

  factory ResetPasswordRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResetPasswordRequest()..mergeFromBuffer(data, registry);
  factory ResetPasswordRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResetPasswordRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResetPasswordRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: ResetPasswordRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'token')
    ..aOS(2, _omitFieldNames ? '' : 'newPassword')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResetPasswordRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResetPasswordRequest copyWith(void Function(ResetPasswordRequest) updates) =>
      super.copyWith((message) => updates(message as ResetPasswordRequest))
          as ResetPasswordRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResetPasswordRequest() / ResetPasswordRequest.new instead')
  static ResetPasswordRequest create() => ResetPasswordRequest._();
  static $pb.GeneratedMessage $_createMessage() => ResetPasswordRequest._();
  @$core.override
  ResetPasswordRequest createEmptyInstance() => ResetPasswordRequest._();
  @$core.pragma('dart2js:noInline')
  static ResetPasswordRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResetPasswordRequest>(
          ResetPasswordRequest.$_createMessage);
  static ResetPasswordRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get token => $_getSZ(0);
  @$pb.TagNumber(1)
  set token($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearToken() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get newPassword => $_getSZ(1);
  @$pb.TagNumber(2)
  set newPassword($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNewPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearNewPassword() => $_clearField(2);
}

class ResetPasswordResponse extends $pb.GeneratedMessage {
  factory ResetPasswordResponse({
    Session? session,
  }) {
    final result = ResetPasswordResponse._();
    if (session != null) result.session = session;
    return result;
  }

  ResetPasswordResponse._();

  factory ResetPasswordResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResetPasswordResponse()..mergeFromBuffer(data, registry);
  factory ResetPasswordResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResetPasswordResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResetPasswordResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: ResetPasswordResponse.$_createMessage)
    ..aOM<Session>(1, _omitFieldNames ? '' : 'session',
        subBuilder: Session.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResetPasswordResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResetPasswordResponse copyWith(
          void Function(ResetPasswordResponse) updates) =>
      super.copyWith((message) => updates(message as ResetPasswordResponse))
          as ResetPasswordResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ResetPasswordResponse() / ResetPasswordResponse.new instead')
  static ResetPasswordResponse create() => ResetPasswordResponse._();
  static $pb.GeneratedMessage $_createMessage() => ResetPasswordResponse._();
  @$core.override
  ResetPasswordResponse createEmptyInstance() => ResetPasswordResponse._();
  @$core.pragma('dart2js:noInline')
  static ResetPasswordResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ResetPasswordResponse>(
          ResetPasswordResponse.$_createMessage);
  static ResetPasswordResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Session get session => $_getN(0);
  @$pb.TagNumber(1)
  set session(Session value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSession() => $_has(0);
  @$pb.TagNumber(1)
  void clearSession() => $_clearField(1);
  @$pb.TagNumber(1)
  Session ensureSession() => $_ensure(0);
}

class EnrollTotpRequest extends $pb.GeneratedMessage {
  factory EnrollTotpRequest() => EnrollTotpRequest._();

  EnrollTotpRequest._();

  factory EnrollTotpRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnrollTotpRequest()..mergeFromBuffer(data, registry);
  factory EnrollTotpRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnrollTotpRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EnrollTotpRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: EnrollTotpRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnrollTotpRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnrollTotpRequest copyWith(void Function(EnrollTotpRequest) updates) =>
      super.copyWith((message) => updates(message as EnrollTotpRequest))
          as EnrollTotpRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EnrollTotpRequest() / EnrollTotpRequest.new instead')
  static EnrollTotpRequest create() => EnrollTotpRequest._();
  static $pb.GeneratedMessage $_createMessage() => EnrollTotpRequest._();
  @$core.override
  EnrollTotpRequest createEmptyInstance() => EnrollTotpRequest._();
  @$core.pragma('dart2js:noInline')
  static EnrollTotpRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EnrollTotpRequest>(
          EnrollTotpRequest.$_createMessage);
  static EnrollTotpRequest? _defaultInstance;
}

class EnrollTotpResponse extends $pb.GeneratedMessage {
  factory EnrollTotpResponse({
    $core.String? factorId,
    $core.String? secret,
    $core.String? otpauthUri,
  }) {
    final result = EnrollTotpResponse._();
    if (factorId != null) result.factorId = factorId;
    if (secret != null) result.secret = secret;
    if (otpauthUri != null) result.otpauthUri = otpauthUri;
    return result;
  }

  EnrollTotpResponse._();

  factory EnrollTotpResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnrollTotpResponse()..mergeFromBuffer(data, registry);
  factory EnrollTotpResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnrollTotpResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EnrollTotpResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: EnrollTotpResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'factorId')
    ..aOS(2, _omitFieldNames ? '' : 'secret')
    ..aOS(3, _omitFieldNames ? '' : 'otpauthUri')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnrollTotpResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnrollTotpResponse copyWith(void Function(EnrollTotpResponse) updates) =>
      super.copyWith((message) => updates(message as EnrollTotpResponse))
          as EnrollTotpResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EnrollTotpResponse() / EnrollTotpResponse.new instead')
  static EnrollTotpResponse create() => EnrollTotpResponse._();
  static $pb.GeneratedMessage $_createMessage() => EnrollTotpResponse._();
  @$core.override
  EnrollTotpResponse createEmptyInstance() => EnrollTotpResponse._();
  @$core.pragma('dart2js:noInline')
  static EnrollTotpResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EnrollTotpResponse>(
          EnrollTotpResponse.$_createMessage);
  static EnrollTotpResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get factorId => $_getSZ(0);
  @$pb.TagNumber(1)
  set factorId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFactorId() => $_has(0);
  @$pb.TagNumber(1)
  void clearFactorId() => $_clearField(1);

  /// Shown once, as text and as a QR code.
  @$pb.TagNumber(2)
  $core.String get secret => $_getSZ(1);
  @$pb.TagNumber(2)
  set secret($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSecret() => $_has(1);
  @$pb.TagNumber(2)
  void clearSecret() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get otpauthUri => $_getSZ(2);
  @$pb.TagNumber(3)
  set otpauthUri($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOtpauthUri() => $_has(2);
  @$pb.TagNumber(3)
  void clearOtpauthUri() => $_clearField(3);
}

class VerifyTotpRequest extends $pb.GeneratedMessage {
  factory VerifyTotpRequest({
    $core.String? factorId,
    $core.String? code,
  }) {
    final result = VerifyTotpRequest._();
    if (factorId != null) result.factorId = factorId;
    if (code != null) result.code = code;
    return result;
  }

  VerifyTotpRequest._();

  factory VerifyTotpRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyTotpRequest()..mergeFromBuffer(data, registry);
  factory VerifyTotpRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyTotpRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifyTotpRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: VerifyTotpRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'factorId')
    ..aOS(2, _omitFieldNames ? '' : 'code')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyTotpRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyTotpRequest copyWith(void Function(VerifyTotpRequest) updates) =>
      super.copyWith((message) => updates(message as VerifyTotpRequest))
          as VerifyTotpRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VerifyTotpRequest() / VerifyTotpRequest.new instead')
  static VerifyTotpRequest create() => VerifyTotpRequest._();
  static $pb.GeneratedMessage $_createMessage() => VerifyTotpRequest._();
  @$core.override
  VerifyTotpRequest createEmptyInstance() => VerifyTotpRequest._();
  @$core.pragma('dart2js:noInline')
  static VerifyTotpRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VerifyTotpRequest>(
          VerifyTotpRequest.$_createMessage);
  static VerifyTotpRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get factorId => $_getSZ(0);
  @$pb.TagNumber(1)
  set factorId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFactorId() => $_has(0);
  @$pb.TagNumber(1)
  void clearFactorId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get code => $_getSZ(1);
  @$pb.TagNumber(2)
  set code($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearCode() => $_clearField(2);
}

class VerifyTotpResponse extends $pb.GeneratedMessage {
  factory VerifyTotpResponse({
    Session? session,
  }) {
    final result = VerifyTotpResponse._();
    if (session != null) result.session = session;
    return result;
  }

  VerifyTotpResponse._();

  factory VerifyTotpResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyTotpResponse()..mergeFromBuffer(data, registry);
  factory VerifyTotpResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyTotpResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifyTotpResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: VerifyTotpResponse.$_createMessage)
    ..aOM<Session>(1, _omitFieldNames ? '' : 'session',
        subBuilder: Session.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyTotpResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyTotpResponse copyWith(void Function(VerifyTotpResponse) updates) =>
      super.copyWith((message) => updates(message as VerifyTotpResponse))
          as VerifyTotpResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VerifyTotpResponse() / VerifyTotpResponse.new instead')
  static VerifyTotpResponse create() => VerifyTotpResponse._();
  static $pb.GeneratedMessage $_createMessage() => VerifyTotpResponse._();
  @$core.override
  VerifyTotpResponse createEmptyInstance() => VerifyTotpResponse._();
  @$core.pragma('dart2js:noInline')
  static VerifyTotpResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VerifyTotpResponse>(
          VerifyTotpResponse.$_createMessage);
  static VerifyTotpResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Session get session => $_getN(0);
  @$pb.TagNumber(1)
  set session(Session value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSession() => $_has(0);
  @$pb.TagNumber(1)
  void clearSession() => $_clearField(1);
  @$pb.TagNumber(1)
  Session ensureSession() => $_ensure(0);
}

class RemoveTotpRequest extends $pb.GeneratedMessage {
  factory RemoveTotpRequest({
    $core.String? factorId,
  }) {
    final result = RemoveTotpRequest._();
    if (factorId != null) result.factorId = factorId;
    return result;
  }

  RemoveTotpRequest._();

  factory RemoveTotpRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveTotpRequest()..mergeFromBuffer(data, registry);
  factory RemoveTotpRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveTotpRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveTotpRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: RemoveTotpRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'factorId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveTotpRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveTotpRequest copyWith(void Function(RemoveTotpRequest) updates) =>
      super.copyWith((message) => updates(message as RemoveTotpRequest))
          as RemoveTotpRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RemoveTotpRequest() / RemoveTotpRequest.new instead')
  static RemoveTotpRequest create() => RemoveTotpRequest._();
  static $pb.GeneratedMessage $_createMessage() => RemoveTotpRequest._();
  @$core.override
  RemoveTotpRequest createEmptyInstance() => RemoveTotpRequest._();
  @$core.pragma('dart2js:noInline')
  static RemoveTotpRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RemoveTotpRequest>(
          RemoveTotpRequest.$_createMessage);
  static RemoveTotpRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get factorId => $_getSZ(0);
  @$pb.TagNumber(1)
  set factorId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFactorId() => $_has(0);
  @$pb.TagNumber(1)
  void clearFactorId() => $_clearField(1);
}

class RemoveTotpResponse extends $pb.GeneratedMessage {
  factory RemoveTotpResponse() => RemoveTotpResponse._();

  RemoveTotpResponse._();

  factory RemoveTotpResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveTotpResponse()..mergeFromBuffer(data, registry);
  factory RemoveTotpResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RemoveTotpResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveTotpResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: RemoveTotpResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveTotpResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveTotpResponse copyWith(void Function(RemoveTotpResponse) updates) =>
      super.copyWith((message) => updates(message as RemoveTotpResponse))
          as RemoveTotpResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RemoveTotpResponse() / RemoveTotpResponse.new instead')
  static RemoveTotpResponse create() => RemoveTotpResponse._();
  static $pb.GeneratedMessage $_createMessage() => RemoveTotpResponse._();
  @$core.override
  RemoveTotpResponse createEmptyInstance() => RemoveTotpResponse._();
  @$core.pragma('dart2js:noInline')
  static RemoveTotpResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveTotpResponse>(
          RemoveTotpResponse.$_createMessage);
  static RemoveTotpResponse? _defaultInstance;
}

class CreateBackupCodesRequest extends $pb.GeneratedMessage {
  factory CreateBackupCodesRequest() => CreateBackupCodesRequest._();

  CreateBackupCodesRequest._();

  factory CreateBackupCodesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateBackupCodesRequest()..mergeFromBuffer(data, registry);
  factory CreateBackupCodesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateBackupCodesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateBackupCodesRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: CreateBackupCodesRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateBackupCodesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateBackupCodesRequest copyWith(
          void Function(CreateBackupCodesRequest) updates) =>
      super.copyWith((message) => updates(message as CreateBackupCodesRequest))
          as CreateBackupCodesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateBackupCodesRequest() / CreateBackupCodesRequest.new instead')
  static CreateBackupCodesRequest create() => CreateBackupCodesRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateBackupCodesRequest._();
  @$core.override
  CreateBackupCodesRequest createEmptyInstance() =>
      CreateBackupCodesRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateBackupCodesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateBackupCodesRequest>(
          CreateBackupCodesRequest.$_createMessage);
  static CreateBackupCodesRequest? _defaultInstance;
}

class CreateBackupCodesResponse extends $pb.GeneratedMessage {
  factory CreateBackupCodesResponse({
    $core.Iterable<$core.String>? codes,
  }) {
    final result = CreateBackupCodesResponse._();
    if (codes != null) result.codes.addAll(codes);
    return result;
  }

  CreateBackupCodesResponse._();

  factory CreateBackupCodesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateBackupCodesResponse()..mergeFromBuffer(data, registry);
  factory CreateBackupCodesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateBackupCodesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateBackupCodesResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: CreateBackupCodesResponse.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'codes')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateBackupCodesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateBackupCodesResponse copyWith(
          void Function(CreateBackupCodesResponse) updates) =>
      super.copyWith((message) => updates(message as CreateBackupCodesResponse))
          as CreateBackupCodesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateBackupCodesResponse() / CreateBackupCodesResponse.new instead')
  static CreateBackupCodesResponse create() => CreateBackupCodesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateBackupCodesResponse._();
  @$core.override
  CreateBackupCodesResponse createEmptyInstance() =>
      CreateBackupCodesResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateBackupCodesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateBackupCodesResponse>(
          CreateBackupCodesResponse.$_createMessage);
  static CreateBackupCodesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get codes => $_getList(0);
}

class UseBackupCodeRequest extends $pb.GeneratedMessage {
  factory UseBackupCodeRequest({
    $core.String? code,
  }) {
    final result = UseBackupCodeRequest._();
    if (code != null) result.code = code;
    return result;
  }

  UseBackupCodeRequest._();

  factory UseBackupCodeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UseBackupCodeRequest()..mergeFromBuffer(data, registry);
  factory UseBackupCodeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UseBackupCodeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UseBackupCodeRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: UseBackupCodeRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UseBackupCodeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UseBackupCodeRequest copyWith(void Function(UseBackupCodeRequest) updates) =>
      super.copyWith((message) => updates(message as UseBackupCodeRequest))
          as UseBackupCodeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UseBackupCodeRequest() / UseBackupCodeRequest.new instead')
  static UseBackupCodeRequest create() => UseBackupCodeRequest._();
  static $pb.GeneratedMessage $_createMessage() => UseBackupCodeRequest._();
  @$core.override
  UseBackupCodeRequest createEmptyInstance() => UseBackupCodeRequest._();
  @$core.pragma('dart2js:noInline')
  static UseBackupCodeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UseBackupCodeRequest>(
          UseBackupCodeRequest.$_createMessage);
  static UseBackupCodeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);
}

class UseBackupCodeResponse extends $pb.GeneratedMessage {
  factory UseBackupCodeResponse({
    $core.bool? ok,
    Session? session,
  }) {
    final result = UseBackupCodeResponse._();
    if (ok != null) result.ok = ok;
    if (session != null) result.session = session;
    return result;
  }

  UseBackupCodeResponse._();

  factory UseBackupCodeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UseBackupCodeResponse()..mergeFromBuffer(data, registry);
  factory UseBackupCodeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UseBackupCodeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UseBackupCodeResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: UseBackupCodeResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'ok')
    ..aOM<Session>(2, _omitFieldNames ? '' : 'session',
        subBuilder: Session.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UseBackupCodeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UseBackupCodeResponse copyWith(
          void Function(UseBackupCodeResponse) updates) =>
      super.copyWith((message) => updates(message as UseBackupCodeResponse))
          as UseBackupCodeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UseBackupCodeResponse() / UseBackupCodeResponse.new instead')
  static UseBackupCodeResponse create() => UseBackupCodeResponse._();
  static $pb.GeneratedMessage $_createMessage() => UseBackupCodeResponse._();
  @$core.override
  UseBackupCodeResponse createEmptyInstance() => UseBackupCodeResponse._();
  @$core.pragma('dart2js:noInline')
  static UseBackupCodeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UseBackupCodeResponse>(
          UseBackupCodeResponse.$_createMessage);
  static UseBackupCodeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get ok => $_getBF(0);
  @$pb.TagNumber(1)
  set ok($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOk() => $_has(0);
  @$pb.TagNumber(1)
  void clearOk() => $_clearField(1);

  @$pb.TagNumber(2)
  Session get session => $_getN(1);
  @$pb.TagNumber(2)
  set session(Session value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSession() => $_has(1);
  @$pb.TagNumber(2)
  void clearSession() => $_clearField(2);
  @$pb.TagNumber(2)
  Session ensureSession() => $_ensure(1);
}

class DeleteBackupCodesRequest extends $pb.GeneratedMessage {
  factory DeleteBackupCodesRequest() => DeleteBackupCodesRequest._();

  DeleteBackupCodesRequest._();

  factory DeleteBackupCodesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteBackupCodesRequest()..mergeFromBuffer(data, registry);
  factory DeleteBackupCodesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteBackupCodesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteBackupCodesRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: DeleteBackupCodesRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteBackupCodesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteBackupCodesRequest copyWith(
          void Function(DeleteBackupCodesRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteBackupCodesRequest))
          as DeleteBackupCodesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteBackupCodesRequest() / DeleteBackupCodesRequest.new instead')
  static DeleteBackupCodesRequest create() => DeleteBackupCodesRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteBackupCodesRequest._();
  @$core.override
  DeleteBackupCodesRequest createEmptyInstance() =>
      DeleteBackupCodesRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteBackupCodesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteBackupCodesRequest>(
          DeleteBackupCodesRequest.$_createMessage);
  static DeleteBackupCodesRequest? _defaultInstance;
}

class DeleteBackupCodesResponse extends $pb.GeneratedMessage {
  factory DeleteBackupCodesResponse() => DeleteBackupCodesResponse._();

  DeleteBackupCodesResponse._();

  factory DeleteBackupCodesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteBackupCodesResponse()..mergeFromBuffer(data, registry);
  factory DeleteBackupCodesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteBackupCodesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteBackupCodesResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: DeleteBackupCodesResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteBackupCodesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteBackupCodesResponse copyWith(
          void Function(DeleteBackupCodesResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteBackupCodesResponse))
          as DeleteBackupCodesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteBackupCodesResponse() / DeleteBackupCodesResponse.new instead')
  static DeleteBackupCodesResponse create() => DeleteBackupCodesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      DeleteBackupCodesResponse._();
  @$core.override
  DeleteBackupCodesResponse createEmptyInstance() =>
      DeleteBackupCodesResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteBackupCodesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteBackupCodesResponse>(
          DeleteBackupCodesResponse.$_createMessage);
  static DeleteBackupCodesResponse? _defaultInstance;
}

class AcceptAgreementRequest extends $pb.GeneratedMessage {
  factory AcceptAgreementRequest({
    $core.int? version,
    $core.String? ipHash,
  }) {
    final result = AcceptAgreementRequest._();
    if (version != null) result.version = version;
    if (ipHash != null) result.ipHash = ipHash;
    return result;
  }

  AcceptAgreementRequest._();

  factory AcceptAgreementRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AcceptAgreementRequest()..mergeFromBuffer(data, registry);
  factory AcceptAgreementRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AcceptAgreementRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AcceptAgreementRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: AcceptAgreementRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'version', fieldType: $pb.PbFieldType.OU3)
    ..aOS(2, _omitFieldNames ? '' : 'ipHash')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AcceptAgreementRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AcceptAgreementRequest copyWith(
          void Function(AcceptAgreementRequest) updates) =>
      super.copyWith((message) => updates(message as AcceptAgreementRequest))
          as AcceptAgreementRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AcceptAgreementRequest() / AcceptAgreementRequest.new instead')
  static AcceptAgreementRequest create() => AcceptAgreementRequest._();
  static $pb.GeneratedMessage $_createMessage() => AcceptAgreementRequest._();
  @$core.override
  AcceptAgreementRequest createEmptyInstance() => AcceptAgreementRequest._();
  @$core.pragma('dart2js:noInline')
  static AcceptAgreementRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AcceptAgreementRequest>(
          AcceptAgreementRequest.$_createMessage);
  static AcceptAgreementRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get version => $_getIZ(0);
  @$pb.TagNumber(1)
  set version($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get ipHash => $_getSZ(1);
  @$pb.TagNumber(2)
  set ipHash($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIpHash() => $_has(1);
  @$pb.TagNumber(2)
  void clearIpHash() => $_clearField(2);
}

class AcceptAgreementResponse extends $pb.GeneratedMessage {
  factory AcceptAgreementResponse() => AcceptAgreementResponse._();

  AcceptAgreementResponse._();

  factory AcceptAgreementResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AcceptAgreementResponse()..mergeFromBuffer(data, registry);
  factory AcceptAgreementResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AcceptAgreementResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AcceptAgreementResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: AcceptAgreementResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AcceptAgreementResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AcceptAgreementResponse copyWith(
          void Function(AcceptAgreementResponse) updates) =>
      super.copyWith((message) => updates(message as AcceptAgreementResponse))
          as AcceptAgreementResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AcceptAgreementResponse() / AcceptAgreementResponse.new instead')
  static AcceptAgreementResponse create() => AcceptAgreementResponse._();
  static $pb.GeneratedMessage $_createMessage() => AcceptAgreementResponse._();
  @$core.override
  AcceptAgreementResponse createEmptyInstance() => AcceptAgreementResponse._();
  @$core.pragma('dart2js:noInline')
  static AcceptAgreementResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AcceptAgreementResponse>(
          AcceptAgreementResponse.$_createMessage);
  static AcceptAgreementResponse? _defaultInstance;
}

class RequestAccountDeletionRequest extends $pb.GeneratedMessage {
  factory RequestAccountDeletionRequest() => RequestAccountDeletionRequest._();

  RequestAccountDeletionRequest._();

  factory RequestAccountDeletionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestAccountDeletionRequest()..mergeFromBuffer(data, registry);
  factory RequestAccountDeletionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestAccountDeletionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestAccountDeletionRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: RequestAccountDeletionRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestAccountDeletionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestAccountDeletionRequest copyWith(
          void Function(RequestAccountDeletionRequest) updates) =>
      super.copyWith(
              (message) => updates(message as RequestAccountDeletionRequest))
          as RequestAccountDeletionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RequestAccountDeletionRequest() / RequestAccountDeletionRequest.new instead')
  static RequestAccountDeletionRequest create() =>
      RequestAccountDeletionRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      RequestAccountDeletionRequest._();
  @$core.override
  RequestAccountDeletionRequest createEmptyInstance() =>
      RequestAccountDeletionRequest._();
  @$core.pragma('dart2js:noInline')
  static RequestAccountDeletionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestAccountDeletionRequest>(
          RequestAccountDeletionRequest.$_createMessage);
  static RequestAccountDeletionRequest? _defaultInstance;
}

class RequestAccountDeletionResponse extends $pb.GeneratedMessage {
  factory RequestAccountDeletionResponse({
    $core.String? deleteAfter,
  }) {
    final result = RequestAccountDeletionResponse._();
    if (deleteAfter != null) result.deleteAfter = deleteAfter;
    return result;
  }

  RequestAccountDeletionResponse._();

  factory RequestAccountDeletionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestAccountDeletionResponse()..mergeFromBuffer(data, registry);
  factory RequestAccountDeletionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestAccountDeletionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestAccountDeletionResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: RequestAccountDeletionResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'deleteAfter')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestAccountDeletionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestAccountDeletionResponse copyWith(
          void Function(RequestAccountDeletionResponse) updates) =>
      super.copyWith(
              (message) => updates(message as RequestAccountDeletionResponse))
          as RequestAccountDeletionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RequestAccountDeletionResponse() / RequestAccountDeletionResponse.new instead')
  static RequestAccountDeletionResponse create() =>
      RequestAccountDeletionResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RequestAccountDeletionResponse._();
  @$core.override
  RequestAccountDeletionResponse createEmptyInstance() =>
      RequestAccountDeletionResponse._();
  @$core.pragma('dart2js:noInline')
  static RequestAccountDeletionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RequestAccountDeletionResponse>(
          RequestAccountDeletionResponse.$_createMessage);
  static RequestAccountDeletionResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get deleteAfter => $_getSZ(0);
  @$pb.TagNumber(1)
  set deleteAfter($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDeleteAfter() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeleteAfter() => $_clearField(1);
}

class CancelAccountDeletionRequest extends $pb.GeneratedMessage {
  factory CancelAccountDeletionRequest() => CancelAccountDeletionRequest._();

  CancelAccountDeletionRequest._();

  factory CancelAccountDeletionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelAccountDeletionRequest()..mergeFromBuffer(data, registry);
  factory CancelAccountDeletionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelAccountDeletionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelAccountDeletionRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: CancelAccountDeletionRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelAccountDeletionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelAccountDeletionRequest copyWith(
          void Function(CancelAccountDeletionRequest) updates) =>
      super.copyWith(
              (message) => updates(message as CancelAccountDeletionRequest))
          as CancelAccountDeletionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CancelAccountDeletionRequest() / CancelAccountDeletionRequest.new instead')
  static CancelAccountDeletionRequest create() =>
      CancelAccountDeletionRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CancelAccountDeletionRequest._();
  @$core.override
  CancelAccountDeletionRequest createEmptyInstance() =>
      CancelAccountDeletionRequest._();
  @$core.pragma('dart2js:noInline')
  static CancelAccountDeletionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelAccountDeletionRequest>(
          CancelAccountDeletionRequest.$_createMessage);
  static CancelAccountDeletionRequest? _defaultInstance;
}

class CancelAccountDeletionResponse extends $pb.GeneratedMessage {
  factory CancelAccountDeletionResponse() => CancelAccountDeletionResponse._();

  CancelAccountDeletionResponse._();

  factory CancelAccountDeletionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelAccountDeletionResponse()..mergeFromBuffer(data, registry);
  factory CancelAccountDeletionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CancelAccountDeletionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CancelAccountDeletionResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: CancelAccountDeletionResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelAccountDeletionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CancelAccountDeletionResponse copyWith(
          void Function(CancelAccountDeletionResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CancelAccountDeletionResponse))
          as CancelAccountDeletionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CancelAccountDeletionResponse() / CancelAccountDeletionResponse.new instead')
  static CancelAccountDeletionResponse create() =>
      CancelAccountDeletionResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CancelAccountDeletionResponse._();
  @$core.override
  CancelAccountDeletionResponse createEmptyInstance() =>
      CancelAccountDeletionResponse._();
  @$core.pragma('dart2js:noInline')
  static CancelAccountDeletionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CancelAccountDeletionResponse>(
          CancelAccountDeletionResponse.$_createMessage);
  static CancelAccountDeletionResponse? _defaultInstance;
}

class GrantStaffRoleRequest extends $pb.GeneratedMessage {
  factory GrantStaffRoleRequest({
    $core.String? email,
    StaffRole? role,
    $core.String? reason,
  }) {
    final result = GrantStaffRoleRequest._();
    if (email != null) result.email = email;
    if (role != null) result.role = role;
    if (reason != null) result.reason = reason;
    return result;
  }

  GrantStaffRoleRequest._();

  factory GrantStaffRoleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GrantStaffRoleRequest()..mergeFromBuffer(data, registry);
  factory GrantStaffRoleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GrantStaffRoleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GrantStaffRoleRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: GrantStaffRoleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aE<StaffRole>(2, _omitFieldNames ? '' : 'role',
        enumValues: StaffRole.values)
    ..aOS(3, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GrantStaffRoleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GrantStaffRoleRequest copyWith(
          void Function(GrantStaffRoleRequest) updates) =>
      super.copyWith((message) => updates(message as GrantStaffRoleRequest))
          as GrantStaffRoleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GrantStaffRoleRequest() / GrantStaffRoleRequest.new instead')
  static GrantStaffRoleRequest create() => GrantStaffRoleRequest._();
  static $pb.GeneratedMessage $_createMessage() => GrantStaffRoleRequest._();
  @$core.override
  GrantStaffRoleRequest createEmptyInstance() => GrantStaffRoleRequest._();
  @$core.pragma('dart2js:noInline')
  static GrantStaffRoleRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GrantStaffRoleRequest>(
          GrantStaffRoleRequest.$_createMessage);
  static GrantStaffRoleRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  @$pb.TagNumber(2)
  StaffRole get role => $_getN(1);
  @$pb.TagNumber(2)
  set role(StaffRole value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasRole() => $_has(1);
  @$pb.TagNumber(2)
  void clearRole() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get reason => $_getSZ(2);
  @$pb.TagNumber(3)
  set reason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearReason() => $_clearField(3);
}

class GrantStaffRoleResponse extends $pb.GeneratedMessage {
  factory GrantStaffRoleResponse({
    $core.String? userId,
  }) {
    final result = GrantStaffRoleResponse._();
    if (userId != null) result.userId = userId;
    return result;
  }

  GrantStaffRoleResponse._();

  factory GrantStaffRoleResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GrantStaffRoleResponse()..mergeFromBuffer(data, registry);
  factory GrantStaffRoleResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GrantStaffRoleResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GrantStaffRoleResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: GrantStaffRoleResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GrantStaffRoleResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GrantStaffRoleResponse copyWith(
          void Function(GrantStaffRoleResponse) updates) =>
      super.copyWith((message) => updates(message as GrantStaffRoleResponse))
          as GrantStaffRoleResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GrantStaffRoleResponse() / GrantStaffRoleResponse.new instead')
  static GrantStaffRoleResponse create() => GrantStaffRoleResponse._();
  static $pb.GeneratedMessage $_createMessage() => GrantStaffRoleResponse._();
  @$core.override
  GrantStaffRoleResponse createEmptyInstance() => GrantStaffRoleResponse._();
  @$core.pragma('dart2js:noInline')
  static GrantStaffRoleResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GrantStaffRoleResponse>(
          GrantStaffRoleResponse.$_createMessage);
  static GrantStaffRoleResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class RevokeStaffRoleRequest extends $pb.GeneratedMessage {
  factory RevokeStaffRoleRequest({
    $core.String? userId,
    StaffRole? role,
    $core.String? reason,
  }) {
    final result = RevokeStaffRoleRequest._();
    if (userId != null) result.userId = userId;
    if (role != null) result.role = role;
    if (reason != null) result.reason = reason;
    return result;
  }

  RevokeStaffRoleRequest._();

  factory RevokeStaffRoleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeStaffRoleRequest()..mergeFromBuffer(data, registry);
  factory RevokeStaffRoleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeStaffRoleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RevokeStaffRoleRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: RevokeStaffRoleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aE<StaffRole>(2, _omitFieldNames ? '' : 'role',
        enumValues: StaffRole.values)
    ..aOS(3, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeStaffRoleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeStaffRoleRequest copyWith(
          void Function(RevokeStaffRoleRequest) updates) =>
      super.copyWith((message) => updates(message as RevokeStaffRoleRequest))
          as RevokeStaffRoleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RevokeStaffRoleRequest() / RevokeStaffRoleRequest.new instead')
  static RevokeStaffRoleRequest create() => RevokeStaffRoleRequest._();
  static $pb.GeneratedMessage $_createMessage() => RevokeStaffRoleRequest._();
  @$core.override
  RevokeStaffRoleRequest createEmptyInstance() => RevokeStaffRoleRequest._();
  @$core.pragma('dart2js:noInline')
  static RevokeStaffRoleRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RevokeStaffRoleRequest>(
          RevokeStaffRoleRequest.$_createMessage);
  static RevokeStaffRoleRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  StaffRole get role => $_getN(1);
  @$pb.TagNumber(2)
  set role(StaffRole value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasRole() => $_has(1);
  @$pb.TagNumber(2)
  void clearRole() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get reason => $_getSZ(2);
  @$pb.TagNumber(3)
  set reason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearReason() => $_clearField(3);
}

class RevokeStaffRoleResponse extends $pb.GeneratedMessage {
  factory RevokeStaffRoleResponse() => RevokeStaffRoleResponse._();

  RevokeStaffRoleResponse._();

  factory RevokeStaffRoleResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeStaffRoleResponse()..mergeFromBuffer(data, registry);
  factory RevokeStaffRoleResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RevokeStaffRoleResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RevokeStaffRoleResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: RevokeStaffRoleResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeStaffRoleResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RevokeStaffRoleResponse copyWith(
          void Function(RevokeStaffRoleResponse) updates) =>
      super.copyWith((message) => updates(message as RevokeStaffRoleResponse))
          as RevokeStaffRoleResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RevokeStaffRoleResponse() / RevokeStaffRoleResponse.new instead')
  static RevokeStaffRoleResponse create() => RevokeStaffRoleResponse._();
  static $pb.GeneratedMessage $_createMessage() => RevokeStaffRoleResponse._();
  @$core.override
  RevokeStaffRoleResponse createEmptyInstance() => RevokeStaffRoleResponse._();
  @$core.pragma('dart2js:noInline')
  static RevokeStaffRoleResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RevokeStaffRoleResponse>(
          RevokeStaffRoleResponse.$_createMessage);
  static RevokeStaffRoleResponse? _defaultInstance;
}

class OpsResetMfaRequest extends $pb.GeneratedMessage {
  factory OpsResetMfaRequest({
    $core.String? userId,
    $core.String? identityNote,
  }) {
    final result = OpsResetMfaRequest._();
    if (userId != null) result.userId = userId;
    if (identityNote != null) result.identityNote = identityNote;
    return result;
  }

  OpsResetMfaRequest._();

  factory OpsResetMfaRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsResetMfaRequest()..mergeFromBuffer(data, registry);
  factory OpsResetMfaRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsResetMfaRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsResetMfaRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: OpsResetMfaRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'identityNote')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsResetMfaRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsResetMfaRequest copyWith(void Function(OpsResetMfaRequest) updates) =>
      super.copyWith((message) => updates(message as OpsResetMfaRequest))
          as OpsResetMfaRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpsResetMfaRequest() / OpsResetMfaRequest.new instead')
  static OpsResetMfaRequest create() => OpsResetMfaRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpsResetMfaRequest._();
  @$core.override
  OpsResetMfaRequest createEmptyInstance() => OpsResetMfaRequest._();
  @$core.pragma('dart2js:noInline')
  static OpsResetMfaRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsResetMfaRequest>(
          OpsResetMfaRequest.$_createMessage);
  static OpsResetMfaRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  /// How the staff member checked who the user is (at least 20 characters).
  @$pb.TagNumber(2)
  $core.String get identityNote => $_getSZ(1);
  @$pb.TagNumber(2)
  set identityNote($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIdentityNote() => $_has(1);
  @$pb.TagNumber(2)
  void clearIdentityNote() => $_clearField(2);
}

class OpsResetMfaResponse extends $pb.GeneratedMessage {
  factory OpsResetMfaResponse() => OpsResetMfaResponse._();

  OpsResetMfaResponse._();

  factory OpsResetMfaResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsResetMfaResponse()..mergeFromBuffer(data, registry);
  factory OpsResetMfaResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpsResetMfaResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpsResetMfaResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: OpsResetMfaResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsResetMfaResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpsResetMfaResponse copyWith(void Function(OpsResetMfaResponse) updates) =>
      super.copyWith((message) => updates(message as OpsResetMfaResponse))
          as OpsResetMfaResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use OpsResetMfaResponse() / OpsResetMfaResponse.new instead')
  static OpsResetMfaResponse create() => OpsResetMfaResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpsResetMfaResponse._();
  @$core.override
  OpsResetMfaResponse createEmptyInstance() => OpsResetMfaResponse._();
  @$core.pragma('dart2js:noInline')
  static OpsResetMfaResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OpsResetMfaResponse>(
          OpsResetMfaResponse.$_createMessage);
  static OpsResetMfaResponse? _defaultInstance;
}

class SanctionUserRequest extends $pb.GeneratedMessage {
  factory SanctionUserRequest({
    $core.String? userId,
    $core.String? kind,
    $core.String? until,
    $core.String? reason,
    $core.String? sanctionId,
  }) {
    final result = SanctionUserRequest._();
    if (userId != null) result.userId = userId;
    if (kind != null) result.kind = kind;
    if (until != null) result.until = until;
    if (reason != null) result.reason = reason;
    if (sanctionId != null) result.sanctionId = sanctionId;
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
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SanctionUserRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'kind')
    ..aOS(3, _omitFieldNames ? '' : 'until')
    ..aOS(4, _omitFieldNames ? '' : 'reason')
    ..aOS(5, _omitFieldNames ? '' : 'sanctionId')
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

  /// warn, suspend or ban.
  @$pb.TagNumber(2)
  $core.String get kind => $_getSZ(1);
  @$pb.TagNumber(2)
  set kind($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasKind() => $_has(1);
  @$pb.TagNumber(2)
  void clearKind() => $_clearField(2);

  /// RFC 3339; empty for a permanent ban or a warning.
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

  /// The sanction trust recorded, for the audit trail.
  @$pb.TagNumber(5)
  $core.String get sanctionId => $_getSZ(4);
  @$pb.TagNumber(5)
  set sanctionId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSanctionId() => $_has(4);
  @$pb.TagNumber(5)
  void clearSanctionId() => $_clearField(5);
}

class SanctionUserResponse extends $pb.GeneratedMessage {
  factory SanctionUserResponse() => SanctionUserResponse._();

  SanctionUserResponse._();

  factory SanctionUserResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SanctionUserResponse()..mergeFromBuffer(data, registry);
  factory SanctionUserResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SanctionUserResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SanctionUserResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: SanctionUserResponse.$_createMessage)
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
}

class LiftSanctionRequest extends $pb.GeneratedMessage {
  factory LiftSanctionRequest({
    $core.String? userId,
    $core.String? sanctionId,
    $core.String? reason,
  }) {
    final result = LiftSanctionRequest._();
    if (userId != null) result.userId = userId;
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
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: LiftSanctionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'sanctionId')
    ..aOS(3, _omitFieldNames ? '' : 'reason')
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
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get sanctionId => $_getSZ(1);
  @$pb.TagNumber(2)
  set sanctionId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSanctionId() => $_has(1);
  @$pb.TagNumber(2)
  void clearSanctionId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get reason => $_getSZ(2);
  @$pb.TagNumber(3)
  set reason($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReason() => $_has(2);
  @$pb.TagNumber(3)
  void clearReason() => $_clearField(3);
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
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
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

class CompleteGithubLinkRequest extends $pb.GeneratedMessage {
  factory CompleteGithubLinkRequest({
    $core.String? userId,
    $core.String? githubLogin,
  }) {
    final result = CompleteGithubLinkRequest._();
    if (userId != null) result.userId = userId;
    if (githubLogin != null) result.githubLogin = githubLogin;
    return result;
  }

  CompleteGithubLinkRequest._();

  factory CompleteGithubLinkRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompleteGithubLinkRequest()..mergeFromBuffer(data, registry);
  factory CompleteGithubLinkRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompleteGithubLinkRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CompleteGithubLinkRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: CompleteGithubLinkRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'githubLogin')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompleteGithubLinkRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompleteGithubLinkRequest copyWith(
          void Function(CompleteGithubLinkRequest) updates) =>
      super.copyWith((message) => updates(message as CompleteGithubLinkRequest))
          as CompleteGithubLinkRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CompleteGithubLinkRequest() / CompleteGithubLinkRequest.new instead')
  static CompleteGithubLinkRequest create() => CompleteGithubLinkRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CompleteGithubLinkRequest._();
  @$core.override
  CompleteGithubLinkRequest createEmptyInstance() =>
      CompleteGithubLinkRequest._();
  @$core.pragma('dart2js:noInline')
  static CompleteGithubLinkRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CompleteGithubLinkRequest>(
          CompleteGithubLinkRequest.$_createMessage);
  static CompleteGithubLinkRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get githubLogin => $_getSZ(1);
  @$pb.TagNumber(2)
  set githubLogin($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasGithubLogin() => $_has(1);
  @$pb.TagNumber(2)
  void clearGithubLogin() => $_clearField(2);
}

class CompleteGithubLinkResponse extends $pb.GeneratedMessage {
  factory CompleteGithubLinkResponse() => CompleteGithubLinkResponse._();

  CompleteGithubLinkResponse._();

  factory CompleteGithubLinkResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompleteGithubLinkResponse()..mergeFromBuffer(data, registry);
  factory CompleteGithubLinkResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CompleteGithubLinkResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CompleteGithubLinkResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: CompleteGithubLinkResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompleteGithubLinkResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CompleteGithubLinkResponse copyWith(
          void Function(CompleteGithubLinkResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CompleteGithubLinkResponse))
          as CompleteGithubLinkResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CompleteGithubLinkResponse() / CompleteGithubLinkResponse.new instead')
  static CompleteGithubLinkResponse create() => CompleteGithubLinkResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CompleteGithubLinkResponse._();
  @$core.override
  CompleteGithubLinkResponse createEmptyInstance() =>
      CompleteGithubLinkResponse._();
  @$core.pragma('dart2js:noInline')
  static CompleteGithubLinkResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CompleteGithubLinkResponse>(
          CompleteGithubLinkResponse.$_createMessage);
  static CompleteGithubLinkResponse? _defaultInstance;
}

class DisconnectGithubRequest extends $pb.GeneratedMessage {
  factory DisconnectGithubRequest({
    $core.String? userId,
    $core.String? githubLogin,
  }) {
    final result = DisconnectGithubRequest._();
    if (userId != null) result.userId = userId;
    if (githubLogin != null) result.githubLogin = githubLogin;
    return result;
  }

  DisconnectGithubRequest._();

  factory DisconnectGithubRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisconnectGithubRequest()..mergeFromBuffer(data, registry);
  factory DisconnectGithubRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisconnectGithubRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DisconnectGithubRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: DisconnectGithubRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..aOS(2, _omitFieldNames ? '' : 'githubLogin')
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

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get githubLogin => $_getSZ(1);
  @$pb.TagNumber(2)
  set githubLogin($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasGithubLogin() => $_has(1);
  @$pb.TagNumber(2)
  void clearGithubLogin() => $_clearField(2);
}

class DisconnectGithubResponse extends $pb.GeneratedMessage {
  factory DisconnectGithubResponse() => DisconnectGithubResponse._();

  DisconnectGithubResponse._();

  factory DisconnectGithubResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisconnectGithubResponse()..mergeFromBuffer(data, registry);
  factory DisconnectGithubResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisconnectGithubResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DisconnectGithubResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'skilient.identity.v1'),
      createEmptyInstance: DisconnectGithubResponse.$_createMessage)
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
}

/// identity: accounts, sign-in, sessions, two-factor, signup gates, agreement versions, staff roles and
/// account deletion (docs/azure/prd.md, service catalogue and "Sign-in and sessions").
///
/// Methods that return a secret (a session, backup codes, a TOTP secret) never store their reply under an
/// idempotency key: a repeat refuses with already_applied (decision 2026-11-25, Q2).
/// Refusals carry a short reason in the x-refusal metadata, never user content.
class IdentityServiceApi {
  final $pb.RpcClient _client;

  IdentityServiceApi(this._client);

  /// GetGateState is what the web app checks on every page: profile, onboarding, agreement, email domain, portals.
  $async.Future<GetGateStateResponse> getGateState(
          $pb.ClientContext? ctx, GetGateStateRequest request) =>
      _client.invoke<GetGateStateResponse>(ctx, 'IdentityService',
          'GetGateState', request, GetGateStateResponse());

  /// SigninStatus says whether a captcha is needed and how long to wait before the next password try.
  $async.Future<SigninStatusResponse> signinStatus(
          $pb.ClientContext? ctx, SigninStatusRequest request) =>
      _client.invoke<SigninStatusResponse>(ctx, 'IdentityService',
          'SigninStatus', request, SigninStatusResponse());

  /// BackupCodesRemaining counts the signed-in user's unused backup codes.
  $async.Future<BackupCodesRemainingResponse> backupCodesRemaining(
          $pb.ClientContext? ctx, BackupCodesRemainingRequest request) =>
      _client.invoke<BackupCodesRemainingResponse>(ctx, 'IdentityService',
          'BackupCodesRemaining', request, BackupCodesRemainingResponse());

  /// StaffRolesOf returns staff roles for many users in one call (the batch method other services use).
  $async.Future<StaffRolesOfResponse> staffRolesOf(
          $pb.ClientContext? ctx, StaffRolesOfRequest request) =>
      _client.invoke<StaffRolesOfResponse>(ctx, 'IdentityService',
          'StaffRolesOf', request, StaffRolesOfResponse());

  /// CurrentAgreementVersion is the newest published agreement version, or 0 when none is published.
  $async.Future<CurrentAgreementVersionResponse> currentAgreementVersion(
          $pb.ClientContext? ctx, CurrentAgreementVersionRequest request) =>
      _client.invoke<CurrentAgreementVersionResponse>(
          ctx,
          'IdentityService',
          'CurrentAgreementVersion',
          request,
          CurrentAgreementVersionResponse());

  /// MyAccount is the signed-in user's own address (the account menu, Settings), never anyone else's.
  $async.Future<MyAccountResponse> myAccount(
          $pb.ClientContext? ctx, MyAccountRequest request) =>
      _client.invoke<MyAccountResponse>(
          ctx, 'IdentityService', 'MyAccount', request, MyAccountResponse());

  /// PersonalEmailDomains lists the public email providers' domains refused as university emails (the signup
  /// page's fast feedback; signed-out web).
  $async.Future<PersonalEmailDomainsResponse> personalEmailDomains(
          $pb.ClientContext? ctx, PersonalEmailDomainsRequest request) =>
      _client.invoke<PersonalEmailDomainsResponse>(ctx, 'IdentityService',
          'PersonalEmailDomains', request, PersonalEmailDomainsResponse());

  /// OpsStaff lists every staff member (super admins, with two-factor).
  $async.Future<OpsStaffResponse> opsStaff(
          $pb.ClientContext? ctx, OpsStaffRequest request) =>
      _client.invoke<OpsStaffResponse>(
          ctx, 'IdentityService', 'OpsStaff', request, OpsStaffResponse());

  /// OpsAccountFacts is identity's line of /ops/users' record (any staff role, with two-factor): whether the
  /// email is confirmed, two-factor and the unused backup codes, the last sign-in and the staff roles (W13).
  $async.Future<OpsAccountFactsResponse> opsAccountFacts(
          $pb.ClientContext? ctx, OpsAccountFactsRequest request) =>
      _client.invoke<OpsAccountFactsResponse>(ctx, 'IdentityService',
          'OpsAccountFacts', request, OpsAccountFactsResponse());

  /// ListSecurityEvents is the signed-in user's recent activity (Settings → Security): sign-ins, new devices,
  /// password and two-factor changes. Newest first, at most 20.
  $async.Future<ListSecurityEventsResponse> listSecurityEvents(
          $pb.ClientContext? ctx, ListSecurityEventsRequest request) =>
      _client.invoke<ListSecurityEventsResponse>(ctx, 'IdentityService',
          'ListSecurityEvents', request, ListSecurityEventsResponse());

  /// ListAuthenticators lists the signed-in user's verified authenticator apps (Settings → Security).
  $async.Future<ListAuthenticatorsResponse> listAuthenticators(
          $pb.ClientContext? ctx, ListAuthenticatorsRequest request) =>
      _client.invoke<ListAuthenticatorsResponse>(ctx, 'IdentityService',
          'ListAuthenticators', request, ListAuthenticatorsResponse());

  /// ListSessions lists the signed-in user's active sessions, marking the current device (Settings → Security, UX-089).
  $async.Future<ListSessionsResponse> listSessions(
          $pb.ClientContext? ctx, ListSessionsRequest request) =>
      _client.invoke<ListSessionsResponse>(ctx, 'IdentityService',
          'ListSessions', request, ListSessionsResponse());

  /// GetSignupDetails gives people what a new account entered at sign-up (its name), for user.created.
  /// Event payloads never carry names, so people reads them here, in one batch call.
  $async.Future<GetSignupDetailsResponse> getSignupDetails(
          $pb.ClientContext? ctx, GetSignupDetailsRequest request) =>
      _client.invoke<GetSignupDetailsResponse>(ctx, 'IdentityService',
          'GetSignupDetails', request, GetSignupDetailsResponse());

  /// CheckEmailDomains says which domains are public email providers', for people's university requests and
  /// staff domain additions (decision 2026-11-25, W2 Q7). People only; one database trip.
  $async.Future<CheckEmailDomainsResponse> checkEmailDomains(
          $pb.ClientContext? ctx, CheckEmailDomainsRequest request) =>
      _client.invoke<CheckEmailDomainsResponse>(ctx, 'IdentityService',
          'CheckEmailDomains', request, CheckEmailDomainsResponse());

  /// ResolveEmails gives, for each address, the confirmed account that holds it and the universities owning its
  /// domain, for community's check-in by email (walk-ins). Community only; at most 50; one database trip.
  $async.Future<ResolveEmailsResponse> resolveEmails(
          $pb.ClientContext? ctx, ResolveEmailsRequest request) =>
      _client.invoke<ResolveEmailsResponse>(ctx, 'IdentityService',
          'ResolveEmails', request, ResolveEmailsResponse());

  /// EmailsOf gives, for each account, its address, whether it is confirmed and whether a ban is in force now, for
  /// credentials (the CV's address and eligibility, the Record's claims by email hash). At most 500; one database
  /// trip.
  $async.Future<EmailsOfResponse> emailsOf(
          $pb.ClientContext? ctx, EmailsOfRequest request) =>
      _client.invoke<EmailsOfResponse>(
          ctx, 'IdentityService', 'EmailsOf', request, EmailsOfResponse());

  /// SendAddressCode emails a 6-digit code to an address with no account behind it, proving whoever enters it holds
  /// the address (December 2026 rework, part 3.2): community's guests registering for an event. 15 minutes, 5 tries,
  /// 5 an hour per address; a new code replaces the open one. Community only.
  $async.Future<SendAddressCodeResponse> sendAddressCode(
          $pb.ClientContext? ctx, SendAddressCodeRequest request) =>
      _client.invoke<SendAddressCodeResponse>(ctx, 'IdentityService',
          'SendAddressCode', request, SendAddressCodeResponse());

  /// CheckAddressCode checks a code SendAddressCode sent: ok uses it up; a wrong code counts a try. Community only.
  $async.Future<CheckAddressCodeResponse> checkAddressCode(
          $pb.ClientContext? ctx, CheckAddressCodeRequest request) =>
      _client.invoke<CheckAddressCodeResponse>(ctx, 'IdentityService',
          'CheckAddressCode', request, CheckAddressCodeResponse());

  /// SignUp checks every signup gate, creates the account and emits user.created.
  $async.Future<SignUpResponse> signUp(
          $pb.ClientContext? ctx, SignUpRequest request) =>
      _client.invoke<SignUpResponse>(
          ctx, 'IdentityService', 'SignUp', request, SignUpResponse());

  /// VerifyEmail confirms an email address with the code sent to it.
  $async.Future<VerifyEmailResponse> verifyEmail(
          $pb.ClientContext? ctx, VerifyEmailRequest request) =>
      _client.invoke<VerifyEmailResponse>(ctx, 'IdentityService', 'VerifyEmail',
          request, VerifyEmailResponse());

  /// RequestEmailCode sends a one-time sign-in code or link.
  $async.Future<RequestEmailCodeResponse> requestEmailCode(
          $pb.ClientContext? ctx, RequestEmailCodeRequest request) =>
      _client.invoke<RequestEmailCodeResponse>(ctx, 'IdentityService',
          'RequestEmailCode', request, RequestEmailCodeResponse());

  /// SignInWithCode signs in with a one-time email code.
  $async.Future<SignInWithCodeResponse> signInWithCode(
          $pb.ClientContext? ctx, SignInWithCodeRequest request) =>
      _client.invoke<SignInWithCodeResponse>(ctx, 'IdentityService',
          'SignInWithCode', request, SignInWithCodeResponse());

  /// SignInPassword checks a password, counts failures, records the device and opens a session.
  $async.Future<SignInPasswordResponse> signInPassword(
          $pb.ClientContext? ctx, SignInPasswordRequest request) =>
      _client.invoke<SignInPasswordResponse>(ctx, 'IdentityService',
          'SignInPassword', request, SignInPasswordResponse());

  /// SignInWithGoogle completes Google sign-in for a university Google account.
  $async.Future<SignInWithGoogleResponse> signInWithGoogle(
          $pb.ClientContext? ctx, SignInWithGoogleRequest request) =>
      _client.invoke<SignInWithGoogleResponse>(ctx, 'IdentityService',
          'SignInWithGoogle', request, SignInWithGoogleResponse());

  /// SignInWithGoogleIdToken completes Google sign-in in the Android app, which holds a Google ID token instead of an
  /// authorization code. Same account rules as SignInWithGoogle; refused as google_unavailable without a client id.
  $async.Future<SignInWithGoogleIdTokenResponse> signInWithGoogleIdToken(
          $pb.ClientContext? ctx, SignInWithGoogleIdTokenRequest request) =>
      _client.invoke<SignInWithGoogleIdTokenResponse>(
          ctx,
          'IdentityService',
          'SignInWithGoogleIdToken',
          request,
          SignInWithGoogleIdTokenResponse());

  /// Refresh rotates the refresh token; reuse within 10 s returns the same next session, reuse after ends the session family.
  $async.Future<RefreshResponse> refresh(
          $pb.ClientContext? ctx, RefreshRequest request) =>
      _client.invoke<RefreshResponse>(
          ctx, 'IdentityService', 'Refresh', request, RefreshResponse());

  /// SignOut ends this device's session (local), every other session (others) or every session (global).
  $async.Future<SignOutResponse> signOut(
          $pb.ClientContext? ctx, SignOutRequest request) =>
      _client.invoke<SignOutResponse>(
          ctx, 'IdentityService', 'SignOut', request, SignOutResponse());

  /// SecurityNotMe is the "this wasn't me" link in a new-device email: every session ends.
  $async.Future<SecurityNotMeResponse> securityNotMe(
          $pb.ClientContext? ctx, SecurityNotMeRequest request) =>
      _client.invoke<SecurityNotMeResponse>(ctx, 'IdentityService',
          'SecurityNotMe', request, SecurityNotMeResponse());

  /// LogSecurityEvent records one of the few events the user's own actions record.
  $async.Future<LogSecurityEventResponse> logSecurityEvent(
          $pb.ClientContext? ctx, LogSecurityEventRequest request) =>
      _client.invoke<LogSecurityEventResponse>(ctx, 'IdentityService',
          'LogSecurityEvent', request, LogSecurityEventResponse());

  /// ChangePassword checks the current password, sets a new one and ends every other session.
  $async.Future<ChangePasswordResponse> changePassword(
          $pb.ClientContext? ctx, ChangePasswordRequest request) =>
      _client.invoke<ChangePasswordResponse>(ctx, 'IdentityService',
          'ChangePassword', request, ChangePasswordResponse());

  /// RequestPasswordReset emails a reset link; it never says whether the account exists.
  $async.Future<RequestPasswordResetResponse> requestPasswordReset(
          $pb.ClientContext? ctx, RequestPasswordResetRequest request) =>
      _client.invoke<RequestPasswordResetResponse>(ctx, 'IdentityService',
          'RequestPasswordReset', request, RequestPasswordResetResponse());

  /// ResetPassword sets a new password from a reset link.
  $async.Future<ResetPasswordResponse> resetPassword(
          $pb.ClientContext? ctx, ResetPasswordRequest request) =>
      _client.invoke<ResetPasswordResponse>(ctx, 'IdentityService',
          'ResetPassword', request, ResetPasswordResponse());

  /// EnrollTotp starts authenticator enrolment and returns the secret to show once.
  $async.Future<EnrollTotpResponse> enrollTotp(
          $pb.ClientContext? ctx, EnrollTotpRequest request) =>
      _client.invoke<EnrollTotpResponse>(
          ctx, 'IdentityService', 'EnrollTotp', request, EnrollTotpResponse());

  /// VerifyTotp checks an authenticator code: it finishes enrolment, or steps the session up to aal2.
  $async.Future<VerifyTotpResponse> verifyTotp(
          $pb.ClientContext? ctx, VerifyTotpRequest request) =>
      _client.invoke<VerifyTotpResponse>(
          ctx, 'IdentityService', 'VerifyTotp', request, VerifyTotpResponse());

  /// RemoveTotp removes the authenticator (two-factor session required).
  $async.Future<RemoveTotpResponse> removeTotp(
          $pb.ClientContext? ctx, RemoveTotpRequest request) =>
      _client.invoke<RemoveTotpResponse>(
          ctx, 'IdentityService', 'RemoveTotp', request, RemoveTotpResponse());

  /// CreateBackupCodes replaces the user's backup codes and returns them once.
  $async.Future<CreateBackupCodesResponse> createBackupCodes(
          $pb.ClientContext? ctx, CreateBackupCodesRequest request) =>
      _client.invoke<CreateBackupCodesResponse>(ctx, 'IdentityService',
          'CreateBackupCodes', request, CreateBackupCodesResponse());

  /// UseBackupCode signs in with a backup code in place of the authenticator, which it removes.
  $async.Future<UseBackupCodeResponse> useBackupCode(
          $pb.ClientContext? ctx, UseBackupCodeRequest request) =>
      _client.invoke<UseBackupCodeResponse>(ctx, 'IdentityService',
          'UseBackupCode', request, UseBackupCodeResponse());

  /// DeleteBackupCodes removes the user's backup codes.
  $async.Future<DeleteBackupCodesResponse> deleteBackupCodes(
          $pb.ClientContext? ctx, DeleteBackupCodesRequest request) =>
      _client.invoke<DeleteBackupCodesResponse>(ctx, 'IdentityService',
          'DeleteBackupCodes', request, DeleteBackupCodesResponse());

  /// AcceptAgreement accepts the current agreement version.
  $async.Future<AcceptAgreementResponse> acceptAgreement(
          $pb.ClientContext? ctx, AcceptAgreementRequest request) =>
      _client.invoke<AcceptAgreementResponse>(ctx, 'IdentityService',
          'AcceptAgreement', request, AcceptAgreementResponse());

  /// RequestAccountDeletion schedules the account for deletion after 14 days.
  $async.Future<RequestAccountDeletionResponse> requestAccountDeletion(
          $pb.ClientContext? ctx, RequestAccountDeletionRequest request) =>
      _client.invoke<RequestAccountDeletionResponse>(ctx, 'IdentityService',
          'RequestAccountDeletion', request, RequestAccountDeletionResponse());

  /// CancelAccountDeletion cancels a pending deletion.
  $async.Future<CancelAccountDeletionResponse> cancelAccountDeletion(
          $pb.ClientContext? ctx, CancelAccountDeletionRequest request) =>
      _client.invoke<CancelAccountDeletionResponse>(ctx, 'IdentityService',
          'CancelAccountDeletion', request, CancelAccountDeletionResponse());

  /// GrantStaffRole gives a role to an account with two-factor set up (super admins, audited).
  $async.Future<GrantStaffRoleResponse> grantStaffRole(
          $pb.ClientContext? ctx, GrantStaffRoleRequest request) =>
      _client.invoke<GrantStaffRoleResponse>(ctx, 'IdentityService',
          'GrantStaffRole', request, GrantStaffRoleResponse());

  /// RevokeStaffRole removes a role; never the last super admin (super admins, audited).
  $async.Future<RevokeStaffRoleResponse> revokeStaffRole(
          $pb.ClientContext? ctx, RevokeStaffRoleRequest request) =>
      _client.invoke<RevokeStaffRoleResponse>(ctx, 'IdentityService',
          'RevokeStaffRole', request, RevokeStaffRoleResponse());

  /// OpsResetMfa removes a user's two-factor after an identity check (super admins, audited).
  $async.Future<OpsResetMfaResponse> opsResetMfa(
          $pb.ClientContext? ctx, OpsResetMfaRequest request) =>
      _client.invoke<OpsResetMfaResponse>(ctx, 'IdentityService', 'OpsResetMfa',
          request, OpsResetMfaResponse());

  /// SanctionUser applies identity's half of a sanction: ends sessions and, for a ban, sets the ban (trust calls it).
  $async.Future<SanctionUserResponse> sanctionUser(
          $pb.ClientContext? ctx, SanctionUserRequest request) =>
      _client.invoke<SanctionUserResponse>(ctx, 'IdentityService',
          'SanctionUser', request, SanctionUserResponse());

  /// LiftSanction lifts identity's half of a ban (trust calls it).
  $async.Future<LiftSanctionResponse> liftSanction(
          $pb.ClientContext? ctx, LiftSanctionRequest request) =>
      _client.invoke<LiftSanctionResponse>(ctx, 'IdentityService',
          'LiftSanction', request, LiftSanctionResponse());

  /// CompleteGithubLink records identity's security event for a GitHub link (work calls it).
  $async.Future<CompleteGithubLinkResponse> completeGithubLink(
          $pb.ClientContext? ctx, CompleteGithubLinkRequest request) =>
      _client.invoke<CompleteGithubLinkResponse>(ctx, 'IdentityService',
          'CompleteGithubLink', request, CompleteGithubLinkResponse());

  /// DisconnectGithub records identity's security event for a GitHub unlink (work calls it).
  $async.Future<DisconnectGithubResponse> disconnectGithub(
          $pb.ClientContext? ctx, DisconnectGithubRequest request) =>
      _client.invoke<DisconnectGithubResponse>(ctx, 'IdentityService',
          'DisconnectGithub', request, DisconnectGithubResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
