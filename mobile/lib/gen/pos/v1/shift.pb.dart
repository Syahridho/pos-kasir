// This is a generated file - do not edit.
//
// Generated from pos/v1/shift.proto.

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

class Shift extends $pb.GeneratedMessage {
  factory Shift({
    $core.String? id,
    $core.String? cashierId,
    $core.String? cashierName,
    $core.String? openedAt,
    $core.String? closedAt,
    $fixnum.Int64? openingCash,
    $fixnum.Int64? closingCash,
    $fixnum.Int64? expectedCash,
    $fixnum.Int64? difference,
    $core.String? status,
    $core.String? noteOpen,
    $core.String? noteClose,
    $core.bool? hasClosingCash_13,
  }) {
    final result = Shift._();
    if (id != null) result.id = id;
    if (cashierId != null) result.cashierId = cashierId;
    if (cashierName != null) result.cashierName = cashierName;
    if (openedAt != null) result.openedAt = openedAt;
    if (closedAt != null) result.closedAt = closedAt;
    if (openingCash != null) result.openingCash = openingCash;
    if (closingCash != null) result.closingCash = closingCash;
    if (expectedCash != null) result.expectedCash = expectedCash;
    if (difference != null) result.difference = difference;
    if (status != null) result.status = status;
    if (noteOpen != null) result.noteOpen = noteOpen;
    if (noteClose != null) result.noteClose = noteClose;
    if (hasClosingCash_13 != null) result.hasClosingCash_13 = hasClosingCash_13;
    return result;
  }

  Shift._();

  factory Shift.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Shift()..mergeFromBuffer(data, registry);
  factory Shift.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Shift()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Shift',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: Shift.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'cashierId')
    ..aOS(3, _omitFieldNames ? '' : 'cashierName')
    ..aOS(4, _omitFieldNames ? '' : 'openedAt')
    ..aOS(5, _omitFieldNames ? '' : 'closedAt')
    ..aInt64(6, _omitFieldNames ? '' : 'openingCash')
    ..aInt64(7, _omitFieldNames ? '' : 'closingCash')
    ..aInt64(8, _omitFieldNames ? '' : 'expectedCash')
    ..aInt64(9, _omitFieldNames ? '' : 'difference')
    ..aOS(10, _omitFieldNames ? '' : 'status')
    ..aOS(11, _omitFieldNames ? '' : 'noteOpen')
    ..aOS(12, _omitFieldNames ? '' : 'noteClose')
    ..aOB(13, _omitFieldNames ? '' : 'hasClosingCash')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Shift clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Shift copyWith(void Function(Shift) updates) =>
      super.copyWith((message) => updates(message as Shift)) as Shift;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Shift() / Shift.new instead')
  static Shift create() => Shift._();
  static $pb.GeneratedMessage $_createMessage() => Shift._();
  @$core.override
  Shift createEmptyInstance() => Shift._();
  @$core.pragma('dart2js:noInline')
  static Shift getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Shift>(Shift.$_createMessage);
  static Shift? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get cashierId => $_getSZ(1);
  @$pb.TagNumber(2)
  set cashierId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCashierId() => $_has(1);
  @$pb.TagNumber(2)
  void clearCashierId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get cashierName => $_getSZ(2);
  @$pb.TagNumber(3)
  set cashierName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCashierName() => $_has(2);
  @$pb.TagNumber(3)
  void clearCashierName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get openedAt => $_getSZ(3);
  @$pb.TagNumber(4)
  set openedAt($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasOpenedAt() => $_has(3);
  @$pb.TagNumber(4)
  void clearOpenedAt() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get closedAt => $_getSZ(4);
  @$pb.TagNumber(5)
  set closedAt($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasClosedAt() => $_has(4);
  @$pb.TagNumber(5)
  void clearClosedAt() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get openingCash => $_getI64(5);
  @$pb.TagNumber(6)
  set openingCash($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasOpeningCash() => $_has(5);
  @$pb.TagNumber(6)
  void clearOpeningCash() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get closingCash => $_getI64(6);
  @$pb.TagNumber(7)
  set closingCash($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasClosingCash() => $_has(6);
  @$pb.TagNumber(7)
  void clearClosingCash() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get expectedCash => $_getI64(7);
  @$pb.TagNumber(8)
  set expectedCash($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasExpectedCash() => $_has(7);
  @$pb.TagNumber(8)
  void clearExpectedCash() => $_clearField(8);

  @$pb.TagNumber(9)
  $fixnum.Int64 get difference => $_getI64(8);
  @$pb.TagNumber(9)
  set difference($fixnum.Int64 value) => $_setInt64(8, value);
  @$pb.TagNumber(9)
  $core.bool hasDifference() => $_has(8);
  @$pb.TagNumber(9)
  void clearDifference() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get status => $_getSZ(9);
  @$pb.TagNumber(10)
  set status($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasStatus() => $_has(9);
  @$pb.TagNumber(10)
  void clearStatus() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get noteOpen => $_getSZ(10);
  @$pb.TagNumber(11)
  set noteOpen($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasNoteOpen() => $_has(10);
  @$pb.TagNumber(11)
  void clearNoteOpen() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get noteClose => $_getSZ(11);
  @$pb.TagNumber(12)
  set noteClose($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasNoteClose() => $_has(11);
  @$pb.TagNumber(12)
  void clearNoteClose() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.bool get hasClosingCash_13 => $_getBF(12);
  @$pb.TagNumber(13)
  set hasClosingCash_13($core.bool value) => $_setBool(12, value);
  @$pb.TagNumber(13)
  $core.bool hasHasClosingCash_13() => $_has(12);
  @$pb.TagNumber(13)
  void clearHasClosingCash_13() => $_clearField(13);
}

class ShiftSummary extends $pb.GeneratedMessage {
  factory ShiftSummary({
    $fixnum.Int64? openingCash,
    $fixnum.Int64? cashSalesTotal,
    $fixnum.Int64? nonCashSalesTotal,
    $fixnum.Int64? cashInTotal,
    $fixnum.Int64? cashOutTotal,
    $fixnum.Int64? cashRefundTotal,
    $fixnum.Int64? expectedCash,
    $fixnum.Int64? paidSalesCount,
  }) {
    final result = ShiftSummary._();
    if (openingCash != null) result.openingCash = openingCash;
    if (cashSalesTotal != null) result.cashSalesTotal = cashSalesTotal;
    if (nonCashSalesTotal != null) result.nonCashSalesTotal = nonCashSalesTotal;
    if (cashInTotal != null) result.cashInTotal = cashInTotal;
    if (cashOutTotal != null) result.cashOutTotal = cashOutTotal;
    if (cashRefundTotal != null) result.cashRefundTotal = cashRefundTotal;
    if (expectedCash != null) result.expectedCash = expectedCash;
    if (paidSalesCount != null) result.paidSalesCount = paidSalesCount;
    return result;
  }

  ShiftSummary._();

  factory ShiftSummary.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShiftSummary()..mergeFromBuffer(data, registry);
  factory ShiftSummary.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShiftSummary()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ShiftSummary',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ShiftSummary.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'openingCash')
    ..aInt64(2, _omitFieldNames ? '' : 'cashSalesTotal')
    ..aInt64(3, _omitFieldNames ? '' : 'nonCashSalesTotal')
    ..aInt64(4, _omitFieldNames ? '' : 'cashInTotal')
    ..aInt64(5, _omitFieldNames ? '' : 'cashOutTotal')
    ..aInt64(6, _omitFieldNames ? '' : 'cashRefundTotal')
    ..aInt64(7, _omitFieldNames ? '' : 'expectedCash')
    ..aInt64(8, _omitFieldNames ? '' : 'paidSalesCount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShiftSummary clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShiftSummary copyWith(void Function(ShiftSummary) updates) =>
      super.copyWith((message) => updates(message as ShiftSummary))
          as ShiftSummary;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ShiftSummary() / ShiftSummary.new instead')
  static ShiftSummary create() => ShiftSummary._();
  static $pb.GeneratedMessage $_createMessage() => ShiftSummary._();
  @$core.override
  ShiftSummary createEmptyInstance() => ShiftSummary._();
  @$core.pragma('dart2js:noInline')
  static ShiftSummary getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ShiftSummary>(
          ShiftSummary.$_createMessage);
  static ShiftSummary? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get openingCash => $_getI64(0);
  @$pb.TagNumber(1)
  set openingCash($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOpeningCash() => $_has(0);
  @$pb.TagNumber(1)
  void clearOpeningCash() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get cashSalesTotal => $_getI64(1);
  @$pb.TagNumber(2)
  set cashSalesTotal($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCashSalesTotal() => $_has(1);
  @$pb.TagNumber(2)
  void clearCashSalesTotal() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get nonCashSalesTotal => $_getI64(2);
  @$pb.TagNumber(3)
  set nonCashSalesTotal($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNonCashSalesTotal() => $_has(2);
  @$pb.TagNumber(3)
  void clearNonCashSalesTotal() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get cashInTotal => $_getI64(3);
  @$pb.TagNumber(4)
  set cashInTotal($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCashInTotal() => $_has(3);
  @$pb.TagNumber(4)
  void clearCashInTotal() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get cashOutTotal => $_getI64(4);
  @$pb.TagNumber(5)
  set cashOutTotal($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCashOutTotal() => $_has(4);
  @$pb.TagNumber(5)
  void clearCashOutTotal() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get cashRefundTotal => $_getI64(5);
  @$pb.TagNumber(6)
  set cashRefundTotal($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCashRefundTotal() => $_has(5);
  @$pb.TagNumber(6)
  void clearCashRefundTotal() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get expectedCash => $_getI64(6);
  @$pb.TagNumber(7)
  set expectedCash($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasExpectedCash() => $_has(6);
  @$pb.TagNumber(7)
  void clearExpectedCash() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get paidSalesCount => $_getI64(7);
  @$pb.TagNumber(8)
  set paidSalesCount($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasPaidSalesCount() => $_has(7);
  @$pb.TagNumber(8)
  void clearPaidSalesCount() => $_clearField(8);
}

class CashMovement extends $pb.GeneratedMessage {
  factory CashMovement({
    $core.String? id,
    $core.String? shiftId,
    $core.String? type,
    $fixnum.Int64? amount,
    $core.String? reason,
    $core.String? createdBy,
    $core.String? createdByName,
    $core.String? createdAt,
  }) {
    final result = CashMovement._();
    if (id != null) result.id = id;
    if (shiftId != null) result.shiftId = shiftId;
    if (type != null) result.type = type;
    if (amount != null) result.amount = amount;
    if (reason != null) result.reason = reason;
    if (createdBy != null) result.createdBy = createdBy;
    if (createdByName != null) result.createdByName = createdByName;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  CashMovement._();

  factory CashMovement.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CashMovement()..mergeFromBuffer(data, registry);
  factory CashMovement.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CashMovement()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CashMovement',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CashMovement.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'shiftId')
    ..aOS(3, _omitFieldNames ? '' : 'type')
    ..aInt64(4, _omitFieldNames ? '' : 'amount')
    ..aOS(5, _omitFieldNames ? '' : 'reason')
    ..aOS(6, _omitFieldNames ? '' : 'createdBy')
    ..aOS(7, _omitFieldNames ? '' : 'createdByName')
    ..aOS(8, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CashMovement clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CashMovement copyWith(void Function(CashMovement) updates) =>
      super.copyWith((message) => updates(message as CashMovement))
          as CashMovement;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CashMovement() / CashMovement.new instead')
  static CashMovement create() => CashMovement._();
  static $pb.GeneratedMessage $_createMessage() => CashMovement._();
  @$core.override
  CashMovement createEmptyInstance() => CashMovement._();
  @$core.pragma('dart2js:noInline')
  static CashMovement getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CashMovement>(
          CashMovement.$_createMessage);
  static CashMovement? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get shiftId => $_getSZ(1);
  @$pb.TagNumber(2)
  set shiftId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasShiftId() => $_has(1);
  @$pb.TagNumber(2)
  void clearShiftId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get type => $_getSZ(2);
  @$pb.TagNumber(3)
  set type($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasType() => $_has(2);
  @$pb.TagNumber(3)
  void clearType() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get amount => $_getI64(3);
  @$pb.TagNumber(4)
  set amount($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAmount() => $_has(3);
  @$pb.TagNumber(4)
  void clearAmount() => $_clearField(4);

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
  $core.String get createdByName => $_getSZ(6);
  @$pb.TagNumber(7)
  set createdByName($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCreatedByName() => $_has(6);
  @$pb.TagNumber(7)
  void clearCreatedByName() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get createdAt => $_getSZ(7);
  @$pb.TagNumber(8)
  set createdAt($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCreatedAt() => $_has(7);
  @$pb.TagNumber(8)
  void clearCreatedAt() => $_clearField(8);
}

class ShiftSaleItem extends $pb.GeneratedMessage {
  factory ShiftSaleItem({
    $core.String? id,
    $core.String? receiptNo,
    $core.String? occurredAt,
    $0.PaymentMethod? paymentMethod,
    $fixnum.Int64? total,
    $core.String? status,
    $fixnum.Int64? refundAmount,
    $core.String? refundMethod,
  }) {
    final result = ShiftSaleItem._();
    if (id != null) result.id = id;
    if (receiptNo != null) result.receiptNo = receiptNo;
    if (occurredAt != null) result.occurredAt = occurredAt;
    if (paymentMethod != null) result.paymentMethod = paymentMethod;
    if (total != null) result.total = total;
    if (status != null) result.status = status;
    if (refundAmount != null) result.refundAmount = refundAmount;
    if (refundMethod != null) result.refundMethod = refundMethod;
    return result;
  }

  ShiftSaleItem._();

  factory ShiftSaleItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShiftSaleItem()..mergeFromBuffer(data, registry);
  factory ShiftSaleItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShiftSaleItem()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ShiftSaleItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ShiftSaleItem.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'receiptNo')
    ..aOS(3, _omitFieldNames ? '' : 'occurredAt')
    ..aE<$0.PaymentMethod>(4, _omitFieldNames ? '' : 'paymentMethod',
        enumValues: $0.PaymentMethod.values)
    ..aInt64(5, _omitFieldNames ? '' : 'total')
    ..aOS(6, _omitFieldNames ? '' : 'status')
    ..aInt64(7, _omitFieldNames ? '' : 'refundAmount')
    ..aOS(8, _omitFieldNames ? '' : 'refundMethod')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShiftSaleItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShiftSaleItem copyWith(void Function(ShiftSaleItem) updates) =>
      super.copyWith((message) => updates(message as ShiftSaleItem))
          as ShiftSaleItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ShiftSaleItem() / ShiftSaleItem.new instead')
  static ShiftSaleItem create() => ShiftSaleItem._();
  static $pb.GeneratedMessage $_createMessage() => ShiftSaleItem._();
  @$core.override
  ShiftSaleItem createEmptyInstance() => ShiftSaleItem._();
  @$core.pragma('dart2js:noInline')
  static ShiftSaleItem getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ShiftSaleItem>(
          ShiftSaleItem.$_createMessage);
  static ShiftSaleItem? _defaultInstance;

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
  $core.String get occurredAt => $_getSZ(2);
  @$pb.TagNumber(3)
  set occurredAt($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOccurredAt() => $_has(2);
  @$pb.TagNumber(3)
  void clearOccurredAt() => $_clearField(3);

  @$pb.TagNumber(4)
  $0.PaymentMethod get paymentMethod => $_getN(3);
  @$pb.TagNumber(4)
  set paymentMethod($0.PaymentMethod value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasPaymentMethod() => $_has(3);
  @$pb.TagNumber(4)
  void clearPaymentMethod() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get total => $_getI64(4);
  @$pb.TagNumber(5)
  set total($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTotal() => $_has(4);
  @$pb.TagNumber(5)
  void clearTotal() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get status => $_getSZ(5);
  @$pb.TagNumber(6)
  set status($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasStatus() => $_has(5);
  @$pb.TagNumber(6)
  void clearStatus() => $_clearField(6);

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

class OpenShiftRequest extends $pb.GeneratedMessage {
  factory OpenShiftRequest({
    $fixnum.Int64? openingCash,
    $core.String? note,
  }) {
    final result = OpenShiftRequest._();
    if (openingCash != null) result.openingCash = openingCash;
    if (note != null) result.note = note;
    return result;
  }

  OpenShiftRequest._();

  factory OpenShiftRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenShiftRequest()..mergeFromBuffer(data, registry);
  factory OpenShiftRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenShiftRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpenShiftRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: OpenShiftRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'openingCash')
    ..aOS(2, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenShiftRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenShiftRequest copyWith(void Function(OpenShiftRequest) updates) =>
      super.copyWith((message) => updates(message as OpenShiftRequest))
          as OpenShiftRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpenShiftRequest() / OpenShiftRequest.new instead')
  static OpenShiftRequest create() => OpenShiftRequest._();
  static $pb.GeneratedMessage $_createMessage() => OpenShiftRequest._();
  @$core.override
  OpenShiftRequest createEmptyInstance() => OpenShiftRequest._();
  @$core.pragma('dart2js:noInline')
  static OpenShiftRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OpenShiftRequest>(
          OpenShiftRequest.$_createMessage);
  static OpenShiftRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get openingCash => $_getI64(0);
  @$pb.TagNumber(1)
  set openingCash($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOpeningCash() => $_has(0);
  @$pb.TagNumber(1)
  void clearOpeningCash() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get note => $_getSZ(1);
  @$pb.TagNumber(2)
  set note($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNote() => $_has(1);
  @$pb.TagNumber(2)
  void clearNote() => $_clearField(2);
}

class OpenShiftResponse extends $pb.GeneratedMessage {
  factory OpenShiftResponse({
    Shift? shift,
    ShiftSummary? summary,
  }) {
    final result = OpenShiftResponse._();
    if (shift != null) result.shift = shift;
    if (summary != null) result.summary = summary;
    return result;
  }

  OpenShiftResponse._();

  factory OpenShiftResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenShiftResponse()..mergeFromBuffer(data, registry);
  factory OpenShiftResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OpenShiftResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OpenShiftResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: OpenShiftResponse.$_createMessage)
    ..aOM<Shift>(1, _omitFieldNames ? '' : 'shift',
        subBuilder: Shift.$_createMessage)
    ..aOM<ShiftSummary>(2, _omitFieldNames ? '' : 'summary',
        subBuilder: ShiftSummary.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenShiftResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OpenShiftResponse copyWith(void Function(OpenShiftResponse) updates) =>
      super.copyWith((message) => updates(message as OpenShiftResponse))
          as OpenShiftResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use OpenShiftResponse() / OpenShiftResponse.new instead')
  static OpenShiftResponse create() => OpenShiftResponse._();
  static $pb.GeneratedMessage $_createMessage() => OpenShiftResponse._();
  @$core.override
  OpenShiftResponse createEmptyInstance() => OpenShiftResponse._();
  @$core.pragma('dart2js:noInline')
  static OpenShiftResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OpenShiftResponse>(
          OpenShiftResponse.$_createMessage);
  static OpenShiftResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Shift get shift => $_getN(0);
  @$pb.TagNumber(1)
  set shift(Shift value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasShift() => $_has(0);
  @$pb.TagNumber(1)
  void clearShift() => $_clearField(1);
  @$pb.TagNumber(1)
  Shift ensureShift() => $_ensure(0);

  @$pb.TagNumber(2)
  ShiftSummary get summary => $_getN(1);
  @$pb.TagNumber(2)
  set summary(ShiftSummary value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSummary() => $_has(1);
  @$pb.TagNumber(2)
  void clearSummary() => $_clearField(2);
  @$pb.TagNumber(2)
  ShiftSummary ensureSummary() => $_ensure(1);
}

class GetCurrentShiftRequest extends $pb.GeneratedMessage {
  factory GetCurrentShiftRequest() => GetCurrentShiftRequest._();

  GetCurrentShiftRequest._();

  factory GetCurrentShiftRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetCurrentShiftRequest()..mergeFromBuffer(data, registry);
  factory GetCurrentShiftRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetCurrentShiftRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetCurrentShiftRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetCurrentShiftRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetCurrentShiftRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetCurrentShiftRequest copyWith(
          void Function(GetCurrentShiftRequest) updates) =>
      super.copyWith((message) => updates(message as GetCurrentShiftRequest))
          as GetCurrentShiftRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetCurrentShiftRequest() / GetCurrentShiftRequest.new instead')
  static GetCurrentShiftRequest create() => GetCurrentShiftRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetCurrentShiftRequest._();
  @$core.override
  GetCurrentShiftRequest createEmptyInstance() => GetCurrentShiftRequest._();
  @$core.pragma('dart2js:noInline')
  static GetCurrentShiftRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetCurrentShiftRequest>(
          GetCurrentShiftRequest.$_createMessage);
  static GetCurrentShiftRequest? _defaultInstance;
}

class GetCurrentShiftResponse extends $pb.GeneratedMessage {
  factory GetCurrentShiftResponse({
    $core.bool? hasOpenShift,
    Shift? shift,
    ShiftSummary? summary,
  }) {
    final result = GetCurrentShiftResponse._();
    if (hasOpenShift != null) result.hasOpenShift = hasOpenShift;
    if (shift != null) result.shift = shift;
    if (summary != null) result.summary = summary;
    return result;
  }

  GetCurrentShiftResponse._();

  factory GetCurrentShiftResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetCurrentShiftResponse()..mergeFromBuffer(data, registry);
  factory GetCurrentShiftResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetCurrentShiftResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetCurrentShiftResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetCurrentShiftResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'hasOpenShift')
    ..aOM<Shift>(2, _omitFieldNames ? '' : 'shift',
        subBuilder: Shift.$_createMessage)
    ..aOM<ShiftSummary>(3, _omitFieldNames ? '' : 'summary',
        subBuilder: ShiftSummary.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetCurrentShiftResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetCurrentShiftResponse copyWith(
          void Function(GetCurrentShiftResponse) updates) =>
      super.copyWith((message) => updates(message as GetCurrentShiftResponse))
          as GetCurrentShiftResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetCurrentShiftResponse() / GetCurrentShiftResponse.new instead')
  static GetCurrentShiftResponse create() => GetCurrentShiftResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetCurrentShiftResponse._();
  @$core.override
  GetCurrentShiftResponse createEmptyInstance() => GetCurrentShiftResponse._();
  @$core.pragma('dart2js:noInline')
  static GetCurrentShiftResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetCurrentShiftResponse>(
          GetCurrentShiftResponse.$_createMessage);
  static GetCurrentShiftResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get hasOpenShift => $_getBF(0);
  @$pb.TagNumber(1)
  set hasOpenShift($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasHasOpenShift() => $_has(0);
  @$pb.TagNumber(1)
  void clearHasOpenShift() => $_clearField(1);

  @$pb.TagNumber(2)
  Shift get shift => $_getN(1);
  @$pb.TagNumber(2)
  set shift(Shift value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasShift() => $_has(1);
  @$pb.TagNumber(2)
  void clearShift() => $_clearField(2);
  @$pb.TagNumber(2)
  Shift ensureShift() => $_ensure(1);

  @$pb.TagNumber(3)
  ShiftSummary get summary => $_getN(2);
  @$pb.TagNumber(3)
  set summary(ShiftSummary value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasSummary() => $_has(2);
  @$pb.TagNumber(3)
  void clearSummary() => $_clearField(3);
  @$pb.TagNumber(3)
  ShiftSummary ensureSummary() => $_ensure(2);
}

class CloseShiftRequest extends $pb.GeneratedMessage {
  factory CloseShiftRequest({
    $core.String? shiftId,
    $fixnum.Int64? closingCash,
    $core.String? note,
  }) {
    final result = CloseShiftRequest._();
    if (shiftId != null) result.shiftId = shiftId;
    if (closingCash != null) result.closingCash = closingCash;
    if (note != null) result.note = note;
    return result;
  }

  CloseShiftRequest._();

  factory CloseShiftRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CloseShiftRequest()..mergeFromBuffer(data, registry);
  factory CloseShiftRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CloseShiftRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CloseShiftRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CloseShiftRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'shiftId')
    ..aInt64(2, _omitFieldNames ? '' : 'closingCash')
    ..aOS(3, _omitFieldNames ? '' : 'note')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseShiftRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseShiftRequest copyWith(void Function(CloseShiftRequest) updates) =>
      super.copyWith((message) => updates(message as CloseShiftRequest))
          as CloseShiftRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CloseShiftRequest() / CloseShiftRequest.new instead')
  static CloseShiftRequest create() => CloseShiftRequest._();
  static $pb.GeneratedMessage $_createMessage() => CloseShiftRequest._();
  @$core.override
  CloseShiftRequest createEmptyInstance() => CloseShiftRequest._();
  @$core.pragma('dart2js:noInline')
  static CloseShiftRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CloseShiftRequest>(
          CloseShiftRequest.$_createMessage);
  static CloseShiftRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get shiftId => $_getSZ(0);
  @$pb.TagNumber(1)
  set shiftId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasShiftId() => $_has(0);
  @$pb.TagNumber(1)
  void clearShiftId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get closingCash => $_getI64(1);
  @$pb.TagNumber(2)
  set closingCash($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasClosingCash() => $_has(1);
  @$pb.TagNumber(2)
  void clearClosingCash() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get note => $_getSZ(2);
  @$pb.TagNumber(3)
  set note($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNote() => $_has(2);
  @$pb.TagNumber(3)
  void clearNote() => $_clearField(3);
}

class CloseShiftResponse extends $pb.GeneratedMessage {
  factory CloseShiftResponse({
    Shift? shift,
    ShiftSummary? summary,
  }) {
    final result = CloseShiftResponse._();
    if (shift != null) result.shift = shift;
    if (summary != null) result.summary = summary;
    return result;
  }

  CloseShiftResponse._();

  factory CloseShiftResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CloseShiftResponse()..mergeFromBuffer(data, registry);
  factory CloseShiftResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CloseShiftResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CloseShiftResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CloseShiftResponse.$_createMessage)
    ..aOM<Shift>(1, _omitFieldNames ? '' : 'shift',
        subBuilder: Shift.$_createMessage)
    ..aOM<ShiftSummary>(2, _omitFieldNames ? '' : 'summary',
        subBuilder: ShiftSummary.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseShiftResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseShiftResponse copyWith(void Function(CloseShiftResponse) updates) =>
      super.copyWith((message) => updates(message as CloseShiftResponse))
          as CloseShiftResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CloseShiftResponse() / CloseShiftResponse.new instead')
  static CloseShiftResponse create() => CloseShiftResponse._();
  static $pb.GeneratedMessage $_createMessage() => CloseShiftResponse._();
  @$core.override
  CloseShiftResponse createEmptyInstance() => CloseShiftResponse._();
  @$core.pragma('dart2js:noInline')
  static CloseShiftResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CloseShiftResponse>(
          CloseShiftResponse.$_createMessage);
  static CloseShiftResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Shift get shift => $_getN(0);
  @$pb.TagNumber(1)
  set shift(Shift value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasShift() => $_has(0);
  @$pb.TagNumber(1)
  void clearShift() => $_clearField(1);
  @$pb.TagNumber(1)
  Shift ensureShift() => $_ensure(0);

  @$pb.TagNumber(2)
  ShiftSummary get summary => $_getN(1);
  @$pb.TagNumber(2)
  set summary(ShiftSummary value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSummary() => $_has(1);
  @$pb.TagNumber(2)
  void clearSummary() => $_clearField(2);
  @$pb.TagNumber(2)
  ShiftSummary ensureSummary() => $_ensure(1);
}

class CreateCashMovementRequest extends $pb.GeneratedMessage {
  factory CreateCashMovementRequest({
    $core.String? shiftId,
    $core.String? type,
    $fixnum.Int64? amount,
    $core.String? reason,
  }) {
    final result = CreateCashMovementRequest._();
    if (shiftId != null) result.shiftId = shiftId;
    if (type != null) result.type = type;
    if (amount != null) result.amount = amount;
    if (reason != null) result.reason = reason;
    return result;
  }

  CreateCashMovementRequest._();

  factory CreateCashMovementRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateCashMovementRequest()..mergeFromBuffer(data, registry);
  factory CreateCashMovementRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateCashMovementRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateCashMovementRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateCashMovementRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'shiftId')
    ..aOS(2, _omitFieldNames ? '' : 'type')
    ..aInt64(3, _omitFieldNames ? '' : 'amount')
    ..aOS(4, _omitFieldNames ? '' : 'reason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateCashMovementRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateCashMovementRequest copyWith(
          void Function(CreateCashMovementRequest) updates) =>
      super.copyWith((message) => updates(message as CreateCashMovementRequest))
          as CreateCashMovementRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateCashMovementRequest() / CreateCashMovementRequest.new instead')
  static CreateCashMovementRequest create() => CreateCashMovementRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateCashMovementRequest._();
  @$core.override
  CreateCashMovementRequest createEmptyInstance() =>
      CreateCashMovementRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateCashMovementRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateCashMovementRequest>(
          CreateCashMovementRequest.$_createMessage);
  static CreateCashMovementRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get shiftId => $_getSZ(0);
  @$pb.TagNumber(1)
  set shiftId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasShiftId() => $_has(0);
  @$pb.TagNumber(1)
  void clearShiftId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get type => $_getSZ(1);
  @$pb.TagNumber(2)
  set type($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasType() => $_has(1);
  @$pb.TagNumber(2)
  void clearType() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get amount => $_getI64(2);
  @$pb.TagNumber(3)
  set amount($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAmount() => $_has(2);
  @$pb.TagNumber(3)
  void clearAmount() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get reason => $_getSZ(3);
  @$pb.TagNumber(4)
  set reason($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasReason() => $_has(3);
  @$pb.TagNumber(4)
  void clearReason() => $_clearField(4);
}

class CreateCashMovementResponse extends $pb.GeneratedMessage {
  factory CreateCashMovementResponse({
    CashMovement? movement,
    ShiftSummary? summary,
  }) {
    final result = CreateCashMovementResponse._();
    if (movement != null) result.movement = movement;
    if (summary != null) result.summary = summary;
    return result;
  }

  CreateCashMovementResponse._();

  factory CreateCashMovementResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateCashMovementResponse()..mergeFromBuffer(data, registry);
  factory CreateCashMovementResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateCashMovementResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateCashMovementResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: CreateCashMovementResponse.$_createMessage)
    ..aOM<CashMovement>(1, _omitFieldNames ? '' : 'movement',
        subBuilder: CashMovement.$_createMessage)
    ..aOM<ShiftSummary>(2, _omitFieldNames ? '' : 'summary',
        subBuilder: ShiftSummary.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateCashMovementResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateCashMovementResponse copyWith(
          void Function(CreateCashMovementResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CreateCashMovementResponse))
          as CreateCashMovementResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CreateCashMovementResponse() / CreateCashMovementResponse.new instead')
  static CreateCashMovementResponse create() => CreateCashMovementResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      CreateCashMovementResponse._();
  @$core.override
  CreateCashMovementResponse createEmptyInstance() =>
      CreateCashMovementResponse._();
  @$core.pragma('dart2js:noInline')
  static CreateCashMovementResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateCashMovementResponse>(
          CreateCashMovementResponse.$_createMessage);
  static CreateCashMovementResponse? _defaultInstance;

  @$pb.TagNumber(1)
  CashMovement get movement => $_getN(0);
  @$pb.TagNumber(1)
  set movement(CashMovement value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMovement() => $_has(0);
  @$pb.TagNumber(1)
  void clearMovement() => $_clearField(1);
  @$pb.TagNumber(1)
  CashMovement ensureMovement() => $_ensure(0);

  @$pb.TagNumber(2)
  ShiftSummary get summary => $_getN(1);
  @$pb.TagNumber(2)
  set summary(ShiftSummary value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSummary() => $_has(1);
  @$pb.TagNumber(2)
  void clearSummary() => $_clearField(2);
  @$pb.TagNumber(2)
  ShiftSummary ensureSummary() => $_ensure(1);
}

class ListShiftsRequest extends $pb.GeneratedMessage {
  factory ListShiftsRequest({
    $core.String? from,
    $core.String? to,
    $core.String? cashierId,
    $core.String? status,
    $core.int? limit,
  }) {
    final result = ListShiftsRequest._();
    if (from != null) result.from = from;
    if (to != null) result.to = to;
    if (cashierId != null) result.cashierId = cashierId;
    if (status != null) result.status = status;
    if (limit != null) result.limit = limit;
    return result;
  }

  ListShiftsRequest._();

  factory ListShiftsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListShiftsRequest()..mergeFromBuffer(data, registry);
  factory ListShiftsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListShiftsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListShiftsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListShiftsRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'from')
    ..aOS(2, _omitFieldNames ? '' : 'to')
    ..aOS(3, _omitFieldNames ? '' : 'cashierId')
    ..aOS(4, _omitFieldNames ? '' : 'status')
    ..aI(5, _omitFieldNames ? '' : 'limit')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListShiftsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListShiftsRequest copyWith(void Function(ListShiftsRequest) updates) =>
      super.copyWith((message) => updates(message as ListShiftsRequest))
          as ListShiftsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListShiftsRequest() / ListShiftsRequest.new instead')
  static ListShiftsRequest create() => ListShiftsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListShiftsRequest._();
  @$core.override
  ListShiftsRequest createEmptyInstance() => ListShiftsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListShiftsRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ListShiftsRequest>(
          ListShiftsRequest.$_createMessage);
  static ListShiftsRequest? _defaultInstance;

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
  $core.String get status => $_getSZ(3);
  @$pb.TagNumber(4)
  set status($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasStatus() => $_has(3);
  @$pb.TagNumber(4)
  void clearStatus() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get limit => $_getIZ(4);
  @$pb.TagNumber(5)
  set limit($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasLimit() => $_has(4);
  @$pb.TagNumber(5)
  void clearLimit() => $_clearField(5);
}

class ListShiftsResponse extends $pb.GeneratedMessage {
  factory ListShiftsResponse({
    $core.Iterable<Shift>? shifts,
  }) {
    final result = ListShiftsResponse._();
    if (shifts != null) result.shifts.addAll(shifts);
    return result;
  }

  ListShiftsResponse._();

  factory ListShiftsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListShiftsResponse()..mergeFromBuffer(data, registry);
  factory ListShiftsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListShiftsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListShiftsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: ListShiftsResponse.$_createMessage)
    ..pPM<Shift>(1, _omitFieldNames ? '' : 'shifts',
        subBuilder: Shift.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListShiftsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListShiftsResponse copyWith(void Function(ListShiftsResponse) updates) =>
      super.copyWith((message) => updates(message as ListShiftsResponse))
          as ListShiftsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListShiftsResponse() / ListShiftsResponse.new instead')
  static ListShiftsResponse create() => ListShiftsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListShiftsResponse._();
  @$core.override
  ListShiftsResponse createEmptyInstance() => ListShiftsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListShiftsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListShiftsResponse>(
          ListShiftsResponse.$_createMessage);
  static ListShiftsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Shift> get shifts => $_getList(0);
}

class GetShiftDetailRequest extends $pb.GeneratedMessage {
  factory GetShiftDetailRequest({
    $core.String? shiftId,
  }) {
    final result = GetShiftDetailRequest._();
    if (shiftId != null) result.shiftId = shiftId;
    return result;
  }

  GetShiftDetailRequest._();

  factory GetShiftDetailRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetShiftDetailRequest()..mergeFromBuffer(data, registry);
  factory GetShiftDetailRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetShiftDetailRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetShiftDetailRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetShiftDetailRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'shiftId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetShiftDetailRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetShiftDetailRequest copyWith(
          void Function(GetShiftDetailRequest) updates) =>
      super.copyWith((message) => updates(message as GetShiftDetailRequest))
          as GetShiftDetailRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetShiftDetailRequest() / GetShiftDetailRequest.new instead')
  static GetShiftDetailRequest create() => GetShiftDetailRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetShiftDetailRequest._();
  @$core.override
  GetShiftDetailRequest createEmptyInstance() => GetShiftDetailRequest._();
  @$core.pragma('dart2js:noInline')
  static GetShiftDetailRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetShiftDetailRequest>(
          GetShiftDetailRequest.$_createMessage);
  static GetShiftDetailRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get shiftId => $_getSZ(0);
  @$pb.TagNumber(1)
  set shiftId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasShiftId() => $_has(0);
  @$pb.TagNumber(1)
  void clearShiftId() => $_clearField(1);
}

class GetShiftDetailResponse extends $pb.GeneratedMessage {
  factory GetShiftDetailResponse({
    Shift? shift,
    ShiftSummary? summary,
    $core.Iterable<CashMovement>? movements,
    $core.Iterable<ShiftSaleItem>? sales,
  }) {
    final result = GetShiftDetailResponse._();
    if (shift != null) result.shift = shift;
    if (summary != null) result.summary = summary;
    if (movements != null) result.movements.addAll(movements);
    if (sales != null) result.sales.addAll(sales);
    return result;
  }

  GetShiftDetailResponse._();

  factory GetShiftDetailResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetShiftDetailResponse()..mergeFromBuffer(data, registry);
  factory GetShiftDetailResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetShiftDetailResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetShiftDetailResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pos.v1'),
      createEmptyInstance: GetShiftDetailResponse.$_createMessage)
    ..aOM<Shift>(1, _omitFieldNames ? '' : 'shift',
        subBuilder: Shift.$_createMessage)
    ..aOM<ShiftSummary>(2, _omitFieldNames ? '' : 'summary',
        subBuilder: ShiftSummary.$_createMessage)
    ..pPM<CashMovement>(3, _omitFieldNames ? '' : 'movements',
        subBuilder: CashMovement.$_createMessage)
    ..pPM<ShiftSaleItem>(4, _omitFieldNames ? '' : 'sales',
        subBuilder: ShiftSaleItem.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetShiftDetailResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetShiftDetailResponse copyWith(
          void Function(GetShiftDetailResponse) updates) =>
      super.copyWith((message) => updates(message as GetShiftDetailResponse))
          as GetShiftDetailResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetShiftDetailResponse() / GetShiftDetailResponse.new instead')
  static GetShiftDetailResponse create() => GetShiftDetailResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetShiftDetailResponse._();
  @$core.override
  GetShiftDetailResponse createEmptyInstance() => GetShiftDetailResponse._();
  @$core.pragma('dart2js:noInline')
  static GetShiftDetailResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetShiftDetailResponse>(
          GetShiftDetailResponse.$_createMessage);
  static GetShiftDetailResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Shift get shift => $_getN(0);
  @$pb.TagNumber(1)
  set shift(Shift value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasShift() => $_has(0);
  @$pb.TagNumber(1)
  void clearShift() => $_clearField(1);
  @$pb.TagNumber(1)
  Shift ensureShift() => $_ensure(0);

  @$pb.TagNumber(2)
  ShiftSummary get summary => $_getN(1);
  @$pb.TagNumber(2)
  set summary(ShiftSummary value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSummary() => $_has(1);
  @$pb.TagNumber(2)
  void clearSummary() => $_clearField(2);
  @$pb.TagNumber(2)
  ShiftSummary ensureSummary() => $_ensure(1);

  @$pb.TagNumber(3)
  $pb.PbList<CashMovement> get movements => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<ShiftSaleItem> get sales => $_getList(3);
}

class ShiftServiceApi {
  final $pb.RpcClient _client;

  ShiftServiceApi(this._client);

  $async.Future<OpenShiftResponse> openShift(
          $pb.ClientContext? ctx, OpenShiftRequest request) =>
      _client.invoke<OpenShiftResponse>(
          ctx, 'ShiftService', 'OpenShift', request, OpenShiftResponse());
  $async.Future<GetCurrentShiftResponse> getCurrentShift(
          $pb.ClientContext? ctx, GetCurrentShiftRequest request) =>
      _client.invoke<GetCurrentShiftResponse>(ctx, 'ShiftService',
          'GetCurrentShift', request, GetCurrentShiftResponse());
  $async.Future<CloseShiftResponse> closeShift(
          $pb.ClientContext? ctx, CloseShiftRequest request) =>
      _client.invoke<CloseShiftResponse>(
          ctx, 'ShiftService', 'CloseShift', request, CloseShiftResponse());
  $async.Future<CreateCashMovementResponse> createCashMovement(
          $pb.ClientContext? ctx, CreateCashMovementRequest request) =>
      _client.invoke<CreateCashMovementResponse>(ctx, 'ShiftService',
          'CreateCashMovement', request, CreateCashMovementResponse());
  $async.Future<ListShiftsResponse> listShifts(
          $pb.ClientContext? ctx, ListShiftsRequest request) =>
      _client.invoke<ListShiftsResponse>(
          ctx, 'ShiftService', 'ListShifts', request, ListShiftsResponse());
  $async.Future<GetShiftDetailResponse> getShiftDetail(
          $pb.ClientContext? ctx, GetShiftDetailRequest request) =>
      _client.invoke<GetShiftDetailResponse>(ctx, 'ShiftService',
          'GetShiftDetail', request, GetShiftDetailResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
