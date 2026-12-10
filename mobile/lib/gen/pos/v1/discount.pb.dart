// This is a generated file - do not edit.
//
// Generated from pos/v1/discount.proto.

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

import 'discount.pbenum.dart';
import 'sale.pb.dart' as $0;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'discount.pbenum.dart';

class Discount extends $pb.GeneratedMessage {
  factory Discount({
    $core.String? id,
    $core.String? name,
    $core.String? description,
    $core.bool? isActive,
    DiscountType? type,
    $fixnum.Int64? value,
    $fixnum.Int64? maxDiscountAmount,
    $fixnum.Int64? minPurchaseAmount,
    DiscountScope? scope,
    DiscountTrigger? trigger,
    $core.String? couponCode,
    $core.int? usageLimit,
    $core.int? usedCount,
    $core.String? startsAt,
    $core.String? endsAt,
    $core.int? daysOfWeek,
    $core.String? timeStart,
    $core.String? timeEnd,
    $core.Iterable<$core.String>? categoryIds,
    $core.Iterable<$core.String>? productIds,
    $core.String? createdAt,
    $core.bool? showInPos,
  }) {
    final result = Discount._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (description != null) result.description = description;
    if (isActive != null) result.isActive = isActive;
    if (type != null) result.type = type;
    if (value != null) result.value = value;
    if (maxDiscountAmount != null) result.maxDiscountAmount = maxDiscountAmount;
    if (minPurchaseAmount != null) result.minPurchaseAmount = minPurchaseAmount;
    if (scope != null) result.scope = scope;
    if (trigger != null) result.trigger = trigger;
    if (couponCode != null) result.couponCode = couponCode;
    if (usageLimit != null) result.usageLimit = usageLimit;
    if (usedCount != null) result.usedCount = usedCount;
    if (startsAt != null) result.startsAt = startsAt;
    if (endsAt != null) result.endsAt = endsAt;
    if (daysOfWeek != null) result.daysOfWeek = daysOfWeek;
    if (timeStart != null) result.timeStart = timeStart;
    if (timeEnd != null) result.timeEnd = timeEnd;
    if (categoryIds != null) result.categoryIds.addAll(categoryIds);
    if (productIds != null) result.productIds.addAll(productIds);
    if (createdAt != null) result.createdAt = createdAt;
    if (showInPos != null) result.showInPos = showInPos;
    return result;
  }

  Discount._();

  factory Discount.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Discount()..mergeFromBuffer(data, registry);
  factory Discount.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Discount()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Discount',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: Discount.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..aOB(4, _omitFieldNames ? '' : 'isActive')
    ..aE<DiscountType>(5, _omitFieldNames ? '' : 'type',
        enumValues: DiscountType.values)
    ..aInt64(6, _omitFieldNames ? '' : 'value')
    ..aInt64(7, _omitFieldNames ? '' : 'maxDiscountAmount')
    ..aInt64(8, _omitFieldNames ? '' : 'minPurchaseAmount')
    ..aE<DiscountScope>(9, _omitFieldNames ? '' : 'scope',
        enumValues: DiscountScope.values)
    ..aE<DiscountTrigger>(10, _omitFieldNames ? '' : 'trigger',
        enumValues: DiscountTrigger.values)
    ..aOS(11, _omitFieldNames ? '' : 'couponCode')
    ..aI(12, _omitFieldNames ? '' : 'usageLimit')
    ..aI(13, _omitFieldNames ? '' : 'usedCount')
    ..aOS(14, _omitFieldNames ? '' : 'startsAt')
    ..aOS(15, _omitFieldNames ? '' : 'endsAt')
    ..aI(16, _omitFieldNames ? '' : 'daysOfWeek')
    ..aOS(17, _omitFieldNames ? '' : 'timeStart')
    ..aOS(18, _omitFieldNames ? '' : 'timeEnd')
    ..pPS(19, _omitFieldNames ? '' : 'categoryIds')
    ..pPS(20, _omitFieldNames ? '' : 'productIds')
    ..aOS(21, _omitFieldNames ? '' : 'createdAt')
    ..aOB(22, _omitFieldNames ? '' : 'showInPos')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Discount clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Discount copyWith(void Function(Discount) updates) =>
      super.copyWith((message) => updates(message as Discount)) as Discount;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Discount() / Discount.new instead')
  static Discount create() => Discount._();
  static $pb.GeneratedMessage $_createMessage() => Discount._();
  @$core.override
  Discount createEmptyInstance() => Discount._();
  @$core.pragma('dart2js:noInline')
  static Discount getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Discount>(Discount.$_createMessage);
  static Discount? _defaultInstance;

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
  $core.String get description => $_getSZ(2);
  @$pb.TagNumber(3)
  set description($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDescription() => $_has(2);
  @$pb.TagNumber(3)
  void clearDescription() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get isActive => $_getBF(3);
  @$pb.TagNumber(4)
  set isActive($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIsActive() => $_has(3);
  @$pb.TagNumber(4)
  void clearIsActive() => $_clearField(4);

  @$pb.TagNumber(5)
  DiscountType get type => $_getN(4);
  @$pb.TagNumber(5)
  set type(DiscountType value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasType() => $_has(4);
  @$pb.TagNumber(5)
  void clearType() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get value => $_getI64(5);
  @$pb.TagNumber(6)
  set value($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasValue() => $_has(5);
  @$pb.TagNumber(6)
  void clearValue() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get maxDiscountAmount => $_getI64(6);
  @$pb.TagNumber(7)
  set maxDiscountAmount($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasMaxDiscountAmount() => $_has(6);
  @$pb.TagNumber(7)
  void clearMaxDiscountAmount() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get minPurchaseAmount => $_getI64(7);
  @$pb.TagNumber(8)
  set minPurchaseAmount($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasMinPurchaseAmount() => $_has(7);
  @$pb.TagNumber(8)
  void clearMinPurchaseAmount() => $_clearField(8);

  @$pb.TagNumber(9)
  DiscountScope get scope => $_getN(8);
  @$pb.TagNumber(9)
  set scope(DiscountScope value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasScope() => $_has(8);
  @$pb.TagNumber(9)
  void clearScope() => $_clearField(9);

  @$pb.TagNumber(10)
  DiscountTrigger get trigger => $_getN(9);
  @$pb.TagNumber(10)
  set trigger(DiscountTrigger value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasTrigger() => $_has(9);
  @$pb.TagNumber(10)
  void clearTrigger() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get couponCode => $_getSZ(10);
  @$pb.TagNumber(11)
  set couponCode($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasCouponCode() => $_has(10);
  @$pb.TagNumber(11)
  void clearCouponCode() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get usageLimit => $_getIZ(11);
  @$pb.TagNumber(12)
  set usageLimit($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasUsageLimit() => $_has(11);
  @$pb.TagNumber(12)
  void clearUsageLimit() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.int get usedCount => $_getIZ(12);
  @$pb.TagNumber(13)
  set usedCount($core.int value) => $_setSignedInt32(12, value);
  @$pb.TagNumber(13)
  $core.bool hasUsedCount() => $_has(12);
  @$pb.TagNumber(13)
  void clearUsedCount() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get startsAt => $_getSZ(13);
  @$pb.TagNumber(14)
  set startsAt($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasStartsAt() => $_has(13);
  @$pb.TagNumber(14)
  void clearStartsAt() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get endsAt => $_getSZ(14);
  @$pb.TagNumber(15)
  set endsAt($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasEndsAt() => $_has(14);
  @$pb.TagNumber(15)
  void clearEndsAt() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.int get daysOfWeek => $_getIZ(15);
  @$pb.TagNumber(16)
  set daysOfWeek($core.int value) => $_setSignedInt32(15, value);
  @$pb.TagNumber(16)
  $core.bool hasDaysOfWeek() => $_has(15);
  @$pb.TagNumber(16)
  void clearDaysOfWeek() => $_clearField(16);

  @$pb.TagNumber(17)
  $core.String get timeStart => $_getSZ(16);
  @$pb.TagNumber(17)
  set timeStart($core.String value) => $_setString(16, value);
  @$pb.TagNumber(17)
  $core.bool hasTimeStart() => $_has(16);
  @$pb.TagNumber(17)
  void clearTimeStart() => $_clearField(17);

  @$pb.TagNumber(18)
  $core.String get timeEnd => $_getSZ(17);
  @$pb.TagNumber(18)
  set timeEnd($core.String value) => $_setString(17, value);
  @$pb.TagNumber(18)
  $core.bool hasTimeEnd() => $_has(17);
  @$pb.TagNumber(18)
  void clearTimeEnd() => $_clearField(18);

  @$pb.TagNumber(19)
  $pb.PbList<$core.String> get categoryIds => $_getList(18);

  @$pb.TagNumber(20)
  $pb.PbList<$core.String> get productIds => $_getList(19);

  @$pb.TagNumber(21)
  $core.String get createdAt => $_getSZ(20);
  @$pb.TagNumber(21)
  set createdAt($core.String value) => $_setString(20, value);
  @$pb.TagNumber(21)
  $core.bool hasCreatedAt() => $_has(20);
  @$pb.TagNumber(21)
  void clearCreatedAt() => $_clearField(21);

  @$pb.TagNumber(22)
  $core.bool get showInPos => $_getBF(21);
  @$pb.TagNumber(22)
  set showInPos($core.bool value) => $_setBool(21, value);
  @$pb.TagNumber(22)
  $core.bool hasShowInPos() => $_has(21);
  @$pb.TagNumber(22)
  void clearShowInPos() => $_clearField(22);
}

class ListDiscountsRequest extends $pb.GeneratedMessage {
  factory ListDiscountsRequest() => ListDiscountsRequest._();

  ListDiscountsRequest._();

  factory ListDiscountsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDiscountsRequest()..mergeFromBuffer(data, registry);
  factory ListDiscountsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDiscountsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListDiscountsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListDiscountsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDiscountsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDiscountsRequest copyWith(void Function(ListDiscountsRequest) updates) =>
      super.copyWith((message) => updates(message as ListDiscountsRequest))
          as ListDiscountsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListDiscountsRequest() / ListDiscountsRequest.new instead')
  static ListDiscountsRequest create() => ListDiscountsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListDiscountsRequest._();
  @$core.override
  ListDiscountsRequest createEmptyInstance() => ListDiscountsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListDiscountsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListDiscountsRequest>(
          ListDiscountsRequest.$_createMessage);
  static ListDiscountsRequest? _defaultInstance;
}

class ListDiscountsResponse extends $pb.GeneratedMessage {
  factory ListDiscountsResponse({
    $core.Iterable<Discount>? discounts,
  }) {
    final result = ListDiscountsResponse._();
    if (discounts != null) result.discounts.addAll(discounts);
    return result;
  }

  ListDiscountsResponse._();

  factory ListDiscountsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDiscountsResponse()..mergeFromBuffer(data, registry);
  factory ListDiscountsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDiscountsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListDiscountsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListDiscountsResponse.$_createMessage)
    ..pPM<Discount>(1, _omitFieldNames ? '' : 'discounts',
        subBuilder: Discount.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDiscountsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDiscountsResponse copyWith(
          void Function(ListDiscountsResponse) updates) =>
      super.copyWith((message) => updates(message as ListDiscountsResponse))
          as ListDiscountsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListDiscountsResponse() / ListDiscountsResponse.new instead')
  static ListDiscountsResponse create() => ListDiscountsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListDiscountsResponse._();
  @$core.override
  ListDiscountsResponse createEmptyInstance() => ListDiscountsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListDiscountsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListDiscountsResponse>(
          ListDiscountsResponse.$_createMessage);
  static ListDiscountsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Discount> get discounts => $_getList(0);
}

class CreateDiscountRequest extends $pb.GeneratedMessage {
  factory CreateDiscountRequest({
    $core.String? name,
    $core.String? description,
    $core.bool? isActive,
    DiscountType? type,
    $fixnum.Int64? value,
    $fixnum.Int64? maxDiscountAmount,
    $fixnum.Int64? minPurchaseAmount,
    DiscountScope? scope,
    DiscountTrigger? trigger,
    $core.String? couponCode,
    $core.int? usageLimit,
    $core.String? startsAt,
    $core.String? endsAt,
    $core.int? daysOfWeek,
    $core.String? timeStart,
    $core.String? timeEnd,
    $core.Iterable<$core.String>? categoryIds,
    $core.Iterable<$core.String>? productIds,
    $core.bool? showInPos,
  }) {
    final result = CreateDiscountRequest._();
    if (name != null) result.name = name;
    if (description != null) result.description = description;
    if (isActive != null) result.isActive = isActive;
    if (type != null) result.type = type;
    if (value != null) result.value = value;
    if (maxDiscountAmount != null) result.maxDiscountAmount = maxDiscountAmount;
    if (minPurchaseAmount != null) result.minPurchaseAmount = minPurchaseAmount;
    if (scope != null) result.scope = scope;
    if (trigger != null) result.trigger = trigger;
    if (couponCode != null) result.couponCode = couponCode;
    if (usageLimit != null) result.usageLimit = usageLimit;
    if (startsAt != null) result.startsAt = startsAt;
    if (endsAt != null) result.endsAt = endsAt;
    if (daysOfWeek != null) result.daysOfWeek = daysOfWeek;
    if (timeStart != null) result.timeStart = timeStart;
    if (timeEnd != null) result.timeEnd = timeEnd;
    if (categoryIds != null) result.categoryIds.addAll(categoryIds);
    if (productIds != null) result.productIds.addAll(productIds);
    if (showInPos != null) result.showInPos = showInPos;
    return result;
  }

  CreateDiscountRequest._();

  factory CreateDiscountRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateDiscountRequest()..mergeFromBuffer(data, registry);
  factory CreateDiscountRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateDiscountRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateDiscountRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateDiscountRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'description')
    ..aOB(3, _omitFieldNames ? '' : 'isActive')
    ..aE<DiscountType>(4, _omitFieldNames ? '' : 'type',
        enumValues: DiscountType.values)
    ..aInt64(5, _omitFieldNames ? '' : 'value')
    ..aInt64(6, _omitFieldNames ? '' : 'maxDiscountAmount')
    ..aInt64(7, _omitFieldNames ? '' : 'minPurchaseAmount')
    ..aE<DiscountScope>(8, _omitFieldNames ? '' : 'scope',
        enumValues: DiscountScope.values)
    ..aE<DiscountTrigger>(9, _omitFieldNames ? '' : 'trigger',
        enumValues: DiscountTrigger.values)
    ..aOS(10, _omitFieldNames ? '' : 'couponCode')
    ..aI(11, _omitFieldNames ? '' : 'usageLimit')
    ..aOS(12, _omitFieldNames ? '' : 'startsAt')
    ..aOS(13, _omitFieldNames ? '' : 'endsAt')
    ..aI(14, _omitFieldNames ? '' : 'daysOfWeek')
    ..aOS(15, _omitFieldNames ? '' : 'timeStart')
    ..aOS(16, _omitFieldNames ? '' : 'timeEnd')
    ..pPS(17, _omitFieldNames ? '' : 'categoryIds')
    ..pPS(18, _omitFieldNames ? '' : 'productIds')
    ..aOB(19, _omitFieldNames ? '' : 'showInPos')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateDiscountRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateDiscountRequest copyWith(
          void Function(CreateDiscountRequest) updates) =>
      super.copyWith((message) => updates(message as CreateDiscountRequest))
          as CreateDiscountRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateDiscountRequest() / CreateDiscountRequest.new instead')
  static CreateDiscountRequest create() => CreateDiscountRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateDiscountRequest._();
  @$core.override
  CreateDiscountRequest createEmptyInstance() => CreateDiscountRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateDiscountRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateDiscountRequest>(
          CreateDiscountRequest.$_createMessage);
  static CreateDiscountRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get description => $_getSZ(1);
  @$pb.TagNumber(2)
  set description($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDescription() => $_has(1);
  @$pb.TagNumber(2)
  void clearDescription() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get isActive => $_getBF(2);
  @$pb.TagNumber(3)
  set isActive($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasIsActive() => $_has(2);
  @$pb.TagNumber(3)
  void clearIsActive() => $_clearField(3);

  @$pb.TagNumber(4)
  DiscountType get type => $_getN(3);
  @$pb.TagNumber(4)
  set type(DiscountType value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasType() => $_has(3);
  @$pb.TagNumber(4)
  void clearType() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get value => $_getI64(4);
  @$pb.TagNumber(5)
  set value($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasValue() => $_has(4);
  @$pb.TagNumber(5)
  void clearValue() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get maxDiscountAmount => $_getI64(5);
  @$pb.TagNumber(6)
  set maxDiscountAmount($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasMaxDiscountAmount() => $_has(5);
  @$pb.TagNumber(6)
  void clearMaxDiscountAmount() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get minPurchaseAmount => $_getI64(6);
  @$pb.TagNumber(7)
  set minPurchaseAmount($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasMinPurchaseAmount() => $_has(6);
  @$pb.TagNumber(7)
  void clearMinPurchaseAmount() => $_clearField(7);

  @$pb.TagNumber(8)
  DiscountScope get scope => $_getN(7);
  @$pb.TagNumber(8)
  set scope(DiscountScope value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasScope() => $_has(7);
  @$pb.TagNumber(8)
  void clearScope() => $_clearField(8);

  @$pb.TagNumber(9)
  DiscountTrigger get trigger => $_getN(8);
  @$pb.TagNumber(9)
  set trigger(DiscountTrigger value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasTrigger() => $_has(8);
  @$pb.TagNumber(9)
  void clearTrigger() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get couponCode => $_getSZ(9);
  @$pb.TagNumber(10)
  set couponCode($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasCouponCode() => $_has(9);
  @$pb.TagNumber(10)
  void clearCouponCode() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get usageLimit => $_getIZ(10);
  @$pb.TagNumber(11)
  set usageLimit($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasUsageLimit() => $_has(10);
  @$pb.TagNumber(11)
  void clearUsageLimit() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get startsAt => $_getSZ(11);
  @$pb.TagNumber(12)
  set startsAt($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasStartsAt() => $_has(11);
  @$pb.TagNumber(12)
  void clearStartsAt() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get endsAt => $_getSZ(12);
  @$pb.TagNumber(13)
  set endsAt($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasEndsAt() => $_has(12);
  @$pb.TagNumber(13)
  void clearEndsAt() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.int get daysOfWeek => $_getIZ(13);
  @$pb.TagNumber(14)
  set daysOfWeek($core.int value) => $_setSignedInt32(13, value);
  @$pb.TagNumber(14)
  $core.bool hasDaysOfWeek() => $_has(13);
  @$pb.TagNumber(14)
  void clearDaysOfWeek() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get timeStart => $_getSZ(14);
  @$pb.TagNumber(15)
  set timeStart($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasTimeStart() => $_has(14);
  @$pb.TagNumber(15)
  void clearTimeStart() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.String get timeEnd => $_getSZ(15);
  @$pb.TagNumber(16)
  set timeEnd($core.String value) => $_setString(15, value);
  @$pb.TagNumber(16)
  $core.bool hasTimeEnd() => $_has(15);
  @$pb.TagNumber(16)
  void clearTimeEnd() => $_clearField(16);

  @$pb.TagNumber(17)
  $pb.PbList<$core.String> get categoryIds => $_getList(16);

  @$pb.TagNumber(18)
  $pb.PbList<$core.String> get productIds => $_getList(17);

  @$pb.TagNumber(19)
  $core.bool get showInPos => $_getBF(18);
  @$pb.TagNumber(19)
  set showInPos($core.bool value) => $_setBool(18, value);
  @$pb.TagNumber(19)
  $core.bool hasShowInPos() => $_has(18);
  @$pb.TagNumber(19)
  void clearShowInPos() => $_clearField(19);
}

class CreateDiscountResponse extends $pb.GeneratedMessage {
  factory CreateDiscountResponse({
    Discount? discount,
  }) {
    final result = CreateDiscountResponse._();
    if (discount != null) result.discount = discount;
    return result;
  }

  CreateDiscountResponse._();

  factory CreateDiscountResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateDiscountResponse()..mergeFromBuffer(data, registry);
  factory CreateDiscountResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateDiscountResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateDiscountResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateDiscountResponse.$_createMessage)
    ..aOM<Discount>(1, _omitFieldNames ? '' : 'discount',
        subBuilder: Discount.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateDiscountResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateDiscountResponse copyWith(
          void Function(CreateDiscountResponse) updates) =>
      super.copyWith((message) => updates(message as CreateDiscountResponse))
          as CreateDiscountResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateDiscountResponse() / CreateDiscountResponse.new instead')
  static CreateDiscountResponse create() => CreateDiscountResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreateDiscountResponse._();
  @$core.override
  CreateDiscountResponse createEmptyInstance() => CreateDiscountResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateDiscountResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateDiscountResponse>(
          CreateDiscountResponse.$_createMessage);
  static CreateDiscountResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Discount get discount => $_getN(0);
  @$pb.TagNumber(1)
  set discount(Discount value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasDiscount() => $_has(0);
  @$pb.TagNumber(1)
  void clearDiscount() => $_clearField(1);
  @$pb.TagNumber(1)
  Discount ensureDiscount() => $_ensure(0);
}

class UpdateDiscountRequest extends $pb.GeneratedMessage {
  factory UpdateDiscountRequest({
    $core.String? id,
    $core.String? name,
    $core.String? description,
    $core.bool? isActive,
    DiscountType? type,
    $fixnum.Int64? value,
    $fixnum.Int64? maxDiscountAmount,
    $fixnum.Int64? minPurchaseAmount,
    DiscountScope? scope,
    DiscountTrigger? trigger,
    $core.String? couponCode,
    $core.int? usageLimit,
    $core.String? startsAt,
    $core.String? endsAt,
    $core.int? daysOfWeek,
    $core.String? timeStart,
    $core.String? timeEnd,
    $core.Iterable<$core.String>? categoryIds,
    $core.Iterable<$core.String>? productIds,
    $core.bool? showInPos,
  }) {
    final result = UpdateDiscountRequest._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (description != null) result.description = description;
    if (isActive != null) result.isActive = isActive;
    if (type != null) result.type = type;
    if (value != null) result.value = value;
    if (maxDiscountAmount != null) result.maxDiscountAmount = maxDiscountAmount;
    if (minPurchaseAmount != null) result.minPurchaseAmount = minPurchaseAmount;
    if (scope != null) result.scope = scope;
    if (trigger != null) result.trigger = trigger;
    if (couponCode != null) result.couponCode = couponCode;
    if (usageLimit != null) result.usageLimit = usageLimit;
    if (startsAt != null) result.startsAt = startsAt;
    if (endsAt != null) result.endsAt = endsAt;
    if (daysOfWeek != null) result.daysOfWeek = daysOfWeek;
    if (timeStart != null) result.timeStart = timeStart;
    if (timeEnd != null) result.timeEnd = timeEnd;
    if (categoryIds != null) result.categoryIds.addAll(categoryIds);
    if (productIds != null) result.productIds.addAll(productIds);
    if (showInPos != null) result.showInPos = showInPos;
    return result;
  }

  UpdateDiscountRequest._();

  factory UpdateDiscountRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateDiscountRequest()..mergeFromBuffer(data, registry);
  factory UpdateDiscountRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateDiscountRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateDiscountRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateDiscountRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..aOB(4, _omitFieldNames ? '' : 'isActive')
    ..aE<DiscountType>(5, _omitFieldNames ? '' : 'type',
        enumValues: DiscountType.values)
    ..aInt64(6, _omitFieldNames ? '' : 'value')
    ..aInt64(7, _omitFieldNames ? '' : 'maxDiscountAmount')
    ..aInt64(8, _omitFieldNames ? '' : 'minPurchaseAmount')
    ..aE<DiscountScope>(9, _omitFieldNames ? '' : 'scope',
        enumValues: DiscountScope.values)
    ..aE<DiscountTrigger>(10, _omitFieldNames ? '' : 'trigger',
        enumValues: DiscountTrigger.values)
    ..aOS(11, _omitFieldNames ? '' : 'couponCode')
    ..aI(12, _omitFieldNames ? '' : 'usageLimit')
    ..aOS(13, _omitFieldNames ? '' : 'startsAt')
    ..aOS(14, _omitFieldNames ? '' : 'endsAt')
    ..aI(15, _omitFieldNames ? '' : 'daysOfWeek')
    ..aOS(16, _omitFieldNames ? '' : 'timeStart')
    ..aOS(17, _omitFieldNames ? '' : 'timeEnd')
    ..pPS(18, _omitFieldNames ? '' : 'categoryIds')
    ..pPS(19, _omitFieldNames ? '' : 'productIds')
    ..aOB(20, _omitFieldNames ? '' : 'showInPos')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateDiscountRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateDiscountRequest copyWith(
          void Function(UpdateDiscountRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateDiscountRequest))
          as UpdateDiscountRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateDiscountRequest() / UpdateDiscountRequest.new instead')
  static UpdateDiscountRequest create() => UpdateDiscountRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateDiscountRequest._();
  @$core.override
  UpdateDiscountRequest createEmptyInstance() => UpdateDiscountRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateDiscountRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateDiscountRequest>(
          UpdateDiscountRequest.$_createMessage);
  static UpdateDiscountRequest? _defaultInstance;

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
  $core.String get description => $_getSZ(2);
  @$pb.TagNumber(3)
  set description($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDescription() => $_has(2);
  @$pb.TagNumber(3)
  void clearDescription() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get isActive => $_getBF(3);
  @$pb.TagNumber(4)
  set isActive($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIsActive() => $_has(3);
  @$pb.TagNumber(4)
  void clearIsActive() => $_clearField(4);

  @$pb.TagNumber(5)
  DiscountType get type => $_getN(4);
  @$pb.TagNumber(5)
  set type(DiscountType value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasType() => $_has(4);
  @$pb.TagNumber(5)
  void clearType() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get value => $_getI64(5);
  @$pb.TagNumber(6)
  set value($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasValue() => $_has(5);
  @$pb.TagNumber(6)
  void clearValue() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get maxDiscountAmount => $_getI64(6);
  @$pb.TagNumber(7)
  set maxDiscountAmount($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasMaxDiscountAmount() => $_has(6);
  @$pb.TagNumber(7)
  void clearMaxDiscountAmount() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get minPurchaseAmount => $_getI64(7);
  @$pb.TagNumber(8)
  set minPurchaseAmount($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasMinPurchaseAmount() => $_has(7);
  @$pb.TagNumber(8)
  void clearMinPurchaseAmount() => $_clearField(8);

  @$pb.TagNumber(9)
  DiscountScope get scope => $_getN(8);
  @$pb.TagNumber(9)
  set scope(DiscountScope value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasScope() => $_has(8);
  @$pb.TagNumber(9)
  void clearScope() => $_clearField(9);

  @$pb.TagNumber(10)
  DiscountTrigger get trigger => $_getN(9);
  @$pb.TagNumber(10)
  set trigger(DiscountTrigger value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasTrigger() => $_has(9);
  @$pb.TagNumber(10)
  void clearTrigger() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get couponCode => $_getSZ(10);
  @$pb.TagNumber(11)
  set couponCode($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasCouponCode() => $_has(10);
  @$pb.TagNumber(11)
  void clearCouponCode() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get usageLimit => $_getIZ(11);
  @$pb.TagNumber(12)
  set usageLimit($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasUsageLimit() => $_has(11);
  @$pb.TagNumber(12)
  void clearUsageLimit() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get startsAt => $_getSZ(12);
  @$pb.TagNumber(13)
  set startsAt($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasStartsAt() => $_has(12);
  @$pb.TagNumber(13)
  void clearStartsAt() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get endsAt => $_getSZ(13);
  @$pb.TagNumber(14)
  set endsAt($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasEndsAt() => $_has(13);
  @$pb.TagNumber(14)
  void clearEndsAt() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.int get daysOfWeek => $_getIZ(14);
  @$pb.TagNumber(15)
  set daysOfWeek($core.int value) => $_setSignedInt32(14, value);
  @$pb.TagNumber(15)
  $core.bool hasDaysOfWeek() => $_has(14);
  @$pb.TagNumber(15)
  void clearDaysOfWeek() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.String get timeStart => $_getSZ(15);
  @$pb.TagNumber(16)
  set timeStart($core.String value) => $_setString(15, value);
  @$pb.TagNumber(16)
  $core.bool hasTimeStart() => $_has(15);
  @$pb.TagNumber(16)
  void clearTimeStart() => $_clearField(16);

  @$pb.TagNumber(17)
  $core.String get timeEnd => $_getSZ(16);
  @$pb.TagNumber(17)
  set timeEnd($core.String value) => $_setString(16, value);
  @$pb.TagNumber(17)
  $core.bool hasTimeEnd() => $_has(16);
  @$pb.TagNumber(17)
  void clearTimeEnd() => $_clearField(17);

  @$pb.TagNumber(18)
  $pb.PbList<$core.String> get categoryIds => $_getList(17);

  @$pb.TagNumber(19)
  $pb.PbList<$core.String> get productIds => $_getList(18);

  @$pb.TagNumber(20)
  $core.bool get showInPos => $_getBF(19);
  @$pb.TagNumber(20)
  set showInPos($core.bool value) => $_setBool(19, value);
  @$pb.TagNumber(20)
  $core.bool hasShowInPos() => $_has(19);
  @$pb.TagNumber(20)
  void clearShowInPos() => $_clearField(20);
}

class UpdateDiscountResponse extends $pb.GeneratedMessage {
  factory UpdateDiscountResponse({
    Discount? discount,
  }) {
    final result = UpdateDiscountResponse._();
    if (discount != null) result.discount = discount;
    return result;
  }

  UpdateDiscountResponse._();

  factory UpdateDiscountResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateDiscountResponse()..mergeFromBuffer(data, registry);
  factory UpdateDiscountResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateDiscountResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateDiscountResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateDiscountResponse.$_createMessage)
    ..aOM<Discount>(1, _omitFieldNames ? '' : 'discount',
        subBuilder: Discount.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateDiscountResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateDiscountResponse copyWith(
          void Function(UpdateDiscountResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateDiscountResponse))
          as UpdateDiscountResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateDiscountResponse() / UpdateDiscountResponse.new instead')
  static UpdateDiscountResponse create() => UpdateDiscountResponse._();
  static $pb.GeneratedMessage $_createMessage() => UpdateDiscountResponse._();
  @$core.override
  UpdateDiscountResponse createEmptyInstance() => UpdateDiscountResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateDiscountResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateDiscountResponse>(
          UpdateDiscountResponse.$_createMessage);
  static UpdateDiscountResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Discount get discount => $_getN(0);
  @$pb.TagNumber(1)
  set discount(Discount value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasDiscount() => $_has(0);
  @$pb.TagNumber(1)
  void clearDiscount() => $_clearField(1);
  @$pb.TagNumber(1)
  Discount ensureDiscount() => $_ensure(0);
}

class SetDiscountActiveRequest extends $pb.GeneratedMessage {
  factory SetDiscountActiveRequest({
    $core.String? id,
    $core.bool? isActive,
  }) {
    final result = SetDiscountActiveRequest._();
    if (id != null) result.id = id;
    if (isActive != null) result.isActive = isActive;
    return result;
  }

  SetDiscountActiveRequest._();

  factory SetDiscountActiveRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDiscountActiveRequest()..mergeFromBuffer(data, registry);
  factory SetDiscountActiveRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDiscountActiveRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetDiscountActiveRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: SetDiscountActiveRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOB(2, _omitFieldNames ? '' : 'isActive')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDiscountActiveRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDiscountActiveRequest copyWith(
          void Function(SetDiscountActiveRequest) updates) =>
      super.copyWith((message) => updates(message as SetDiscountActiveRequest))
          as SetDiscountActiveRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetDiscountActiveRequest() / SetDiscountActiveRequest.new instead')
  static SetDiscountActiveRequest create() => SetDiscountActiveRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetDiscountActiveRequest._();
  @$core.override
  SetDiscountActiveRequest createEmptyInstance() =>
      SetDiscountActiveRequest._();
  @$core.pragma('dart2js:noInline')
  static SetDiscountActiveRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetDiscountActiveRequest>(
          SetDiscountActiveRequest.$_createMessage);
  static SetDiscountActiveRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get isActive => $_getBF(1);
  @$pb.TagNumber(2)
  set isActive($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIsActive() => $_has(1);
  @$pb.TagNumber(2)
  void clearIsActive() => $_clearField(2);
}

class SetDiscountActiveResponse extends $pb.GeneratedMessage {
  factory SetDiscountActiveResponse({
    Discount? discount,
  }) {
    final result = SetDiscountActiveResponse._();
    if (discount != null) result.discount = discount;
    return result;
  }

  SetDiscountActiveResponse._();

  factory SetDiscountActiveResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDiscountActiveResponse()..mergeFromBuffer(data, registry);
  factory SetDiscountActiveResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDiscountActiveResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetDiscountActiveResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: SetDiscountActiveResponse.$_createMessage)
    ..aOM<Discount>(1, _omitFieldNames ? '' : 'discount',
        subBuilder: Discount.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDiscountActiveResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDiscountActiveResponse copyWith(
          void Function(SetDiscountActiveResponse) updates) =>
      super.copyWith((message) => updates(message as SetDiscountActiveResponse))
          as SetDiscountActiveResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetDiscountActiveResponse() / SetDiscountActiveResponse.new instead')
  static SetDiscountActiveResponse create() => SetDiscountActiveResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      SetDiscountActiveResponse._();
  @$core.override
  SetDiscountActiveResponse createEmptyInstance() =>
      SetDiscountActiveResponse._();
  @$core.pragma('dart2js:noInline')
  static SetDiscountActiveResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetDiscountActiveResponse>(
          SetDiscountActiveResponse.$_createMessage);
  static SetDiscountActiveResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Discount get discount => $_getN(0);
  @$pb.TagNumber(1)
  set discount(Discount value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasDiscount() => $_has(0);
  @$pb.TagNumber(1)
  void clearDiscount() => $_clearField(1);
  @$pb.TagNumber(1)
  Discount ensureDiscount() => $_ensure(0);
}

class DeleteDiscountRequest extends $pb.GeneratedMessage {
  factory DeleteDiscountRequest({
    $core.String? id,
  }) {
    final result = DeleteDiscountRequest._();
    if (id != null) result.id = id;
    return result;
  }

  DeleteDiscountRequest._();

  factory DeleteDiscountRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteDiscountRequest()..mergeFromBuffer(data, registry);
  factory DeleteDiscountRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteDiscountRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteDiscountRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: DeleteDiscountRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteDiscountRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteDiscountRequest copyWith(
          void Function(DeleteDiscountRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteDiscountRequest))
          as DeleteDiscountRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteDiscountRequest() / DeleteDiscountRequest.new instead')
  static DeleteDiscountRequest create() => DeleteDiscountRequest._();
  static $pb.GeneratedMessage $_createMessage() => DeleteDiscountRequest._();
  @$core.override
  DeleteDiscountRequest createEmptyInstance() => DeleteDiscountRequest._();
  @$core.pragma('dart2js:noInline')
  static DeleteDiscountRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteDiscountRequest>(
          DeleteDiscountRequest.$_createMessage);
  static DeleteDiscountRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class DeleteDiscountResponse extends $pb.GeneratedMessage {
  factory DeleteDiscountResponse() => DeleteDiscountResponse._();

  DeleteDiscountResponse._();

  factory DeleteDiscountResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteDiscountResponse()..mergeFromBuffer(data, registry);
  factory DeleteDiscountResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteDiscountResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteDiscountResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: DeleteDiscountResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteDiscountResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteDiscountResponse copyWith(
          void Function(DeleteDiscountResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteDiscountResponse))
          as DeleteDiscountResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeleteDiscountResponse() / DeleteDiscountResponse.new instead')
  static DeleteDiscountResponse create() => DeleteDiscountResponse._();
  static $pb.GeneratedMessage $_createMessage() => DeleteDiscountResponse._();
  @$core.override
  DeleteDiscountResponse createEmptyInstance() => DeleteDiscountResponse._();
  @$core.pragma('dart2js:noInline')
  static DeleteDiscountResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteDiscountResponse>(
          DeleteDiscountResponse.$_createMessage);
  static DeleteDiscountResponse? _defaultInstance;
}

class PreviewCartRequest extends $pb.GeneratedMessage {
  factory PreviewCartRequest({
    $core.Iterable<$0.SaleItemInput>? items,
    $core.String? couponCode,
    $core.String? selectedDiscountId,
  }) {
    final result = PreviewCartRequest._();
    if (items != null) result.items.addAll(items);
    if (couponCode != null) result.couponCode = couponCode;
    if (selectedDiscountId != null)
      result.selectedDiscountId = selectedDiscountId;
    return result;
  }

  PreviewCartRequest._();

  factory PreviewCartRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PreviewCartRequest()..mergeFromBuffer(data, registry);
  factory PreviewCartRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PreviewCartRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PreviewCartRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: PreviewCartRequest.$_createMessage)
    ..pPM<$0.SaleItemInput>(1, _omitFieldNames ? '' : 'items',
        subBuilder: $0.SaleItemInput.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'couponCode')
    ..aOS(3, _omitFieldNames ? '' : 'selectedDiscountId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PreviewCartRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PreviewCartRequest copyWith(void Function(PreviewCartRequest) updates) =>
      super.copyWith((message) => updates(message as PreviewCartRequest))
          as PreviewCartRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PreviewCartRequest() / PreviewCartRequest.new instead')
  static PreviewCartRequest create() => PreviewCartRequest._();
  static $pb.GeneratedMessage $_createMessage() => PreviewCartRequest._();
  @$core.override
  PreviewCartRequest createEmptyInstance() => PreviewCartRequest._();
  @$core.pragma('dart2js:noInline')
  static PreviewCartRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PreviewCartRequest>(
          PreviewCartRequest.$_createMessage);
  static PreviewCartRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$0.SaleItemInput> get items => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get couponCode => $_getSZ(1);
  @$pb.TagNumber(2)
  set couponCode($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCouponCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearCouponCode() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get selectedDiscountId => $_getSZ(2);
  @$pb.TagNumber(3)
  set selectedDiscountId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSelectedDiscountId() => $_has(2);
  @$pb.TagNumber(3)
  void clearSelectedDiscountId() => $_clearField(3);
}

class AppliedDiscountInfo extends $pb.GeneratedMessage {
  factory AppliedDiscountInfo({
    $core.String? id,
    $core.String? name,
    $fixnum.Int64? amount,
    $core.String? couponCode,
  }) {
    final result = AppliedDiscountInfo._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (amount != null) result.amount = amount;
    if (couponCode != null) result.couponCode = couponCode;
    return result;
  }

  AppliedDiscountInfo._();

  factory AppliedDiscountInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppliedDiscountInfo()..mergeFromBuffer(data, registry);
  factory AppliedDiscountInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppliedDiscountInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppliedDiscountInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: AppliedDiscountInfo.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aInt64(3, _omitFieldNames ? '' : 'amount')
    ..aOS(4, _omitFieldNames ? '' : 'couponCode')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppliedDiscountInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppliedDiscountInfo copyWith(void Function(AppliedDiscountInfo) updates) =>
      super.copyWith((message) => updates(message as AppliedDiscountInfo))
          as AppliedDiscountInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use AppliedDiscountInfo() / AppliedDiscountInfo.new instead')
  static AppliedDiscountInfo create() => AppliedDiscountInfo._();
  static $pb.GeneratedMessage $_createMessage() => AppliedDiscountInfo._();
  @$core.override
  AppliedDiscountInfo createEmptyInstance() => AppliedDiscountInfo._();
  @$core.pragma('dart2js:noInline')
  static AppliedDiscountInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppliedDiscountInfo>(
          AppliedDiscountInfo.$_createMessage);
  static AppliedDiscountInfo? _defaultInstance;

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
  $fixnum.Int64 get amount => $_getI64(2);
  @$pb.TagNumber(3)
  set amount($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAmount() => $_has(2);
  @$pb.TagNumber(3)
  void clearAmount() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get couponCode => $_getSZ(3);
  @$pb.TagNumber(4)
  set couponCode($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCouponCode() => $_has(3);
  @$pb.TagNumber(4)
  void clearCouponCode() => $_clearField(4);
}

class PreviewCartResponse extends $pb.GeneratedMessage {
  factory PreviewCartResponse({
    $fixnum.Int64? subtotal,
    AppliedDiscountInfo? appliedDiscount,
    $fixnum.Int64? total,
    $core.String? couponError,
    $core.String? couponNotice,
  }) {
    final result = PreviewCartResponse._();
    if (subtotal != null) result.subtotal = subtotal;
    if (appliedDiscount != null) result.appliedDiscount = appliedDiscount;
    if (total != null) result.total = total;
    if (couponError != null) result.couponError = couponError;
    if (couponNotice != null) result.couponNotice = couponNotice;
    return result;
  }

  PreviewCartResponse._();

  factory PreviewCartResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PreviewCartResponse()..mergeFromBuffer(data, registry);
  factory PreviewCartResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PreviewCartResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PreviewCartResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: PreviewCartResponse.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'subtotal')
    ..aOM<AppliedDiscountInfo>(2, _omitFieldNames ? '' : 'appliedDiscount',
        subBuilder: AppliedDiscountInfo.$_createMessage)
    ..aInt64(3, _omitFieldNames ? '' : 'total')
    ..aOS(4, _omitFieldNames ? '' : 'couponError')
    ..aOS(5, _omitFieldNames ? '' : 'couponNotice')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PreviewCartResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PreviewCartResponse copyWith(void Function(PreviewCartResponse) updates) =>
      super.copyWith((message) => updates(message as PreviewCartResponse))
          as PreviewCartResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use PreviewCartResponse() / PreviewCartResponse.new instead')
  static PreviewCartResponse create() => PreviewCartResponse._();
  static $pb.GeneratedMessage $_createMessage() => PreviewCartResponse._();
  @$core.override
  PreviewCartResponse createEmptyInstance() => PreviewCartResponse._();
  @$core.pragma('dart2js:noInline')
  static PreviewCartResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PreviewCartResponse>(
          PreviewCartResponse.$_createMessage);
  static PreviewCartResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get subtotal => $_getI64(0);
  @$pb.TagNumber(1)
  set subtotal($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSubtotal() => $_has(0);
  @$pb.TagNumber(1)
  void clearSubtotal() => $_clearField(1);

  @$pb.TagNumber(2)
  AppliedDiscountInfo get appliedDiscount => $_getN(1);
  @$pb.TagNumber(2)
  set appliedDiscount(AppliedDiscountInfo value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasAppliedDiscount() => $_has(1);
  @$pb.TagNumber(2)
  void clearAppliedDiscount() => $_clearField(2);
  @$pb.TagNumber(2)
  AppliedDiscountInfo ensureAppliedDiscount() => $_ensure(1);

  @$pb.TagNumber(3)
  $fixnum.Int64 get total => $_getI64(2);
  @$pb.TagNumber(3)
  set total($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotal() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotal() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get couponError => $_getSZ(3);
  @$pb.TagNumber(4)
  set couponError($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCouponError() => $_has(3);
  @$pb.TagNumber(4)
  void clearCouponError() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get couponNotice => $_getSZ(4);
  @$pb.TagNumber(5)
  set couponNotice($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCouponNotice() => $_has(4);
  @$pb.TagNumber(5)
  void clearCouponNotice() => $_clearField(5);
}

class AvailableDiscount extends $pb.GeneratedMessage {
  factory AvailableDiscount({
    $core.String? id,
    $core.String? name,
    $core.String? description,
    DiscountType? type,
    $fixnum.Int64? value,
    $fixnum.Int64? maxDiscountAmount,
    $fixnum.Int64? minPurchaseAmount,
    DiscountScope? scope,
    $fixnum.Int64? estimatedAmount,
    $core.bool? eligible,
    $core.String? ineligibleReason,
    $core.int? remainingQuota,
    $core.bool? hasQuotaLimit,
    $core.String? scopeSummary,
  }) {
    final result = AvailableDiscount._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (description != null) result.description = description;
    if (type != null) result.type = type;
    if (value != null) result.value = value;
    if (maxDiscountAmount != null) result.maxDiscountAmount = maxDiscountAmount;
    if (minPurchaseAmount != null) result.minPurchaseAmount = minPurchaseAmount;
    if (scope != null) result.scope = scope;
    if (estimatedAmount != null) result.estimatedAmount = estimatedAmount;
    if (eligible != null) result.eligible = eligible;
    if (ineligibleReason != null) result.ineligibleReason = ineligibleReason;
    if (remainingQuota != null) result.remainingQuota = remainingQuota;
    if (hasQuotaLimit != null) result.hasQuotaLimit = hasQuotaLimit;
    if (scopeSummary != null) result.scopeSummary = scopeSummary;
    return result;
  }

  AvailableDiscount._();

  factory AvailableDiscount.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AvailableDiscount()..mergeFromBuffer(data, registry);
  factory AvailableDiscount.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AvailableDiscount()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AvailableDiscount',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: AvailableDiscount.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..aE<DiscountType>(4, _omitFieldNames ? '' : 'type',
        enumValues: DiscountType.values)
    ..aInt64(5, _omitFieldNames ? '' : 'value')
    ..aInt64(6, _omitFieldNames ? '' : 'maxDiscountAmount')
    ..aInt64(7, _omitFieldNames ? '' : 'minPurchaseAmount')
    ..aE<DiscountScope>(8, _omitFieldNames ? '' : 'scope',
        enumValues: DiscountScope.values)
    ..aInt64(9, _omitFieldNames ? '' : 'estimatedAmount')
    ..aOB(10, _omitFieldNames ? '' : 'eligible')
    ..aOS(11, _omitFieldNames ? '' : 'ineligibleReason')
    ..aI(12, _omitFieldNames ? '' : 'remainingQuota')
    ..aOB(13, _omitFieldNames ? '' : 'hasQuotaLimit')
    ..aOS(14, _omitFieldNames ? '' : 'scopeSummary')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AvailableDiscount clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AvailableDiscount copyWith(void Function(AvailableDiscount) updates) =>
      super.copyWith((message) => updates(message as AvailableDiscount))
          as AvailableDiscount;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AvailableDiscount() / AvailableDiscount.new instead')
  static AvailableDiscount create() => AvailableDiscount._();
  static $pb.GeneratedMessage $_createMessage() => AvailableDiscount._();
  @$core.override
  AvailableDiscount createEmptyInstance() => AvailableDiscount._();
  @$core.pragma('dart2js:noInline')
  static AvailableDiscount getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AvailableDiscount>(
          AvailableDiscount.$_createMessage);
  static AvailableDiscount? _defaultInstance;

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
  $core.String get description => $_getSZ(2);
  @$pb.TagNumber(3)
  set description($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDescription() => $_has(2);
  @$pb.TagNumber(3)
  void clearDescription() => $_clearField(3);

  @$pb.TagNumber(4)
  DiscountType get type => $_getN(3);
  @$pb.TagNumber(4)
  set type(DiscountType value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasType() => $_has(3);
  @$pb.TagNumber(4)
  void clearType() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get value => $_getI64(4);
  @$pb.TagNumber(5)
  set value($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasValue() => $_has(4);
  @$pb.TagNumber(5)
  void clearValue() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get maxDiscountAmount => $_getI64(5);
  @$pb.TagNumber(6)
  set maxDiscountAmount($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasMaxDiscountAmount() => $_has(5);
  @$pb.TagNumber(6)
  void clearMaxDiscountAmount() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get minPurchaseAmount => $_getI64(6);
  @$pb.TagNumber(7)
  set minPurchaseAmount($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasMinPurchaseAmount() => $_has(6);
  @$pb.TagNumber(7)
  void clearMinPurchaseAmount() => $_clearField(7);

  @$pb.TagNumber(8)
  DiscountScope get scope => $_getN(7);
  @$pb.TagNumber(8)
  set scope(DiscountScope value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasScope() => $_has(7);
  @$pb.TagNumber(8)
  void clearScope() => $_clearField(8);

  @$pb.TagNumber(9)
  $fixnum.Int64 get estimatedAmount => $_getI64(8);
  @$pb.TagNumber(9)
  set estimatedAmount($fixnum.Int64 value) => $_setInt64(8, value);
  @$pb.TagNumber(9)
  $core.bool hasEstimatedAmount() => $_has(8);
  @$pb.TagNumber(9)
  void clearEstimatedAmount() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get eligible => $_getBF(9);
  @$pb.TagNumber(10)
  set eligible($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasEligible() => $_has(9);
  @$pb.TagNumber(10)
  void clearEligible() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get ineligibleReason => $_getSZ(10);
  @$pb.TagNumber(11)
  set ineligibleReason($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasIneligibleReason() => $_has(10);
  @$pb.TagNumber(11)
  void clearIneligibleReason() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get remainingQuota => $_getIZ(11);
  @$pb.TagNumber(12)
  set remainingQuota($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasRemainingQuota() => $_has(11);
  @$pb.TagNumber(12)
  void clearRemainingQuota() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.bool get hasQuotaLimit => $_getBF(12);
  @$pb.TagNumber(13)
  set hasQuotaLimit($core.bool value) => $_setBool(12, value);
  @$pb.TagNumber(13)
  $core.bool hasHasQuotaLimit() => $_has(12);
  @$pb.TagNumber(13)
  void clearHasQuotaLimit() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get scopeSummary => $_getSZ(13);
  @$pb.TagNumber(14)
  set scopeSummary($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasScopeSummary() => $_has(13);
  @$pb.TagNumber(14)
  void clearScopeSummary() => $_clearField(14);
}

class ListAvailableDiscountsRequest extends $pb.GeneratedMessage {
  factory ListAvailableDiscountsRequest({
    $core.Iterable<$0.SaleItemInput>? items,
  }) {
    final result = ListAvailableDiscountsRequest._();
    if (items != null) result.items.addAll(items);
    return result;
  }

  ListAvailableDiscountsRequest._();

  factory ListAvailableDiscountsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListAvailableDiscountsRequest()..mergeFromBuffer(data, registry);
  factory ListAvailableDiscountsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListAvailableDiscountsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListAvailableDiscountsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListAvailableDiscountsRequest.$_createMessage)
    ..pPM<$0.SaleItemInput>(1, _omitFieldNames ? '' : 'items',
        subBuilder: $0.SaleItemInput.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListAvailableDiscountsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListAvailableDiscountsRequest copyWith(
          void Function(ListAvailableDiscountsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ListAvailableDiscountsRequest))
          as ListAvailableDiscountsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListAvailableDiscountsRequest() / ListAvailableDiscountsRequest.new instead')
  static ListAvailableDiscountsRequest create() =>
      ListAvailableDiscountsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListAvailableDiscountsRequest._();
  @$core.override
  ListAvailableDiscountsRequest createEmptyInstance() =>
      ListAvailableDiscountsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListAvailableDiscountsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListAvailableDiscountsRequest>(
          ListAvailableDiscountsRequest.$_createMessage);
  static ListAvailableDiscountsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$0.SaleItemInput> get items => $_getList(0);
}

class ListAvailableDiscountsResponse extends $pb.GeneratedMessage {
  factory ListAvailableDiscountsResponse({
    $core.Iterable<AvailableDiscount>? discounts,
    AppliedDiscountInfo? autoDiscount,
  }) {
    final result = ListAvailableDiscountsResponse._();
    if (discounts != null) result.discounts.addAll(discounts);
    if (autoDiscount != null) result.autoDiscount = autoDiscount;
    return result;
  }

  ListAvailableDiscountsResponse._();

  factory ListAvailableDiscountsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListAvailableDiscountsResponse()..mergeFromBuffer(data, registry);
  factory ListAvailableDiscountsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListAvailableDiscountsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListAvailableDiscountsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListAvailableDiscountsResponse.$_createMessage)
    ..pPM<AvailableDiscount>(1, _omitFieldNames ? '' : 'discounts',
        subBuilder: AvailableDiscount.$_createMessage)
    ..aOM<AppliedDiscountInfo>(2, _omitFieldNames ? '' : 'autoDiscount',
        subBuilder: AppliedDiscountInfo.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListAvailableDiscountsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListAvailableDiscountsResponse copyWith(
          void Function(ListAvailableDiscountsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListAvailableDiscountsResponse))
          as ListAvailableDiscountsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListAvailableDiscountsResponse() / ListAvailableDiscountsResponse.new instead')
  static ListAvailableDiscountsResponse create() =>
      ListAvailableDiscountsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListAvailableDiscountsResponse._();
  @$core.override
  ListAvailableDiscountsResponse createEmptyInstance() =>
      ListAvailableDiscountsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListAvailableDiscountsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListAvailableDiscountsResponse>(
          ListAvailableDiscountsResponse.$_createMessage);
  static ListAvailableDiscountsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<AvailableDiscount> get discounts => $_getList(0);

  @$pb.TagNumber(2)
  AppliedDiscountInfo get autoDiscount => $_getN(1);
  @$pb.TagNumber(2)
  set autoDiscount(AppliedDiscountInfo value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasAutoDiscount() => $_has(1);
  @$pb.TagNumber(2)
  void clearAutoDiscount() => $_clearField(2);
  @$pb.TagNumber(2)
  AppliedDiscountInfo ensureAutoDiscount() => $_ensure(1);
}

class DiscountUsageAuditItem extends $pb.GeneratedMessage {
  factory DiscountUsageAuditItem({
    $core.String? discountId,
    $core.String? discountName,
    $core.String? cashierId,
    $core.String? cashierName,
    $fixnum.Int64? usageCount,
    $fixnum.Int64? totalDiscountAmount,
  }) {
    final result = DiscountUsageAuditItem._();
    if (discountId != null) result.discountId = discountId;
    if (discountName != null) result.discountName = discountName;
    if (cashierId != null) result.cashierId = cashierId;
    if (cashierName != null) result.cashierName = cashierName;
    if (usageCount != null) result.usageCount = usageCount;
    if (totalDiscountAmount != null)
      result.totalDiscountAmount = totalDiscountAmount;
    return result;
  }

  DiscountUsageAuditItem._();

  factory DiscountUsageAuditItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DiscountUsageAuditItem()..mergeFromBuffer(data, registry);
  factory DiscountUsageAuditItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DiscountUsageAuditItem()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DiscountUsageAuditItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: DiscountUsageAuditItem.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'discountId')
    ..aOS(2, _omitFieldNames ? '' : 'discountName')
    ..aOS(3, _omitFieldNames ? '' : 'cashierId')
    ..aOS(4, _omitFieldNames ? '' : 'cashierName')
    ..aInt64(5, _omitFieldNames ? '' : 'usageCount')
    ..aInt64(6, _omitFieldNames ? '' : 'totalDiscountAmount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DiscountUsageAuditItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DiscountUsageAuditItem copyWith(
          void Function(DiscountUsageAuditItem) updates) =>
      super.copyWith((message) => updates(message as DiscountUsageAuditItem))
          as DiscountUsageAuditItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DiscountUsageAuditItem() / DiscountUsageAuditItem.new instead')
  static DiscountUsageAuditItem create() => DiscountUsageAuditItem._();
  static $pb.GeneratedMessage $_createMessage() => DiscountUsageAuditItem._();
  @$core.override
  DiscountUsageAuditItem createEmptyInstance() => DiscountUsageAuditItem._();
  @$core.pragma('dart2js:noInline')
  static DiscountUsageAuditItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DiscountUsageAuditItem>(
          DiscountUsageAuditItem.$_createMessage);
  static DiscountUsageAuditItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get discountId => $_getSZ(0);
  @$pb.TagNumber(1)
  set discountId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDiscountId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDiscountId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get discountName => $_getSZ(1);
  @$pb.TagNumber(2)
  set discountName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDiscountName() => $_has(1);
  @$pb.TagNumber(2)
  void clearDiscountName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get cashierId => $_getSZ(2);
  @$pb.TagNumber(3)
  set cashierId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCashierId() => $_has(2);
  @$pb.TagNumber(3)
  void clearCashierId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get cashierName => $_getSZ(3);
  @$pb.TagNumber(4)
  set cashierName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCashierName() => $_has(3);
  @$pb.TagNumber(4)
  void clearCashierName() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get usageCount => $_getI64(4);
  @$pb.TagNumber(5)
  set usageCount($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasUsageCount() => $_has(4);
  @$pb.TagNumber(5)
  void clearUsageCount() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get totalDiscountAmount => $_getI64(5);
  @$pb.TagNumber(6)
  set totalDiscountAmount($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTotalDiscountAmount() => $_has(5);
  @$pb.TagNumber(6)
  void clearTotalDiscountAmount() => $_clearField(6);
}

class GetDiscountUsageAuditRequest extends $pb.GeneratedMessage {
  factory GetDiscountUsageAuditRequest() => GetDiscountUsageAuditRequest._();

  GetDiscountUsageAuditRequest._();

  factory GetDiscountUsageAuditRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDiscountUsageAuditRequest()..mergeFromBuffer(data, registry);
  factory GetDiscountUsageAuditRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDiscountUsageAuditRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDiscountUsageAuditRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetDiscountUsageAuditRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDiscountUsageAuditRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDiscountUsageAuditRequest copyWith(
          void Function(GetDiscountUsageAuditRequest) updates) =>
      super.copyWith(
              (message) => updates(message as GetDiscountUsageAuditRequest))
          as GetDiscountUsageAuditRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetDiscountUsageAuditRequest() / GetDiscountUsageAuditRequest.new instead')
  static GetDiscountUsageAuditRequest create() =>
      GetDiscountUsageAuditRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetDiscountUsageAuditRequest._();
  @$core.override
  GetDiscountUsageAuditRequest createEmptyInstance() =>
      GetDiscountUsageAuditRequest._();
  @$core.pragma('dart2js:noInline')
  static GetDiscountUsageAuditRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetDiscountUsageAuditRequest>(
          GetDiscountUsageAuditRequest.$_createMessage);
  static GetDiscountUsageAuditRequest? _defaultInstance;
}

class GetDiscountUsageAuditResponse extends $pb.GeneratedMessage {
  factory GetDiscountUsageAuditResponse({
    $core.Iterable<DiscountUsageAuditItem>? items,
  }) {
    final result = GetDiscountUsageAuditResponse._();
    if (items != null) result.items.addAll(items);
    return result;
  }

  GetDiscountUsageAuditResponse._();

  factory GetDiscountUsageAuditResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDiscountUsageAuditResponse()..mergeFromBuffer(data, registry);
  factory GetDiscountUsageAuditResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDiscountUsageAuditResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDiscountUsageAuditResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetDiscountUsageAuditResponse.$_createMessage)
    ..pPM<DiscountUsageAuditItem>(1, _omitFieldNames ? '' : 'items',
        subBuilder: DiscountUsageAuditItem.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDiscountUsageAuditResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDiscountUsageAuditResponse copyWith(
          void Function(GetDiscountUsageAuditResponse) updates) =>
      super.copyWith(
              (message) => updates(message as GetDiscountUsageAuditResponse))
          as GetDiscountUsageAuditResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetDiscountUsageAuditResponse() / GetDiscountUsageAuditResponse.new instead')
  static GetDiscountUsageAuditResponse create() =>
      GetDiscountUsageAuditResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetDiscountUsageAuditResponse._();
  @$core.override
  GetDiscountUsageAuditResponse createEmptyInstance() =>
      GetDiscountUsageAuditResponse._();
  @$core.pragma('dart2js:noInline')
  static GetDiscountUsageAuditResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetDiscountUsageAuditResponse>(
          GetDiscountUsageAuditResponse.$_createMessage);
  static GetDiscountUsageAuditResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<DiscountUsageAuditItem> get items => $_getList(0);
}

class DiscountServiceApi {
  final $pb.RpcClient _client;

  DiscountServiceApi(this._client);

  $async.Future<ListDiscountsResponse> listDiscounts(
          $pb.ClientContext? ctx, ListDiscountsRequest request) =>
      _client.invoke<ListDiscountsResponse>(ctx, 'DiscountService',
          'ListDiscounts', request, ListDiscountsResponse());
  $async.Future<CreateDiscountResponse> createDiscount(
          $pb.ClientContext? ctx, CreateDiscountRequest request) =>
      _client.invoke<CreateDiscountResponse>(ctx, 'DiscountService',
          'CreateDiscount', request, CreateDiscountResponse());
  $async.Future<UpdateDiscountResponse> updateDiscount(
          $pb.ClientContext? ctx, UpdateDiscountRequest request) =>
      _client.invoke<UpdateDiscountResponse>(ctx, 'DiscountService',
          'UpdateDiscount', request, UpdateDiscountResponse());
  $async.Future<SetDiscountActiveResponse> setDiscountActive(
          $pb.ClientContext? ctx, SetDiscountActiveRequest request) =>
      _client.invoke<SetDiscountActiveResponse>(ctx, 'DiscountService',
          'SetDiscountActive', request, SetDiscountActiveResponse());
  $async.Future<DeleteDiscountResponse> deleteDiscount(
          $pb.ClientContext? ctx, DeleteDiscountRequest request) =>
      _client.invoke<DeleteDiscountResponse>(ctx, 'DiscountService',
          'DeleteDiscount', request, DeleteDiscountResponse());
  $async.Future<PreviewCartResponse> previewCart(
          $pb.ClientContext? ctx, PreviewCartRequest request) =>
      _client.invoke<PreviewCartResponse>(ctx, 'DiscountService', 'PreviewCart',
          request, PreviewCartResponse());
  $async.Future<ListAvailableDiscountsResponse> listAvailableDiscounts(
          $pb.ClientContext? ctx, ListAvailableDiscountsRequest request) =>
      _client.invoke<ListAvailableDiscountsResponse>(ctx, 'DiscountService',
          'ListAvailableDiscounts', request, ListAvailableDiscountsResponse());
  $async.Future<GetDiscountUsageAuditResponse> getDiscountUsageAudit(
          $pb.ClientContext? ctx, GetDiscountUsageAuditRequest request) =>
      _client.invoke<GetDiscountUsageAuditResponse>(ctx, 'DiscountService',
          'GetDiscountUsageAudit', request, GetDiscountUsageAuditResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
