// This is a generated file - do not edit.
//
// Generated from pos/v1/sales_monitor.proto.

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

import 'sale.pbenum.dart' as $0;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class SaleEventItem extends $pb.GeneratedMessage {
  factory SaleEventItem({
    $core.String? productId,
    $core.String? productName,
    $fixnum.Int64? price,
    $fixnum.Int64? qty,
    $fixnum.Int64? subtotal,
  }) {
    final result = SaleEventItem._();
    if (productId != null) result.productId = productId;
    if (productName != null) result.productName = productName;
    if (price != null) result.price = price;
    if (qty != null) result.qty = qty;
    if (subtotal != null) result.subtotal = subtotal;
    return result;
  }

  SaleEventItem._();

  factory SaleEventItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaleEventItem()..mergeFromBuffer(data, registry);
  factory SaleEventItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaleEventItem()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaleEventItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: SaleEventItem.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'productId')
    ..aOS(2, _omitFieldNames ? '' : 'productName')
    ..aInt64(3, _omitFieldNames ? '' : 'price')
    ..aInt64(4, _omitFieldNames ? '' : 'qty')
    ..aInt64(5, _omitFieldNames ? '' : 'subtotal')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaleEventItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaleEventItem copyWith(void Function(SaleEventItem) updates) =>
      super.copyWith((message) => updates(message as SaleEventItem))
          as SaleEventItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SaleEventItem() / SaleEventItem.new instead')
  static SaleEventItem create() => SaleEventItem._();
  static $pb.GeneratedMessage $_createMessage() => SaleEventItem._();
  @$core.override
  SaleEventItem createEmptyInstance() => SaleEventItem._();
  @$core.pragma('dart2js:noInline')
  static SaleEventItem getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SaleEventItem>(
          SaleEventItem.$_createMessage);
  static SaleEventItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get productId => $_getSZ(0);
  @$pb.TagNumber(1)
  set productId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasProductId() => $_has(0);
  @$pb.TagNumber(1)
  void clearProductId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get productName => $_getSZ(1);
  @$pb.TagNumber(2)
  set productName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasProductName() => $_has(1);
  @$pb.TagNumber(2)
  void clearProductName() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get price => $_getI64(2);
  @$pb.TagNumber(3)
  set price($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPrice() => $_has(2);
  @$pb.TagNumber(3)
  void clearPrice() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get qty => $_getI64(3);
  @$pb.TagNumber(4)
  set qty($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasQty() => $_has(3);
  @$pb.TagNumber(4)
  void clearQty() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get subtotal => $_getI64(4);
  @$pb.TagNumber(5)
  set subtotal($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSubtotal() => $_has(4);
  @$pb.TagNumber(5)
  void clearSubtotal() => $_clearField(5);
}

class SaleEvent extends $pb.GeneratedMessage {
  factory SaleEvent({
    $core.String? id,
    $core.String? receiptNo,
    $core.String? createdAt,
    $core.String? cashierId,
    $core.String? cashierName,
    $core.Iterable<SaleEventItem>? items,
    $fixnum.Int64? total,
    $fixnum.Int64? cashReceived,
    $fixnum.Int64? change,
    $0.PaymentMethod? paymentMethod,
    $fixnum.Int64? subtotal,
    $fixnum.Int64? discountAmount,
    $core.String? discountName,
    $core.String? couponCode,
    $core.String? eventType,
    $core.String? source,
  }) {
    final result = SaleEvent._();
    if (id != null) result.id = id;
    if (receiptNo != null) result.receiptNo = receiptNo;
    if (createdAt != null) result.createdAt = createdAt;
    if (cashierId != null) result.cashierId = cashierId;
    if (cashierName != null) result.cashierName = cashierName;
    if (items != null) result.items.addAll(items);
    if (total != null) result.total = total;
    if (cashReceived != null) result.cashReceived = cashReceived;
    if (change != null) result.change = change;
    if (paymentMethod != null) result.paymentMethod = paymentMethod;
    if (subtotal != null) result.subtotal = subtotal;
    if (discountAmount != null) result.discountAmount = discountAmount;
    if (discountName != null) result.discountName = discountName;
    if (couponCode != null) result.couponCode = couponCode;
    if (eventType != null) result.eventType = eventType;
    if (source != null) result.source = source;
    return result;
  }

  SaleEvent._();

  factory SaleEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaleEvent()..mergeFromBuffer(data, registry);
  factory SaleEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaleEvent()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaleEvent',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: SaleEvent.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'receiptNo')
    ..aOS(3, _omitFieldNames ? '' : 'createdAt')
    ..aOS(4, _omitFieldNames ? '' : 'cashierId')
    ..aOS(5, _omitFieldNames ? '' : 'cashierName')
    ..pPM<SaleEventItem>(6, _omitFieldNames ? '' : 'items',
        subBuilder: SaleEventItem.$_createMessage)
    ..aInt64(7, _omitFieldNames ? '' : 'total')
    ..aInt64(8, _omitFieldNames ? '' : 'cashReceived')
    ..aInt64(9, _omitFieldNames ? '' : 'change')
    ..aE<$0.PaymentMethod>(10, _omitFieldNames ? '' : 'paymentMethod',
        enumValues: $0.PaymentMethod.values)
    ..aInt64(11, _omitFieldNames ? '' : 'subtotal')
    ..aInt64(12, _omitFieldNames ? '' : 'discountAmount')
    ..aOS(13, _omitFieldNames ? '' : 'discountName')
    ..aOS(14, _omitFieldNames ? '' : 'couponCode')
    ..aOS(15, _omitFieldNames ? '' : 'eventType')
    ..aOS(16, _omitFieldNames ? '' : 'source')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaleEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaleEvent copyWith(void Function(SaleEvent) updates) =>
      super.copyWith((message) => updates(message as SaleEvent)) as SaleEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SaleEvent() / SaleEvent.new instead')
  static SaleEvent create() => SaleEvent._();
  static $pb.GeneratedMessage $_createMessage() => SaleEvent._();
  @$core.override
  SaleEvent createEmptyInstance() => SaleEvent._();
  @$core.pragma('dart2js:noInline')
  static SaleEvent getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SaleEvent>(SaleEvent.$_createMessage);
  static SaleEvent? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get receiptNo => $_getSZ(1);
  @$pb.TagNumber(2)
  set receiptNo($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReceiptNo() => $_has(1);
  @$pb.TagNumber(2)
  void clearReceiptNo() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get createdAt => $_getSZ(2);
  @$pb.TagNumber(3)
  set createdAt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCreatedAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearCreatedAt() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get cashierId => $_getSZ(3);
  @$pb.TagNumber(4)
  set cashierId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCashierId() => $_has(3);
  @$pb.TagNumber(4)
  void clearCashierId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get cashierName => $_getSZ(4);
  @$pb.TagNumber(5)
  set cashierName($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCashierName() => $_has(4);
  @$pb.TagNumber(5)
  void clearCashierName() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<SaleEventItem> get items => $_getList(5);

  @$pb.TagNumber(7)
  $fixnum.Int64 get total => $_getI64(6);
  @$pb.TagNumber(7)
  set total($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasTotal() => $_has(6);
  @$pb.TagNumber(7)
  void clearTotal() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get cashReceived => $_getI64(7);
  @$pb.TagNumber(8)
  set cashReceived($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCashReceived() => $_has(7);
  @$pb.TagNumber(8)
  void clearCashReceived() => $_clearField(8);

  @$pb.TagNumber(9)
  $fixnum.Int64 get change => $_getI64(8);
  @$pb.TagNumber(9)
  set change($fixnum.Int64 value) => $_setInt64(8, value);
  @$pb.TagNumber(9)
  $core.bool hasChange() => $_has(8);
  @$pb.TagNumber(9)
  void clearChange() => $_clearField(9);

  @$pb.TagNumber(10)
  $0.PaymentMethod get paymentMethod => $_getN(9);
  @$pb.TagNumber(10)
  set paymentMethod($0.PaymentMethod value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasPaymentMethod() => $_has(9);
  @$pb.TagNumber(10)
  void clearPaymentMethod() => $_clearField(10);

  @$pb.TagNumber(11)
  $fixnum.Int64 get subtotal => $_getI64(10);
  @$pb.TagNumber(11)
  set subtotal($fixnum.Int64 value) => $_setInt64(10, value);
  @$pb.TagNumber(11)
  $core.bool hasSubtotal() => $_has(10);
  @$pb.TagNumber(11)
  void clearSubtotal() => $_clearField(11);

  @$pb.TagNumber(12)
  $fixnum.Int64 get discountAmount => $_getI64(11);
  @$pb.TagNumber(12)
  set discountAmount($fixnum.Int64 value) => $_setInt64(11, value);
  @$pb.TagNumber(12)
  $core.bool hasDiscountAmount() => $_has(11);
  @$pb.TagNumber(12)
  void clearDiscountAmount() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get discountName => $_getSZ(12);
  @$pb.TagNumber(13)
  set discountName($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasDiscountName() => $_has(12);
  @$pb.TagNumber(13)
  void clearDiscountName() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get couponCode => $_getSZ(13);
  @$pb.TagNumber(14)
  set couponCode($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasCouponCode() => $_has(13);
  @$pb.TagNumber(14)
  void clearCouponCode() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get eventType => $_getSZ(14);
  @$pb.TagNumber(15)
  set eventType($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasEventType() => $_has(14);
  @$pb.TagNumber(15)
  void clearEventType() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.String get source => $_getSZ(15);
  @$pb.TagNumber(16)
  set source($core.String value) => $_setString(15, value);
  @$pb.TagNumber(16)
  $core.bool hasSource() => $_has(15);
  @$pb.TagNumber(16)
  void clearSource() => $_clearField(16);
}

class TopProductSummary extends $pb.GeneratedMessage {
  factory TopProductSummary({
    $core.String? productId,
    $core.String? productName,
    $fixnum.Int64? totalQty,
    $fixnum.Int64? totalRevenue,
  }) {
    final result = TopProductSummary._();
    if (productId != null) result.productId = productId;
    if (productName != null) result.productName = productName;
    if (totalQty != null) result.totalQty = totalQty;
    if (totalRevenue != null) result.totalRevenue = totalRevenue;
    return result;
  }

  TopProductSummary._();

  factory TopProductSummary.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TopProductSummary()..mergeFromBuffer(data, registry);
  factory TopProductSummary.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TopProductSummary()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TopProductSummary',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: TopProductSummary.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'productId')
    ..aOS(2, _omitFieldNames ? '' : 'productName')
    ..aInt64(3, _omitFieldNames ? '' : 'totalQty')
    ..aInt64(4, _omitFieldNames ? '' : 'totalRevenue')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TopProductSummary clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TopProductSummary copyWith(void Function(TopProductSummary) updates) =>
      super.copyWith((message) => updates(message as TopProductSummary))
          as TopProductSummary;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TopProductSummary() / TopProductSummary.new instead')
  static TopProductSummary create() => TopProductSummary._();
  static $pb.GeneratedMessage $_createMessage() => TopProductSummary._();
  @$core.override
  TopProductSummary createEmptyInstance() => TopProductSummary._();
  @$core.pragma('dart2js:noInline')
  static TopProductSummary getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TopProductSummary>(
          TopProductSummary.$_createMessage);
  static TopProductSummary? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get productId => $_getSZ(0);
  @$pb.TagNumber(1)
  set productId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasProductId() => $_has(0);
  @$pb.TagNumber(1)
  void clearProductId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get productName => $_getSZ(1);
  @$pb.TagNumber(2)
  set productName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasProductName() => $_has(1);
  @$pb.TagNumber(2)
  void clearProductName() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get totalQty => $_getI64(2);
  @$pb.TagNumber(3)
  set totalQty($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotalQty() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotalQty() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get totalRevenue => $_getI64(3);
  @$pb.TagNumber(4)
  set totalRevenue($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTotalRevenue() => $_has(3);
  @$pb.TagNumber(4)
  void clearTotalRevenue() => $_clearField(4);
}

class CashierSalesSummary extends $pb.GeneratedMessage {
  factory CashierSalesSummary({
    $core.String? cashierId,
    $core.String? cashierName,
    $fixnum.Int64? transactionCount,
    $fixnum.Int64? totalRevenue,
  }) {
    final result = CashierSalesSummary._();
    if (cashierId != null) result.cashierId = cashierId;
    if (cashierName != null) result.cashierName = cashierName;
    if (transactionCount != null) result.transactionCount = transactionCount;
    if (totalRevenue != null) result.totalRevenue = totalRevenue;
    return result;
  }

  CashierSalesSummary._();

  factory CashierSalesSummary.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CashierSalesSummary()..mergeFromBuffer(data, registry);
  factory CashierSalesSummary.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CashierSalesSummary()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CashierSalesSummary',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CashierSalesSummary.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'cashierId')
    ..aOS(2, _omitFieldNames ? '' : 'cashierName')
    ..aInt64(3, _omitFieldNames ? '' : 'transactionCount')
    ..aInt64(4, _omitFieldNames ? '' : 'totalRevenue')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CashierSalesSummary clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CashierSalesSummary copyWith(void Function(CashierSalesSummary) updates) =>
      super.copyWith((message) => updates(message as CashierSalesSummary))
          as CashierSalesSummary;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use CashierSalesSummary() / CashierSalesSummary.new instead')
  static CashierSalesSummary create() => CashierSalesSummary._();
  static $pb.GeneratedMessage $_createMessage() => CashierSalesSummary._();
  @$core.override
  CashierSalesSummary createEmptyInstance() => CashierSalesSummary._();
  @$core.pragma('dart2js:noInline')
  static CashierSalesSummary getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CashierSalesSummary>(
          CashierSalesSummary.$_createMessage);
  static CashierSalesSummary? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get cashierId => $_getSZ(0);
  @$pb.TagNumber(1)
  set cashierId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCashierId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCashierId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get cashierName => $_getSZ(1);
  @$pb.TagNumber(2)
  set cashierName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCashierName() => $_has(1);
  @$pb.TagNumber(2)
  void clearCashierName() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get transactionCount => $_getI64(2);
  @$pb.TagNumber(3)
  set transactionCount($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTransactionCount() => $_has(2);
  @$pb.TagNumber(3)
  void clearTransactionCount() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get totalRevenue => $_getI64(3);
  @$pb.TagNumber(4)
  set totalRevenue($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTotalRevenue() => $_has(3);
  @$pb.TagNumber(4)
  void clearTotalRevenue() => $_clearField(4);
}

class HourlySalesPoint extends $pb.GeneratedMessage {
  factory HourlySalesPoint({
    $core.int? hour,
    $fixnum.Int64? transactionCount,
    $fixnum.Int64? totalRevenue,
  }) {
    final result = HourlySalesPoint._();
    if (hour != null) result.hour = hour;
    if (transactionCount != null) result.transactionCount = transactionCount;
    if (totalRevenue != null) result.totalRevenue = totalRevenue;
    return result;
  }

  HourlySalesPoint._();

  factory HourlySalesPoint.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HourlySalesPoint()..mergeFromBuffer(data, registry);
  factory HourlySalesPoint.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HourlySalesPoint()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HourlySalesPoint',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: HourlySalesPoint.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'hour')
    ..aInt64(2, _omitFieldNames ? '' : 'transactionCount')
    ..aInt64(3, _omitFieldNames ? '' : 'totalRevenue')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HourlySalesPoint clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HourlySalesPoint copyWith(void Function(HourlySalesPoint) updates) =>
      super.copyWith((message) => updates(message as HourlySalesPoint))
          as HourlySalesPoint;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use HourlySalesPoint() / HourlySalesPoint.new instead')
  static HourlySalesPoint create() => HourlySalesPoint._();
  static $pb.GeneratedMessage $_createMessage() => HourlySalesPoint._();
  @$core.override
  HourlySalesPoint createEmptyInstance() => HourlySalesPoint._();
  @$core.pragma('dart2js:noInline')
  static HourlySalesPoint getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<HourlySalesPoint>(
          HourlySalesPoint.$_createMessage);
  static HourlySalesPoint? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get hour => $_getIZ(0);
  @$pb.TagNumber(1)
  set hour($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasHour() => $_has(0);
  @$pb.TagNumber(1)
  void clearHour() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get transactionCount => $_getI64(1);
  @$pb.TagNumber(2)
  set transactionCount($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTransactionCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearTransactionCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get totalRevenue => $_getI64(2);
  @$pb.TagNumber(3)
  set totalRevenue($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotalRevenue() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotalRevenue() => $_clearField(3);
}

class GetTodaySummaryRequest extends $pb.GeneratedMessage {
  factory GetTodaySummaryRequest() => GetTodaySummaryRequest._();

  GetTodaySummaryRequest._();

  factory GetTodaySummaryRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetTodaySummaryRequest()..mergeFromBuffer(data, registry);
  factory GetTodaySummaryRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetTodaySummaryRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetTodaySummaryRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetTodaySummaryRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetTodaySummaryRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetTodaySummaryRequest copyWith(
          void Function(GetTodaySummaryRequest) updates) =>
      super.copyWith((message) => updates(message as GetTodaySummaryRequest))
          as GetTodaySummaryRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetTodaySummaryRequest() / GetTodaySummaryRequest.new instead')
  static GetTodaySummaryRequest create() => GetTodaySummaryRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetTodaySummaryRequest._();
  @$core.override
  GetTodaySummaryRequest createEmptyInstance() => GetTodaySummaryRequest._();
  @$core.pragma('dart2js:noInline')
  static GetTodaySummaryRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetTodaySummaryRequest>(
          GetTodaySummaryRequest.$_createMessage);
  static GetTodaySummaryRequest? _defaultInstance;
}

class GetTodaySummaryResponse extends $pb.GeneratedMessage {
  factory GetTodaySummaryResponse({
    $fixnum.Int64? totalRevenue,
    $fixnum.Int64? transactionCount,
    $fixnum.Int64? averageOrderValue,
    $core.Iterable<TopProductSummary>? topProducts,
    $core.Iterable<CashierSalesSummary>? byCashier,
    $core.Iterable<HourlySalesPoint>? hourly,
    $fixnum.Int64? totalDiscount,
    $fixnum.Int64? openShiftOpeningCash,
    $fixnum.Int64? estimatedDrawerCash,
    $fixnum.Int64? openShiftCount,
  }) {
    final result = GetTodaySummaryResponse._();
    if (totalRevenue != null) result.totalRevenue = totalRevenue;
    if (transactionCount != null) result.transactionCount = transactionCount;
    if (averageOrderValue != null) result.averageOrderValue = averageOrderValue;
    if (topProducts != null) result.topProducts.addAll(topProducts);
    if (byCashier != null) result.byCashier.addAll(byCashier);
    if (hourly != null) result.hourly.addAll(hourly);
    if (totalDiscount != null) result.totalDiscount = totalDiscount;
    if (openShiftOpeningCash != null)
      result.openShiftOpeningCash = openShiftOpeningCash;
    if (estimatedDrawerCash != null)
      result.estimatedDrawerCash = estimatedDrawerCash;
    if (openShiftCount != null) result.openShiftCount = openShiftCount;
    return result;
  }

  GetTodaySummaryResponse._();

  factory GetTodaySummaryResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetTodaySummaryResponse()..mergeFromBuffer(data, registry);
  factory GetTodaySummaryResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetTodaySummaryResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetTodaySummaryResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetTodaySummaryResponse.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'totalRevenue')
    ..aInt64(2, _omitFieldNames ? '' : 'transactionCount')
    ..aInt64(3, _omitFieldNames ? '' : 'averageOrderValue')
    ..pPM<TopProductSummary>(4, _omitFieldNames ? '' : 'topProducts',
        subBuilder: TopProductSummary.$_createMessage)
    ..pPM<CashierSalesSummary>(5, _omitFieldNames ? '' : 'byCashier',
        subBuilder: CashierSalesSummary.$_createMessage)
    ..pPM<HourlySalesPoint>(6, _omitFieldNames ? '' : 'hourly',
        subBuilder: HourlySalesPoint.$_createMessage)
    ..aInt64(7, _omitFieldNames ? '' : 'totalDiscount')
    ..aInt64(8, _omitFieldNames ? '' : 'openShiftOpeningCash')
    ..aInt64(9, _omitFieldNames ? '' : 'estimatedDrawerCash')
    ..aInt64(10, _omitFieldNames ? '' : 'openShiftCount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetTodaySummaryResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetTodaySummaryResponse copyWith(
          void Function(GetTodaySummaryResponse) updates) =>
      super.copyWith((message) => updates(message as GetTodaySummaryResponse))
          as GetTodaySummaryResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetTodaySummaryResponse() / GetTodaySummaryResponse.new instead')
  static GetTodaySummaryResponse create() => GetTodaySummaryResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetTodaySummaryResponse._();
  @$core.override
  GetTodaySummaryResponse createEmptyInstance() => GetTodaySummaryResponse._();
  @$core.pragma('dart2js:noInline')
  static GetTodaySummaryResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetTodaySummaryResponse>(
          GetTodaySummaryResponse.$_createMessage);
  static GetTodaySummaryResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get totalRevenue => $_getI64(0);
  @$pb.TagNumber(1)
  set totalRevenue($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTotalRevenue() => $_has(0);
  @$pb.TagNumber(1)
  void clearTotalRevenue() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get transactionCount => $_getI64(1);
  @$pb.TagNumber(2)
  set transactionCount($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTransactionCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearTransactionCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get averageOrderValue => $_getI64(2);
  @$pb.TagNumber(3)
  set averageOrderValue($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAverageOrderValue() => $_has(2);
  @$pb.TagNumber(3)
  void clearAverageOrderValue() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<TopProductSummary> get topProducts => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<CashierSalesSummary> get byCashier => $_getList(4);

  @$pb.TagNumber(6)
  $pb.PbList<HourlySalesPoint> get hourly => $_getList(5);

  @$pb.TagNumber(7)
  $fixnum.Int64 get totalDiscount => $_getI64(6);
  @$pb.TagNumber(7)
  set totalDiscount($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasTotalDiscount() => $_has(6);
  @$pb.TagNumber(7)
  void clearTotalDiscount() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get openShiftOpeningCash => $_getI64(7);
  @$pb.TagNumber(8)
  set openShiftOpeningCash($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasOpenShiftOpeningCash() => $_has(7);
  @$pb.TagNumber(8)
  void clearOpenShiftOpeningCash() => $_clearField(8);

  @$pb.TagNumber(9)
  $fixnum.Int64 get estimatedDrawerCash => $_getI64(8);
  @$pb.TagNumber(9)
  set estimatedDrawerCash($fixnum.Int64 value) => $_setInt64(8, value);
  @$pb.TagNumber(9)
  $core.bool hasEstimatedDrawerCash() => $_has(8);
  @$pb.TagNumber(9)
  void clearEstimatedDrawerCash() => $_clearField(9);

  @$pb.TagNumber(10)
  $fixnum.Int64 get openShiftCount => $_getI64(9);
  @$pb.TagNumber(10)
  set openShiftCount($fixnum.Int64 value) => $_setInt64(9, value);
  @$pb.TagNumber(10)
  $core.bool hasOpenShiftCount() => $_has(9);
  @$pb.TagNumber(10)
  void clearOpenShiftCount() => $_clearField(10);
}

class ListRecentSalesRequest extends $pb.GeneratedMessage {
  factory ListRecentSalesRequest({
    $core.String? sinceTime,
    $core.int? limit,
  }) {
    final result = ListRecentSalesRequest._();
    if (sinceTime != null) result.sinceTime = sinceTime;
    if (limit != null) result.limit = limit;
    return result;
  }

  ListRecentSalesRequest._();

  factory ListRecentSalesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListRecentSalesRequest()..mergeFromBuffer(data, registry);
  factory ListRecentSalesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListRecentSalesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListRecentSalesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListRecentSalesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'sinceTime')
    ..aI(2, _omitFieldNames ? '' : 'limit')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListRecentSalesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListRecentSalesRequest copyWith(
          void Function(ListRecentSalesRequest) updates) =>
      super.copyWith((message) => updates(message as ListRecentSalesRequest))
          as ListRecentSalesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListRecentSalesRequest() / ListRecentSalesRequest.new instead')
  static ListRecentSalesRequest create() => ListRecentSalesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListRecentSalesRequest._();
  @$core.override
  ListRecentSalesRequest createEmptyInstance() => ListRecentSalesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListRecentSalesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListRecentSalesRequest>(
          ListRecentSalesRequest.$_createMessage);
  static ListRecentSalesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sinceTime => $_getSZ(0);
  @$pb.TagNumber(1)
  set sinceTime($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSinceTime() => $_has(0);
  @$pb.TagNumber(1)
  void clearSinceTime() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get limit => $_getIZ(1);
  @$pb.TagNumber(2)
  set limit($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLimit() => $_has(1);
  @$pb.TagNumber(2)
  void clearLimit() => $_clearField(2);
}

class ListRecentSalesResponse extends $pb.GeneratedMessage {
  factory ListRecentSalesResponse({
    $core.Iterable<SaleEvent>? sales,
  }) {
    final result = ListRecentSalesResponse._();
    if (sales != null) result.sales.addAll(sales);
    return result;
  }

  ListRecentSalesResponse._();

  factory ListRecentSalesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListRecentSalesResponse()..mergeFromBuffer(data, registry);
  factory ListRecentSalesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListRecentSalesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListRecentSalesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListRecentSalesResponse.$_createMessage)
    ..pPM<SaleEvent>(1, _omitFieldNames ? '' : 'sales',
        subBuilder: SaleEvent.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListRecentSalesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListRecentSalesResponse copyWith(
          void Function(ListRecentSalesResponse) updates) =>
      super.copyWith((message) => updates(message as ListRecentSalesResponse))
          as ListRecentSalesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListRecentSalesResponse() / ListRecentSalesResponse.new instead')
  static ListRecentSalesResponse create() => ListRecentSalesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListRecentSalesResponse._();
  @$core.override
  ListRecentSalesResponse createEmptyInstance() => ListRecentSalesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListRecentSalesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListRecentSalesResponse>(
          ListRecentSalesResponse.$_createMessage);
  static ListRecentSalesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SaleEvent> get sales => $_getList(0);
}

class StreamSalesRequest extends $pb.GeneratedMessage {
  factory StreamSalesRequest() => StreamSalesRequest._();

  StreamSalesRequest._();

  factory StreamSalesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StreamSalesRequest()..mergeFromBuffer(data, registry);
  factory StreamSalesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StreamSalesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StreamSalesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: StreamSalesRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StreamSalesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StreamSalesRequest copyWith(void Function(StreamSalesRequest) updates) =>
      super.copyWith((message) => updates(message as StreamSalesRequest))
          as StreamSalesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StreamSalesRequest() / StreamSalesRequest.new instead')
  static StreamSalesRequest create() => StreamSalesRequest._();
  static $pb.GeneratedMessage $_createMessage() => StreamSalesRequest._();
  @$core.override
  StreamSalesRequest createEmptyInstance() => StreamSalesRequest._();
  @$core.pragma('dart2js:noInline')
  static StreamSalesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StreamSalesRequest>(
          StreamSalesRequest.$_createMessage);
  static StreamSalesRequest? _defaultInstance;
}

class Heartbeat extends $pb.GeneratedMessage {
  factory Heartbeat({
    $core.String? timestamp,
  }) {
    final result = Heartbeat._();
    if (timestamp != null) result.timestamp = timestamp;
    return result;
  }

  Heartbeat._();

  factory Heartbeat.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Heartbeat()..mergeFromBuffer(data, registry);
  factory Heartbeat.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Heartbeat()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Heartbeat',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: Heartbeat.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'timestamp')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Heartbeat clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Heartbeat copyWith(void Function(Heartbeat) updates) =>
      super.copyWith((message) => updates(message as Heartbeat)) as Heartbeat;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Heartbeat() / Heartbeat.new instead')
  static Heartbeat create() => Heartbeat._();
  static $pb.GeneratedMessage $_createMessage() => Heartbeat._();
  @$core.override
  Heartbeat createEmptyInstance() => Heartbeat._();
  @$core.pragma('dart2js:noInline')
  static Heartbeat getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Heartbeat>(Heartbeat.$_createMessage);
  static Heartbeat? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get timestamp => $_getSZ(0);
  @$pb.TagNumber(1)
  set timestamp($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTimestamp() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimestamp() => $_clearField(1);
}

enum StreamSalesResponse_Event { sale, heartbeat, notSet }

class StreamSalesResponse extends $pb.GeneratedMessage {
  factory StreamSalesResponse({
    SaleEvent? sale,
    Heartbeat? heartbeat,
  }) {
    final result = StreamSalesResponse._();
    if (sale != null) result.sale = sale;
    if (heartbeat != null) result.heartbeat = heartbeat;
    return result;
  }

  StreamSalesResponse._();

  factory StreamSalesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StreamSalesResponse()..mergeFromBuffer(data, registry);
  factory StreamSalesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StreamSalesResponse()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, StreamSalesResponse_Event>
      _StreamSalesResponse_EventByTag = {
    1: StreamSalesResponse_Event.sale,
    2: StreamSalesResponse_Event.heartbeat,
    0: StreamSalesResponse_Event.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StreamSalesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: StreamSalesResponse.$_createMessage)
    ..oo(0, [1, 2])
    ..aOM<SaleEvent>(1, _omitFieldNames ? '' : 'sale',
        subBuilder: SaleEvent.$_createMessage)
    ..aOM<Heartbeat>(2, _omitFieldNames ? '' : 'heartbeat',
        subBuilder: Heartbeat.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StreamSalesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StreamSalesResponse copyWith(void Function(StreamSalesResponse) updates) =>
      super.copyWith((message) => updates(message as StreamSalesResponse))
          as StreamSalesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use StreamSalesResponse() / StreamSalesResponse.new instead')
  static StreamSalesResponse create() => StreamSalesResponse._();
  static $pb.GeneratedMessage $_createMessage() => StreamSalesResponse._();
  @$core.override
  StreamSalesResponse createEmptyInstance() => StreamSalesResponse._();
  @$core.pragma('dart2js:noInline')
  static StreamSalesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StreamSalesResponse>(
          StreamSalesResponse.$_createMessage);
  static StreamSalesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  StreamSalesResponse_Event whichEvent() =>
      _StreamSalesResponse_EventByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearEvent() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  SaleEvent get sale => $_getN(0);
  @$pb.TagNumber(1)
  set sale(SaleEvent value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSale() => $_has(0);
  @$pb.TagNumber(1)
  void clearSale() => $_clearField(1);
  @$pb.TagNumber(1)
  SaleEvent ensureSale() => $_ensure(0);

  @$pb.TagNumber(2)
  Heartbeat get heartbeat => $_getN(1);
  @$pb.TagNumber(2)
  set heartbeat(Heartbeat value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasHeartbeat() => $_has(1);
  @$pb.TagNumber(2)
  void clearHeartbeat() => $_clearField(2);
  @$pb.TagNumber(2)
  Heartbeat ensureHeartbeat() => $_ensure(1);
}

class SalesMonitorServiceApi {
  final $pb.RpcClient _client;

  SalesMonitorServiceApi(this._client);

  $async.Future<GetTodaySummaryResponse> getTodaySummary(
          $pb.ClientContext? ctx, GetTodaySummaryRequest request) =>
      _client.invoke<GetTodaySummaryResponse>(ctx, 'SalesMonitorService',
          'GetTodaySummary', request, GetTodaySummaryResponse());
  $async.Future<ListRecentSalesResponse> listRecentSales(
          $pb.ClientContext? ctx, ListRecentSalesRequest request) =>
      _client.invoke<ListRecentSalesResponse>(ctx, 'SalesMonitorService',
          'ListRecentSales', request, ListRecentSalesResponse());
  $async.Future<StreamSalesResponse> streamSales(
          $pb.ClientContext? ctx, StreamSalesRequest request) =>
      _client.invoke<StreamSalesResponse>(ctx, 'SalesMonitorService',
          'StreamSales', request, StreamSalesResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
