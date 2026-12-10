// This is a generated file - do not edit.
//
// Generated from pos/v1/sale.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class PaymentMethod extends $pb.ProtobufEnum {
  static const PaymentMethod CASH =
      PaymentMethod._(0, _omitEnumNames ? '' : 'CASH');
  static const PaymentMethod QRIS =
      PaymentMethod._(1, _omitEnumNames ? '' : 'QRIS');

  static const $core.List<PaymentMethod> values = <PaymentMethod>[
    CASH,
    QRIS,
  ];

  static final $core.List<PaymentMethod?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 1);
  static PaymentMethod? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const PaymentMethod._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
