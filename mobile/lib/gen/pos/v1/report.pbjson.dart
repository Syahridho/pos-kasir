// This is a generated file - do not edit.
//
// Generated from pos/v1/report.proto.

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

import 'sale.pbjson.dart' as $0;

@$core.Deprecated('Use reportGroupByDescriptor instead')
const ReportGroupBy$json = {
  '1': 'ReportGroupBy',
  '2': [
    {'1': 'DAY', '2': 0},
    {'1': 'HOUR', '2': 1},
  ],
};

/// Descriptor for `ReportGroupBy`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List reportGroupByDescriptor =
    $convert.base64Decode('Cg1SZXBvcnRHcm91cEJ5EgcKA0RBWRAAEggKBEhPVVIQAQ==');

@$core.Deprecated('Use saleSummaryRowDescriptor instead')
const SaleSummaryRow$json = {
  '1': 'SaleSummaryRow',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'receipt_no', '3': 2, '4': 1, '5': 9, '10': 'receiptNo'},
    {'1': 'created_at', '3': 3, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'cashier_id', '3': 4, '4': 1, '5': 9, '10': 'cashierId'},
    {'1': 'cashier_name', '3': 5, '4': 1, '5': 9, '10': 'cashierName'},
    {
      '1': 'payment_method',
      '3': 6,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.PaymentMethod',
      '10': 'paymentMethod'
    },
    {'1': 'subtotal', '3': 7, '4': 1, '5': 3, '10': 'subtotal'},
    {'1': 'discount_amount', '3': 8, '4': 1, '5': 3, '10': 'discountAmount'},
    {'1': 'discount_name', '3': 9, '4': 1, '5': 9, '10': 'discountName'},
    {'1': 'total', '3': 10, '4': 1, '5': 3, '10': 'total'},
    {'1': 'status', '3': 11, '4': 1, '5': 9, '10': 'status'},
    {'1': 'void_reason_code', '3': 12, '4': 1, '5': 9, '10': 'voidReasonCode'},
    {'1': 'source', '3': 13, '4': 1, '5': 9, '10': 'source'},
    {'1': 'needs_review', '3': 14, '4': 1, '5': 8, '10': 'needsReview'},
    {'1': 'review_reason', '3': 15, '4': 1, '5': 9, '10': 'reviewReason'},
    {
      '1': 'client_receipt_no',
      '3': 16,
      '4': 1,
      '5': 9,
      '10': 'clientReceiptNo'
    },
  ],
};

/// Descriptor for `SaleSummaryRow`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saleSummaryRowDescriptor = $convert.base64Decode(
    'Cg5TYWxlU3VtbWFyeVJvdxIOCgJpZBgBIAEoCVICaWQSHQoKcmVjZWlwdF9ubxgCIAEoCVIJcm'
    'VjZWlwdE5vEh0KCmNyZWF0ZWRfYXQYAyABKAlSCWNyZWF0ZWRBdBIdCgpjYXNoaWVyX2lkGAQg'
    'ASgJUgljYXNoaWVySWQSIQoMY2FzaGllcl9uYW1lGAUgASgJUgtjYXNoaWVyTmFtZRI8Cg5wYX'
    'ltZW50X21ldGhvZBgGIAEoDjIVLnBvcy52MS5QYXltZW50TWV0aG9kUg1wYXltZW50TWV0aG9k'
    'EhoKCHN1YnRvdGFsGAcgASgDUghzdWJ0b3RhbBInCg9kaXNjb3VudF9hbW91bnQYCCABKANSDm'
    'Rpc2NvdW50QW1vdW50EiMKDWRpc2NvdW50X25hbWUYCSABKAlSDGRpc2NvdW50TmFtZRIUCgV0'
    'b3RhbBgKIAEoA1IFdG90YWwSFgoGc3RhdHVzGAsgASgJUgZzdGF0dXMSKAoQdm9pZF9yZWFzb2'
    '5fY29kZRgMIAEoCVIOdm9pZFJlYXNvbkNvZGUSFgoGc291cmNlGA0gASgJUgZzb3VyY2USIQoM'
    'bmVlZHNfcmV2aWV3GA4gASgIUgtuZWVkc1JldmlldxIjCg1yZXZpZXdfcmVhc29uGA8gASgJUg'
    'xyZXZpZXdSZWFzb24SKgoRY2xpZW50X3JlY2VpcHRfbm8YECABKAlSD2NsaWVudFJlY2VpcHRO'
    'bw==');

@$core.Deprecated('Use listSalesRequestDescriptor instead')
const ListSalesRequest$json = {
  '1': 'ListSalesRequest',
  '2': [
    {'1': 'from', '3': 1, '4': 1, '5': 9, '10': 'from'},
    {'1': 'to', '3': 2, '4': 1, '5': 9, '10': 'to'},
    {'1': 'cashier_id', '3': 3, '4': 1, '5': 9, '10': 'cashierId'},
    {'1': 'payment_method', '3': 4, '4': 1, '5': 9, '10': 'paymentMethod'},
    {'1': 'status', '3': 5, '4': 1, '5': 9, '10': 'status'},
    {'1': 'search', '3': 6, '4': 1, '5': 9, '10': 'search'},
    {'1': 'page_size', '3': 7, '4': 1, '5': 5, '10': 'pageSize'},
    {'1': 'cursor', '3': 8, '4': 1, '5': 9, '10': 'cursor'},
    {'1': 'only_needs_review', '3': 9, '4': 1, '5': 8, '10': 'onlyNeedsReview'},
  ],
};

/// Descriptor for `ListSalesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSalesRequestDescriptor = $convert.base64Decode(
    'ChBMaXN0U2FsZXNSZXF1ZXN0EhIKBGZyb20YASABKAlSBGZyb20SDgoCdG8YAiABKAlSAnRvEh'
    '0KCmNhc2hpZXJfaWQYAyABKAlSCWNhc2hpZXJJZBIlCg5wYXltZW50X21ldGhvZBgEIAEoCVIN'
    'cGF5bWVudE1ldGhvZBIWCgZzdGF0dXMYBSABKAlSBnN0YXR1cxIWCgZzZWFyY2gYBiABKAlSBn'
    'NlYXJjaBIbCglwYWdlX3NpemUYByABKAVSCHBhZ2VTaXplEhYKBmN1cnNvchgIIAEoCVIGY3Vy'
    'c29yEioKEW9ubHlfbmVlZHNfcmV2aWV3GAkgASgIUg9vbmx5TmVlZHNSZXZpZXc=');

@$core.Deprecated('Use listSalesResponseDescriptor instead')
const ListSalesResponse$json = {
  '1': 'ListSalesResponse',
  '2': [
    {
      '1': 'sales',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.SaleSummaryRow',
      '10': 'sales'
    },
    {'1': 'next_cursor', '3': 2, '4': 1, '5': 9, '10': 'nextCursor'},
    {'1': 'has_more', '3': 3, '4': 1, '5': 8, '10': 'hasMore'},
  ],
};

/// Descriptor for `ListSalesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listSalesResponseDescriptor = $convert.base64Decode(
    'ChFMaXN0U2FsZXNSZXNwb25zZRIsCgVzYWxlcxgBIAMoCzIWLnBvcy52MS5TYWxlU3VtbWFyeV'
    'Jvd1IFc2FsZXMSHwoLbmV4dF9jdXJzb3IYAiABKAlSCm5leHRDdXJzb3ISGQoIaGFzX21vcmUY'
    'AyABKAhSB2hhc01vcmU=');

@$core.Deprecated('Use getSalesDetailRequestDescriptor instead')
const GetSalesDetailRequest$json = {
  '1': 'GetSalesDetailRequest',
  '2': [
    {'1': 'sale_id', '3': 1, '4': 1, '5': 9, '10': 'saleId'},
  ],
};

/// Descriptor for `GetSalesDetailRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSalesDetailRequestDescriptor =
    $convert.base64Decode(
        'ChVHZXRTYWxlc0RldGFpbFJlcXVlc3QSFwoHc2FsZV9pZBgBIAEoCVIGc2FsZUlk');

@$core.Deprecated('Use getSalesDetailResponseDescriptor instead')
const GetSalesDetailResponse$json = {
  '1': 'GetSalesDetailResponse',
  '2': [
    {
      '1': 'receipt',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Receipt',
      '10': 'receipt'
    },
  ],
};

/// Descriptor for `GetSalesDetailResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSalesDetailResponseDescriptor =
    $convert.base64Decode(
        'ChZHZXRTYWxlc0RldGFpbFJlc3BvbnNlEikKB3JlY2VpcHQYASABKAsyDy5wb3MudjEuUmVjZW'
        'lwdFIHcmVjZWlwdA==');

@$core.Deprecated('Use reportSummaryDescriptor instead')
const ReportSummary$json = {
  '1': 'ReportSummary',
  '2': [
    {'1': 'gross_subtotal', '3': 1, '4': 1, '5': 3, '10': 'grossSubtotal'},
    {'1': 'total_discount', '3': 2, '4': 1, '5': 3, '10': 'totalDiscount'},
    {'1': 'net_revenue', '3': 3, '4': 1, '5': 3, '10': 'netRevenue'},
    {'1': 'paid_count', '3': 4, '4': 1, '5': 3, '10': 'paidCount'},
    {
      '1': 'average_order_value',
      '3': 5,
      '4': 1,
      '5': 3,
      '10': 'averageOrderValue'
    },
    {'1': 'voided_count', '3': 6, '4': 1, '5': 3, '10': 'voidedCount'},
    {'1': 'voided_amount', '3': 7, '4': 1, '5': 3, '10': 'voidedAmount'},
  ],
};

/// Descriptor for `ReportSummary`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reportSummaryDescriptor = $convert.base64Decode(
    'Cg1SZXBvcnRTdW1tYXJ5EiUKDmdyb3NzX3N1YnRvdGFsGAEgASgDUg1ncm9zc1N1YnRvdGFsEi'
    'UKDnRvdGFsX2Rpc2NvdW50GAIgASgDUg10b3RhbERpc2NvdW50Eh8KC25ldF9yZXZlbnVlGAMg'
    'ASgDUgpuZXRSZXZlbnVlEh0KCnBhaWRfY291bnQYBCABKANSCXBhaWRDb3VudBIuChNhdmVyYW'
    'dlX29yZGVyX3ZhbHVlGAUgASgDUhFhdmVyYWdlT3JkZXJWYWx1ZRIhCgx2b2lkZWRfY291bnQY'
    'BiABKANSC3ZvaWRlZENvdW50EiMKDXZvaWRlZF9hbW91bnQYByABKANSDHZvaWRlZEFtb3VudA'
    '==');

@$core.Deprecated('Use reportTrendPointDescriptor instead')
const ReportTrendPoint$json = {
  '1': 'ReportTrendPoint',
  '2': [
    {'1': 'label', '3': 1, '4': 1, '5': 9, '10': 'label'},
    {
      '1': 'transaction_count',
      '3': 2,
      '4': 1,
      '5': 3,
      '10': 'transactionCount'
    },
    {'1': 'net_revenue', '3': 3, '4': 1, '5': 3, '10': 'netRevenue'},
    {'1': 'total_discount', '3': 4, '4': 1, '5': 3, '10': 'totalDiscount'},
  ],
};

/// Descriptor for `ReportTrendPoint`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reportTrendPointDescriptor = $convert.base64Decode(
    'ChBSZXBvcnRUcmVuZFBvaW50EhQKBWxhYmVsGAEgASgJUgVsYWJlbBIrChF0cmFuc2FjdGlvbl'
    '9jb3VudBgCIAEoA1IQdHJhbnNhY3Rpb25Db3VudBIfCgtuZXRfcmV2ZW51ZRgDIAEoA1IKbmV0'
    'UmV2ZW51ZRIlCg50b3RhbF9kaXNjb3VudBgEIAEoA1INdG90YWxEaXNjb3VudA==');

@$core.Deprecated('Use paymentMethodSummaryDescriptor instead')
const PaymentMethodSummary$json = {
  '1': 'PaymentMethodSummary',
  '2': [
    {
      '1': 'payment_method',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.PaymentMethod',
      '10': 'paymentMethod'
    },
    {
      '1': 'transaction_count',
      '3': 2,
      '4': 1,
      '5': 3,
      '10': 'transactionCount'
    },
    {'1': 'net_revenue', '3': 3, '4': 1, '5': 3, '10': 'netRevenue'},
  ],
};

/// Descriptor for `PaymentMethodSummary`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List paymentMethodSummaryDescriptor = $convert.base64Decode(
    'ChRQYXltZW50TWV0aG9kU3VtbWFyeRI8Cg5wYXltZW50X21ldGhvZBgBIAEoDjIVLnBvcy52MS'
    '5QYXltZW50TWV0aG9kUg1wYXltZW50TWV0aG9kEisKEXRyYW5zYWN0aW9uX2NvdW50GAIgASgD'
    'UhB0cmFuc2FjdGlvbkNvdW50Eh8KC25ldF9yZXZlbnVlGAMgASgDUgpuZXRSZXZlbnVl');

@$core.Deprecated('Use reportCashierSummaryDescriptor instead')
const ReportCashierSummary$json = {
  '1': 'ReportCashierSummary',
  '2': [
    {'1': 'cashier_id', '3': 1, '4': 1, '5': 9, '10': 'cashierId'},
    {'1': 'cashier_name', '3': 2, '4': 1, '5': 9, '10': 'cashierName'},
    {
      '1': 'transaction_count',
      '3': 3,
      '4': 1,
      '5': 3,
      '10': 'transactionCount'
    },
    {'1': 'net_revenue', '3': 4, '4': 1, '5': 3, '10': 'netRevenue'},
    {'1': 'total_discount', '3': 5, '4': 1, '5': 3, '10': 'totalDiscount'},
  ],
};

/// Descriptor for `ReportCashierSummary`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reportCashierSummaryDescriptor = $convert.base64Decode(
    'ChRSZXBvcnRDYXNoaWVyU3VtbWFyeRIdCgpjYXNoaWVyX2lkGAEgASgJUgljYXNoaWVySWQSIQ'
    'oMY2FzaGllcl9uYW1lGAIgASgJUgtjYXNoaWVyTmFtZRIrChF0cmFuc2FjdGlvbl9jb3VudBgD'
    'IAEoA1IQdHJhbnNhY3Rpb25Db3VudBIfCgtuZXRfcmV2ZW51ZRgEIAEoA1IKbmV0UmV2ZW51ZR'
    'IlCg50b3RhbF9kaXNjb3VudBgFIAEoA1INdG90YWxEaXNjb3VudA==');

@$core.Deprecated('Use reportProductSummaryDescriptor instead')
const ReportProductSummary$json = {
  '1': 'ReportProductSummary',
  '2': [
    {'1': 'product_id', '3': 1, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'product_name', '3': 2, '4': 1, '5': 9, '10': 'productName'},
    {'1': 'total_qty', '3': 3, '4': 1, '5': 3, '10': 'totalQty'},
    {'1': 'total_revenue', '3': 4, '4': 1, '5': 3, '10': 'totalRevenue'},
  ],
};

/// Descriptor for `ReportProductSummary`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reportProductSummaryDescriptor = $convert.base64Decode(
    'ChRSZXBvcnRQcm9kdWN0U3VtbWFyeRIdCgpwcm9kdWN0X2lkGAEgASgJUglwcm9kdWN0SWQSIQ'
    'oMcHJvZHVjdF9uYW1lGAIgASgJUgtwcm9kdWN0TmFtZRIbCgl0b3RhbF9xdHkYAyABKANSCHRv'
    'dGFsUXR5EiMKDXRvdGFsX3JldmVudWUYBCABKANSDHRvdGFsUmV2ZW51ZQ==');

@$core.Deprecated('Use reportCategorySummaryDescriptor instead')
const ReportCategorySummary$json = {
  '1': 'ReportCategorySummary',
  '2': [
    {'1': 'category_name', '3': 1, '4': 1, '5': 9, '10': 'categoryName'},
    {'1': 'total_qty', '3': 2, '4': 1, '5': 3, '10': 'totalQty'},
    {'1': 'total_revenue', '3': 3, '4': 1, '5': 3, '10': 'totalRevenue'},
  ],
};

/// Descriptor for `ReportCategorySummary`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reportCategorySummaryDescriptor = $convert.base64Decode(
    'ChVSZXBvcnRDYXRlZ29yeVN1bW1hcnkSIwoNY2F0ZWdvcnlfbmFtZRgBIAEoCVIMY2F0ZWdvcn'
    'lOYW1lEhsKCXRvdGFsX3F0eRgCIAEoA1IIdG90YWxRdHkSIwoNdG90YWxfcmV2ZW51ZRgDIAEo'
    'A1IMdG90YWxSZXZlbnVl');

@$core.Deprecated('Use getSalesReportRequestDescriptor instead')
const GetSalesReportRequest$json = {
  '1': 'GetSalesReportRequest',
  '2': [
    {'1': 'from', '3': 1, '4': 1, '5': 9, '10': 'from'},
    {'1': 'to', '3': 2, '4': 1, '5': 9, '10': 'to'},
    {
      '1': 'group_by',
      '3': 3,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.ReportGroupBy',
      '10': 'groupBy'
    },
  ],
};

/// Descriptor for `GetSalesReportRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSalesReportRequestDescriptor = $convert.base64Decode(
    'ChVHZXRTYWxlc1JlcG9ydFJlcXVlc3QSEgoEZnJvbRgBIAEoCVIEZnJvbRIOCgJ0bxgCIAEoCV'
    'ICdG8SMAoIZ3JvdXBfYnkYAyABKA4yFS5wb3MudjEuUmVwb3J0R3JvdXBCeVIHZ3JvdXBCeQ==');

@$core.Deprecated('Use getSalesReportResponseDescriptor instead')
const GetSalesReportResponse$json = {
  '1': 'GetSalesReportResponse',
  '2': [
    {
      '1': 'summary',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.ReportSummary',
      '10': 'summary'
    },
    {
      '1': 'trend',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.ReportTrendPoint',
      '10': 'trend'
    },
    {
      '1': 'by_payment_method',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.PaymentMethodSummary',
      '10': 'byPaymentMethod'
    },
    {
      '1': 'by_cashier',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.ReportCashierSummary',
      '10': 'byCashier'
    },
    {
      '1': 'top_products',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.ReportProductSummary',
      '10': 'topProducts'
    },
    {
      '1': 'by_category',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.ReportCategorySummary',
      '10': 'byCategory'
    },
  ],
};

/// Descriptor for `GetSalesReportResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSalesReportResponseDescriptor = $convert.base64Decode(
    'ChZHZXRTYWxlc1JlcG9ydFJlc3BvbnNlEi8KB3N1bW1hcnkYASABKAsyFS5wb3MudjEuUmVwb3'
    'J0U3VtbWFyeVIHc3VtbWFyeRIuCgV0cmVuZBgCIAMoCzIYLnBvcy52MS5SZXBvcnRUcmVuZFBv'
    'aW50UgV0cmVuZBJIChFieV9wYXltZW50X21ldGhvZBgDIAMoCzIcLnBvcy52MS5QYXltZW50TW'
    'V0aG9kU3VtbWFyeVIPYnlQYXltZW50TWV0aG9kEjsKCmJ5X2Nhc2hpZXIYBCADKAsyHC5wb3Mu'
    'djEuUmVwb3J0Q2FzaGllclN1bW1hcnlSCWJ5Q2FzaGllchI/Cgx0b3BfcHJvZHVjdHMYBSADKA'
    'syHC5wb3MudjEuUmVwb3J0UHJvZHVjdFN1bW1hcnlSC3RvcFByb2R1Y3RzEj4KC2J5X2NhdGVn'
    'b3J5GAYgAygLMh0ucG9zLnYxLlJlcG9ydENhdGVnb3J5U3VtbWFyeVIKYnlDYXRlZ29yeQ==');

@$core.Deprecated('Use exportSalesReportRequestDescriptor instead')
const ExportSalesReportRequest$json = {
  '1': 'ExportSalesReportRequest',
  '2': [
    {'1': 'from', '3': 1, '4': 1, '5': 9, '10': 'from'},
    {'1': 'to', '3': 2, '4': 1, '5': 9, '10': 'to'},
    {'1': 'format', '3': 3, '4': 1, '5': 9, '10': 'format'},
  ],
};

/// Descriptor for `ExportSalesReportRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List exportSalesReportRequestDescriptor =
    $convert.base64Decode(
        'ChhFeHBvcnRTYWxlc1JlcG9ydFJlcXVlc3QSEgoEZnJvbRgBIAEoCVIEZnJvbRIOCgJ0bxgCIA'
        'EoCVICdG8SFgoGZm9ybWF0GAMgASgJUgZmb3JtYXQ=');

@$core.Deprecated('Use exportSalesReportResponseDescriptor instead')
const ExportSalesReportResponse$json = {
  '1': 'ExportSalesReportResponse',
  '2': [
    {'1': 'data', '3': 1, '4': 1, '5': 12, '10': 'data'},
    {'1': 'filename', '3': 2, '4': 1, '5': 9, '10': 'filename'},
    {'1': 'content_type', '3': 3, '4': 1, '5': 9, '10': 'contentType'},
  ],
};

/// Descriptor for `ExportSalesReportResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List exportSalesReportResponseDescriptor = $convert.base64Decode(
    'ChlFeHBvcnRTYWxlc1JlcG9ydFJlc3BvbnNlEhIKBGRhdGEYASABKAxSBGRhdGESGgoIZmlsZW'
    '5hbWUYAiABKAlSCGZpbGVuYW1lEiEKDGNvbnRlbnRfdHlwZRgDIAEoCVILY29udGVudFR5cGU=');

const $core.Map<$core.String, $core.dynamic> ReportServiceBase$json = {
  '1': 'ReportService',
  '2': [
    {
      '1': 'ListSales',
      '2': '.pos.v1.ListSalesRequest',
      '3': '.pos.v1.ListSalesResponse'
    },
    {
      '1': 'GetSalesDetail',
      '2': '.pos.v1.GetSalesDetailRequest',
      '3': '.pos.v1.GetSalesDetailResponse'
    },
    {
      '1': 'GetSalesReport',
      '2': '.pos.v1.GetSalesReportRequest',
      '3': '.pos.v1.GetSalesReportResponse'
    },
    {
      '1': 'ExportSalesReport',
      '2': '.pos.v1.ExportSalesReportRequest',
      '3': '.pos.v1.ExportSalesReportResponse'
    },
  ],
};

@$core.Deprecated('Use reportServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    ReportServiceBase$messageJson = {
  '.pos.v1.ListSalesRequest': ListSalesRequest$json,
  '.pos.v1.ListSalesResponse': ListSalesResponse$json,
  '.pos.v1.SaleSummaryRow': SaleSummaryRow$json,
  '.pos.v1.GetSalesDetailRequest': GetSalesDetailRequest$json,
  '.pos.v1.GetSalesDetailResponse': GetSalesDetailResponse$json,
  '.pos.v1.Receipt': $0.Receipt$json,
  '.pos.v1.ReceiptItem': $0.ReceiptItem$json,
  '.pos.v1.StoreReceiptSettings': $0.StoreReceiptSettings$json,
  '.pos.v1.GetSalesReportRequest': GetSalesReportRequest$json,
  '.pos.v1.GetSalesReportResponse': GetSalesReportResponse$json,
  '.pos.v1.ReportSummary': ReportSummary$json,
  '.pos.v1.ReportTrendPoint': ReportTrendPoint$json,
  '.pos.v1.PaymentMethodSummary': PaymentMethodSummary$json,
  '.pos.v1.ReportCashierSummary': ReportCashierSummary$json,
  '.pos.v1.ReportProductSummary': ReportProductSummary$json,
  '.pos.v1.ReportCategorySummary': ReportCategorySummary$json,
  '.pos.v1.ExportSalesReportRequest': ExportSalesReportRequest$json,
  '.pos.v1.ExportSalesReportResponse': ExportSalesReportResponse$json,
};

/// Descriptor for `ReportService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List reportServiceDescriptor = $convert.base64Decode(
    'Cg1SZXBvcnRTZXJ2aWNlEkAKCUxpc3RTYWxlcxIYLnBvcy52MS5MaXN0U2FsZXNSZXF1ZXN0Gh'
    'kucG9zLnYxLkxpc3RTYWxlc1Jlc3BvbnNlEk8KDkdldFNhbGVzRGV0YWlsEh0ucG9zLnYxLkdl'
    'dFNhbGVzRGV0YWlsUmVxdWVzdBoeLnBvcy52MS5HZXRTYWxlc0RldGFpbFJlc3BvbnNlEk8KDk'
    'dldFNhbGVzUmVwb3J0Eh0ucG9zLnYxLkdldFNhbGVzUmVwb3J0UmVxdWVzdBoeLnBvcy52MS5H'
    'ZXRTYWxlc1JlcG9ydFJlc3BvbnNlElgKEUV4cG9ydFNhbGVzUmVwb3J0EiAucG9zLnYxLkV4cG'
    '9ydFNhbGVzUmVwb3J0UmVxdWVzdBohLnBvcy52MS5FeHBvcnRTYWxlc1JlcG9ydFJlc3BvbnNl');
