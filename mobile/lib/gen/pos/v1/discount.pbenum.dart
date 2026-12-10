// This is a generated file - do not edit.
//
// Generated from pos/v1/discount.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class DiscountType extends $pb.ProtobufEnum {
  static const DiscountType PERCENT =
      DiscountType._(0, _omitEnumNames ? '' : 'PERCENT');
  static const DiscountType FIXED =
      DiscountType._(1, _omitEnumNames ? '' : 'FIXED');

  static const $core.List<DiscountType> values = <DiscountType>[
    PERCENT,
    FIXED,
  ];

  static final $core.List<DiscountType?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 1);
  static DiscountType? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const DiscountType._(super.value, super.name);
}

class DiscountScope extends $pb.ProtobufEnum {
  static const DiscountScope ALL =
      DiscountScope._(0, _omitEnumNames ? '' : 'ALL');
  static const DiscountScope CATEGORIES =
      DiscountScope._(1, _omitEnumNames ? '' : 'CATEGORIES');
  static const DiscountScope PRODUCTS =
      DiscountScope._(2, _omitEnumNames ? '' : 'PRODUCTS');

  static const $core.List<DiscountScope> values = <DiscountScope>[
    ALL,
    CATEGORIES,
    PRODUCTS,
  ];

  static final $core.List<DiscountScope?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static DiscountScope? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const DiscountScope._(super.value, super.name);
}

class DiscountTrigger extends $pb.ProtobufEnum {
  static const DiscountTrigger AUTO =
      DiscountTrigger._(0, _omitEnumNames ? '' : 'AUTO');
  static const DiscountTrigger COUPON =
      DiscountTrigger._(1, _omitEnumNames ? '' : 'COUPON');

  static const $core.List<DiscountTrigger> values = <DiscountTrigger>[
    AUTO,
    COUPON,
  ];

  static final $core.List<DiscountTrigger?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 1);
  static DiscountTrigger? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const DiscountTrigger._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
