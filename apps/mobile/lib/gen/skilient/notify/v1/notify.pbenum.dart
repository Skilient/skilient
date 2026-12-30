// This is a generated file - do not edit.
//
// Generated from skilient/notify/v1/notify.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class EmailChannel extends $pb.ProtobufEnum {
  static const EmailChannel EMAIL_CHANNEL_UNSPECIFIED =
      EmailChannel._(0, _omitEnumNames ? '' : 'EMAIL_CHANNEL_UNSPECIFIED');
  static const EmailChannel EMAIL_CHANNEL_INSTANT_EMAIL =
      EmailChannel._(1, _omitEnumNames ? '' : 'EMAIL_CHANNEL_INSTANT_EMAIL');
  static const EmailChannel EMAIL_CHANNEL_DIGEST =
      EmailChannel._(2, _omitEnumNames ? '' : 'EMAIL_CHANNEL_DIGEST');
  static const EmailChannel EMAIL_CHANNEL_OFF =
      EmailChannel._(3, _omitEnumNames ? '' : 'EMAIL_CHANNEL_OFF');

  static const $core.List<EmailChannel> values = <EmailChannel>[
    EMAIL_CHANNEL_UNSPECIFIED,
    EMAIL_CHANNEL_INSTANT_EMAIL,
    EMAIL_CHANNEL_DIGEST,
    EMAIL_CHANNEL_OFF,
  ];

  static final $core.List<EmailChannel?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static EmailChannel? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const EmailChannel._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
