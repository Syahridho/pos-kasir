// This is a generated file - do not edit.
//
// Generated from pos/v1/sale.proto.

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

import 'sale.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'sale.pbenum.dart';

class SaleItemInput extends $pb.GeneratedMessage {
  factory SaleItemInput({
    $core.String? productId,
    $fixnum.Int64? qty,
  }) {
    final result = SaleItemInput._();
    if (productId != null) result.productId = productId;
    if (qty != null) result.qty = qty;
    return result;
  }

  SaleItemInput._();

  factory SaleItemInput.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaleItemInput()..mergeFromBuffer(data, registry);
  factory SaleItemInput.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaleItemInput()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaleItemInput',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: SaleItemInput.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'productId')
    ..aInt64(2, _omitFieldNames ? '' : 'qty')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaleItemInput clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaleItemInput copyWith(void Function(SaleItemInput) updates) =>
      super.copyWith((message) => updates(message as SaleItemInput))
          as SaleItemInput;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SaleItemInput() / SaleItemInput.new instead')
  static SaleItemInput create() => SaleItemInput._();
  static $pb.GeneratedMessage $_createMessage() => SaleItemInput._();
  @$core.override
  SaleItemInput createEmptyInstance() => SaleItemInput._();
  @$core.pragma('dart2js:noInline')
  static SaleItemInput getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SaleItemInput>(
          SaleItemInput.$_createMessage);
  static SaleItemInput? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get productId => $_getSZ(0);
  @$pb.TagNumber(1)
  set productId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasProductId() => $_has(0);
  @$pb.TagNumber(1)
  void clearProductId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get qty => $_getI64(1);
  @$pb.TagNumber(2)
  set qty($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQty() => $_has(1);
  @$pb.TagNumber(2)
  void clearQty() => $_clearField(2);
}

class CreateSaleRequest extends $pb.GeneratedMessage {
  factory CreateSaleRequest({
    $core.String? id,
    $core.String? receiptNo,
    $core.Iterable<SaleItemInput>? items,
    $fixnum.Int64? cashReceived,
    PaymentMethod? paymentMethod,
    $core.String? couponCode,
    $core.String? selectedDiscountId,
  }) {
    final result = CreateSaleRequest._();
    if (id != null) result.id = id;
    if (receiptNo != null) result.receiptNo = receiptNo;
    if (items != null) result.items.addAll(items);
    if (cashReceived != null) result.cashReceived = cashReceived;
    if (paymentMethod != null) result.paymentMethod = paymentMethod;
    if (couponCode != null) result.couponCode = couponCode;
    if (selectedDiscountId != null)
      result.selectedDiscountId = selectedDiscountId;
    return result;
  }

  CreateSaleRequest._();

  factory CreateSaleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateSaleRequest()..mergeFromBuffer(data, registry);
  factory CreateSaleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateSaleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateSaleRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateSaleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'receiptNo')
    ..pPM<SaleItemInput>(3, _omitFieldNames ? '' : 'items',
        subBuilder: SaleItemInput.$_createMessage)
    ..aInt64(4, _omitFieldNames ? '' : 'cashReceived')
    ..aE<PaymentMethod>(5, _omitFieldNames ? '' : 'paymentMethod',
        enumValues: PaymentMethod.values)
    ..aOS(6, _omitFieldNames ? '' : 'couponCode')
    ..aOS(7, _omitFieldNames ? '' : 'selectedDiscountId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateSaleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateSaleRequest copyWith(void Function(CreateSaleRequest) updates) =>
      super.copyWith((message) => updates(message as CreateSaleRequest))
          as CreateSaleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CreateSaleRequest() / CreateSaleRequest.new instead')
  static CreateSaleRequest create() => CreateSaleRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateSaleRequest._();
  @$core.override
  CreateSaleRequest createEmptyInstance() => CreateSaleRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateSaleRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CreateSaleRequest>(
          CreateSaleRequest.$_createMessage);
  static CreateSaleRequest? _defaultInstance;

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
  $pb.PbList<SaleItemInput> get items => $_getList(2);

  @$pb.TagNumber(4)
  $fixnum.Int64 get cashReceived => $_getI64(3);
  @$pb.TagNumber(4)
  set cashReceived($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCashReceived() => $_has(3);
  @$pb.TagNumber(4)
  void clearCashReceived() => $_clearField(4);

  @$pb.TagNumber(5)
  PaymentMethod get paymentMethod => $_getN(4);
  @$pb.TagNumber(5)
  set paymentMethod(PaymentMethod value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasPaymentMethod() => $_has(4);
  @$pb.TagNumber(5)
  void clearPaymentMethod() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get couponCode => $_getSZ(5);
  @$pb.TagNumber(6)
  set couponCode($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCouponCode() => $_has(5);
  @$pb.TagNumber(6)
  void clearCouponCode() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get selectedDiscountId => $_getSZ(6);
  @$pb.TagNumber(7)
  set selectedDiscountId($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasSelectedDiscountId() => $_has(6);
  @$pb.TagNumber(7)
  void clearSelectedDiscountId() => $_clearField(7);
}

class CreateSaleResponse extends $pb.GeneratedMessage {
  factory CreateSaleResponse({
    $core.String? id,
    $core.String? receiptNo,
    $fixnum.Int64? total,
    $fixnum.Int64? cashReceived,
    $fixnum.Int64? change,
    $core.bool? duplicate,
    $core.String? cashierId,
    $core.String? cashierName,
    PaymentMethod? paymentMethod,
    $fixnum.Int64? subtotal,
    $fixnum.Int64? discountAmount,
    $core.String? discountName,
    $core.String? couponCode,
  }) {
    final result = CreateSaleResponse._();
    if (id != null) result.id = id;
    if (receiptNo != null) result.receiptNo = receiptNo;
    if (total != null) result.total = total;
    if (cashReceived != null) result.cashReceived = cashReceived;
    if (change != null) result.change = change;
    if (duplicate != null) result.duplicate = duplicate;
    if (cashierId != null) result.cashierId = cashierId;
    if (cashierName != null) result.cashierName = cashierName;
    if (paymentMethod != null) result.paymentMethod = paymentMethod;
    if (subtotal != null) result.subtotal = subtotal;
    if (discountAmount != null) result.discountAmount = discountAmount;
    if (discountName != null) result.discountName = discountName;
    if (couponCode != null) result.couponCode = couponCode;
    return result;
  }

  CreateSaleResponse._();

  factory CreateSaleResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateSaleResponse()..mergeFromBuffer(data, registry);
  factory CreateSaleResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateSaleResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateSaleResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateSaleResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'receiptNo')
    ..aInt64(3, _omitFieldNames ? '' : 'total')
    ..aInt64(4, _omitFieldNames ? '' : 'cashReceived')
    ..aInt64(5, _omitFieldNames ? '' : 'change')
    ..aOB(6, _omitFieldNames ? '' : 'duplicate')
    ..aOS(7, _omitFieldNames ? '' : 'cashierId')
    ..aOS(8, _omitFieldNames ? '' : 'cashierName')
    ..aE<PaymentMethod>(9, _omitFieldNames ? '' : 'paymentMethod',
        enumValues: PaymentMethod.values)
    ..aInt64(10, _omitFieldNames ? '' : 'subtotal')
    ..aInt64(11, _omitFieldNames ? '' : 'discountAmount')
    ..aOS(12, _omitFieldNames ? '' : 'discountName')
    ..aOS(13, _omitFieldNames ? '' : 'couponCode')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateSaleResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateSaleResponse copyWith(void Function(CreateSaleResponse) updates) =>
      super.copyWith((message) => updates(message as CreateSaleResponse))
          as CreateSaleResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CreateSaleResponse() / CreateSaleResponse.new instead')
  static CreateSaleResponse create() => CreateSaleResponse._();
  static $pb.GeneratedMessage $_createMessage() => CreateSaleResponse._();
  @$core.override
  CreateSaleResponse createEmptyInstance() => CreateSaleResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateSaleResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateSaleResponse>(
          CreateSaleResponse.$_createMessage);
  static CreateSaleResponse? _defaultInstance;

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
  $fixnum.Int64 get total => $_getI64(2);
  @$pb.TagNumber(3)
  set total($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotal() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotal() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get cashReceived => $_getI64(3);
  @$pb.TagNumber(4)
  set cashReceived($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCashReceived() => $_has(3);
  @$pb.TagNumber(4)
  void clearCashReceived() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get change => $_getI64(4);
  @$pb.TagNumber(5)
  set change($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasChange() => $_has(4);
  @$pb.TagNumber(5)
  void clearChange() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get duplicate => $_getBF(5);
  @$pb.TagNumber(6)
  set duplicate($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDuplicate() => $_has(5);
  @$pb.TagNumber(6)
  void clearDuplicate() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get cashierId => $_getSZ(6);
  @$pb.TagNumber(7)
  set cashierId($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCashierId() => $_has(6);
  @$pb.TagNumber(7)
  void clearCashierId() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get cashierName => $_getSZ(7);
  @$pb.TagNumber(8)
  set cashierName($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCashierName() => $_has(7);
  @$pb.TagNumber(8)
  void clearCashierName() => $_clearField(8);

  @$pb.TagNumber(9)
  PaymentMethod get paymentMethod => $_getN(8);
  @$pb.TagNumber(9)
  set paymentMethod(PaymentMethod value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasPaymentMethod() => $_has(8);
  @$pb.TagNumber(9)
  void clearPaymentMethod() => $_clearField(9);

  @$pb.TagNumber(10)
  $fixnum.Int64 get subtotal => $_getI64(9);
  @$pb.TagNumber(10)
  set subtotal($fixnum.Int64 value) => $_setInt64(9, value);
  @$pb.TagNumber(10)
  $core.bool hasSubtotal() => $_has(9);
  @$pb.TagNumber(10)
  void clearSubtotal() => $_clearField(10);

  @$pb.TagNumber(11)
  $fixnum.Int64 get discountAmount => $_getI64(10);
  @$pb.TagNumber(11)
  set discountAmount($fixnum.Int64 value) => $_setInt64(10, value);
  @$pb.TagNumber(11)
  $core.bool hasDiscountAmount() => $_has(10);
  @$pb.TagNumber(11)
  void clearDiscountAmount() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get discountName => $_getSZ(11);
  @$pb.TagNumber(12)
  set discountName($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasDiscountName() => $_has(11);
  @$pb.TagNumber(12)
  void clearDiscountName() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get couponCode => $_getSZ(12);
  @$pb.TagNumber(13)
  set couponCode($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasCouponCode() => $_has(12);
  @$pb.TagNumber(13)
  void clearCouponCode() => $_clearField(13);
}

class StoreReceiptSettings extends $pb.GeneratedMessage {
  factory StoreReceiptSettings({
    $core.String? storeName,
    $core.String? address,
    $core.String? phone,
    $core.String? footerText,
  }) {
    final result = StoreReceiptSettings._();
    if (storeName != null) result.storeName = storeName;
    if (address != null) result.address = address;
    if (phone != null) result.phone = phone;
    if (footerText != null) result.footerText = footerText;
    return result;
  }

  StoreReceiptSettings._();

  factory StoreReceiptSettings.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StoreReceiptSettings()..mergeFromBuffer(data, registry);
  factory StoreReceiptSettings.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StoreReceiptSettings()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StoreReceiptSettings',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: StoreReceiptSettings.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'storeName')
    ..aOS(2, _omitFieldNames ? '' : 'address')
    ..aOS(3, _omitFieldNames ? '' : 'phone')
    ..aOS(4, _omitFieldNames ? '' : 'footerText')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StoreReceiptSettings clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StoreReceiptSettings copyWith(void Function(StoreReceiptSettings) updates) =>
      super.copyWith((message) => updates(message as StoreReceiptSettings))
          as StoreReceiptSettings;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StoreReceiptSettings() / StoreReceiptSettings.new instead')
  static StoreReceiptSettings create() => StoreReceiptSettings._();
  static $pb.GeneratedMessage $_createMessage() => StoreReceiptSettings._();
  @$core.override
  StoreReceiptSettings createEmptyInstance() => StoreReceiptSettings._();
  @$core.pragma('dart2js:noInline')
  static StoreReceiptSettings getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StoreReceiptSettings>(
          StoreReceiptSettings.$_createMessage);
  static StoreReceiptSettings? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get storeName => $_getSZ(0);
  @$pb.TagNumber(1)
  set storeName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStoreName() => $_has(0);
  @$pb.TagNumber(1)
  void clearStoreName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get address => $_getSZ(1);
  @$pb.TagNumber(2)
  set address($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAddress() => $_has(1);
  @$pb.TagNumber(2)
  void clearAddress() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get phone => $_getSZ(2);
  @$pb.TagNumber(3)
  set phone($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPhone() => $_has(2);
  @$pb.TagNumber(3)
  void clearPhone() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get footerText => $_getSZ(3);
  @$pb.TagNumber(4)
  set footerText($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasFooterText() => $_has(3);
  @$pb.TagNumber(4)
  void clearFooterText() => $_clearField(4);
}

class ReceiptItem extends $pb.GeneratedMessage {
  factory ReceiptItem({
    $core.String? name,
    $fixnum.Int64? price,
    $fixnum.Int64? qty,
    $fixnum.Int64? subtotal,
  }) {
    final result = ReceiptItem._();
    if (name != null) result.name = name;
    if (price != null) result.price = price;
    if (qty != null) result.qty = qty;
    if (subtotal != null) result.subtotal = subtotal;
    return result;
  }

  ReceiptItem._();

  factory ReceiptItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptItem()..mergeFromBuffer(data, registry);
  factory ReceiptItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptItem()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReceiptItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ReceiptItem.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aInt64(2, _omitFieldNames ? '' : 'price')
    ..aInt64(3, _omitFieldNames ? '' : 'qty')
    ..aInt64(4, _omitFieldNames ? '' : 'subtotal')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptItem copyWith(void Function(ReceiptItem) updates) =>
      super.copyWith((message) => updates(message as ReceiptItem))
          as ReceiptItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ReceiptItem() / ReceiptItem.new instead')
  static ReceiptItem create() => ReceiptItem._();
  static $pb.GeneratedMessage $_createMessage() => ReceiptItem._();
  @$core.override
  ReceiptItem createEmptyInstance() => ReceiptItem._();
  @$core.pragma('dart2js:noInline')
  static ReceiptItem getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ReceiptItem>(
          ReceiptItem.$_createMessage);
  static ReceiptItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get price => $_getI64(1);
  @$pb.TagNumber(2)
  set price($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPrice() => $_has(1);
  @$pb.TagNumber(2)
  void clearPrice() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get qty => $_getI64(2);
  @$pb.TagNumber(3)
  set qty($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasQty() => $_has(2);
  @$pb.TagNumber(3)
  void clearQty() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get subtotal => $_getI64(3);
  @$pb.TagNumber(4)
  set subtotal($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSubtotal() => $_has(3);
  @$pb.TagNumber(4)
  void clearSubtotal() => $_clearField(4);
}

class Receipt extends $pb.GeneratedMessage {
  factory Receipt({
    $core.String? transactionId,
    $core.String? receiptNo,
    $core.String? createdAt,
    $core.String? cashierName,
    PaymentMethod? paymentMethod,
    $core.Iterable<ReceiptItem>? items,
    $fixnum.Int64? total,
    $fixnum.Int64? cashReceived,
    $fixnum.Int64? change,
    StoreReceiptSettings? store,
    $fixnum.Int64? subtotal,
    $fixnum.Int64? discountAmount,
    $core.String? discountName,
    $core.String? couponCode,
    $core.String? status,
    $core.String? voidedAt,
    $core.String? voidedByName,
    $core.String? voidReasonCode,
    $core.String? voidNote,
    $fixnum.Int64? refundAmount,
    $core.String? refundMethod,
    $core.String? source,
    $core.bool? needsReview,
    $core.String? reviewReason,
    $core.String? clientReceiptNo,
  }) {
    final result = Receipt._();
    if (transactionId != null) result.transactionId = transactionId;
    if (receiptNo != null) result.receiptNo = receiptNo;
    if (createdAt != null) result.createdAt = createdAt;
    if (cashierName != null) result.cashierName = cashierName;
    if (paymentMethod != null) result.paymentMethod = paymentMethod;
    if (items != null) result.items.addAll(items);
    if (total != null) result.total = total;
    if (cashReceived != null) result.cashReceived = cashReceived;
    if (change != null) result.change = change;
    if (store != null) result.store = store;
    if (subtotal != null) result.subtotal = subtotal;
    if (discountAmount != null) result.discountAmount = discountAmount;
    if (discountName != null) result.discountName = discountName;
    if (couponCode != null) result.couponCode = couponCode;
    if (status != null) result.status = status;
    if (voidedAt != null) result.voidedAt = voidedAt;
    if (voidedByName != null) result.voidedByName = voidedByName;
    if (voidReasonCode != null) result.voidReasonCode = voidReasonCode;
    if (voidNote != null) result.voidNote = voidNote;
    if (refundAmount != null) result.refundAmount = refundAmount;
    if (refundMethod != null) result.refundMethod = refundMethod;
    if (source != null) result.source = source;
    if (needsReview != null) result.needsReview = needsReview;
    if (reviewReason != null) result.reviewReason = reviewReason;
    if (clientReceiptNo != null) result.clientReceiptNo = clientReceiptNo;
    return result;
  }

  Receipt._();

  factory Receipt.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Receipt()..mergeFromBuffer(data, registry);
  factory Receipt.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Receipt()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Receipt',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: Receipt.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'transactionId')
    ..aOS(2, _omitFieldNames ? '' : 'receiptNo')
    ..aOS(3, _omitFieldNames ? '' : 'createdAt')
    ..aOS(4, _omitFieldNames ? '' : 'cashierName')
    ..aE<PaymentMethod>(5, _omitFieldNames ? '' : 'paymentMethod',
        enumValues: PaymentMethod.values)
    ..pPM<ReceiptItem>(6, _omitFieldNames ? '' : 'items',
        subBuilder: ReceiptItem.$_createMessage)
    ..aInt64(7, _omitFieldNames ? '' : 'total')
    ..aInt64(8, _omitFieldNames ? '' : 'cashReceived')
    ..aInt64(9, _omitFieldNames ? '' : 'change')
    ..aOM<StoreReceiptSettings>(10, _omitFieldNames ? '' : 'store',
        subBuilder: StoreReceiptSettings.$_createMessage)
    ..aInt64(11, _omitFieldNames ? '' : 'subtotal')
    ..aInt64(12, _omitFieldNames ? '' : 'discountAmount')
    ..aOS(13, _omitFieldNames ? '' : 'discountName')
    ..aOS(14, _omitFieldNames ? '' : 'couponCode')
    ..aOS(15, _omitFieldNames ? '' : 'status')
    ..aOS(16, _omitFieldNames ? '' : 'voidedAt')
    ..aOS(17, _omitFieldNames ? '' : 'voidedByName')
    ..aOS(18, _omitFieldNames ? '' : 'voidReasonCode')
    ..aOS(19, _omitFieldNames ? '' : 'voidNote')
    ..aInt64(20, _omitFieldNames ? '' : 'refundAmount')
    ..aOS(21, _omitFieldNames ? '' : 'refundMethod')
    ..aOS(22, _omitFieldNames ? '' : 'source')
    ..aOB(23, _omitFieldNames ? '' : 'needsReview')
    ..aOS(24, _omitFieldNames ? '' : 'reviewReason')
    ..aOS(25, _omitFieldNames ? '' : 'clientReceiptNo')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Receipt clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Receipt copyWith(void Function(Receipt) updates) =>
      super.copyWith((message) => updates(message as Receipt)) as Receipt;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Receipt() / Receipt.new instead')
  static Receipt create() => Receipt._();
  static $pb.GeneratedMessage $_createMessage() => Receipt._();
  @$core.override
  Receipt createEmptyInstance() => Receipt._();
  @$core.pragma('dart2js:noInline')
  static Receipt getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Receipt>(Receipt.$_createMessage);
  static Receipt? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get transactionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set transactionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTransactionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearTransactionId() => $_clearField(1);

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
  $core.String get cashierName => $_getSZ(3);
  @$pb.TagNumber(4)
  set cashierName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCashierName() => $_has(3);
  @$pb.TagNumber(4)
  void clearCashierName() => $_clearField(4);

  @$pb.TagNumber(5)
  PaymentMethod get paymentMethod => $_getN(4);
  @$pb.TagNumber(5)
  set paymentMethod(PaymentMethod value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasPaymentMethod() => $_has(4);
  @$pb.TagNumber(5)
  void clearPaymentMethod() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<ReceiptItem> get items => $_getList(5);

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
  StoreReceiptSettings get store => $_getN(9);
  @$pb.TagNumber(10)
  set store(StoreReceiptSettings value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasStore() => $_has(9);
  @$pb.TagNumber(10)
  void clearStore() => $_clearField(10);
  @$pb.TagNumber(10)
  StoreReceiptSettings ensureStore() => $_ensure(9);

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
  $core.String get status => $_getSZ(14);
  @$pb.TagNumber(15)
  set status($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasStatus() => $_has(14);
  @$pb.TagNumber(15)
  void clearStatus() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.String get voidedAt => $_getSZ(15);
  @$pb.TagNumber(16)
  set voidedAt($core.String value) => $_setString(15, value);
  @$pb.TagNumber(16)
  $core.bool hasVoidedAt() => $_has(15);
  @$pb.TagNumber(16)
  void clearVoidedAt() => $_clearField(16);

  @$pb.TagNumber(17)
  $core.String get voidedByName => $_getSZ(16);
  @$pb.TagNumber(17)
  set voidedByName($core.String value) => $_setString(16, value);
  @$pb.TagNumber(17)
  $core.bool hasVoidedByName() => $_has(16);
  @$pb.TagNumber(17)
  void clearVoidedByName() => $_clearField(17);

  @$pb.TagNumber(18)
  $core.String get voidReasonCode => $_getSZ(17);
  @$pb.TagNumber(18)
  set voidReasonCode($core.String value) => $_setString(17, value);
  @$pb.TagNumber(18)
  $core.bool hasVoidReasonCode() => $_has(17);
  @$pb.TagNumber(18)
  void clearVoidReasonCode() => $_clearField(18);

  @$pb.TagNumber(19)
  $core.String get voidNote => $_getSZ(18);
  @$pb.TagNumber(19)
  set voidNote($core.String value) => $_setString(18, value);
  @$pb.TagNumber(19)
  $core.bool hasVoidNote() => $_has(18);
  @$pb.TagNumber(19)
  void clearVoidNote() => $_clearField(19);

  @$pb.TagNumber(20)
  $fixnum.Int64 get refundAmount => $_getI64(19);
  @$pb.TagNumber(20)
  set refundAmount($fixnum.Int64 value) => $_setInt64(19, value);
  @$pb.TagNumber(20)
  $core.bool hasRefundAmount() => $_has(19);
  @$pb.TagNumber(20)
  void clearRefundAmount() => $_clearField(20);

  @$pb.TagNumber(21)
  $core.String get refundMethod => $_getSZ(20);
  @$pb.TagNumber(21)
  set refundMethod($core.String value) => $_setString(20, value);
  @$pb.TagNumber(21)
  $core.bool hasRefundMethod() => $_has(20);
  @$pb.TagNumber(21)
  void clearRefundMethod() => $_clearField(21);

  @$pb.TagNumber(22)
  $core.String get source => $_getSZ(21);
  @$pb.TagNumber(22)
  set source($core.String value) => $_setString(21, value);
  @$pb.TagNumber(22)
  $core.bool hasSource() => $_has(21);
  @$pb.TagNumber(22)
  void clearSource() => $_clearField(22);

  @$pb.TagNumber(23)
  $core.bool get needsReview => $_getBF(22);
  @$pb.TagNumber(23)
  set needsReview($core.bool value) => $_setBool(22, value);
  @$pb.TagNumber(23)
  $core.bool hasNeedsReview() => $_has(22);
  @$pb.TagNumber(23)
  void clearNeedsReview() => $_clearField(23);

  @$pb.TagNumber(24)
  $core.String get reviewReason => $_getSZ(23);
  @$pb.TagNumber(24)
  set reviewReason($core.String value) => $_setString(23, value);
  @$pb.TagNumber(24)
  $core.bool hasReviewReason() => $_has(23);
  @$pb.TagNumber(24)
  void clearReviewReason() => $_clearField(24);

  @$pb.TagNumber(25)
  $core.String get clientReceiptNo => $_getSZ(24);
  @$pb.TagNumber(25)
  set clientReceiptNo($core.String value) => $_setString(24, value);
  @$pb.TagNumber(25)
  $core.bool hasClientReceiptNo() => $_has(24);
  @$pb.TagNumber(25)
  void clearClientReceiptNo() => $_clearField(25);
}

class GetReceiptRequest extends $pb.GeneratedMessage {
  factory GetReceiptRequest({
    $core.String? transactionId,
  }) {
    final result = GetReceiptRequest._();
    if (transactionId != null) result.transactionId = transactionId;
    return result;
  }

  GetReceiptRequest._();

  factory GetReceiptRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetReceiptRequest()..mergeFromBuffer(data, registry);
  factory GetReceiptRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetReceiptRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetReceiptRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetReceiptRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'transactionId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetReceiptRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetReceiptRequest copyWith(void Function(GetReceiptRequest) updates) =>
      super.copyWith((message) => updates(message as GetReceiptRequest))
          as GetReceiptRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetReceiptRequest() / GetReceiptRequest.new instead')
  static GetReceiptRequest create() => GetReceiptRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetReceiptRequest._();
  @$core.override
  GetReceiptRequest createEmptyInstance() => GetReceiptRequest._();
  @$core.pragma('dart2js:noInline')
  static GetReceiptRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetReceiptRequest>(
          GetReceiptRequest.$_createMessage);
  static GetReceiptRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get transactionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set transactionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTransactionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearTransactionId() => $_clearField(1);
}

class GetReceiptResponse extends $pb.GeneratedMessage {
  factory GetReceiptResponse({
    Receipt? receipt,
  }) {
    final result = GetReceiptResponse._();
    if (receipt != null) result.receipt = receipt;
    return result;
  }

  GetReceiptResponse._();

  factory GetReceiptResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetReceiptResponse()..mergeFromBuffer(data, registry);
  factory GetReceiptResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetReceiptResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetReceiptResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetReceiptResponse.$_createMessage)
    ..aOM<Receipt>(1, _omitFieldNames ? '' : 'receipt',
        subBuilder: Receipt.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetReceiptResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetReceiptResponse copyWith(void Function(GetReceiptResponse) updates) =>
      super.copyWith((message) => updates(message as GetReceiptResponse))
          as GetReceiptResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetReceiptResponse() / GetReceiptResponse.new instead')
  static GetReceiptResponse create() => GetReceiptResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetReceiptResponse._();
  @$core.override
  GetReceiptResponse createEmptyInstance() => GetReceiptResponse._();
  @$core.pragma('dart2js:noInline')
  static GetReceiptResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetReceiptResponse>(
          GetReceiptResponse.$_createMessage);
  static GetReceiptResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Receipt get receipt => $_getN(0);
  @$pb.TagNumber(1)
  set receipt(Receipt value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasReceipt() => $_has(0);
  @$pb.TagNumber(1)
  void clearReceipt() => $_clearField(1);
  @$pb.TagNumber(1)
  Receipt ensureReceipt() => $_ensure(0);
}

class GetStoreReceiptSettingsRequest extends $pb.GeneratedMessage {
  factory GetStoreReceiptSettingsRequest() =>
      GetStoreReceiptSettingsRequest._();

  GetStoreReceiptSettingsRequest._();

  factory GetStoreReceiptSettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetStoreReceiptSettingsRequest()..mergeFromBuffer(data, registry);
  factory GetStoreReceiptSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetStoreReceiptSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetStoreReceiptSettingsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetStoreReceiptSettingsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetStoreReceiptSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetStoreReceiptSettingsRequest copyWith(
          void Function(GetStoreReceiptSettingsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as GetStoreReceiptSettingsRequest))
          as GetStoreReceiptSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetStoreReceiptSettingsRequest() / GetStoreReceiptSettingsRequest.new instead')
  static GetStoreReceiptSettingsRequest create() =>
      GetStoreReceiptSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetStoreReceiptSettingsRequest._();
  @$core.override
  GetStoreReceiptSettingsRequest createEmptyInstance() =>
      GetStoreReceiptSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetStoreReceiptSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetStoreReceiptSettingsRequest>(
          GetStoreReceiptSettingsRequest.$_createMessage);
  static GetStoreReceiptSettingsRequest? _defaultInstance;
}

class GetStoreReceiptSettingsResponse extends $pb.GeneratedMessage {
  factory GetStoreReceiptSettingsResponse({
    StoreReceiptSettings? settings,
  }) {
    final result = GetStoreReceiptSettingsResponse._();
    if (settings != null) result.settings = settings;
    return result;
  }

  GetStoreReceiptSettingsResponse._();

  factory GetStoreReceiptSettingsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetStoreReceiptSettingsResponse()..mergeFromBuffer(data, registry);
  factory GetStoreReceiptSettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetStoreReceiptSettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetStoreReceiptSettingsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetStoreReceiptSettingsResponse.$_createMessage)
    ..aOM<StoreReceiptSettings>(1, _omitFieldNames ? '' : 'settings',
        subBuilder: StoreReceiptSettings.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetStoreReceiptSettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetStoreReceiptSettingsResponse copyWith(
          void Function(GetStoreReceiptSettingsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as GetStoreReceiptSettingsResponse))
          as GetStoreReceiptSettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetStoreReceiptSettingsResponse() / GetStoreReceiptSettingsResponse.new instead')
  static GetStoreReceiptSettingsResponse create() =>
      GetStoreReceiptSettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetStoreReceiptSettingsResponse._();
  @$core.override
  GetStoreReceiptSettingsResponse createEmptyInstance() =>
      GetStoreReceiptSettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static GetStoreReceiptSettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetStoreReceiptSettingsResponse>(
          GetStoreReceiptSettingsResponse.$_createMessage);
  static GetStoreReceiptSettingsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  StoreReceiptSettings get settings => $_getN(0);
  @$pb.TagNumber(1)
  set settings(StoreReceiptSettings value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSettings() => $_has(0);
  @$pb.TagNumber(1)
  void clearSettings() => $_clearField(1);
  @$pb.TagNumber(1)
  StoreReceiptSettings ensureSettings() => $_ensure(0);
}

class UpdateStoreReceiptSettingsRequest extends $pb.GeneratedMessage {
  factory UpdateStoreReceiptSettingsRequest({
    StoreReceiptSettings? settings,
  }) {
    final result = UpdateStoreReceiptSettingsRequest._();
    if (settings != null) result.settings = settings;
    return result;
  }

  UpdateStoreReceiptSettingsRequest._();

  factory UpdateStoreReceiptSettingsRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateStoreReceiptSettingsRequest()..mergeFromBuffer(data, registry);
  factory UpdateStoreReceiptSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateStoreReceiptSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateStoreReceiptSettingsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateStoreReceiptSettingsRequest.$_createMessage)
    ..aOM<StoreReceiptSettings>(1, _omitFieldNames ? '' : 'settings',
        subBuilder: StoreReceiptSettings.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateStoreReceiptSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateStoreReceiptSettingsRequest copyWith(
          void Function(UpdateStoreReceiptSettingsRequest) updates) =>
      super.copyWith((message) =>
              updates(message as UpdateStoreReceiptSettingsRequest))
          as UpdateStoreReceiptSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateStoreReceiptSettingsRequest() / UpdateStoreReceiptSettingsRequest.new instead')
  static UpdateStoreReceiptSettingsRequest create() =>
      UpdateStoreReceiptSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateStoreReceiptSettingsRequest._();
  @$core.override
  UpdateStoreReceiptSettingsRequest createEmptyInstance() =>
      UpdateStoreReceiptSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateStoreReceiptSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateStoreReceiptSettingsRequest>(
          UpdateStoreReceiptSettingsRequest.$_createMessage);
  static UpdateStoreReceiptSettingsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  StoreReceiptSettings get settings => $_getN(0);
  @$pb.TagNumber(1)
  set settings(StoreReceiptSettings value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSettings() => $_has(0);
  @$pb.TagNumber(1)
  void clearSettings() => $_clearField(1);
  @$pb.TagNumber(1)
  StoreReceiptSettings ensureSettings() => $_ensure(0);
}

class UpdateStoreReceiptSettingsResponse extends $pb.GeneratedMessage {
  factory UpdateStoreReceiptSettingsResponse({
    StoreReceiptSettings? settings,
  }) {
    final result = UpdateStoreReceiptSettingsResponse._();
    if (settings != null) result.settings = settings;
    return result;
  }

  UpdateStoreReceiptSettingsResponse._();

  factory UpdateStoreReceiptSettingsResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateStoreReceiptSettingsResponse()..mergeFromBuffer(data, registry);
  factory UpdateStoreReceiptSettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateStoreReceiptSettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateStoreReceiptSettingsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateStoreReceiptSettingsResponse.$_createMessage)
    ..aOM<StoreReceiptSettings>(1, _omitFieldNames ? '' : 'settings',
        subBuilder: StoreReceiptSettings.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateStoreReceiptSettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateStoreReceiptSettingsResponse copyWith(
          void Function(UpdateStoreReceiptSettingsResponse) updates) =>
      super.copyWith((message) =>
              updates(message as UpdateStoreReceiptSettingsResponse))
          as UpdateStoreReceiptSettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateStoreReceiptSettingsResponse() / UpdateStoreReceiptSettingsResponse.new instead')
  static UpdateStoreReceiptSettingsResponse create() =>
      UpdateStoreReceiptSettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateStoreReceiptSettingsResponse._();
  @$core.override
  UpdateStoreReceiptSettingsResponse createEmptyInstance() =>
      UpdateStoreReceiptSettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateStoreReceiptSettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateStoreReceiptSettingsResponse>(
          UpdateStoreReceiptSettingsResponse.$_createMessage);
  static UpdateStoreReceiptSettingsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  StoreReceiptSettings get settings => $_getN(0);
  @$pb.TagNumber(1)
  set settings(StoreReceiptSettings value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSettings() => $_has(0);
  @$pb.TagNumber(1)
  void clearSettings() => $_clearField(1);
  @$pb.TagNumber(1)
  StoreReceiptSettings ensureSettings() => $_ensure(0);
}

class QrisSettings extends $pb.GeneratedMessage {
  factory QrisSettings({
    $core.bool? configured,
    $core.String? merchantName,
    $core.String? nmid,
  }) {
    final result = QrisSettings._();
    if (configured != null) result.configured = configured;
    if (merchantName != null) result.merchantName = merchantName;
    if (nmid != null) result.nmid = nmid;
    return result;
  }

  QrisSettings._();

  factory QrisSettings.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      QrisSettings()..mergeFromBuffer(data, registry);
  factory QrisSettings.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      QrisSettings()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'QrisSettings',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: QrisSettings.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'configured')
    ..aOS(2, _omitFieldNames ? '' : 'merchantName')
    ..aOS(3, _omitFieldNames ? '' : 'nmid')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QrisSettings clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QrisSettings copyWith(void Function(QrisSettings) updates) =>
      super.copyWith((message) => updates(message as QrisSettings))
          as QrisSettings;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use QrisSettings() / QrisSettings.new instead')
  static QrisSettings create() => QrisSettings._();
  static $pb.GeneratedMessage $_createMessage() => QrisSettings._();
  @$core.override
  QrisSettings createEmptyInstance() => QrisSettings._();
  @$core.pragma('dart2js:noInline')
  static QrisSettings getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<QrisSettings>(
          QrisSettings.$_createMessage);
  static QrisSettings? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get configured => $_getBF(0);
  @$pb.TagNumber(1)
  set configured($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasConfigured() => $_has(0);
  @$pb.TagNumber(1)
  void clearConfigured() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get merchantName => $_getSZ(1);
  @$pb.TagNumber(2)
  set merchantName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMerchantName() => $_has(1);
  @$pb.TagNumber(2)
  void clearMerchantName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get nmid => $_getSZ(2);
  @$pb.TagNumber(3)
  set nmid($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNmid() => $_has(2);
  @$pb.TagNumber(3)
  void clearNmid() => $_clearField(3);
}

class GetQrisSettingsRequest extends $pb.GeneratedMessage {
  factory GetQrisSettingsRequest() => GetQrisSettingsRequest._();

  GetQrisSettingsRequest._();

  factory GetQrisSettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetQrisSettingsRequest()..mergeFromBuffer(data, registry);
  factory GetQrisSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetQrisSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetQrisSettingsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetQrisSettingsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetQrisSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetQrisSettingsRequest copyWith(
          void Function(GetQrisSettingsRequest) updates) =>
      super.copyWith((message) => updates(message as GetQrisSettingsRequest))
          as GetQrisSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetQrisSettingsRequest() / GetQrisSettingsRequest.new instead')
  static GetQrisSettingsRequest create() => GetQrisSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetQrisSettingsRequest._();
  @$core.override
  GetQrisSettingsRequest createEmptyInstance() => GetQrisSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetQrisSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetQrisSettingsRequest>(
          GetQrisSettingsRequest.$_createMessage);
  static GetQrisSettingsRequest? _defaultInstance;
}

class GetQrisSettingsResponse extends $pb.GeneratedMessage {
  factory GetQrisSettingsResponse({
    QrisSettings? settings,
  }) {
    final result = GetQrisSettingsResponse._();
    if (settings != null) result.settings = settings;
    return result;
  }

  GetQrisSettingsResponse._();

  factory GetQrisSettingsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetQrisSettingsResponse()..mergeFromBuffer(data, registry);
  factory GetQrisSettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetQrisSettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetQrisSettingsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetQrisSettingsResponse.$_createMessage)
    ..aOM<QrisSettings>(1, _omitFieldNames ? '' : 'settings',
        subBuilder: QrisSettings.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetQrisSettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetQrisSettingsResponse copyWith(
          void Function(GetQrisSettingsResponse) updates) =>
      super.copyWith((message) => updates(message as GetQrisSettingsResponse))
          as GetQrisSettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetQrisSettingsResponse() / GetQrisSettingsResponse.new instead')
  static GetQrisSettingsResponse create() => GetQrisSettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetQrisSettingsResponse._();
  @$core.override
  GetQrisSettingsResponse createEmptyInstance() => GetQrisSettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static GetQrisSettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetQrisSettingsResponse>(
          GetQrisSettingsResponse.$_createMessage);
  static GetQrisSettingsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  QrisSettings get settings => $_getN(0);
  @$pb.TagNumber(1)
  set settings(QrisSettings value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSettings() => $_has(0);
  @$pb.TagNumber(1)
  void clearSettings() => $_clearField(1);
  @$pb.TagNumber(1)
  QrisSettings ensureSettings() => $_ensure(0);
}

class UpdateQrisSettingsRequest extends $pb.GeneratedMessage {
  factory UpdateQrisSettingsRequest({
    $core.String? qrisStaticPayload,
  }) {
    final result = UpdateQrisSettingsRequest._();
    if (qrisStaticPayload != null) result.qrisStaticPayload = qrisStaticPayload;
    return result;
  }

  UpdateQrisSettingsRequest._();

  factory UpdateQrisSettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateQrisSettingsRequest()..mergeFromBuffer(data, registry);
  factory UpdateQrisSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateQrisSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateQrisSettingsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateQrisSettingsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'qrisStaticPayload')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateQrisSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateQrisSettingsRequest copyWith(
          void Function(UpdateQrisSettingsRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateQrisSettingsRequest))
          as UpdateQrisSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateQrisSettingsRequest() / UpdateQrisSettingsRequest.new instead')
  static UpdateQrisSettingsRequest create() => UpdateQrisSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateQrisSettingsRequest._();
  @$core.override
  UpdateQrisSettingsRequest createEmptyInstance() =>
      UpdateQrisSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateQrisSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateQrisSettingsRequest>(
          UpdateQrisSettingsRequest.$_createMessage);
  static UpdateQrisSettingsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get qrisStaticPayload => $_getSZ(0);
  @$pb.TagNumber(1)
  set qrisStaticPayload($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQrisStaticPayload() => $_has(0);
  @$pb.TagNumber(1)
  void clearQrisStaticPayload() => $_clearField(1);
}

class UpdateQrisSettingsResponse extends $pb.GeneratedMessage {
  factory UpdateQrisSettingsResponse({
    QrisSettings? settings,
  }) {
    final result = UpdateQrisSettingsResponse._();
    if (settings != null) result.settings = settings;
    return result;
  }

  UpdateQrisSettingsResponse._();

  factory UpdateQrisSettingsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateQrisSettingsResponse()..mergeFromBuffer(data, registry);
  factory UpdateQrisSettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateQrisSettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateQrisSettingsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateQrisSettingsResponse.$_createMessage)
    ..aOM<QrisSettings>(1, _omitFieldNames ? '' : 'settings',
        subBuilder: QrisSettings.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateQrisSettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateQrisSettingsResponse copyWith(
          void Function(UpdateQrisSettingsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as UpdateQrisSettingsResponse))
          as UpdateQrisSettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateQrisSettingsResponse() / UpdateQrisSettingsResponse.new instead')
  static UpdateQrisSettingsResponse create() => UpdateQrisSettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateQrisSettingsResponse._();
  @$core.override
  UpdateQrisSettingsResponse createEmptyInstance() =>
      UpdateQrisSettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateQrisSettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateQrisSettingsResponse>(
          UpdateQrisSettingsResponse.$_createMessage);
  static UpdateQrisSettingsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  QrisSettings get settings => $_getN(0);
  @$pb.TagNumber(1)
  set settings(QrisSettings value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSettings() => $_has(0);
  @$pb.TagNumber(1)
  void clearSettings() => $_clearField(1);
  @$pb.TagNumber(1)
  QrisSettings ensureSettings() => $_ensure(0);
}

class CreateQrisPaymentRequest extends $pb.GeneratedMessage {
  factory CreateQrisPaymentRequest({
    $core.String? id,
    $core.String? receiptNo,
    $core.Iterable<SaleItemInput>? items,
    $core.String? couponCode,
    $core.String? selectedDiscountId,
  }) {
    final result = CreateQrisPaymentRequest._();
    if (id != null) result.id = id;
    if (receiptNo != null) result.receiptNo = receiptNo;
    if (items != null) result.items.addAll(items);
    if (couponCode != null) result.couponCode = couponCode;
    if (selectedDiscountId != null)
      result.selectedDiscountId = selectedDiscountId;
    return result;
  }

  CreateQrisPaymentRequest._();

  factory CreateQrisPaymentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateQrisPaymentRequest()..mergeFromBuffer(data, registry);
  factory CreateQrisPaymentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateQrisPaymentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateQrisPaymentRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateQrisPaymentRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'receiptNo')
    ..pPM<SaleItemInput>(3, _omitFieldNames ? '' : 'items',
        subBuilder: SaleItemInput.$_createMessage)
    ..aOS(4, _omitFieldNames ? '' : 'couponCode')
    ..aOS(5, _omitFieldNames ? '' : 'selectedDiscountId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateQrisPaymentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateQrisPaymentRequest copyWith(
          void Function(CreateQrisPaymentRequest) updates) =>
      super.copyWith((message) => updates(message as CreateQrisPaymentRequest))
          as CreateQrisPaymentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateQrisPaymentRequest() / CreateQrisPaymentRequest.new instead')
  static CreateQrisPaymentRequest create() => CreateQrisPaymentRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateQrisPaymentRequest._();
  @$core.override
  CreateQrisPaymentRequest createEmptyInstance() =>
      CreateQrisPaymentRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateQrisPaymentRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateQrisPaymentRequest>(
          CreateQrisPaymentRequest.$_createMessage);
  static CreateQrisPaymentRequest? _defaultInstance;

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
  $pb.PbList<SaleItemInput> get items => $_getList(2);

  @$pb.TagNumber(4)
  $core.String get couponCode => $_getSZ(3);
  @$pb.TagNumber(4)
  set couponCode($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCouponCode() => $_has(3);
  @$pb.TagNumber(4)
  void clearCouponCode() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get selectedDiscountId => $_getSZ(4);
  @$pb.TagNumber(5)
  set selectedDiscountId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSelectedDiscountId() => $_has(4);
  @$pb.TagNumber(5)
  void clearSelectedDiscountId() => $_clearField(5);
}

class CreateQrisPaymentResponse extends $pb.GeneratedMessage {
  factory CreateQrisPaymentResponse({
    $core.String? transactionId,
    $core.String? receiptNo,
    $fixnum.Int64? total,
    $core.String? dynamicPayload,
    $core.String? merchantName,
    $fixnum.Int64? subtotal,
    $fixnum.Int64? discountAmount,
    $core.String? discountName,
    $core.String? couponCode,
  }) {
    final result = CreateQrisPaymentResponse._();
    if (transactionId != null) result.transactionId = transactionId;
    if (receiptNo != null) result.receiptNo = receiptNo;
    if (total != null) result.total = total;
    if (dynamicPayload != null) result.dynamicPayload = dynamicPayload;
    if (merchantName != null) result.merchantName = merchantName;
    if (subtotal != null) result.subtotal = subtotal;
    if (discountAmount != null) result.discountAmount = discountAmount;
    if (discountName != null) result.discountName = discountName;
    if (couponCode != null) result.couponCode = couponCode;
    return result;
  }

  CreateQrisPaymentResponse._();

  factory CreateQrisPaymentResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateQrisPaymentResponse()..mergeFromBuffer(data, registry);
  factory CreateQrisPaymentResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateQrisPaymentResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateQrisPaymentResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateQrisPaymentResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'transactionId')
    ..aOS(2, _omitFieldNames ? '' : 'receiptNo')
    ..aInt64(3, _omitFieldNames ? '' : 'total')
    ..aOS(4, _omitFieldNames ? '' : 'dynamicPayload')
    ..aOS(5, _omitFieldNames ? '' : 'merchantName')
    ..aInt64(6, _omitFieldNames ? '' : 'subtotal')
    ..aInt64(7, _omitFieldNames ? '' : 'discountAmount')
    ..aOS(8, _omitFieldNames ? '' : 'discountName')
    ..aOS(9, _omitFieldNames ? '' : 'couponCode')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateQrisPaymentResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateQrisPaymentResponse copyWith(
          void Function(CreateQrisPaymentResponse) updates) =>
      super.copyWith((message) => updates(message as CreateQrisPaymentResponse))
          as CreateQrisPaymentResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateQrisPaymentResponse() / CreateQrisPaymentResponse.new instead')
  static CreateQrisPaymentResponse create() => CreateQrisPaymentResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateQrisPaymentResponse._();
  @$core.override
  CreateQrisPaymentResponse createEmptyInstance() =>
      CreateQrisPaymentResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateQrisPaymentResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateQrisPaymentResponse>(
          CreateQrisPaymentResponse.$_createMessage);
  static CreateQrisPaymentResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get transactionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set transactionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTransactionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearTransactionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get receiptNo => $_getSZ(1);
  @$pb.TagNumber(2)
  set receiptNo($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReceiptNo() => $_has(1);
  @$pb.TagNumber(2)
  void clearReceiptNo() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get total => $_getI64(2);
  @$pb.TagNumber(3)
  set total($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotal() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotal() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get dynamicPayload => $_getSZ(3);
  @$pb.TagNumber(4)
  set dynamicPayload($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDynamicPayload() => $_has(3);
  @$pb.TagNumber(4)
  void clearDynamicPayload() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get merchantName => $_getSZ(4);
  @$pb.TagNumber(5)
  set merchantName($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasMerchantName() => $_has(4);
  @$pb.TagNumber(5)
  void clearMerchantName() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get subtotal => $_getI64(5);
  @$pb.TagNumber(6)
  set subtotal($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSubtotal() => $_has(5);
  @$pb.TagNumber(6)
  void clearSubtotal() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get discountAmount => $_getI64(6);
  @$pb.TagNumber(7)
  set discountAmount($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasDiscountAmount() => $_has(6);
  @$pb.TagNumber(7)
  void clearDiscountAmount() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get discountName => $_getSZ(7);
  @$pb.TagNumber(8)
  set discountName($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDiscountName() => $_has(7);
  @$pb.TagNumber(8)
  void clearDiscountName() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get couponCode => $_getSZ(8);
  @$pb.TagNumber(9)
  set couponCode($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasCouponCode() => $_has(8);
  @$pb.TagNumber(9)
  void clearCouponCode() => $_clearField(9);
}

class ConfirmQrisPaymentRequest extends $pb.GeneratedMessage {
  factory ConfirmQrisPaymentRequest({
    $core.String? transactionId,
  }) {
    final result = ConfirmQrisPaymentRequest._();
    if (transactionId != null) result.transactionId = transactionId;
    return result;
  }

  ConfirmQrisPaymentRequest._();

  factory ConfirmQrisPaymentRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmQrisPaymentRequest()..mergeFromBuffer(data, registry);
  factory ConfirmQrisPaymentRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfirmQrisPaymentRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfirmQrisPaymentRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ConfirmQrisPaymentRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'transactionId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmQrisPaymentRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfirmQrisPaymentRequest copyWith(
          void Function(ConfirmQrisPaymentRequest) updates) =>
      super.copyWith((message) => updates(message as ConfirmQrisPaymentRequest))
          as ConfirmQrisPaymentRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ConfirmQrisPaymentRequest() / ConfirmQrisPaymentRequest.new instead')
  static ConfirmQrisPaymentRequest create() => ConfirmQrisPaymentRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ConfirmQrisPaymentRequest._();
  @$core.override
  ConfirmQrisPaymentRequest createEmptyInstance() =>
      ConfirmQrisPaymentRequest._();
  @$core.pragma('dart2js:noInline')
  static ConfirmQrisPaymentRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConfirmQrisPaymentRequest>(
          ConfirmQrisPaymentRequest.$_createMessage);
  static ConfirmQrisPaymentRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get transactionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set transactionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTransactionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearTransactionId() => $_clearField(1);
}

class GetStockFeatureSettingRequest extends $pb.GeneratedMessage {
  factory GetStockFeatureSettingRequest() => GetStockFeatureSettingRequest._();

  GetStockFeatureSettingRequest._();

  factory GetStockFeatureSettingRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetStockFeatureSettingRequest()..mergeFromBuffer(data, registry);
  factory GetStockFeatureSettingRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetStockFeatureSettingRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetStockFeatureSettingRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetStockFeatureSettingRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetStockFeatureSettingRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetStockFeatureSettingRequest copyWith(
          void Function(GetStockFeatureSettingRequest) updates) =>
      super.copyWith(
              (message) => updates(message as GetStockFeatureSettingRequest))
          as GetStockFeatureSettingRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetStockFeatureSettingRequest() / GetStockFeatureSettingRequest.new instead')
  static GetStockFeatureSettingRequest create() =>
      GetStockFeatureSettingRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetStockFeatureSettingRequest._();
  @$core.override
  GetStockFeatureSettingRequest createEmptyInstance() =>
      GetStockFeatureSettingRequest._();
  @$core.pragma('dart2js:noInline')
  static GetStockFeatureSettingRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetStockFeatureSettingRequest>(
          GetStockFeatureSettingRequest.$_createMessage);
  static GetStockFeatureSettingRequest? _defaultInstance;
}

class GetStockFeatureSettingResponse extends $pb.GeneratedMessage {
  factory GetStockFeatureSettingResponse({
    $core.bool? enabled,
  }) {
    final result = GetStockFeatureSettingResponse._();
    if (enabled != null) result.enabled = enabled;
    return result;
  }

  GetStockFeatureSettingResponse._();

  factory GetStockFeatureSettingResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetStockFeatureSettingResponse()..mergeFromBuffer(data, registry);
  factory GetStockFeatureSettingResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetStockFeatureSettingResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetStockFeatureSettingResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetStockFeatureSettingResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'enabled')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetStockFeatureSettingResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetStockFeatureSettingResponse copyWith(
          void Function(GetStockFeatureSettingResponse) updates) =>
      super.copyWith(
              (message) => updates(message as GetStockFeatureSettingResponse))
          as GetStockFeatureSettingResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetStockFeatureSettingResponse() / GetStockFeatureSettingResponse.new instead')
  static GetStockFeatureSettingResponse create() =>
      GetStockFeatureSettingResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetStockFeatureSettingResponse._();
  @$core.override
  GetStockFeatureSettingResponse createEmptyInstance() =>
      GetStockFeatureSettingResponse._();
  @$core.pragma('dart2js:noInline')
  static GetStockFeatureSettingResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetStockFeatureSettingResponse>(
          GetStockFeatureSettingResponse.$_createMessage);
  static GetStockFeatureSettingResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get enabled => $_getBF(0);
  @$pb.TagNumber(1)
  set enabled($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEnabled() => $_has(0);
  @$pb.TagNumber(1)
  void clearEnabled() => $_clearField(1);
}

class UpdateStockFeatureSettingRequest extends $pb.GeneratedMessage {
  factory UpdateStockFeatureSettingRequest({
    $core.bool? enabled,
  }) {
    final result = UpdateStockFeatureSettingRequest._();
    if (enabled != null) result.enabled = enabled;
    return result;
  }

  UpdateStockFeatureSettingRequest._();

  factory UpdateStockFeatureSettingRequest.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateStockFeatureSettingRequest()..mergeFromBuffer(data, registry);
  factory UpdateStockFeatureSettingRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateStockFeatureSettingRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateStockFeatureSettingRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateStockFeatureSettingRequest.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'enabled')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateStockFeatureSettingRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateStockFeatureSettingRequest copyWith(
          void Function(UpdateStockFeatureSettingRequest) updates) =>
      super.copyWith(
              (message) => updates(message as UpdateStockFeatureSettingRequest))
          as UpdateStockFeatureSettingRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateStockFeatureSettingRequest() / UpdateStockFeatureSettingRequest.new instead')
  static UpdateStockFeatureSettingRequest create() =>
      UpdateStockFeatureSettingRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateStockFeatureSettingRequest._();
  @$core.override
  UpdateStockFeatureSettingRequest createEmptyInstance() =>
      UpdateStockFeatureSettingRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateStockFeatureSettingRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateStockFeatureSettingRequest>(
          UpdateStockFeatureSettingRequest.$_createMessage);
  static UpdateStockFeatureSettingRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get enabled => $_getBF(0);
  @$pb.TagNumber(1)
  set enabled($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEnabled() => $_has(0);
  @$pb.TagNumber(1)
  void clearEnabled() => $_clearField(1);
}

class UpdateStockFeatureSettingResponse extends $pb.GeneratedMessage {
  factory UpdateStockFeatureSettingResponse({
    $core.bool? enabled,
  }) {
    final result = UpdateStockFeatureSettingResponse._();
    if (enabled != null) result.enabled = enabled;
    return result;
  }

  UpdateStockFeatureSettingResponse._();

  factory UpdateStockFeatureSettingResponse.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateStockFeatureSettingResponse()..mergeFromBuffer(data, registry);
  factory UpdateStockFeatureSettingResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateStockFeatureSettingResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateStockFeatureSettingResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateStockFeatureSettingResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'enabled')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateStockFeatureSettingResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateStockFeatureSettingResponse copyWith(
          void Function(UpdateStockFeatureSettingResponse) updates) =>
      super.copyWith((message) =>
              updates(message as UpdateStockFeatureSettingResponse))
          as UpdateStockFeatureSettingResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateStockFeatureSettingResponse() / UpdateStockFeatureSettingResponse.new instead')
  static UpdateStockFeatureSettingResponse create() =>
      UpdateStockFeatureSettingResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateStockFeatureSettingResponse._();
  @$core.override
  UpdateStockFeatureSettingResponse createEmptyInstance() =>
      UpdateStockFeatureSettingResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateStockFeatureSettingResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateStockFeatureSettingResponse>(
          UpdateStockFeatureSettingResponse.$_createMessage);
  static UpdateStockFeatureSettingResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get enabled => $_getBF(0);
  @$pb.TagNumber(1)
  set enabled($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEnabled() => $_has(0);
  @$pb.TagNumber(1)
  void clearEnabled() => $_clearField(1);
}

class VoidSaleRequest extends $pb.GeneratedMessage {
  factory VoidSaleRequest({
    $core.String? saleId,
    $core.String? reasonCode,
    $core.String? note,
    $core.String? ownerPin,
  }) {
    final result = VoidSaleRequest._();
    if (saleId != null) result.saleId = saleId;
    if (reasonCode != null) result.reasonCode = reasonCode;
    if (note != null) result.note = note;
    if (ownerPin != null) result.ownerPin = ownerPin;
    return result;
  }

  VoidSaleRequest._();

  factory VoidSaleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VoidSaleRequest()..mergeFromBuffer(data, registry);
  factory VoidSaleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VoidSaleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VoidSaleRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: VoidSaleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'saleId')
    ..aOS(2, _omitFieldNames ? '' : 'reasonCode')
    ..aOS(3, _omitFieldNames ? '' : 'note')
    ..aOS(4, _omitFieldNames ? '' : 'ownerPin')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VoidSaleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VoidSaleRequest copyWith(void Function(VoidSaleRequest) updates) =>
      super.copyWith((message) => updates(message as VoidSaleRequest))
          as VoidSaleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VoidSaleRequest() / VoidSaleRequest.new instead')
  static VoidSaleRequest create() => VoidSaleRequest._();
  static $pb.GeneratedMessage $_createMessage() => VoidSaleRequest._();
  @$core.override
  VoidSaleRequest createEmptyInstance() => VoidSaleRequest._();
  @$core.pragma('dart2js:noInline')
  static VoidSaleRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VoidSaleRequest>(
          VoidSaleRequest.$_createMessage);
  static VoidSaleRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get saleId => $_getSZ(0);
  @$pb.TagNumber(1)
  set saleId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSaleId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSaleId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get reasonCode => $_getSZ(1);
  @$pb.TagNumber(2)
  set reasonCode($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReasonCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearReasonCode() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get note => $_getSZ(2);
  @$pb.TagNumber(3)
  set note($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNote() => $_has(2);
  @$pb.TagNumber(3)
  void clearNote() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get ownerPin => $_getSZ(3);
  @$pb.TagNumber(4)
  set ownerPin($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasOwnerPin() => $_has(3);
  @$pb.TagNumber(4)
  void clearOwnerPin() => $_clearField(4);
}

class VoidedStockItem extends $pb.GeneratedMessage {
  factory VoidedStockItem({
    $core.String? productId,
    $core.String? productName,
    $core.int? restoredQty,
  }) {
    final result = VoidedStockItem._();
    if (productId != null) result.productId = productId;
    if (productName != null) result.productName = productName;
    if (restoredQty != null) result.restoredQty = restoredQty;
    return result;
  }

  VoidedStockItem._();

  factory VoidedStockItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VoidedStockItem()..mergeFromBuffer(data, registry);
  factory VoidedStockItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VoidedStockItem()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VoidedStockItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: VoidedStockItem.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'productId')
    ..aOS(2, _omitFieldNames ? '' : 'productName')
    ..aI(3, _omitFieldNames ? '' : 'restoredQty')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VoidedStockItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VoidedStockItem copyWith(void Function(VoidedStockItem) updates) =>
      super.copyWith((message) => updates(message as VoidedStockItem))
          as VoidedStockItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VoidedStockItem() / VoidedStockItem.new instead')
  static VoidedStockItem create() => VoidedStockItem._();
  static $pb.GeneratedMessage $_createMessage() => VoidedStockItem._();
  @$core.override
  VoidedStockItem createEmptyInstance() => VoidedStockItem._();
  @$core.pragma('dart2js:noInline')
  static VoidedStockItem getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VoidedStockItem>(
          VoidedStockItem.$_createMessage);
  static VoidedStockItem? _defaultInstance;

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
  $core.int get restoredQty => $_getIZ(2);
  @$pb.TagNumber(3)
  set restoredQty($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRestoredQty() => $_has(2);
  @$pb.TagNumber(3)
  void clearRestoredQty() => $_clearField(3);
}

class VoidSaleResponse extends $pb.GeneratedMessage {
  factory VoidSaleResponse({
    $core.String? saleId,
    $core.String? receiptNo,
    $core.String? status,
    $core.String? voidedAt,
    $core.Iterable<VoidedStockItem>? restoredItems,
    $core.bool? couponRestored,
    $fixnum.Int64? refundAmount,
    $core.String? refundMethod,
  }) {
    final result = VoidSaleResponse._();
    if (saleId != null) result.saleId = saleId;
    if (receiptNo != null) result.receiptNo = receiptNo;
    if (status != null) result.status = status;
    if (voidedAt != null) result.voidedAt = voidedAt;
    if (restoredItems != null) result.restoredItems.addAll(restoredItems);
    if (couponRestored != null) result.couponRestored = couponRestored;
    if (refundAmount != null) result.refundAmount = refundAmount;
    if (refundMethod != null) result.refundMethod = refundMethod;
    return result;
  }

  VoidSaleResponse._();

  factory VoidSaleResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VoidSaleResponse()..mergeFromBuffer(data, registry);
  factory VoidSaleResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VoidSaleResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VoidSaleResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: VoidSaleResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'saleId')
    ..aOS(2, _omitFieldNames ? '' : 'receiptNo')
    ..aOS(3, _omitFieldNames ? '' : 'status')
    ..aOS(4, _omitFieldNames ? '' : 'voidedAt')
    ..pPM<VoidedStockItem>(5, _omitFieldNames ? '' : 'restoredItems',
        subBuilder: VoidedStockItem.$_createMessage)
    ..aOB(6, _omitFieldNames ? '' : 'couponRestored')
    ..aInt64(7, _omitFieldNames ? '' : 'refundAmount')
    ..aOS(8, _omitFieldNames ? '' : 'refundMethod')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VoidSaleResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VoidSaleResponse copyWith(void Function(VoidSaleResponse) updates) =>
      super.copyWith((message) => updates(message as VoidSaleResponse))
          as VoidSaleResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VoidSaleResponse() / VoidSaleResponse.new instead')
  static VoidSaleResponse create() => VoidSaleResponse._();
  static $pb.GeneratedMessage $_createMessage() => VoidSaleResponse._();
  @$core.override
  VoidSaleResponse createEmptyInstance() => VoidSaleResponse._();
  @$core.pragma('dart2js:noInline')
  static VoidSaleResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VoidSaleResponse>(
          VoidSaleResponse.$_createMessage);
  static VoidSaleResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get saleId => $_getSZ(0);
  @$pb.TagNumber(1)
  set saleId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSaleId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSaleId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get receiptNo => $_getSZ(1);
  @$pb.TagNumber(2)
  set receiptNo($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReceiptNo() => $_has(1);
  @$pb.TagNumber(2)
  void clearReceiptNo() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get status => $_getSZ(2);
  @$pb.TagNumber(3)
  set status($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStatus() => $_has(2);
  @$pb.TagNumber(3)
  void clearStatus() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get voidedAt => $_getSZ(3);
  @$pb.TagNumber(4)
  set voidedAt($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVoidedAt() => $_has(3);
  @$pb.TagNumber(4)
  void clearVoidedAt() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<VoidedStockItem> get restoredItems => $_getList(4);

  @$pb.TagNumber(6)
  $core.bool get couponRestored => $_getBF(5);
  @$pb.TagNumber(6)
  set couponRestored($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCouponRestored() => $_has(5);
  @$pb.TagNumber(6)
  void clearCouponRestored() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get refundAmount => $_getI64(6);
  @$pb.TagNumber(7)
  set refundAmount($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasRefundAmount() => $_has(6);
  @$pb.TagNumber(7)
  void clearRefundAmount() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get refundMethod => $_getSZ(7);
  @$pb.TagNumber(8)
  set refundMethod($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasRefundMethod() => $_has(7);
  @$pb.TagNumber(8)
  void clearRefundMethod() => $_clearField(8);
}

class VoidSettings extends $pb.GeneratedMessage {
  factory VoidSettings({
    $core.bool? hasPin,
    $core.int? employeeVoidWindowMinutes,
  }) {
    final result = VoidSettings._();
    if (hasPin != null) result.hasPin = hasPin;
    if (employeeVoidWindowMinutes != null)
      result.employeeVoidWindowMinutes = employeeVoidWindowMinutes;
    return result;
  }

  VoidSettings._();

  factory VoidSettings.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VoidSettings()..mergeFromBuffer(data, registry);
  factory VoidSettings.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VoidSettings()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VoidSettings',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: VoidSettings.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'hasPin')
    ..aI(2, _omitFieldNames ? '' : 'employeeVoidWindowMinutes')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VoidSettings clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VoidSettings copyWith(void Function(VoidSettings) updates) =>
      super.copyWith((message) => updates(message as VoidSettings))
          as VoidSettings;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VoidSettings() / VoidSettings.new instead')
  static VoidSettings create() => VoidSettings._();
  static $pb.GeneratedMessage $_createMessage() => VoidSettings._();
  @$core.override
  VoidSettings createEmptyInstance() => VoidSettings._();
  @$core.pragma('dart2js:noInline')
  static VoidSettings getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VoidSettings>(
          VoidSettings.$_createMessage);
  static VoidSettings? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get hasPin => $_getBF(0);
  @$pb.TagNumber(1)
  set hasPin($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasHasPin() => $_has(0);
  @$pb.TagNumber(1)
  void clearHasPin() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get employeeVoidWindowMinutes => $_getIZ(1);
  @$pb.TagNumber(2)
  set employeeVoidWindowMinutes($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmployeeVoidWindowMinutes() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmployeeVoidWindowMinutes() => $_clearField(2);
}

class GetVoidSettingsRequest extends $pb.GeneratedMessage {
  factory GetVoidSettingsRequest() => GetVoidSettingsRequest._();

  GetVoidSettingsRequest._();

  factory GetVoidSettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetVoidSettingsRequest()..mergeFromBuffer(data, registry);
  factory GetVoidSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetVoidSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetVoidSettingsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetVoidSettingsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetVoidSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetVoidSettingsRequest copyWith(
          void Function(GetVoidSettingsRequest) updates) =>
      super.copyWith((message) => updates(message as GetVoidSettingsRequest))
          as GetVoidSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetVoidSettingsRequest() / GetVoidSettingsRequest.new instead')
  static GetVoidSettingsRequest create() => GetVoidSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetVoidSettingsRequest._();
  @$core.override
  GetVoidSettingsRequest createEmptyInstance() => GetVoidSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static GetVoidSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetVoidSettingsRequest>(
          GetVoidSettingsRequest.$_createMessage);
  static GetVoidSettingsRequest? _defaultInstance;
}

class GetVoidSettingsResponse extends $pb.GeneratedMessage {
  factory GetVoidSettingsResponse({
    VoidSettings? settings,
  }) {
    final result = GetVoidSettingsResponse._();
    if (settings != null) result.settings = settings;
    return result;
  }

  GetVoidSettingsResponse._();

  factory GetVoidSettingsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetVoidSettingsResponse()..mergeFromBuffer(data, registry);
  factory GetVoidSettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetVoidSettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetVoidSettingsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetVoidSettingsResponse.$_createMessage)
    ..aOM<VoidSettings>(1, _omitFieldNames ? '' : 'settings',
        subBuilder: VoidSettings.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetVoidSettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetVoidSettingsResponse copyWith(
          void Function(GetVoidSettingsResponse) updates) =>
      super.copyWith((message) => updates(message as GetVoidSettingsResponse))
          as GetVoidSettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetVoidSettingsResponse() / GetVoidSettingsResponse.new instead')
  static GetVoidSettingsResponse create() => GetVoidSettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetVoidSettingsResponse._();
  @$core.override
  GetVoidSettingsResponse createEmptyInstance() => GetVoidSettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static GetVoidSettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetVoidSettingsResponse>(
          GetVoidSettingsResponse.$_createMessage);
  static GetVoidSettingsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  VoidSettings get settings => $_getN(0);
  @$pb.TagNumber(1)
  set settings(VoidSettings value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSettings() => $_has(0);
  @$pb.TagNumber(1)
  void clearSettings() => $_clearField(1);
  @$pb.TagNumber(1)
  VoidSettings ensureSettings() => $_ensure(0);
}

class SetVoidPinRequest extends $pb.GeneratedMessage {
  factory SetVoidPinRequest({
    $core.String? newPin,
    $core.String? currentPin,
  }) {
    final result = SetVoidPinRequest._();
    if (newPin != null) result.newPin = newPin;
    if (currentPin != null) result.currentPin = currentPin;
    return result;
  }

  SetVoidPinRequest._();

  factory SetVoidPinRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetVoidPinRequest()..mergeFromBuffer(data, registry);
  factory SetVoidPinRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetVoidPinRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetVoidPinRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: SetVoidPinRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'newPin')
    ..aOS(2, _omitFieldNames ? '' : 'currentPin')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetVoidPinRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetVoidPinRequest copyWith(void Function(SetVoidPinRequest) updates) =>
      super.copyWith((message) => updates(message as SetVoidPinRequest))
          as SetVoidPinRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetVoidPinRequest() / SetVoidPinRequest.new instead')
  static SetVoidPinRequest create() => SetVoidPinRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetVoidPinRequest._();
  @$core.override
  SetVoidPinRequest createEmptyInstance() => SetVoidPinRequest._();
  @$core.pragma('dart2js:noInline')
  static SetVoidPinRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetVoidPinRequest>(
          SetVoidPinRequest.$_createMessage);
  static SetVoidPinRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get newPin => $_getSZ(0);
  @$pb.TagNumber(1)
  set newPin($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasNewPin() => $_has(0);
  @$pb.TagNumber(1)
  void clearNewPin() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get currentPin => $_getSZ(1);
  @$pb.TagNumber(2)
  set currentPin($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCurrentPin() => $_has(1);
  @$pb.TagNumber(2)
  void clearCurrentPin() => $_clearField(2);
}

class SetVoidPinResponse extends $pb.GeneratedMessage {
  factory SetVoidPinResponse({
    $core.bool? hasPin,
  }) {
    final result = SetVoidPinResponse._();
    if (hasPin != null) result.hasPin = hasPin;
    return result;
  }

  SetVoidPinResponse._();

  factory SetVoidPinResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetVoidPinResponse()..mergeFromBuffer(data, registry);
  factory SetVoidPinResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetVoidPinResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetVoidPinResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: SetVoidPinResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'hasPin')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetVoidPinResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetVoidPinResponse copyWith(void Function(SetVoidPinResponse) updates) =>
      super.copyWith((message) => updates(message as SetVoidPinResponse))
          as SetVoidPinResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetVoidPinResponse() / SetVoidPinResponse.new instead')
  static SetVoidPinResponse create() => SetVoidPinResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetVoidPinResponse._();
  @$core.override
  SetVoidPinResponse createEmptyInstance() => SetVoidPinResponse._();
  @$core.pragma('dart2js:noInline')
  static SetVoidPinResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetVoidPinResponse>(
          SetVoidPinResponse.$_createMessage);
  static SetVoidPinResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get hasPin => $_getBF(0);
  @$pb.TagNumber(1)
  set hasPin($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasHasPin() => $_has(0);
  @$pb.TagNumber(1)
  void clearHasPin() => $_clearField(1);
}

class UpdateVoidSettingsRequest extends $pb.GeneratedMessage {
  factory UpdateVoidSettingsRequest({
    $core.int? employeeVoidWindowMinutes,
  }) {
    final result = UpdateVoidSettingsRequest._();
    if (employeeVoidWindowMinutes != null)
      result.employeeVoidWindowMinutes = employeeVoidWindowMinutes;
    return result;
  }

  UpdateVoidSettingsRequest._();

  factory UpdateVoidSettingsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateVoidSettingsRequest()..mergeFromBuffer(data, registry);
  factory UpdateVoidSettingsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateVoidSettingsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateVoidSettingsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateVoidSettingsRequest.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'employeeVoidWindowMinutes')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateVoidSettingsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateVoidSettingsRequest copyWith(
          void Function(UpdateVoidSettingsRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateVoidSettingsRequest))
          as UpdateVoidSettingsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateVoidSettingsRequest() / UpdateVoidSettingsRequest.new instead')
  static UpdateVoidSettingsRequest create() => UpdateVoidSettingsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateVoidSettingsRequest._();
  @$core.override
  UpdateVoidSettingsRequest createEmptyInstance() =>
      UpdateVoidSettingsRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateVoidSettingsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateVoidSettingsRequest>(
          UpdateVoidSettingsRequest.$_createMessage);
  static UpdateVoidSettingsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get employeeVoidWindowMinutes => $_getIZ(0);
  @$pb.TagNumber(1)
  set employeeVoidWindowMinutes($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmployeeVoidWindowMinutes() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmployeeVoidWindowMinutes() => $_clearField(1);
}

class UpdateVoidSettingsResponse extends $pb.GeneratedMessage {
  factory UpdateVoidSettingsResponse({
    VoidSettings? settings,
  }) {
    final result = UpdateVoidSettingsResponse._();
    if (settings != null) result.settings = settings;
    return result;
  }

  UpdateVoidSettingsResponse._();

  factory UpdateVoidSettingsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateVoidSettingsResponse()..mergeFromBuffer(data, registry);
  factory UpdateVoidSettingsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateVoidSettingsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateVoidSettingsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: UpdateVoidSettingsResponse.$_createMessage)
    ..aOM<VoidSettings>(1, _omitFieldNames ? '' : 'settings',
        subBuilder: VoidSettings.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateVoidSettingsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateVoidSettingsResponse copyWith(
          void Function(UpdateVoidSettingsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as UpdateVoidSettingsResponse))
          as UpdateVoidSettingsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UpdateVoidSettingsResponse() / UpdateVoidSettingsResponse.new instead')
  static UpdateVoidSettingsResponse create() => UpdateVoidSettingsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UpdateVoidSettingsResponse._();
  @$core.override
  UpdateVoidSettingsResponse createEmptyInstance() =>
      UpdateVoidSettingsResponse._();
  @$core.pragma('dart2js:noInline')
  static UpdateVoidSettingsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateVoidSettingsResponse>(
          UpdateVoidSettingsResponse.$_createMessage);
  static UpdateVoidSettingsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  VoidSettings get settings => $_getN(0);
  @$pb.TagNumber(1)
  set settings(VoidSettings value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSettings() => $_has(0);
  @$pb.TagNumber(1)
  void clearSettings() => $_clearField(1);
  @$pb.TagNumber(1)
  VoidSettings ensureSettings() => $_ensure(0);
}

class OfflineSaleItemInput extends $pb.GeneratedMessage {
  factory OfflineSaleItemInput({
    $core.String? productId,
    $fixnum.Int64? qty,
    $fixnum.Int64? clientUnitPrice,
    $core.String? productName,
  }) {
    final result = OfflineSaleItemInput._();
    if (productId != null) result.productId = productId;
    if (qty != null) result.qty = qty;
    if (clientUnitPrice != null) result.clientUnitPrice = clientUnitPrice;
    if (productName != null) result.productName = productName;
    return result;
  }

  OfflineSaleItemInput._();

  factory OfflineSaleItemInput.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OfflineSaleItemInput()..mergeFromBuffer(data, registry);
  factory OfflineSaleItemInput.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OfflineSaleItemInput()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OfflineSaleItemInput',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: OfflineSaleItemInput.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'productId')
    ..aInt64(2, _omitFieldNames ? '' : 'qty')
    ..aInt64(3, _omitFieldNames ? '' : 'clientUnitPrice')
    ..aOS(4, _omitFieldNames ? '' : 'productName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OfflineSaleItemInput clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OfflineSaleItemInput copyWith(void Function(OfflineSaleItemInput) updates) =>
      super.copyWith((message) => updates(message as OfflineSaleItemInput))
          as OfflineSaleItemInput;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OfflineSaleItemInput() / OfflineSaleItemInput.new instead')
  static OfflineSaleItemInput create() => OfflineSaleItemInput._();
  static $pb.GeneratedMessage $_createMessage() => OfflineSaleItemInput._();
  @$core.override
  OfflineSaleItemInput createEmptyInstance() => OfflineSaleItemInput._();
  @$core.pragma('dart2js:noInline')
  static OfflineSaleItemInput getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OfflineSaleItemInput>(
          OfflineSaleItemInput.$_createMessage);
  static OfflineSaleItemInput? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get productId => $_getSZ(0);
  @$pb.TagNumber(1)
  set productId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasProductId() => $_has(0);
  @$pb.TagNumber(1)
  void clearProductId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get qty => $_getI64(1);
  @$pb.TagNumber(2)
  set qty($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQty() => $_has(1);
  @$pb.TagNumber(2)
  void clearQty() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get clientUnitPrice => $_getI64(2);
  @$pb.TagNumber(3)
  set clientUnitPrice($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasClientUnitPrice() => $_has(2);
  @$pb.TagNumber(3)
  void clearClientUnitPrice() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get productName => $_getSZ(3);
  @$pb.TagNumber(4)
  set productName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasProductName() => $_has(3);
  @$pb.TagNumber(4)
  void clearProductName() => $_clearField(4);
}

class OfflineSaleInput extends $pb.GeneratedMessage {
  factory OfflineSaleInput({
    $core.String? clientSaleId,
    $core.String? clientReceiptNo,
    $core.String? deviceId,
    $core.String? occurredAt,
    $core.String? cashierId,
    $core.Iterable<OfflineSaleItemInput>? items,
    $fixnum.Int64? cashReceived,
    $core.String? shiftId,
  }) {
    final result = OfflineSaleInput._();
    if (clientSaleId != null) result.clientSaleId = clientSaleId;
    if (clientReceiptNo != null) result.clientReceiptNo = clientReceiptNo;
    if (deviceId != null) result.deviceId = deviceId;
    if (occurredAt != null) result.occurredAt = occurredAt;
    if (cashierId != null) result.cashierId = cashierId;
    if (items != null) result.items.addAll(items);
    if (cashReceived != null) result.cashReceived = cashReceived;
    if (shiftId != null) result.shiftId = shiftId;
    return result;
  }

  OfflineSaleInput._();

  factory OfflineSaleInput.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OfflineSaleInput()..mergeFromBuffer(data, registry);
  factory OfflineSaleInput.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OfflineSaleInput()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OfflineSaleInput',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: OfflineSaleInput.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'clientSaleId')
    ..aOS(2, _omitFieldNames ? '' : 'clientReceiptNo')
    ..aOS(3, _omitFieldNames ? '' : 'deviceId')
    ..aOS(4, _omitFieldNames ? '' : 'occurredAt')
    ..aOS(5, _omitFieldNames ? '' : 'cashierId')
    ..pPM<OfflineSaleItemInput>(6, _omitFieldNames ? '' : 'items',
        subBuilder: OfflineSaleItemInput.$_createMessage)
    ..aInt64(7, _omitFieldNames ? '' : 'cashReceived')
    ..aOS(8, _omitFieldNames ? '' : 'shiftId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OfflineSaleInput clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OfflineSaleInput copyWith(void Function(OfflineSaleInput) updates) =>
      super.copyWith((message) => updates(message as OfflineSaleInput))
          as OfflineSaleInput;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OfflineSaleInput() / OfflineSaleInput.new instead')
  static OfflineSaleInput create() => OfflineSaleInput._();
  static $pb.GeneratedMessage $_createMessage() => OfflineSaleInput._();
  @$core.override
  OfflineSaleInput createEmptyInstance() => OfflineSaleInput._();
  @$core.pragma('dart2js:noInline')
  static OfflineSaleInput getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OfflineSaleInput>(
          OfflineSaleInput.$_createMessage);
  static OfflineSaleInput? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get clientSaleId => $_getSZ(0);
  @$pb.TagNumber(1)
  set clientSaleId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasClientSaleId() => $_has(0);
  @$pb.TagNumber(1)
  void clearClientSaleId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get clientReceiptNo => $_getSZ(1);
  @$pb.TagNumber(2)
  set clientReceiptNo($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasClientReceiptNo() => $_has(1);
  @$pb.TagNumber(2)
  void clearClientReceiptNo() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get deviceId => $_getSZ(2);
  @$pb.TagNumber(3)
  set deviceId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDeviceId() => $_has(2);
  @$pb.TagNumber(3)
  void clearDeviceId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get occurredAt => $_getSZ(3);
  @$pb.TagNumber(4)
  set occurredAt($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasOccurredAt() => $_has(3);
  @$pb.TagNumber(4)
  void clearOccurredAt() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get cashierId => $_getSZ(4);
  @$pb.TagNumber(5)
  set cashierId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCashierId() => $_has(4);
  @$pb.TagNumber(5)
  void clearCashierId() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<OfflineSaleItemInput> get items => $_getList(5);

  @$pb.TagNumber(7)
  $fixnum.Int64 get cashReceived => $_getI64(6);
  @$pb.TagNumber(7)
  set cashReceived($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCashReceived() => $_has(6);
  @$pb.TagNumber(7)
  void clearCashReceived() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get shiftId => $_getSZ(7);
  @$pb.TagNumber(8)
  set shiftId($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasShiftId() => $_has(7);
  @$pb.TagNumber(8)
  void clearShiftId() => $_clearField(8);
}

class SyncOfflineSalesRequest extends $pb.GeneratedMessage {
  factory SyncOfflineSalesRequest({
    $core.Iterable<OfflineSaleInput>? sales,
  }) {
    final result = SyncOfflineSalesRequest._();
    if (sales != null) result.sales.addAll(sales);
    return result;
  }

  SyncOfflineSalesRequest._();

  factory SyncOfflineSalesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncOfflineSalesRequest()..mergeFromBuffer(data, registry);
  factory SyncOfflineSalesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncOfflineSalesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncOfflineSalesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: SyncOfflineSalesRequest.$_createMessage)
    ..pPM<OfflineSaleInput>(1, _omitFieldNames ? '' : 'sales',
        subBuilder: OfflineSaleInput.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncOfflineSalesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncOfflineSalesRequest copyWith(
          void Function(SyncOfflineSalesRequest) updates) =>
      super.copyWith((message) => updates(message as SyncOfflineSalesRequest))
          as SyncOfflineSalesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SyncOfflineSalesRequest() / SyncOfflineSalesRequest.new instead')
  static SyncOfflineSalesRequest create() => SyncOfflineSalesRequest._();
  static $pb.GeneratedMessage $_createMessage() => SyncOfflineSalesRequest._();
  @$core.override
  SyncOfflineSalesRequest createEmptyInstance() => SyncOfflineSalesRequest._();
  @$core.pragma('dart2js:noInline')
  static SyncOfflineSalesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SyncOfflineSalesRequest>(
          SyncOfflineSalesRequest.$_createMessage);
  static SyncOfflineSalesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<OfflineSaleInput> get sales => $_getList(0);
}

class OfflineSyncItemResult extends $pb.GeneratedMessage {
  factory OfflineSyncItemResult({
    $core.String? clientSaleId,
    $core.String? status,
    $core.String? saleId,
    $core.String? receiptNo,
    $core.bool? needsReview,
    $core.String? reviewReason,
    $core.String? message,
  }) {
    final result = OfflineSyncItemResult._();
    if (clientSaleId != null) result.clientSaleId = clientSaleId;
    if (status != null) result.status = status;
    if (saleId != null) result.saleId = saleId;
    if (receiptNo != null) result.receiptNo = receiptNo;
    if (needsReview != null) result.needsReview = needsReview;
    if (reviewReason != null) result.reviewReason = reviewReason;
    if (message != null) result.message = message;
    return result;
  }

  OfflineSyncItemResult._();

  factory OfflineSyncItemResult.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OfflineSyncItemResult()..mergeFromBuffer(data, registry);
  factory OfflineSyncItemResult.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OfflineSyncItemResult()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OfflineSyncItemResult',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: OfflineSyncItemResult.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'clientSaleId')
    ..aOS(2, _omitFieldNames ? '' : 'status')
    ..aOS(3, _omitFieldNames ? '' : 'saleId')
    ..aOS(4, _omitFieldNames ? '' : 'receiptNo')
    ..aOB(5, _omitFieldNames ? '' : 'needsReview')
    ..aOS(6, _omitFieldNames ? '' : 'reviewReason')
    ..aOS(7, _omitFieldNames ? '' : 'message')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OfflineSyncItemResult clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OfflineSyncItemResult copyWith(
          void Function(OfflineSyncItemResult) updates) =>
      super.copyWith((message) => updates(message as OfflineSyncItemResult))
          as OfflineSyncItemResult;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OfflineSyncItemResult() / OfflineSyncItemResult.new instead')
  static OfflineSyncItemResult create() => OfflineSyncItemResult._();
  static $pb.GeneratedMessage $_createMessage() => OfflineSyncItemResult._();
  @$core.override
  OfflineSyncItemResult createEmptyInstance() => OfflineSyncItemResult._();
  @$core.pragma('dart2js:noInline')
  static OfflineSyncItemResult getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OfflineSyncItemResult>(
          OfflineSyncItemResult.$_createMessage);
  static OfflineSyncItemResult? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get clientSaleId => $_getSZ(0);
  @$pb.TagNumber(1)
  set clientSaleId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasClientSaleId() => $_has(0);
  @$pb.TagNumber(1)
  void clearClientSaleId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get status => $_getSZ(1);
  @$pb.TagNumber(2)
  set status($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatus() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get saleId => $_getSZ(2);
  @$pb.TagNumber(3)
  set saleId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSaleId() => $_has(2);
  @$pb.TagNumber(3)
  void clearSaleId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get receiptNo => $_getSZ(3);
  @$pb.TagNumber(4)
  set receiptNo($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasReceiptNo() => $_has(3);
  @$pb.TagNumber(4)
  void clearReceiptNo() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get needsReview => $_getBF(4);
  @$pb.TagNumber(5)
  set needsReview($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasNeedsReview() => $_has(4);
  @$pb.TagNumber(5)
  void clearNeedsReview() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get reviewReason => $_getSZ(5);
  @$pb.TagNumber(6)
  set reviewReason($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasReviewReason() => $_has(5);
  @$pb.TagNumber(6)
  void clearReviewReason() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get message => $_getSZ(6);
  @$pb.TagNumber(7)
  set message($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasMessage() => $_has(6);
  @$pb.TagNumber(7)
  void clearMessage() => $_clearField(7);
}

class SyncOfflineSalesResponse extends $pb.GeneratedMessage {
  factory SyncOfflineSalesResponse({
    $core.Iterable<OfflineSyncItemResult>? results,
  }) {
    final result = SyncOfflineSalesResponse._();
    if (results != null) result.results.addAll(results);
    return result;
  }

  SyncOfflineSalesResponse._();

  factory SyncOfflineSalesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncOfflineSalesResponse()..mergeFromBuffer(data, registry);
  factory SyncOfflineSalesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncOfflineSalesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncOfflineSalesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: SyncOfflineSalesResponse.$_createMessage)
    ..pPM<OfflineSyncItemResult>(1, _omitFieldNames ? '' : 'results',
        subBuilder: OfflineSyncItemResult.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncOfflineSalesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncOfflineSalesResponse copyWith(
          void Function(SyncOfflineSalesResponse) updates) =>
      super.copyWith((message) => updates(message as SyncOfflineSalesResponse))
          as SyncOfflineSalesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SyncOfflineSalesResponse() / SyncOfflineSalesResponse.new instead')
  static SyncOfflineSalesResponse create() => SyncOfflineSalesResponse._();
  static $pb.GeneratedMessage $_createMessage() => SyncOfflineSalesResponse._();
  @$core.override
  SyncOfflineSalesResponse createEmptyInstance() =>
      SyncOfflineSalesResponse._();
  @$core.pragma('dart2js:noInline')
  static SyncOfflineSalesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SyncOfflineSalesResponse>(
          SyncOfflineSalesResponse.$_createMessage);
  static SyncOfflineSalesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<OfflineSyncItemResult> get results => $_getList(0);
}

class MarkSaleReviewedRequest extends $pb.GeneratedMessage {
  factory MarkSaleReviewedRequest({
    $core.String? saleId,
  }) {
    final result = MarkSaleReviewedRequest._();
    if (saleId != null) result.saleId = saleId;
    return result;
  }

  MarkSaleReviewedRequest._();

  factory MarkSaleReviewedRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkSaleReviewedRequest()..mergeFromBuffer(data, registry);
  factory MarkSaleReviewedRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkSaleReviewedRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkSaleReviewedRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: MarkSaleReviewedRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'saleId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkSaleReviewedRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkSaleReviewedRequest copyWith(
          void Function(MarkSaleReviewedRequest) updates) =>
      super.copyWith((message) => updates(message as MarkSaleReviewedRequest))
          as MarkSaleReviewedRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MarkSaleReviewedRequest() / MarkSaleReviewedRequest.new instead')
  static MarkSaleReviewedRequest create() => MarkSaleReviewedRequest._();
  static $pb.GeneratedMessage $_createMessage() => MarkSaleReviewedRequest._();
  @$core.override
  MarkSaleReviewedRequest createEmptyInstance() => MarkSaleReviewedRequest._();
  @$core.pragma('dart2js:noInline')
  static MarkSaleReviewedRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MarkSaleReviewedRequest>(
          MarkSaleReviewedRequest.$_createMessage);
  static MarkSaleReviewedRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get saleId => $_getSZ(0);
  @$pb.TagNumber(1)
  set saleId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSaleId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSaleId() => $_clearField(1);
}

class MarkSaleReviewedResponse extends $pb.GeneratedMessage {
  factory MarkSaleReviewedResponse({
    $core.String? saleId,
    $core.bool? needsReview,
  }) {
    final result = MarkSaleReviewedResponse._();
    if (saleId != null) result.saleId = saleId;
    if (needsReview != null) result.needsReview = needsReview;
    return result;
  }

  MarkSaleReviewedResponse._();

  factory MarkSaleReviewedResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkSaleReviewedResponse()..mergeFromBuffer(data, registry);
  factory MarkSaleReviewedResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MarkSaleReviewedResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MarkSaleReviewedResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: MarkSaleReviewedResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'saleId')
    ..aOB(2, _omitFieldNames ? '' : 'needsReview')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkSaleReviewedResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MarkSaleReviewedResponse copyWith(
          void Function(MarkSaleReviewedResponse) updates) =>
      super.copyWith((message) => updates(message as MarkSaleReviewedResponse))
          as MarkSaleReviewedResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use MarkSaleReviewedResponse() / MarkSaleReviewedResponse.new instead')
  static MarkSaleReviewedResponse create() => MarkSaleReviewedResponse._();
  static $pb.GeneratedMessage $_createMessage() => MarkSaleReviewedResponse._();
  @$core.override
  MarkSaleReviewedResponse createEmptyInstance() =>
      MarkSaleReviewedResponse._();
  @$core.pragma('dart2js:noInline')
  static MarkSaleReviewedResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MarkSaleReviewedResponse>(
          MarkSaleReviewedResponse.$_createMessage);
  static MarkSaleReviewedResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get saleId => $_getSZ(0);
  @$pb.TagNumber(1)
  set saleId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSaleId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSaleId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get needsReview => $_getBF(1);
  @$pb.TagNumber(2)
  set needsReview($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNeedsReview() => $_has(1);
  @$pb.TagNumber(2)
  void clearNeedsReview() => $_clearField(2);
}

class SaleServiceApi {
  final $pb.RpcClient _client;

  SaleServiceApi(this._client);

  $async.Future<CreateSaleResponse> createSale(
          $pb.ClientContext? ctx, CreateSaleRequest request) =>
      _client.invoke<CreateSaleResponse>(
          ctx, 'SaleService', 'CreateSale', request, CreateSaleResponse());
  $async.Future<GetReceiptResponse> getReceipt(
          $pb.ClientContext? ctx, GetReceiptRequest request) =>
      _client.invoke<GetReceiptResponse>(
          ctx, 'SaleService', 'GetReceipt', request, GetReceiptResponse());
  $async.Future<GetStoreReceiptSettingsResponse> getStoreReceiptSettings(
          $pb.ClientContext? ctx, GetStoreReceiptSettingsRequest request) =>
      _client.invoke<GetStoreReceiptSettingsResponse>(
          ctx,
          'SaleService',
          'GetStoreReceiptSettings',
          request,
          GetStoreReceiptSettingsResponse());
  $async.Future<UpdateStoreReceiptSettingsResponse> updateStoreReceiptSettings(
          $pb.ClientContext? ctx, UpdateStoreReceiptSettingsRequest request) =>
      _client.invoke<UpdateStoreReceiptSettingsResponse>(
          ctx,
          'SaleService',
          'UpdateStoreReceiptSettings',
          request,
          UpdateStoreReceiptSettingsResponse());
  $async.Future<GetQrisSettingsResponse> getQrisSettings(
          $pb.ClientContext? ctx, GetQrisSettingsRequest request) =>
      _client.invoke<GetQrisSettingsResponse>(ctx, 'SaleService',
          'GetQrisSettings', request, GetQrisSettingsResponse());
  $async.Future<UpdateQrisSettingsResponse> updateQrisSettings(
          $pb.ClientContext? ctx, UpdateQrisSettingsRequest request) =>
      _client.invoke<UpdateQrisSettingsResponse>(ctx, 'SaleService',
          'UpdateQrisSettings', request, UpdateQrisSettingsResponse());
  $async.Future<CreateQrisPaymentResponse> createQrisPayment(
          $pb.ClientContext? ctx, CreateQrisPaymentRequest request) =>
      _client.invoke<CreateQrisPaymentResponse>(ctx, 'SaleService',
          'CreateQrisPayment', request, CreateQrisPaymentResponse());
  $async.Future<CreateSaleResponse> confirmQrisPayment(
          $pb.ClientContext? ctx, ConfirmQrisPaymentRequest request) =>
      _client.invoke<CreateSaleResponse>(ctx, 'SaleService',
          'ConfirmQrisPayment', request, CreateSaleResponse());
  $async.Future<GetStockFeatureSettingResponse> getStockFeatureSetting(
          $pb.ClientContext? ctx, GetStockFeatureSettingRequest request) =>
      _client.invoke<GetStockFeatureSettingResponse>(ctx, 'SaleService',
          'GetStockFeatureSetting', request, GetStockFeatureSettingResponse());
  $async.Future<UpdateStockFeatureSettingResponse> updateStockFeatureSetting(
          $pb.ClientContext? ctx, UpdateStockFeatureSettingRequest request) =>
      _client.invoke<UpdateStockFeatureSettingResponse>(
          ctx,
          'SaleService',
          'UpdateStockFeatureSetting',
          request,
          UpdateStockFeatureSettingResponse());
  $async.Future<VoidSaleResponse> voidSale(
          $pb.ClientContext? ctx, VoidSaleRequest request) =>
      _client.invoke<VoidSaleResponse>(
          ctx, 'SaleService', 'VoidSale', request, VoidSaleResponse());
  $async.Future<GetVoidSettingsResponse> getVoidSettings(
          $pb.ClientContext? ctx, GetVoidSettingsRequest request) =>
      _client.invoke<GetVoidSettingsResponse>(ctx, 'SaleService',
          'GetVoidSettings', request, GetVoidSettingsResponse());
  $async.Future<SetVoidPinResponse> setVoidPin(
          $pb.ClientContext? ctx, SetVoidPinRequest request) =>
      _client.invoke<SetVoidPinResponse>(
          ctx, 'SaleService', 'SetVoidPin', request, SetVoidPinResponse());
  $async.Future<UpdateVoidSettingsResponse> updateVoidSettings(
          $pb.ClientContext? ctx, UpdateVoidSettingsRequest request) =>
      _client.invoke<UpdateVoidSettingsResponse>(ctx, 'SaleService',
          'UpdateVoidSettings', request, UpdateVoidSettingsResponse());
  $async.Future<SyncOfflineSalesResponse> syncOfflineSales(
          $pb.ClientContext? ctx, SyncOfflineSalesRequest request) =>
      _client.invoke<SyncOfflineSalesResponse>(ctx, 'SaleService',
          'SyncOfflineSales', request, SyncOfflineSalesResponse());
  $async.Future<MarkSaleReviewedResponse> markSaleReviewed(
          $pb.ClientContext? ctx, MarkSaleReviewedRequest request) =>
      _client.invoke<MarkSaleReviewedResponse>(ctx, 'SaleService',
          'MarkSaleReviewed', request, MarkSaleReviewedResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
