// This is a generated file - do not edit.
//
// Generated from pos/v1/sales_monitor.proto.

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

@$core.Deprecated('Use saleEventItemDescriptor instead')
const SaleEventItem$json = {
  '1': 'SaleEventItem',
  '2': [
    {'1': 'product_id', '3': 1, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'product_name', '3': 2, '4': 1, '5': 9, '10': 'productName'},
    {'1': 'price', '3': 3, '4': 1, '5': 3, '10': 'price'},
    {'1': 'qty', '3': 4, '4': 1, '5': 3, '10': 'qty'},
    {'1': 'subtotal', '3': 5, '4': 1, '5': 3, '10': 'subtotal'},
  ],
};

/// Descriptor for `SaleEventItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saleEventItemDescriptor = $convert.base64Decode(
    'Cg1TYWxlRXZlbnRJdGVtEh0KCnByb2R1Y3RfaWQYASABKAlSCXByb2R1Y3RJZBIhCgxwcm9kdW'
    'N0X25hbWUYAiABKAlSC3Byb2R1Y3ROYW1lEhQKBXByaWNlGAMgASgDUgVwcmljZRIQCgNxdHkY'
    'BCABKANSA3F0eRIaCghzdWJ0b3RhbBgFIAEoA1IIc3VidG90YWw=');

@$core.Deprecated('Use saleEventDescriptor instead')
const SaleEvent$json = {
  '1': 'SaleEvent',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'receipt_no', '3': 2, '4': 1, '5': 9, '10': 'receiptNo'},
    {'1': 'created_at', '3': 3, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'cashier_id', '3': 4, '4': 1, '5': 9, '10': 'cashierId'},
    {'1': 'cashier_name', '3': 5, '4': 1, '5': 9, '10': 'cashierName'},
    {
      '1': 'items',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.SaleEventItem',
      '10': 'items'
    },
    {'1': 'total', '3': 7, '4': 1, '5': 3, '10': 'total'},
    {'1': 'cash_received', '3': 8, '4': 1, '5': 3, '10': 'cashReceived'},
    {'1': 'change', '3': 9, '4': 1, '5': 3, '10': 'change'},
    {
      '1': 'payment_method',
      '3': 10,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.PaymentMethod',
      '10': 'paymentMethod'
    },
    {'1': 'subtotal', '3': 11, '4': 1, '5': 3, '10': 'subtotal'},
    {'1': 'discount_amount', '3': 12, '4': 1, '5': 3, '10': 'discountAmount'},
    {'1': 'discount_name', '3': 13, '4': 1, '5': 9, '10': 'discountName'},
    {'1': 'coupon_code', '3': 14, '4': 1, '5': 9, '10': 'couponCode'},
    {'1': 'event_type', '3': 15, '4': 1, '5': 9, '10': 'eventType'},
    {'1': 'source', '3': 16, '4': 1, '5': 9, '10': 'source'},
  ],
};

/// Descriptor for `SaleEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saleEventDescriptor = $convert.base64Decode(
    'CglTYWxlRXZlbnQSDgoCaWQYASABKAlSAmlkEh0KCnJlY2VpcHRfbm8YAiABKAlSCXJlY2VpcH'
    'RObxIdCgpjcmVhdGVkX2F0GAMgASgJUgljcmVhdGVkQXQSHQoKY2FzaGllcl9pZBgEIAEoCVIJ'
    'Y2FzaGllcklkEiEKDGNhc2hpZXJfbmFtZRgFIAEoCVILY2FzaGllck5hbWUSKwoFaXRlbXMYBi'
    'ADKAsyFS5wb3MudjEuU2FsZUV2ZW50SXRlbVIFaXRlbXMSFAoFdG90YWwYByABKANSBXRvdGFs'
    'EiMKDWNhc2hfcmVjZWl2ZWQYCCABKANSDGNhc2hSZWNlaXZlZBIWCgZjaGFuZ2UYCSABKANSBm'
    'NoYW5nZRI8Cg5wYXltZW50X21ldGhvZBgKIAEoDjIVLnBvcy52MS5QYXltZW50TWV0aG9kUg1w'
    'YXltZW50TWV0aG9kEhoKCHN1YnRvdGFsGAsgASgDUghzdWJ0b3RhbBInCg9kaXNjb3VudF9hbW'
    '91bnQYDCABKANSDmRpc2NvdW50QW1vdW50EiMKDWRpc2NvdW50X25hbWUYDSABKAlSDGRpc2Nv'
    'dW50TmFtZRIfCgtjb3Vwb25fY29kZRgOIAEoCVIKY291cG9uQ29kZRIdCgpldmVudF90eXBlGA'
    '8gASgJUglldmVudFR5cGUSFgoGc291cmNlGBAgASgJUgZzb3VyY2U=');

@$core.Deprecated('Use topProductSummaryDescriptor instead')
const TopProductSummary$json = {
  '1': 'TopProductSummary',
  '2': [
    {'1': 'product_id', '3': 1, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'product_name', '3': 2, '4': 1, '5': 9, '10': 'productName'},
    {'1': 'total_qty', '3': 3, '4': 1, '5': 3, '10': 'totalQty'},
    {'1': 'total_revenue', '3': 4, '4': 1, '5': 3, '10': 'totalRevenue'},
  ],
};

/// Descriptor for `TopProductSummary`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List topProductSummaryDescriptor = $convert.base64Decode(
    'ChFUb3BQcm9kdWN0U3VtbWFyeRIdCgpwcm9kdWN0X2lkGAEgASgJUglwcm9kdWN0SWQSIQoMcH'
    'JvZHVjdF9uYW1lGAIgASgJUgtwcm9kdWN0TmFtZRIbCgl0b3RhbF9xdHkYAyABKANSCHRvdGFs'
    'UXR5EiMKDXRvdGFsX3JldmVudWUYBCABKANSDHRvdGFsUmV2ZW51ZQ==');

@$core.Deprecated('Use cashierSalesSummaryDescriptor instead')
const CashierSalesSummary$json = {
  '1': 'CashierSalesSummary',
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
    {'1': 'total_revenue', '3': 4, '4': 1, '5': 3, '10': 'totalRevenue'},
  ],
};

/// Descriptor for `CashierSalesSummary`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cashierSalesSummaryDescriptor = $convert.base64Decode(
    'ChNDYXNoaWVyU2FsZXNTdW1tYXJ5Eh0KCmNhc2hpZXJfaWQYASABKAlSCWNhc2hpZXJJZBIhCg'
    'xjYXNoaWVyX25hbWUYAiABKAlSC2Nhc2hpZXJOYW1lEisKEXRyYW5zYWN0aW9uX2NvdW50GAMg'
    'ASgDUhB0cmFuc2FjdGlvbkNvdW50EiMKDXRvdGFsX3JldmVudWUYBCABKANSDHRvdGFsUmV2ZW'
    '51ZQ==');

@$core.Deprecated('Use hourlySalesPointDescriptor instead')
const HourlySalesPoint$json = {
  '1': 'HourlySalesPoint',
  '2': [
    {'1': 'hour', '3': 1, '4': 1, '5': 5, '10': 'hour'},
    {
      '1': 'transaction_count',
      '3': 2,
      '4': 1,
      '5': 3,
      '10': 'transactionCount'
    },
    {'1': 'total_revenue', '3': 3, '4': 1, '5': 3, '10': 'totalRevenue'},
  ],
};

/// Descriptor for `HourlySalesPoint`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List hourlySalesPointDescriptor = $convert.base64Decode(
    'ChBIb3VybHlTYWxlc1BvaW50EhIKBGhvdXIYASABKAVSBGhvdXISKwoRdHJhbnNhY3Rpb25fY2'
    '91bnQYAiABKANSEHRyYW5zYWN0aW9uQ291bnQSIwoNdG90YWxfcmV2ZW51ZRgDIAEoA1IMdG90'
    'YWxSZXZlbnVl');

@$core.Deprecated('Use getTodaySummaryRequestDescriptor instead')
const GetTodaySummaryRequest$json = {
  '1': 'GetTodaySummaryRequest',
};

/// Descriptor for `GetTodaySummaryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getTodaySummaryRequestDescriptor =
    $convert.base64Decode('ChZHZXRUb2RheVN1bW1hcnlSZXF1ZXN0');

@$core.Deprecated('Use getTodaySummaryResponseDescriptor instead')
const GetTodaySummaryResponse$json = {
  '1': 'GetTodaySummaryResponse',
  '2': [
    {'1': 'total_revenue', '3': 1, '4': 1, '5': 3, '10': 'totalRevenue'},
    {
      '1': 'transaction_count',
      '3': 2,
      '4': 1,
      '5': 3,
      '10': 'transactionCount'
    },
    {
      '1': 'average_order_value',
      '3': 3,
      '4': 1,
      '5': 3,
      '10': 'averageOrderValue'
    },
    {
      '1': 'top_products',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.TopProductSummary',
      '10': 'topProducts'
    },
    {
      '1': 'by_cashier',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.CashierSalesSummary',
      '10': 'byCashier'
    },
    {
      '1': 'hourly',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.HourlySalesPoint',
      '10': 'hourly'
    },
    {'1': 'total_discount', '3': 7, '4': 1, '5': 3, '10': 'totalDiscount'},
    {
      '1': 'open_shift_opening_cash',
      '3': 8,
      '4': 1,
      '5': 3,
      '10': 'openShiftOpeningCash'
    },
    {
      '1': 'estimated_drawer_cash',
      '3': 9,
      '4': 1,
      '5': 3,
      '10': 'estimatedDrawerCash'
    },
    {'1': 'open_shift_count', '3': 10, '4': 1, '5': 3, '10': 'openShiftCount'},
  ],
};

/// Descriptor for `GetTodaySummaryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getTodaySummaryResponseDescriptor = $convert.base64Decode(
    'ChdHZXRUb2RheVN1bW1hcnlSZXNwb25zZRIjCg10b3RhbF9yZXZlbnVlGAEgASgDUgx0b3RhbF'
    'JldmVudWUSKwoRdHJhbnNhY3Rpb25fY291bnQYAiABKANSEHRyYW5zYWN0aW9uQ291bnQSLgoT'
    'YXZlcmFnZV9vcmRlcl92YWx1ZRgDIAEoA1IRYXZlcmFnZU9yZGVyVmFsdWUSPAoMdG9wX3Byb2'
    'R1Y3RzGAQgAygLMhkucG9zLnYxLlRvcFByb2R1Y3RTdW1tYXJ5Ugt0b3BQcm9kdWN0cxI6Cgpi'
    'eV9jYXNoaWVyGAUgAygLMhsucG9zLnYxLkNhc2hpZXJTYWxlc1N1bW1hcnlSCWJ5Q2FzaGllch'
    'IwCgZob3VybHkYBiADKAsyGC5wb3MudjEuSG91cmx5U2FsZXNQb2ludFIGaG91cmx5EiUKDnRv'
    'dGFsX2Rpc2NvdW50GAcgASgDUg10b3RhbERpc2NvdW50EjUKF29wZW5fc2hpZnRfb3BlbmluZ1'
    '9jYXNoGAggASgDUhRvcGVuU2hpZnRPcGVuaW5nQ2FzaBIyChVlc3RpbWF0ZWRfZHJhd2VyX2Nh'
    'c2gYCSABKANSE2VzdGltYXRlZERyYXdlckNhc2gSKAoQb3Blbl9zaGlmdF9jb3VudBgKIAEoA1'
    'IOb3BlblNoaWZ0Q291bnQ=');

@$core.Deprecated('Use listRecentSalesRequestDescriptor instead')
const ListRecentSalesRequest$json = {
  '1': 'ListRecentSalesRequest',
  '2': [
    {'1': 'since_time', '3': 1, '4': 1, '5': 9, '10': 'sinceTime'},
    {'1': 'limit', '3': 2, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `ListRecentSalesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listRecentSalesRequestDescriptor =
    $convert.base64Decode(
        'ChZMaXN0UmVjZW50U2FsZXNSZXF1ZXN0Eh0KCnNpbmNlX3RpbWUYASABKAlSCXNpbmNlVGltZR'
        'IUCgVsaW1pdBgCIAEoBVIFbGltaXQ=');

@$core.Deprecated('Use listRecentSalesResponseDescriptor instead')
const ListRecentSalesResponse$json = {
  '1': 'ListRecentSalesResponse',
  '2': [
    {
      '1': 'sales',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.SaleEvent',
      '10': 'sales'
    },
  ],
};

/// Descriptor for `ListRecentSalesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listRecentSalesResponseDescriptor =
    $convert.base64Decode(
        'ChdMaXN0UmVjZW50U2FsZXNSZXNwb25zZRInCgVzYWxlcxgBIAMoCzIRLnBvcy52MS5TYWxlRX'
        'ZlbnRSBXNhbGVz');

@$core.Deprecated('Use streamSalesRequestDescriptor instead')
const StreamSalesRequest$json = {
  '1': 'StreamSalesRequest',
};

/// Descriptor for `StreamSalesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List streamSalesRequestDescriptor =
    $convert.base64Decode('ChJTdHJlYW1TYWxlc1JlcXVlc3Q=');

@$core.Deprecated('Use heartbeatDescriptor instead')
const Heartbeat$json = {
  '1': 'Heartbeat',
  '2': [
    {'1': 'timestamp', '3': 1, '4': 1, '5': 9, '10': 'timestamp'},
  ],
};

/// Descriptor for `Heartbeat`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List heartbeatDescriptor = $convert
    .base64Decode('CglIZWFydGJlYXQSHAoJdGltZXN0YW1wGAEgASgJUgl0aW1lc3RhbXA=');

@$core.Deprecated('Use streamSalesResponseDescriptor instead')
const StreamSalesResponse$json = {
  '1': 'StreamSalesResponse',
  '2': [
    {
      '1': 'sale',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.SaleEvent',
      '9': 0,
      '10': 'sale'
    },
    {
      '1': 'heartbeat',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Heartbeat',
      '9': 0,
      '10': 'heartbeat'
    },
  ],
  '8': [
    {'1': 'event'},
  ],
};

/// Descriptor for `StreamSalesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List streamSalesResponseDescriptor = $convert.base64Decode(
    'ChNTdHJlYW1TYWxlc1Jlc3BvbnNlEicKBHNhbGUYASABKAsyES5wb3MudjEuU2FsZUV2ZW50SA'
    'BSBHNhbGUSMQoJaGVhcnRiZWF0GAIgASgLMhEucG9zLnYxLkhlYXJ0YmVhdEgAUgloZWFydGJl'
    'YXRCBwoFZXZlbnQ=');

const $core.Map<$core.String, $core.dynamic> SalesMonitorServiceBase$json = {
  '1': 'SalesMonitorService',
  '2': [
    {
      '1': 'GetTodaySummary',
      '2': '.pos.v1.GetTodaySummaryRequest',
      '3': '.pos.v1.GetTodaySummaryResponse'
    },
    {
      '1': 'ListRecentSales',
      '2': '.pos.v1.ListRecentSalesRequest',
      '3': '.pos.v1.ListRecentSalesResponse'
    },
    {
      '1': 'StreamSales',
      '2': '.pos.v1.StreamSalesRequest',
      '3': '.pos.v1.StreamSalesResponse',
      '6': true
    },
  ],
};

@$core.Deprecated('Use salesMonitorServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    SalesMonitorServiceBase$messageJson = {
  '.pos.v1.GetTodaySummaryRequest': GetTodaySummaryRequest$json,
  '.pos.v1.GetTodaySummaryResponse': GetTodaySummaryResponse$json,
  '.pos.v1.TopProductSummary': TopProductSummary$json,
  '.pos.v1.CashierSalesSummary': CashierSalesSummary$json,
  '.pos.v1.HourlySalesPoint': HourlySalesPoint$json,
  '.pos.v1.ListRecentSalesRequest': ListRecentSalesRequest$json,
  '.pos.v1.ListRecentSalesResponse': ListRecentSalesResponse$json,
  '.pos.v1.SaleEvent': SaleEvent$json,
  '.pos.v1.SaleEventItem': SaleEventItem$json,
  '.pos.v1.StreamSalesRequest': StreamSalesRequest$json,
  '.pos.v1.StreamSalesResponse': StreamSalesResponse$json,
  '.pos.v1.Heartbeat': Heartbeat$json,
};

/// Descriptor for `SalesMonitorService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List salesMonitorServiceDescriptor = $convert.base64Decode(
    'ChNTYWxlc01vbml0b3JTZXJ2aWNlElIKD0dldFRvZGF5U3VtbWFyeRIeLnBvcy52MS5HZXRUb2'
    'RheVN1bW1hcnlSZXF1ZXN0Gh8ucG9zLnYxLkdldFRvZGF5U3VtbWFyeVJlc3BvbnNlElIKD0xp'
    'c3RSZWNlbnRTYWxlcxIeLnBvcy52MS5MaXN0UmVjZW50U2FsZXNSZXF1ZXN0Gh8ucG9zLnYxLk'
    'xpc3RSZWNlbnRTYWxlc1Jlc3BvbnNlEkgKC1N0cmVhbVNhbGVzEhoucG9zLnYxLlN0cmVhbVNh'
    'bGVzUmVxdWVzdBobLnBvcy52MS5TdHJlYW1TYWxlc1Jlc3BvbnNlMAE=');
