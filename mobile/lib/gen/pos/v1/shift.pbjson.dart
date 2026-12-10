// This is a generated file - do not edit.
//
// Generated from pos/v1/shift.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use shiftDescriptor instead')
const Shift$json = {
  '1': 'Shift',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'cashier_id', '3': 2, '4': 1, '5': 9, '10': 'cashierId'},
    {'1': 'cashier_name', '3': 3, '4': 1, '5': 9, '10': 'cashierName'},
    {'1': 'opened_at', '3': 4, '4': 1, '5': 9, '10': 'openedAt'},
    {'1': 'closed_at', '3': 5, '4': 1, '5': 9, '10': 'closedAt'},
    {'1': 'opening_cash', '3': 6, '4': 1, '5': 3, '10': 'openingCash'},
    {'1': 'closing_cash', '3': 7, '4': 1, '5': 3, '10': 'closingCash'},
    {'1': 'expected_cash', '3': 8, '4': 1, '5': 3, '10': 'expectedCash'},
    {'1': 'difference', '3': 9, '4': 1, '5': 3, '10': 'difference'},
    {'1': 'status', '3': 10, '4': 1, '5': 9, '10': 'status'},
    {'1': 'note_open', '3': 11, '4': 1, '5': 9, '10': 'noteOpen'},
    {'1': 'note_close', '3': 12, '4': 1, '5': 9, '10': 'noteClose'},
    {'1': 'has_closing_cash', '3': 13, '4': 1, '5': 8, '10': 'hasClosingCash'},
  ],
};

/// Descriptor for `Shift`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List shiftDescriptor = $convert.base64Decode(
    'CgVTaGlmdBIOCgJpZBgBIAEoCVICaWQSHQoKY2FzaGllcl9pZBgCIAEoCVIJY2FzaGllcklkEi'
    'EKDGNhc2hpZXJfbmFtZRgDIAEoCVILY2FzaGllck5hbWUSGwoJb3BlbmVkX2F0GAQgASgJUghv'
    'cGVuZWRBdBIbCgljbG9zZWRfYXQYBSABKAlSCGNsb3NlZEF0EiEKDG9wZW5pbmdfY2FzaBgGIA'
    'EoA1ILb3BlbmluZ0Nhc2gSIQoMY2xvc2luZ19jYXNoGAcgASgDUgtjbG9zaW5nQ2FzaBIjCg1l'
    'eHBlY3RlZF9jYXNoGAggASgDUgxleHBlY3RlZENhc2gSHgoKZGlmZmVyZW5jZRgJIAEoA1IKZG'
    'lmZmVyZW5jZRIWCgZzdGF0dXMYCiABKAlSBnN0YXR1cxIbCglub3RlX29wZW4YCyABKAlSCG5v'
    'dGVPcGVuEh0KCm5vdGVfY2xvc2UYDCABKAlSCW5vdGVDbG9zZRIoChBoYXNfY2xvc2luZ19jYX'
    'NoGA0gASgIUg5oYXNDbG9zaW5nQ2FzaA==');

@$core.Deprecated('Use shiftSummaryDescriptor instead')
const ShiftSummary$json = {
  '1': 'ShiftSummary',
  '2': [
    {'1': 'opening_cash', '3': 1, '4': 1, '5': 3, '10': 'openingCash'},
    {'1': 'cash_sales_total', '3': 2, '4': 1, '5': 3, '10': 'cashSalesTotal'},
    {
      '1': 'non_cash_sales_total',
      '3': 3,
      '4': 1,
      '5': 3,
      '10': 'nonCashSalesTotal'
    },
    {'1': 'cash_in_total', '3': 4, '4': 1, '5': 3, '10': 'cashInTotal'},
    {'1': 'cash_out_total', '3': 5, '4': 1, '5': 3, '10': 'cashOutTotal'},
    {'1': 'cash_refund_total', '3': 6, '4': 1, '5': 3, '10': 'cashRefundTotal'},
    {'1': 'expected_cash', '3': 7, '4': 1, '5': 3, '10': 'expectedCash'},
    {'1': 'paid_sales_count', '3': 8, '4': 1, '5': 3, '10': 'paidSalesCount'},
  ],
};

/// Descriptor for `ShiftSummary`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List shiftSummaryDescriptor = $convert.base64Decode(
    'CgxTaGlmdFN1bW1hcnkSIQoMb3BlbmluZ19jYXNoGAEgASgDUgtvcGVuaW5nQ2FzaBIoChBjYX'
    'NoX3NhbGVzX3RvdGFsGAIgASgDUg5jYXNoU2FsZXNUb3RhbBIvChRub25fY2FzaF9zYWxlc190'
    'b3RhbBgDIAEoA1IRbm9uQ2FzaFNhbGVzVG90YWwSIgoNY2FzaF9pbl90b3RhbBgEIAEoA1ILY2'
    'FzaEluVG90YWwSJAoOY2FzaF9vdXRfdG90YWwYBSABKANSDGNhc2hPdXRUb3RhbBIqChFjYXNo'
    'X3JlZnVuZF90b3RhbBgGIAEoA1IPY2FzaFJlZnVuZFRvdGFsEiMKDWV4cGVjdGVkX2Nhc2gYBy'
    'ABKANSDGV4cGVjdGVkQ2FzaBIoChBwYWlkX3NhbGVzX2NvdW50GAggASgDUg5wYWlkU2FsZXND'
    'b3VudA==');

@$core.Deprecated('Use cashMovementDescriptor instead')
const CashMovement$json = {
  '1': 'CashMovement',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'shift_id', '3': 2, '4': 1, '5': 9, '10': 'shiftId'},
    {'1': 'type', '3': 3, '4': 1, '5': 9, '10': 'type'},
    {'1': 'amount', '3': 4, '4': 1, '5': 3, '10': 'amount'},
    {'1': 'reason', '3': 5, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'created_by', '3': 6, '4': 1, '5': 9, '10': 'createdBy'},
    {'1': 'created_by_name', '3': 7, '4': 1, '5': 9, '10': 'createdByName'},
    {'1': 'created_at', '3': 8, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `CashMovement`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cashMovementDescriptor = $convert.base64Decode(
    'CgxDYXNoTW92ZW1lbnQSDgoCaWQYASABKAlSAmlkEhkKCHNoaWZ0X2lkGAIgASgJUgdzaGlmdE'
    'lkEhIKBHR5cGUYAyABKAlSBHR5cGUSFgoGYW1vdW50GAQgASgDUgZhbW91bnQSFgoGcmVhc29u'
    'GAUgASgJUgZyZWFzb24SHQoKY3JlYXRlZF9ieRgGIAEoCVIJY3JlYXRlZEJ5EiYKD2NyZWF0ZW'
    'RfYnlfbmFtZRgHIAEoCVINY3JlYXRlZEJ5TmFtZRIdCgpjcmVhdGVkX2F0GAggASgJUgljcmVh'
    'dGVkQXQ=');

@$core.Deprecated('Use shiftSaleItemDescriptor instead')
const ShiftSaleItem$json = {
  '1': 'ShiftSaleItem',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'receipt_no', '3': 2, '4': 1, '5': 9, '10': 'receiptNo'},
    {'1': 'occurred_at', '3': 3, '4': 1, '5': 9, '10': 'occurredAt'},
    {
      '1': 'payment_method',
      '3': 4,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.PaymentMethod',
      '10': 'paymentMethod'
    },
    {'1': 'total', '3': 5, '4': 1, '5': 3, '10': 'total'},
    {'1': 'status', '3': 6, '4': 1, '5': 9, '10': 'status'},
    {'1': 'refund_amount', '3': 7, '4': 1, '5': 3, '10': 'refundAmount'},
    {'1': 'refund_method', '3': 8, '4': 1, '5': 9, '10': 'refundMethod'},
  ],
};

/// Descriptor for `ShiftSaleItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List shiftSaleItemDescriptor = $convert.base64Decode(
    'Cg1TaGlmdFNhbGVJdGVtEg4KAmlkGAEgASgJUgJpZBIdCgpyZWNlaXB0X25vGAIgASgJUglyZW'
    'NlaXB0Tm8SHwoLb2NjdXJyZWRfYXQYAyABKAlSCm9jY3VycmVkQXQSPAoOcGF5bWVudF9tZXRo'
    'b2QYBCABKA4yFS5wb3MudjEuUGF5bWVudE1ldGhvZFINcGF5bWVudE1ldGhvZBIUCgV0b3RhbB'
    'gFIAEoA1IFdG90YWwSFgoGc3RhdHVzGAYgASgJUgZzdGF0dXMSIwoNcmVmdW5kX2Ftb3VudBgH'
    'IAEoA1IMcmVmdW5kQW1vdW50EiMKDXJlZnVuZF9tZXRob2QYCCABKAlSDHJlZnVuZE1ldGhvZA'
    '==');

@$core.Deprecated('Use openShiftRequestDescriptor instead')
const OpenShiftRequest$json = {
  '1': 'OpenShiftRequest',
  '2': [
    {'1': 'opening_cash', '3': 1, '4': 1, '5': 3, '10': 'openingCash'},
    {'1': 'note', '3': 2, '4': 1, '5': 9, '10': 'note'},
  ],
};

/// Descriptor for `OpenShiftRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List openShiftRequestDescriptor = $convert.base64Decode(
    'ChBPcGVuU2hpZnRSZXF1ZXN0EiEKDG9wZW5pbmdfY2FzaBgBIAEoA1ILb3BlbmluZ0Nhc2gSEg'
    'oEbm90ZRgCIAEoCVIEbm90ZQ==');

@$core.Deprecated('Use openShiftResponseDescriptor instead')
const OpenShiftResponse$json = {
  '1': 'OpenShiftResponse',
  '2': [
    {
      '1': 'shift',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Shift',
      '10': 'shift'
    },
    {
      '1': 'summary',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.ShiftSummary',
      '10': 'summary'
    },
  ],
};

/// Descriptor for `OpenShiftResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List openShiftResponseDescriptor = $convert.base64Decode(
    'ChFPcGVuU2hpZnRSZXNwb25zZRIjCgVzaGlmdBgBIAEoCzINLnBvcy52MS5TaGlmdFIFc2hpZn'
    'QSLgoHc3VtbWFyeRgCIAEoCzIULnBvcy52MS5TaGlmdFN1bW1hcnlSB3N1bW1hcnk=');

@$core.Deprecated('Use getCurrentShiftRequestDescriptor instead')
const GetCurrentShiftRequest$json = {
  '1': 'GetCurrentShiftRequest',
};

/// Descriptor for `GetCurrentShiftRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCurrentShiftRequestDescriptor =
    $convert.base64Decode('ChZHZXRDdXJyZW50U2hpZnRSZXF1ZXN0');

@$core.Deprecated('Use getCurrentShiftResponseDescriptor instead')
const GetCurrentShiftResponse$json = {
  '1': 'GetCurrentShiftResponse',
  '2': [
    {'1': 'has_open_shift', '3': 1, '4': 1, '5': 8, '10': 'hasOpenShift'},
    {
      '1': 'shift',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Shift',
      '10': 'shift'
    },
    {
      '1': 'summary',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.ShiftSummary',
      '10': 'summary'
    },
  ],
};

/// Descriptor for `GetCurrentShiftResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCurrentShiftResponseDescriptor = $convert.base64Decode(
    'ChdHZXRDdXJyZW50U2hpZnRSZXNwb25zZRIkCg5oYXNfb3Blbl9zaGlmdBgBIAEoCFIMaGFzT3'
    'BlblNoaWZ0EiMKBXNoaWZ0GAIgASgLMg0ucG9zLnYxLlNoaWZ0UgVzaGlmdBIuCgdzdW1tYXJ5'
    'GAMgASgLMhQucG9zLnYxLlNoaWZ0U3VtbWFyeVIHc3VtbWFyeQ==');

@$core.Deprecated('Use closeShiftRequestDescriptor instead')
const CloseShiftRequest$json = {
  '1': 'CloseShiftRequest',
  '2': [
    {'1': 'shift_id', '3': 1, '4': 1, '5': 9, '10': 'shiftId'},
    {'1': 'closing_cash', '3': 2, '4': 1, '5': 3, '10': 'closingCash'},
    {'1': 'note', '3': 3, '4': 1, '5': 9, '10': 'note'},
  ],
};

/// Descriptor for `CloseShiftRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List closeShiftRequestDescriptor = $convert.base64Decode(
    'ChFDbG9zZVNoaWZ0UmVxdWVzdBIZCghzaGlmdF9pZBgBIAEoCVIHc2hpZnRJZBIhCgxjbG9zaW'
    '5nX2Nhc2gYAiABKANSC2Nsb3NpbmdDYXNoEhIKBG5vdGUYAyABKAlSBG5vdGU=');

@$core.Deprecated('Use closeShiftResponseDescriptor instead')
const CloseShiftResponse$json = {
  '1': 'CloseShiftResponse',
  '2': [
    {
      '1': 'shift',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Shift',
      '10': 'shift'
    },
    {
      '1': 'summary',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.ShiftSummary',
      '10': 'summary'
    },
  ],
};

/// Descriptor for `CloseShiftResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List closeShiftResponseDescriptor = $convert.base64Decode(
    'ChJDbG9zZVNoaWZ0UmVzcG9uc2USIwoFc2hpZnQYASABKAsyDS5wb3MudjEuU2hpZnRSBXNoaW'
    'Z0Ei4KB3N1bW1hcnkYAiABKAsyFC5wb3MudjEuU2hpZnRTdW1tYXJ5UgdzdW1tYXJ5');

@$core.Deprecated('Use createCashMovementRequestDescriptor instead')
const CreateCashMovementRequest$json = {
  '1': 'CreateCashMovementRequest',
  '2': [
    {'1': 'shift_id', '3': 1, '4': 1, '5': 9, '10': 'shiftId'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
    {'1': 'amount', '3': 3, '4': 1, '5': 3, '10': 'amount'},
    {'1': 'reason', '3': 4, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `CreateCashMovementRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createCashMovementRequestDescriptor = $convert.base64Decode(
    'ChlDcmVhdGVDYXNoTW92ZW1lbnRSZXF1ZXN0EhkKCHNoaWZ0X2lkGAEgASgJUgdzaGlmdElkEh'
    'IKBHR5cGUYAiABKAlSBHR5cGUSFgoGYW1vdW50GAMgASgDUgZhbW91bnQSFgoGcmVhc29uGAQg'
    'ASgJUgZyZWFzb24=');

@$core.Deprecated('Use createCashMovementResponseDescriptor instead')
const CreateCashMovementResponse$json = {
  '1': 'CreateCashMovementResponse',
  '2': [
    {
      '1': 'movement',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.CashMovement',
      '10': 'movement'
    },
    {
      '1': 'summary',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.ShiftSummary',
      '10': 'summary'
    },
  ],
};

/// Descriptor for `CreateCashMovementResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createCashMovementResponseDescriptor =
    $convert.base64Decode(
        'ChpDcmVhdGVDYXNoTW92ZW1lbnRSZXNwb25zZRIwCghtb3ZlbWVudBgBIAEoCzIULnBvcy52MS'
        '5DYXNoTW92ZW1lbnRSCG1vdmVtZW50Ei4KB3N1bW1hcnkYAiABKAsyFC5wb3MudjEuU2hpZnRT'
        'dW1tYXJ5UgdzdW1tYXJ5');

@$core.Deprecated('Use listShiftsRequestDescriptor instead')
const ListShiftsRequest$json = {
  '1': 'ListShiftsRequest',
  '2': [
    {'1': 'from', '3': 1, '4': 1, '5': 9, '10': 'from'},
    {'1': 'to', '3': 2, '4': 1, '5': 9, '10': 'to'},
    {'1': 'cashier_id', '3': 3, '4': 1, '5': 9, '10': 'cashierId'},
    {'1': 'status', '3': 4, '4': 1, '5': 9, '10': 'status'},
    {'1': 'limit', '3': 5, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `ListShiftsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listShiftsRequestDescriptor = $convert.base64Decode(
    'ChFMaXN0U2hpZnRzUmVxdWVzdBISCgRmcm9tGAEgASgJUgRmcm9tEg4KAnRvGAIgASgJUgJ0bx'
    'IdCgpjYXNoaWVyX2lkGAMgASgJUgljYXNoaWVySWQSFgoGc3RhdHVzGAQgASgJUgZzdGF0dXMS'
    'FAoFbGltaXQYBSABKAVSBWxpbWl0');

@$core.Deprecated('Use listShiftsResponseDescriptor instead')
const ListShiftsResponse$json = {
  '1': 'ListShiftsResponse',
  '2': [
    {
      '1': 'shifts',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.Shift',
      '10': 'shifts'
    },
  ],
};

/// Descriptor for `ListShiftsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listShiftsResponseDescriptor = $convert.base64Decode(
    'ChJMaXN0U2hpZnRzUmVzcG9uc2USJQoGc2hpZnRzGAEgAygLMg0ucG9zLnYxLlNoaWZ0UgZzaG'
    'lmdHM=');

@$core.Deprecated('Use getShiftDetailRequestDescriptor instead')
const GetShiftDetailRequest$json = {
  '1': 'GetShiftDetailRequest',
  '2': [
    {'1': 'shift_id', '3': 1, '4': 1, '5': 9, '10': 'shiftId'},
  ],
};

/// Descriptor for `GetShiftDetailRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getShiftDetailRequestDescriptor =
    $convert.base64Decode(
        'ChVHZXRTaGlmdERldGFpbFJlcXVlc3QSGQoIc2hpZnRfaWQYASABKAlSB3NoaWZ0SWQ=');

@$core.Deprecated('Use getShiftDetailResponseDescriptor instead')
const GetShiftDetailResponse$json = {
  '1': 'GetShiftDetailResponse',
  '2': [
    {
      '1': 'shift',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Shift',
      '10': 'shift'
    },
    {
      '1': 'summary',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.ShiftSummary',
      '10': 'summary'
    },
    {
      '1': 'movements',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.CashMovement',
      '10': 'movements'
    },
    {
      '1': 'sales',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.ShiftSaleItem',
      '10': 'sales'
    },
  ],
};

/// Descriptor for `GetShiftDetailResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getShiftDetailResponseDescriptor = $convert.base64Decode(
    'ChZHZXRTaGlmdERldGFpbFJlc3BvbnNlEiMKBXNoaWZ0GAEgASgLMg0ucG9zLnYxLlNoaWZ0Ug'
    'VzaGlmdBIuCgdzdW1tYXJ5GAIgASgLMhQucG9zLnYxLlNoaWZ0U3VtbWFyeVIHc3VtbWFyeRIy'
    'Cgltb3ZlbWVudHMYAyADKAsyFC5wb3MudjEuQ2FzaE1vdmVtZW50Ugltb3ZlbWVudHMSKwoFc2'
    'FsZXMYBCADKAsyFS5wb3MudjEuU2hpZnRTYWxlSXRlbVIFc2FsZXM=');

const $core.Map<$core.String, $core.dynamic> ShiftServiceBase$json = {
  '1': 'ShiftService',
  '2': [
    {
      '1': 'OpenShift',
      '2': '.pos.v1.OpenShiftRequest',
      '3': '.pos.v1.OpenShiftResponse'
    },
    {
      '1': 'GetCurrentShift',
      '2': '.pos.v1.GetCurrentShiftRequest',
      '3': '.pos.v1.GetCurrentShiftResponse'
    },
    {
      '1': 'CloseShift',
      '2': '.pos.v1.CloseShiftRequest',
      '3': '.pos.v1.CloseShiftResponse'
    },
    {
      '1': 'CreateCashMovement',
      '2': '.pos.v1.CreateCashMovementRequest',
      '3': '.pos.v1.CreateCashMovementResponse'
    },
    {
      '1': 'ListShifts',
      '2': '.pos.v1.ListShiftsRequest',
      '3': '.pos.v1.ListShiftsResponse'
    },
    {
      '1': 'GetShiftDetail',
      '2': '.pos.v1.GetShiftDetailRequest',
      '3': '.pos.v1.GetShiftDetailResponse'
    },
  ],
};

@$core.Deprecated('Use shiftServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    ShiftServiceBase$messageJson = {
  '.pos.v1.OpenShiftRequest': OpenShiftRequest$json,
  '.pos.v1.OpenShiftResponse': OpenShiftResponse$json,
  '.pos.v1.Shift': Shift$json,
  '.pos.v1.ShiftSummary': ShiftSummary$json,
  '.pos.v1.GetCurrentShiftRequest': GetCurrentShiftRequest$json,
  '.pos.v1.GetCurrentShiftResponse': GetCurrentShiftResponse$json,
  '.pos.v1.CloseShiftRequest': CloseShiftRequest$json,
  '.pos.v1.CloseShiftResponse': CloseShiftResponse$json,
  '.pos.v1.CreateCashMovementRequest': CreateCashMovementRequest$json,
  '.pos.v1.CreateCashMovementResponse': CreateCashMovementResponse$json,
  '.pos.v1.CashMovement': CashMovement$json,
  '.pos.v1.ListShiftsRequest': ListShiftsRequest$json,
  '.pos.v1.ListShiftsResponse': ListShiftsResponse$json,
  '.pos.v1.GetShiftDetailRequest': GetShiftDetailRequest$json,
  '.pos.v1.GetShiftDetailResponse': GetShiftDetailResponse$json,
  '.pos.v1.ShiftSaleItem': ShiftSaleItem$json,
};

/// Descriptor for `ShiftService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List shiftServiceDescriptor = $convert.base64Decode(
    'CgxTaGlmdFNlcnZpY2USQAoJT3BlblNoaWZ0EhgucG9zLnYxLk9wZW5TaGlmdFJlcXVlc3QaGS'
    '5wb3MudjEuT3BlblNoaWZ0UmVzcG9uc2USUgoPR2V0Q3VycmVudFNoaWZ0Eh4ucG9zLnYxLkdl'
    'dEN1cnJlbnRTaGlmdFJlcXVlc3QaHy5wb3MudjEuR2V0Q3VycmVudFNoaWZ0UmVzcG9uc2USQw'
    'oKQ2xvc2VTaGlmdBIZLnBvcy52MS5DbG9zZVNoaWZ0UmVxdWVzdBoaLnBvcy52MS5DbG9zZVNo'
    'aWZ0UmVzcG9uc2USWwoSQ3JlYXRlQ2FzaE1vdmVtZW50EiEucG9zLnYxLkNyZWF0ZUNhc2hNb3'
    'ZlbWVudFJlcXVlc3QaIi5wb3MudjEuQ3JlYXRlQ2FzaE1vdmVtZW50UmVzcG9uc2USQwoKTGlz'
    'dFNoaWZ0cxIZLnBvcy52MS5MaXN0U2hpZnRzUmVxdWVzdBoaLnBvcy52MS5MaXN0U2hpZnRzUm'
    'VzcG9uc2USTwoOR2V0U2hpZnREZXRhaWwSHS5wb3MudjEuR2V0U2hpZnREZXRhaWxSZXF1ZXN0'
    'Gh4ucG9zLnYxLkdldFNoaWZ0RGV0YWlsUmVzcG9uc2U=');
