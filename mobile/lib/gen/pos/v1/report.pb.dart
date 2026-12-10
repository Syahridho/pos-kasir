// This is a generated file - do not edit.
//
// Generated from pos/v1/report.proto.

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

import 'report.pbenum.dart';
import 'sale.pb.dart' as $0;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'report.pbenum.dart';

class SaleSummaryRow extends $pb.GeneratedMessage {
  factory SaleSummaryRow({
    $core.String? id,
    $core.String? receiptNo,
    $core.String? createdAt,
    $core.String? cashierId,
    $core.String? cashierName,
    $0.PaymentMethod? paymentMethod,
    $fixnum.Int64? subtotal,
    $fixnum.Int64? discountAmount,
    $core.String? discountName,
    $fixnum.Int64? total,
    $core.String? status,
    $core.String? voidReasonCode,
    $core.String? source,
    $core.bool? needsReview,
    $core.String? reviewReason,
    $core.String? clientReceiptNo,
  }) {
    final result = SaleSummaryRow._();
    if (id != null) result.id = id;
    if (receiptNo != null) result.receiptNo = receiptNo;
    if (createdAt != null) result.createdAt = createdAt;
    if (cashierId != null) result.cashierId = cashierId;
    if (cashierName != null) result.cashierName = cashierName;
    if (paymentMethod != null) result.paymentMethod = paymentMethod;
    if (subtotal != null) result.subtotal = subtotal;
    if (discountAmount != null) result.discountAmount = discountAmount;
    if (discountName != null) result.discountName = discountName;
    if (total != null) result.total = total;
    if (status != null) result.status = status;
    if (voidReasonCode != null) result.voidReasonCode = voidReasonCode;
    if (source != null) result.source = source;
    if (needsReview != null) result.needsReview = needsReview;
    if (reviewReason != null) result.reviewReason = reviewReason;
    if (clientReceiptNo != null) result.clientReceiptNo = clientReceiptNo;
    return result;
  }

  SaleSummaryRow._();

  factory SaleSummaryRow.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaleSummaryRow()..mergeFromBuffer(data, registry);
  factory SaleSummaryRow.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SaleSummaryRow()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SaleSummaryRow',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: SaleSummaryRow.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'receiptNo')
    ..aOS(3, _omitFieldNames ? '' : 'createdAt')
    ..aOS(4, _omitFieldNames ? '' : 'cashierId')
    ..aOS(5, _omitFieldNames ? '' : 'cashierName')
    ..aE<$0.PaymentMethod>(6, _omitFieldNames ? '' : 'paymentMethod',
        enumValues: $0.PaymentMethod.values)
    ..aInt64(7, _omitFieldNames ? '' : 'subtotal')
    ..aInt64(8, _omitFieldNames ? '' : 'discountAmount')
    ..aOS(9, _omitFieldNames ? '' : 'discountName')
    ..aInt64(10, _omitFieldNames ? '' : 'total')
    ..aOS(11, _omitFieldNames ? '' : 'status')
    ..aOS(12, _omitFieldNames ? '' : 'voidReasonCode')
    ..aOS(13, _omitFieldNames ? '' : 'source')
    ..aOB(14, _omitFieldNames ? '' : 'needsReview')
    ..aOS(15, _omitFieldNames ? '' : 'reviewReason')
    ..aOS(16, _omitFieldNames ? '' : 'clientReceiptNo')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaleSummaryRow clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SaleSummaryRow copyWith(void Function(SaleSummaryRow) updates) =>
      super.copyWith((message) => updates(message as SaleSummaryRow))
          as SaleSummaryRow;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SaleSummaryRow() / SaleSummaryRow.new instead')
  static SaleSummaryRow create() => SaleSummaryRow._();
  static $pb.GeneratedMessage $_createMessage() => SaleSummaryRow._();
  @$core.override
  SaleSummaryRow createEmptyInstance() => SaleSummaryRow._();
  @$core.pragma('dart2js:noInline')
  static SaleSummaryRow getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SaleSummaryRow>(
          SaleSummaryRow.$_createMessage);
  static SaleSummaryRow? _defaultInstance;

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
  $0.PaymentMethod get paymentMethod => $_getN(5);
  @$pb.TagNumber(6)
  set paymentMethod($0.PaymentMethod value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasPaymentMethod() => $_has(5);
  @$pb.TagNumber(6)
  void clearPaymentMethod() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get subtotal => $_getI64(6);
  @$pb.TagNumber(7)
  set subtotal($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasSubtotal() => $_has(6);
  @$pb.TagNumber(7)
  void clearSubtotal() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get discountAmount => $_getI64(7);
  @$pb.TagNumber(8)
  set discountAmount($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDiscountAmount() => $_has(7);
  @$pb.TagNumber(8)
  void clearDiscountAmount() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get discountName => $_getSZ(8);
  @$pb.TagNumber(9)
  set discountName($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasDiscountName() => $_has(8);
  @$pb.TagNumber(9)
  void clearDiscountName() => $_clearField(9);

  @$pb.TagNumber(10)
  $fixnum.Int64 get total => $_getI64(9);
  @$pb.TagNumber(10)
  set total($fixnum.Int64 value) => $_setInt64(9, value);
  @$pb.TagNumber(10)
  $core.bool hasTotal() => $_has(9);
  @$pb.TagNumber(10)
  void clearTotal() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get status => $_getSZ(10);
  @$pb.TagNumber(11)
  set status($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasStatus() => $_has(10);
  @$pb.TagNumber(11)
  void clearStatus() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get voidReasonCode => $_getSZ(11);
  @$pb.TagNumber(12)
  set voidReasonCode($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasVoidReasonCode() => $_has(11);
  @$pb.TagNumber(12)
  void clearVoidReasonCode() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get source => $_getSZ(12);
  @$pb.TagNumber(13)
  set source($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasSource() => $_has(12);
  @$pb.TagNumber(13)
  void clearSource() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.bool get needsReview => $_getBF(13);
  @$pb.TagNumber(14)
  set needsReview($core.bool value) => $_setBool(13, value);
  @$pb.TagNumber(14)
  $core.bool hasNeedsReview() => $_has(13);
  @$pb.TagNumber(14)
  void clearNeedsReview() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get reviewReason => $_getSZ(14);
  @$pb.TagNumber(15)
  set reviewReason($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasReviewReason() => $_has(14);
  @$pb.TagNumber(15)
  void clearReviewReason() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.String get clientReceiptNo => $_getSZ(15);
  @$pb.TagNumber(16)
  set clientReceiptNo($core.String value) => $_setString(15, value);
  @$pb.TagNumber(16)
  $core.bool hasClientReceiptNo() => $_has(15);
  @$pb.TagNumber(16)
  void clearClientReceiptNo() => $_clearField(16);
}

class ListSalesRequest extends $pb.GeneratedMessage {
  factory ListSalesRequest({
    $core.String? from,
    $core.String? to,
    $core.String? cashierId,
    $core.String? paymentMethod,
    $core.String? status,
    $core.String? search,
    $core.int? pageSize,
    $core.String? cursor,
    $core.bool? onlyNeedsReview,
  }) {
    final result = ListSalesRequest._();
    if (from != null) result.from = from;
    if (to != null) result.to = to;
    if (cashierId != null) result.cashierId = cashierId;
    if (paymentMethod != null) result.paymentMethod = paymentMethod;
    if (status != null) result.status = status;
    if (search != null) result.search = search;
    if (pageSize != null) result.pageSize = pageSize;
    if (cursor != null) result.cursor = cursor;
    if (onlyNeedsReview != null) result.onlyNeedsReview = onlyNeedsReview;
    return result;
  }

  ListSalesRequest._();

  factory ListSalesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSalesRequest()..mergeFromBuffer(data, registry);
  factory ListSalesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSalesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSalesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListSalesRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'from')
    ..aOS(2, _omitFieldNames ? '' : 'to')
    ..aOS(3, _omitFieldNames ? '' : 'cashierId')
    ..aOS(4, _omitFieldNames ? '' : 'paymentMethod')
    ..aOS(5, _omitFieldNames ? '' : 'status')
    ..aOS(6, _omitFieldNames ? '' : 'search')
    ..aI(7, _omitFieldNames ? '' : 'pageSize')
    ..aOS(8, _omitFieldNames ? '' : 'cursor')
    ..aOB(9, _omitFieldNames ? '' : 'onlyNeedsReview')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSalesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSalesRequest copyWith(void Function(ListSalesRequest) updates) =>
      super.copyWith((message) => updates(message as ListSalesRequest))
          as ListSalesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListSalesRequest() / ListSalesRequest.new instead')
  static ListSalesRequest create() => ListSalesRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListSalesRequest._();
  @$core.override
  ListSalesRequest createEmptyInstance() => ListSalesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListSalesRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListSalesRequest>(
          ListSalesRequest.$_createMessage);
  static ListSalesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get from => $_getSZ(0);
  @$pb.TagNumber(1)
  set from($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFrom() => $_has(0);
  @$pb.TagNumber(1)
  void clearFrom() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get to => $_getSZ(1);
  @$pb.TagNumber(2)
  set to($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTo() => $_has(1);
  @$pb.TagNumber(2)
  void clearTo() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get cashierId => $_getSZ(2);
  @$pb.TagNumber(3)
  set cashierId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCashierId() => $_has(2);
  @$pb.TagNumber(3)
  void clearCashierId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get paymentMethod => $_getSZ(3);
  @$pb.TagNumber(4)
  set paymentMethod($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPaymentMethod() => $_has(3);
  @$pb.TagNumber(4)
  void clearPaymentMethod() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get status => $_getSZ(4);
  @$pb.TagNumber(5)
  set status($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasStatus() => $_has(4);
  @$pb.TagNumber(5)
  void clearStatus() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get search => $_getSZ(5);
  @$pb.TagNumber(6)
  set search($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSearch() => $_has(5);
  @$pb.TagNumber(6)
  void clearSearch() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get pageSize => $_getIZ(6);
  @$pb.TagNumber(7)
  set pageSize($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasPageSize() => $_has(6);
  @$pb.TagNumber(7)
  void clearPageSize() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get cursor => $_getSZ(7);
  @$pb.TagNumber(8)
  set cursor($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCursor() => $_has(7);
  @$pb.TagNumber(8)
  void clearCursor() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.bool get onlyNeedsReview => $_getBF(8);
  @$pb.TagNumber(9)
  set onlyNeedsReview($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasOnlyNeedsReview() => $_has(8);
  @$pb.TagNumber(9)
  void clearOnlyNeedsReview() => $_clearField(9);
}

class ListSalesResponse extends $pb.GeneratedMessage {
  factory ListSalesResponse({
    $core.Iterable<SaleSummaryRow>? sales,
    $core.String? nextCursor,
    $core.bool? hasMore,
  }) {
    final result = ListSalesResponse._();
    if (sales != null) result.sales.addAll(sales);
    if (nextCursor != null) result.nextCursor = nextCursor;
    if (hasMore != null) result.hasMore = hasMore;
    return result;
  }

  ListSalesResponse._();

  factory ListSalesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSalesResponse()..mergeFromBuffer(data, registry);
  factory ListSalesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListSalesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListSalesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListSalesResponse.$_createMessage)
    ..pPM<SaleSummaryRow>(1, _omitFieldNames ? '' : 'sales',
        subBuilder: SaleSummaryRow.$_createMessage)
    ..aOS(2, _omitFieldNames ? '' : 'nextCursor')
    ..aOB(3, _omitFieldNames ? '' : 'hasMore')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSalesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListSalesResponse copyWith(void Function(ListSalesResponse) updates) =>
      super.copyWith((message) => updates(message as ListSalesResponse))
          as ListSalesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListSalesResponse() / ListSalesResponse.new instead')
  static ListSalesResponse create() => ListSalesResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListSalesResponse._();
  @$core.override
  ListSalesResponse createEmptyInstance() => ListSalesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListSalesResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListSalesResponse>(
          ListSalesResponse.$_createMessage);
  static ListSalesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SaleSummaryRow> get sales => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get nextCursor => $_getSZ(1);
  @$pb.TagNumber(2)
  set nextCursor($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNextCursor() => $_has(1);
  @$pb.TagNumber(2)
  void clearNextCursor() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get hasMore => $_getBF(2);
  @$pb.TagNumber(3)
  set hasMore($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHasMore() => $_has(2);
  @$pb.TagNumber(3)
  void clearHasMore() => $_clearField(3);
}

class GetSalesDetailRequest extends $pb.GeneratedMessage {
  factory GetSalesDetailRequest({
    $core.String? saleId,
  }) {
    final result = GetSalesDetailRequest._();
    if (saleId != null) result.saleId = saleId;
    return result;
  }

  GetSalesDetailRequest._();

  factory GetSalesDetailRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSalesDetailRequest()..mergeFromBuffer(data, registry);
  factory GetSalesDetailRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSalesDetailRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSalesDetailRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetSalesDetailRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'saleId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSalesDetailRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSalesDetailRequest copyWith(
          void Function(GetSalesDetailRequest) updates) =>
      super.copyWith((message) => updates(message as GetSalesDetailRequest))
          as GetSalesDetailRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetSalesDetailRequest() / GetSalesDetailRequest.new instead')
  static GetSalesDetailRequest create() => GetSalesDetailRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetSalesDetailRequest._();
  @$core.override
  GetSalesDetailRequest createEmptyInstance() => GetSalesDetailRequest._();
  @$core.pragma('dart2js:noInline')
  static GetSalesDetailRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSalesDetailRequest>(
          GetSalesDetailRequest.$_createMessage);
  static GetSalesDetailRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get saleId => $_getSZ(0);
  @$pb.TagNumber(1)
  set saleId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSaleId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSaleId() => $_clearField(1);
}

class GetSalesDetailResponse extends $pb.GeneratedMessage {
  factory GetSalesDetailResponse({
    $0.Receipt? receipt,
  }) {
    final result = GetSalesDetailResponse._();
    if (receipt != null) result.receipt = receipt;
    return result;
  }

  GetSalesDetailResponse._();

  factory GetSalesDetailResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSalesDetailResponse()..mergeFromBuffer(data, registry);
  factory GetSalesDetailResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSalesDetailResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSalesDetailResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetSalesDetailResponse.$_createMessage)
    ..aOM<$0.Receipt>(1, _omitFieldNames ? '' : 'receipt',
        subBuilder: $0.Receipt.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSalesDetailResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSalesDetailResponse copyWith(
          void Function(GetSalesDetailResponse) updates) =>
      super.copyWith((message) => updates(message as GetSalesDetailResponse))
          as GetSalesDetailResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetSalesDetailResponse() / GetSalesDetailResponse.new instead')
  static GetSalesDetailResponse create() => GetSalesDetailResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetSalesDetailResponse._();
  @$core.override
  GetSalesDetailResponse createEmptyInstance() => GetSalesDetailResponse._();
  @$core.pragma('dart2js:noInline')
  static GetSalesDetailResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSalesDetailResponse>(
          GetSalesDetailResponse.$_createMessage);
  static GetSalesDetailResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $0.Receipt get receipt => $_getN(0);
  @$pb.TagNumber(1)
  set receipt($0.Receipt value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasReceipt() => $_has(0);
  @$pb.TagNumber(1)
  void clearReceipt() => $_clearField(1);
  @$pb.TagNumber(1)
  $0.Receipt ensureReceipt() => $_ensure(0);
}

class ReportSummary extends $pb.GeneratedMessage {
  factory ReportSummary({
    $fixnum.Int64? grossSubtotal,
    $fixnum.Int64? totalDiscount,
    $fixnum.Int64? netRevenue,
    $fixnum.Int64? paidCount,
    $fixnum.Int64? averageOrderValue,
    $fixnum.Int64? voidedCount,
    $fixnum.Int64? voidedAmount,
  }) {
    final result = ReportSummary._();
    if (grossSubtotal != null) result.grossSubtotal = grossSubtotal;
    if (totalDiscount != null) result.totalDiscount = totalDiscount;
    if (netRevenue != null) result.netRevenue = netRevenue;
    if (paidCount != null) result.paidCount = paidCount;
    if (averageOrderValue != null) result.averageOrderValue = averageOrderValue;
    if (voidedCount != null) result.voidedCount = voidedCount;
    if (voidedAmount != null) result.voidedAmount = voidedAmount;
    return result;
  }

  ReportSummary._();

  factory ReportSummary.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportSummary()..mergeFromBuffer(data, registry);
  factory ReportSummary.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportSummary()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReportSummary',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ReportSummary.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'grossSubtotal')
    ..aInt64(2, _omitFieldNames ? '' : 'totalDiscount')
    ..aInt64(3, _omitFieldNames ? '' : 'netRevenue')
    ..aInt64(4, _omitFieldNames ? '' : 'paidCount')
    ..aInt64(5, _omitFieldNames ? '' : 'averageOrderValue')
    ..aInt64(6, _omitFieldNames ? '' : 'voidedCount')
    ..aInt64(7, _omitFieldNames ? '' : 'voidedAmount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportSummary clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportSummary copyWith(void Function(ReportSummary) updates) =>
      super.copyWith((message) => updates(message as ReportSummary))
          as ReportSummary;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ReportSummary() / ReportSummary.new instead')
  static ReportSummary create() => ReportSummary._();
  static $pb.GeneratedMessage $_createMessage() => ReportSummary._();
  @$core.override
  ReportSummary createEmptyInstance() => ReportSummary._();
  @$core.pragma('dart2js:noInline')
  static ReportSummary getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ReportSummary>(
          ReportSummary.$_createMessage);
  static ReportSummary? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get grossSubtotal => $_getI64(0);
  @$pb.TagNumber(1)
  set grossSubtotal($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasGrossSubtotal() => $_has(0);
  @$pb.TagNumber(1)
  void clearGrossSubtotal() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get totalDiscount => $_getI64(1);
  @$pb.TagNumber(2)
  set totalDiscount($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotalDiscount() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotalDiscount() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get netRevenue => $_getI64(2);
  @$pb.TagNumber(3)
  set netRevenue($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNetRevenue() => $_has(2);
  @$pb.TagNumber(3)
  void clearNetRevenue() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get paidCount => $_getI64(3);
  @$pb.TagNumber(4)
  set paidCount($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPaidCount() => $_has(3);
  @$pb.TagNumber(4)
  void clearPaidCount() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get averageOrderValue => $_getI64(4);
  @$pb.TagNumber(5)
  set averageOrderValue($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAverageOrderValue() => $_has(4);
  @$pb.TagNumber(5)
  void clearAverageOrderValue() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get voidedCount => $_getI64(5);
  @$pb.TagNumber(6)
  set voidedCount($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasVoidedCount() => $_has(5);
  @$pb.TagNumber(6)
  void clearVoidedCount() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get voidedAmount => $_getI64(6);
  @$pb.TagNumber(7)
  set voidedAmount($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasVoidedAmount() => $_has(6);
  @$pb.TagNumber(7)
  void clearVoidedAmount() => $_clearField(7);
}

class ReportTrendPoint extends $pb.GeneratedMessage {
  factory ReportTrendPoint({
    $core.String? label,
    $fixnum.Int64? transactionCount,
    $fixnum.Int64? netRevenue,
    $fixnum.Int64? totalDiscount,
  }) {
    final result = ReportTrendPoint._();
    if (label != null) result.label = label;
    if (transactionCount != null) result.transactionCount = transactionCount;
    if (netRevenue != null) result.netRevenue = netRevenue;
    if (totalDiscount != null) result.totalDiscount = totalDiscount;
    return result;
  }

  ReportTrendPoint._();

  factory ReportTrendPoint.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportTrendPoint()..mergeFromBuffer(data, registry);
  factory ReportTrendPoint.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportTrendPoint()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReportTrendPoint',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ReportTrendPoint.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'label')
    ..aInt64(2, _omitFieldNames ? '' : 'transactionCount')
    ..aInt64(3, _omitFieldNames ? '' : 'netRevenue')
    ..aInt64(4, _omitFieldNames ? '' : 'totalDiscount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportTrendPoint clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportTrendPoint copyWith(void Function(ReportTrendPoint) updates) =>
      super.copyWith((message) => updates(message as ReportTrendPoint))
          as ReportTrendPoint;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ReportTrendPoint() / ReportTrendPoint.new instead')
  static ReportTrendPoint create() => ReportTrendPoint._();
  static $pb.GeneratedMessage $_createMessage() => ReportTrendPoint._();
  @$core.override
  ReportTrendPoint createEmptyInstance() => ReportTrendPoint._();
  @$core.pragma('dart2js:noInline')
  static ReportTrendPoint getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ReportTrendPoint>(
          ReportTrendPoint.$_createMessage);
  static ReportTrendPoint? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get label => $_getSZ(0);
  @$pb.TagNumber(1)
  set label($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLabel() => $_has(0);
  @$pb.TagNumber(1)
  void clearLabel() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get transactionCount => $_getI64(1);
  @$pb.TagNumber(2)
  set transactionCount($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTransactionCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearTransactionCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get netRevenue => $_getI64(2);
  @$pb.TagNumber(3)
  set netRevenue($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNetRevenue() => $_has(2);
  @$pb.TagNumber(3)
  void clearNetRevenue() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get totalDiscount => $_getI64(3);
  @$pb.TagNumber(4)
  set totalDiscount($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTotalDiscount() => $_has(3);
  @$pb.TagNumber(4)
  void clearTotalDiscount() => $_clearField(4);
}

class PaymentMethodSummary extends $pb.GeneratedMessage {
  factory PaymentMethodSummary({
    $0.PaymentMethod? paymentMethod,
    $fixnum.Int64? transactionCount,
    $fixnum.Int64? netRevenue,
  }) {
    final result = PaymentMethodSummary._();
    if (paymentMethod != null) result.paymentMethod = paymentMethod;
    if (transactionCount != null) result.transactionCount = transactionCount;
    if (netRevenue != null) result.netRevenue = netRevenue;
    return result;
  }

  PaymentMethodSummary._();

  factory PaymentMethodSummary.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PaymentMethodSummary()..mergeFromBuffer(data, registry);
  factory PaymentMethodSummary.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PaymentMethodSummary()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PaymentMethodSummary',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: PaymentMethodSummary.$_createMessage)
    ..aE<$0.PaymentMethod>(1, _omitFieldNames ? '' : 'paymentMethod',
        enumValues: $0.PaymentMethod.values)
    ..aInt64(2, _omitFieldNames ? '' : 'transactionCount')
    ..aInt64(3, _omitFieldNames ? '' : 'netRevenue')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PaymentMethodSummary clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PaymentMethodSummary copyWith(void Function(PaymentMethodSummary) updates) =>
      super.copyWith((message) => updates(message as PaymentMethodSummary))
          as PaymentMethodSummary;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PaymentMethodSummary() / PaymentMethodSummary.new instead')
  static PaymentMethodSummary create() => PaymentMethodSummary._();
  static $pb.GeneratedMessage $_createMessage() => PaymentMethodSummary._();
  @$core.override
  PaymentMethodSummary createEmptyInstance() => PaymentMethodSummary._();
  @$core.pragma('dart2js:noInline')
  static PaymentMethodSummary getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PaymentMethodSummary>(
          PaymentMethodSummary.$_createMessage);
  static PaymentMethodSummary? _defaultInstance;

  @$pb.TagNumber(1)
  $0.PaymentMethod get paymentMethod => $_getN(0);
  @$pb.TagNumber(1)
  set paymentMethod($0.PaymentMethod value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPaymentMethod() => $_has(0);
  @$pb.TagNumber(1)
  void clearPaymentMethod() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get transactionCount => $_getI64(1);
  @$pb.TagNumber(2)
  set transactionCount($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTransactionCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearTransactionCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get netRevenue => $_getI64(2);
  @$pb.TagNumber(3)
  set netRevenue($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNetRevenue() => $_has(2);
  @$pb.TagNumber(3)
  void clearNetRevenue() => $_clearField(3);
}

class ReportCashierSummary extends $pb.GeneratedMessage {
  factory ReportCashierSummary({
    $core.String? cashierId,
    $core.String? cashierName,
    $fixnum.Int64? transactionCount,
    $fixnum.Int64? netRevenue,
    $fixnum.Int64? totalDiscount,
  }) {
    final result = ReportCashierSummary._();
    if (cashierId != null) result.cashierId = cashierId;
    if (cashierName != null) result.cashierName = cashierName;
    if (transactionCount != null) result.transactionCount = transactionCount;
    if (netRevenue != null) result.netRevenue = netRevenue;
    if (totalDiscount != null) result.totalDiscount = totalDiscount;
    return result;
  }

  ReportCashierSummary._();

  factory ReportCashierSummary.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportCashierSummary()..mergeFromBuffer(data, registry);
  factory ReportCashierSummary.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportCashierSummary()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReportCashierSummary',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ReportCashierSummary.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'cashierId')
    ..aOS(2, _omitFieldNames ? '' : 'cashierName')
    ..aInt64(3, _omitFieldNames ? '' : 'transactionCount')
    ..aInt64(4, _omitFieldNames ? '' : 'netRevenue')
    ..aInt64(5, _omitFieldNames ? '' : 'totalDiscount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportCashierSummary clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportCashierSummary copyWith(void Function(ReportCashierSummary) updates) =>
      super.copyWith((message) => updates(message as ReportCashierSummary))
          as ReportCashierSummary;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReportCashierSummary() / ReportCashierSummary.new instead')
  static ReportCashierSummary create() => ReportCashierSummary._();
  static $pb.GeneratedMessage $_createMessage() => ReportCashierSummary._();
  @$core.override
  ReportCashierSummary createEmptyInstance() => ReportCashierSummary._();
  @$core.pragma('dart2js:noInline')
  static ReportCashierSummary getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReportCashierSummary>(
          ReportCashierSummary.$_createMessage);
  static ReportCashierSummary? _defaultInstance;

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
  $fixnum.Int64 get netRevenue => $_getI64(3);
  @$pb.TagNumber(4)
  set netRevenue($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasNetRevenue() => $_has(3);
  @$pb.TagNumber(4)
  void clearNetRevenue() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get totalDiscount => $_getI64(4);
  @$pb.TagNumber(5)
  set totalDiscount($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTotalDiscount() => $_has(4);
  @$pb.TagNumber(5)
  void clearTotalDiscount() => $_clearField(5);
}

class ReportProductSummary extends $pb.GeneratedMessage {
  factory ReportProductSummary({
    $core.String? productId,
    $core.String? productName,
    $fixnum.Int64? totalQty,
    $fixnum.Int64? totalRevenue,
  }) {
    final result = ReportProductSummary._();
    if (productId != null) result.productId = productId;
    if (productName != null) result.productName = productName;
    if (totalQty != null) result.totalQty = totalQty;
    if (totalRevenue != null) result.totalRevenue = totalRevenue;
    return result;
  }

  ReportProductSummary._();

  factory ReportProductSummary.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportProductSummary()..mergeFromBuffer(data, registry);
  factory ReportProductSummary.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportProductSummary()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReportProductSummary',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ReportProductSummary.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'productId')
    ..aOS(2, _omitFieldNames ? '' : 'productName')
    ..aInt64(3, _omitFieldNames ? '' : 'totalQty')
    ..aInt64(4, _omitFieldNames ? '' : 'totalRevenue')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportProductSummary clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportProductSummary copyWith(void Function(ReportProductSummary) updates) =>
      super.copyWith((message) => updates(message as ReportProductSummary))
          as ReportProductSummary;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReportProductSummary() / ReportProductSummary.new instead')
  static ReportProductSummary create() => ReportProductSummary._();
  static $pb.GeneratedMessage $_createMessage() => ReportProductSummary._();
  @$core.override
  ReportProductSummary createEmptyInstance() => ReportProductSummary._();
  @$core.pragma('dart2js:noInline')
  static ReportProductSummary getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReportProductSummary>(
          ReportProductSummary.$_createMessage);
  static ReportProductSummary? _defaultInstance;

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

class ReportCategorySummary extends $pb.GeneratedMessage {
  factory ReportCategorySummary({
    $core.String? categoryName,
    $fixnum.Int64? totalQty,
    $fixnum.Int64? totalRevenue,
  }) {
    final result = ReportCategorySummary._();
    if (categoryName != null) result.categoryName = categoryName;
    if (totalQty != null) result.totalQty = totalQty;
    if (totalRevenue != null) result.totalRevenue = totalRevenue;
    return result;
  }

  ReportCategorySummary._();

  factory ReportCategorySummary.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportCategorySummary()..mergeFromBuffer(data, registry);
  factory ReportCategorySummary.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReportCategorySummary()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReportCategorySummary',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ReportCategorySummary.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'categoryName')
    ..aInt64(2, _omitFieldNames ? '' : 'totalQty')
    ..aInt64(3, _omitFieldNames ? '' : 'totalRevenue')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportCategorySummary clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportCategorySummary copyWith(
          void Function(ReportCategorySummary) updates) =>
      super.copyWith((message) => updates(message as ReportCategorySummary))
          as ReportCategorySummary;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ReportCategorySummary() / ReportCategorySummary.new instead')
  static ReportCategorySummary create() => ReportCategorySummary._();
  static $pb.GeneratedMessage $_createMessage() => ReportCategorySummary._();
  @$core.override
  ReportCategorySummary createEmptyInstance() => ReportCategorySummary._();
  @$core.pragma('dart2js:noInline')
  static ReportCategorySummary getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReportCategorySummary>(
          ReportCategorySummary.$_createMessage);
  static ReportCategorySummary? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get categoryName => $_getSZ(0);
  @$pb.TagNumber(1)
  set categoryName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCategoryName() => $_has(0);
  @$pb.TagNumber(1)
  void clearCategoryName() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get totalQty => $_getI64(1);
  @$pb.TagNumber(2)
  set totalQty($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotalQty() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotalQty() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get totalRevenue => $_getI64(2);
  @$pb.TagNumber(3)
  set totalRevenue($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotalRevenue() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotalRevenue() => $_clearField(3);
}

class GetSalesReportRequest extends $pb.GeneratedMessage {
  factory GetSalesReportRequest({
    $core.String? from,
    $core.String? to,
    ReportGroupBy? groupBy,
  }) {
    final result = GetSalesReportRequest._();
    if (from != null) result.from = from;
    if (to != null) result.to = to;
    if (groupBy != null) result.groupBy = groupBy;
    return result;
  }

  GetSalesReportRequest._();

  factory GetSalesReportRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSalesReportRequest()..mergeFromBuffer(data, registry);
  factory GetSalesReportRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSalesReportRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSalesReportRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetSalesReportRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'from')
    ..aOS(2, _omitFieldNames ? '' : 'to')
    ..aE<ReportGroupBy>(3, _omitFieldNames ? '' : 'groupBy',
        enumValues: ReportGroupBy.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSalesReportRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSalesReportRequest copyWith(
          void Function(GetSalesReportRequest) updates) =>
      super.copyWith((message) => updates(message as GetSalesReportRequest))
          as GetSalesReportRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetSalesReportRequest() / GetSalesReportRequest.new instead')
  static GetSalesReportRequest create() => GetSalesReportRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetSalesReportRequest._();
  @$core.override
  GetSalesReportRequest createEmptyInstance() => GetSalesReportRequest._();
  @$core.pragma('dart2js:noInline')
  static GetSalesReportRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSalesReportRequest>(
          GetSalesReportRequest.$_createMessage);
  static GetSalesReportRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get from => $_getSZ(0);
  @$pb.TagNumber(1)
  set from($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFrom() => $_has(0);
  @$pb.TagNumber(1)
  void clearFrom() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get to => $_getSZ(1);
  @$pb.TagNumber(2)
  set to($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTo() => $_has(1);
  @$pb.TagNumber(2)
  void clearTo() => $_clearField(2);

  @$pb.TagNumber(3)
  ReportGroupBy get groupBy => $_getN(2);
  @$pb.TagNumber(3)
  set groupBy(ReportGroupBy value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasGroupBy() => $_has(2);
  @$pb.TagNumber(3)
  void clearGroupBy() => $_clearField(3);
}

class GetSalesReportResponse extends $pb.GeneratedMessage {
  factory GetSalesReportResponse({
    ReportSummary? summary,
    $core.Iterable<ReportTrendPoint>? trend,
    $core.Iterable<PaymentMethodSummary>? byPaymentMethod,
    $core.Iterable<ReportCashierSummary>? byCashier,
    $core.Iterable<ReportProductSummary>? topProducts,
    $core.Iterable<ReportCategorySummary>? byCategory,
  }) {
    final result = GetSalesReportResponse._();
    if (summary != null) result.summary = summary;
    if (trend != null) result.trend.addAll(trend);
    if (byPaymentMethod != null) result.byPaymentMethod.addAll(byPaymentMethod);
    if (byCashier != null) result.byCashier.addAll(byCashier);
    if (topProducts != null) result.topProducts.addAll(topProducts);
    if (byCategory != null) result.byCategory.addAll(byCategory);
    return result;
  }

  GetSalesReportResponse._();

  factory GetSalesReportResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSalesReportResponse()..mergeFromBuffer(data, registry);
  factory GetSalesReportResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetSalesReportResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSalesReportResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetSalesReportResponse.$_createMessage)
    ..aOM<ReportSummary>(1, _omitFieldNames ? '' : 'summary',
        subBuilder: ReportSummary.$_createMessage)
    ..pPM<ReportTrendPoint>(2, _omitFieldNames ? '' : 'trend',
        subBuilder: ReportTrendPoint.$_createMessage)
    ..pPM<PaymentMethodSummary>(3, _omitFieldNames ? '' : 'byPaymentMethod',
        subBuilder: PaymentMethodSummary.$_createMessage)
    ..pPM<ReportCashierSummary>(4, _omitFieldNames ? '' : 'byCashier',
        subBuilder: ReportCashierSummary.$_createMessage)
    ..pPM<ReportProductSummary>(5, _omitFieldNames ? '' : 'topProducts',
        subBuilder: ReportProductSummary.$_createMessage)
    ..pPM<ReportCategorySummary>(6, _omitFieldNames ? '' : 'byCategory',
        subBuilder: ReportCategorySummary.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSalesReportResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSalesReportResponse copyWith(
          void Function(GetSalesReportResponse) updates) =>
      super.copyWith((message) => updates(message as GetSalesReportResponse))
          as GetSalesReportResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetSalesReportResponse() / GetSalesReportResponse.new instead')
  static GetSalesReportResponse create() => GetSalesReportResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetSalesReportResponse._();
  @$core.override
  GetSalesReportResponse createEmptyInstance() => GetSalesReportResponse._();
  @$core.pragma('dart2js:noInline')
  static GetSalesReportResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSalesReportResponse>(
          GetSalesReportResponse.$_createMessage);
  static GetSalesReportResponse? _defaultInstance;

  @$pb.TagNumber(1)
  ReportSummary get summary => $_getN(0);
  @$pb.TagNumber(1)
  set summary(ReportSummary value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSummary() => $_has(0);
  @$pb.TagNumber(1)
  void clearSummary() => $_clearField(1);
  @$pb.TagNumber(1)
  ReportSummary ensureSummary() => $_ensure(0);

  @$pb.TagNumber(2)
  $pb.PbList<ReportTrendPoint> get trend => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<PaymentMethodSummary> get byPaymentMethod => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<ReportCashierSummary> get byCashier => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<ReportProductSummary> get topProducts => $_getList(4);

  @$pb.TagNumber(6)
  $pb.PbList<ReportCategorySummary> get byCategory => $_getList(5);
}

class ExportSalesReportRequest extends $pb.GeneratedMessage {
  factory ExportSalesReportRequest({
    $core.String? from,
    $core.String? to,
    $core.String? format,
  }) {
    final result = ExportSalesReportRequest._();
    if (from != null) result.from = from;
    if (to != null) result.to = to;
    if (format != null) result.format = format;
    return result;
  }

  ExportSalesReportRequest._();

  factory ExportSalesReportRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportSalesReportRequest()..mergeFromBuffer(data, registry);
  factory ExportSalesReportRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportSalesReportRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExportSalesReportRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ExportSalesReportRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'from')
    ..aOS(2, _omitFieldNames ? '' : 'to')
    ..aOS(3, _omitFieldNames ? '' : 'format')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportSalesReportRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportSalesReportRequest copyWith(
          void Function(ExportSalesReportRequest) updates) =>
      super.copyWith((message) => updates(message as ExportSalesReportRequest))
          as ExportSalesReportRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ExportSalesReportRequest() / ExportSalesReportRequest.new instead')
  static ExportSalesReportRequest create() => ExportSalesReportRequest._();
  static $pb.GeneratedMessage $_createMessage() => ExportSalesReportRequest._();
  @$core.override
  ExportSalesReportRequest createEmptyInstance() =>
      ExportSalesReportRequest._();
  @$core.pragma('dart2js:noInline')
  static ExportSalesReportRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ExportSalesReportRequest>(
          ExportSalesReportRequest.$_createMessage);
  static ExportSalesReportRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get from => $_getSZ(0);
  @$pb.TagNumber(1)
  set from($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFrom() => $_has(0);
  @$pb.TagNumber(1)
  void clearFrom() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get to => $_getSZ(1);
  @$pb.TagNumber(2)
  set to($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTo() => $_has(1);
  @$pb.TagNumber(2)
  void clearTo() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get format => $_getSZ(2);
  @$pb.TagNumber(3)
  set format($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFormat() => $_has(2);
  @$pb.TagNumber(3)
  void clearFormat() => $_clearField(3);
}

class ExportSalesReportResponse extends $pb.GeneratedMessage {
  factory ExportSalesReportResponse({
    $core.List<$core.int>? data,
    $core.String? filename,
    $core.String? contentType,
  }) {
    final result = ExportSalesReportResponse._();
    if (data != null) result.data = data;
    if (filename != null) result.filename = filename;
    if (contentType != null) result.contentType = contentType;
    return result;
  }

  ExportSalesReportResponse._();

  factory ExportSalesReportResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportSalesReportResponse()..mergeFromBuffer(data, registry);
  factory ExportSalesReportResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ExportSalesReportResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ExportSalesReportResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ExportSalesReportResponse.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..aOS(2, _omitFieldNames ? '' : 'filename')
    ..aOS(3, _omitFieldNames ? '' : 'contentType')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportSalesReportResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ExportSalesReportResponse copyWith(
          void Function(ExportSalesReportResponse) updates) =>
      super.copyWith((message) => updates(message as ExportSalesReportResponse))
          as ExportSalesReportResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ExportSalesReportResponse() / ExportSalesReportResponse.new instead')
  static ExportSalesReportResponse create() => ExportSalesReportResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ExportSalesReportResponse._();
  @$core.override
  ExportSalesReportResponse createEmptyInstance() =>
      ExportSalesReportResponse._();
  @$core.pragma('dart2js:noInline')
  static ExportSalesReportResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ExportSalesReportResponse>(
          ExportSalesReportResponse.$_createMessage);
  static ExportSalesReportResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get data => $_getN(0);
  @$pb.TagNumber(1)
  set data($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get filename => $_getSZ(1);
  @$pb.TagNumber(2)
  set filename($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFilename() => $_has(1);
  @$pb.TagNumber(2)
  void clearFilename() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get contentType => $_getSZ(2);
  @$pb.TagNumber(3)
  set contentType($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasContentType() => $_has(2);
  @$pb.TagNumber(3)
  void clearContentType() => $_clearField(3);
}

class ReportServiceApi {
  final $pb.RpcClient _client;

  ReportServiceApi(this._client);

  $async.Future<ListSalesResponse> listSales(
          $pb.ClientContext? ctx, ListSalesRequest request) =>
      _client.invoke<ListSalesResponse>(
          ctx, 'ReportService', 'ListSales', request, ListSalesResponse());
  $async.Future<GetSalesDetailResponse> getSalesDetail(
          $pb.ClientContext? ctx, GetSalesDetailRequest request) =>
      _client.invoke<GetSalesDetailResponse>(ctx, 'ReportService',
          'GetSalesDetail', request, GetSalesDetailResponse());
  $async.Future<GetSalesReportResponse> getSalesReport(
          $pb.ClientContext? ctx, GetSalesReportRequest request) =>
      _client.invoke<GetSalesReportResponse>(ctx, 'ReportService',
          'GetSalesReport', request, GetSalesReportResponse());
  $async.Future<ExportSalesReportResponse> exportSalesReport(
          $pb.ClientContext? ctx, ExportSalesReportRequest request) =>
      _client.invoke<ExportSalesReportResponse>(ctx, 'ReportService',
          'ExportSalesReport', request, ExportSalesReportResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
