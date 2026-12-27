// This is a generated file - do not edit.
//
// Generated from skilient/identity/v1/identity.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class AccountRole extends $pb.ProtobufEnum {
  static const AccountRole ACCOUNT_ROLE_UNSPECIFIED =
      AccountRole._(0, _omitEnumNames ? '' : 'ACCOUNT_ROLE_UNSPECIFIED');
  static const AccountRole ACCOUNT_ROLE_STUDENT =
      AccountRole._(1, _omitEnumNames ? '' : 'ACCOUNT_ROLE_STUDENT');
  static const AccountRole ACCOUNT_ROLE_FACULTY =
      AccountRole._(2, _omitEnumNames ? '' : 'ACCOUNT_ROLE_FACULTY');
  static const AccountRole ACCOUNT_ROLE_RECRUITER =
      AccountRole._(3, _omitEnumNames ? '' : 'ACCOUNT_ROLE_RECRUITER');
  static const AccountRole ACCOUNT_ROLE_UNIVERSITY_ADMIN =
      AccountRole._(4, _omitEnumNames ? '' : 'ACCOUNT_ROLE_UNIVERSITY_ADMIN');

  static const $core.List<AccountRole> values = <AccountRole>[
    ACCOUNT_ROLE_UNSPECIFIED,
    ACCOUNT_ROLE_STUDENT,
    ACCOUNT_ROLE_FACULTY,
    ACCOUNT_ROLE_RECRUITER,
    ACCOUNT_ROLE_UNIVERSITY_ADMIN,
  ];

  static final $core.List<AccountRole?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 4);
  static AccountRole? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const AccountRole._(super.value, super.name);
}

class StaffRole extends $pb.ProtobufEnum {
  static const StaffRole STAFF_ROLE_UNSPECIFIED =
      StaffRole._(0, _omitEnumNames ? '' : 'STAFF_ROLE_UNSPECIFIED');
  static const StaffRole STAFF_ROLE_MODERATOR =
      StaffRole._(1, _omitEnumNames ? '' : 'STAFF_ROLE_MODERATOR');
  static const StaffRole STAFF_ROLE_TRUST_REVIEWER =
      StaffRole._(2, _omitEnumNames ? '' : 'STAFF_ROLE_TRUST_REVIEWER');
  static const StaffRole STAFF_ROLE_ACCOUNTS =
      StaffRole._(3, _omitEnumNames ? '' : 'STAFF_ROLE_ACCOUNTS');
  static const StaffRole STAFF_ROLE_SUPER_ADMIN =
      StaffRole._(4, _omitEnumNames ? '' : 'STAFF_ROLE_SUPER_ADMIN');

  static const $core.List<StaffRole> values = <StaffRole>[
    STAFF_ROLE_UNSPECIFIED,
    STAFF_ROLE_MODERATOR,
    STAFF_ROLE_TRUST_REVIEWER,
    STAFF_ROLE_ACCOUNTS,
    STAFF_ROLE_SUPER_ADMIN,
  ];

  static final $core.List<StaffRole?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 4);
  static StaffRole? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const StaffRole._(super.value, super.name);
}

class SignOutScope extends $pb.ProtobufEnum {
  static const SignOutScope SIGN_OUT_SCOPE_UNSPECIFIED =
      SignOutScope._(0, _omitEnumNames ? '' : 'SIGN_OUT_SCOPE_UNSPECIFIED');

  /// This device only.
  static const SignOutScope SIGN_OUT_SCOPE_LOCAL =
      SignOutScope._(1, _omitEnumNames ? '' : 'SIGN_OUT_SCOPE_LOCAL');

  /// Every other device.
  static const SignOutScope SIGN_OUT_SCOPE_OTHERS =
      SignOutScope._(2, _omitEnumNames ? '' : 'SIGN_OUT_SCOPE_OTHERS');

  /// Every device.
  static const SignOutScope SIGN_OUT_SCOPE_GLOBAL =
      SignOutScope._(3, _omitEnumNames ? '' : 'SIGN_OUT_SCOPE_GLOBAL');

  static const $core.List<SignOutScope> values = <SignOutScope>[
    SIGN_OUT_SCOPE_UNSPECIFIED,
    SIGN_OUT_SCOPE_LOCAL,
    SIGN_OUT_SCOPE_OTHERS,
    SIGN_OUT_SCOPE_GLOBAL,
  ];

  static final $core.List<SignOutScope?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static SignOutScope? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const SignOutScope._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
