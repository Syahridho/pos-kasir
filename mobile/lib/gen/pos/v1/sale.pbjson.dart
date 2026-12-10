// This is a generated file - do not edit.
//
// Generated from pos/v1/sale.proto.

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

@$core.Deprecated('Use paymentMethodDescriptor instead')
const PaymentMethod$json = {
  '1': 'PaymentMethod',
  '2': [
    {'1': 'CASH', '2': 0},
    {'1': 'QRIS', '2': 1},
  ],
};

/// Descriptor for `PaymentMethod`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List paymentMethodDescriptor =
    $convert.base64Decode('Cg1QYXltZW50TWV0aG9kEggKBENBU0gQABIICgRRUklTEAE=');

@$core.Deprecated('Use saleItemInputDescriptor instead')
const SaleItemInput$json = {
  '1': 'SaleItemInput',
  '2': [
    {'1': 'product_id', '3': 1, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'qty', '3': 2, '4': 1, '5': 3, '10': 'qty'},
  ],
};

/// Descriptor for `SaleItemInput`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saleItemInputDescriptor = $convert.base64Decode(
    'Cg1TYWxlSXRlbUlucHV0Eh0KCnByb2R1Y3RfaWQYASABKAlSCXByb2R1Y3RJZBIQCgNxdHkYAi'
    'ABKANSA3F0eQ==');

@$core.Deprecated('Use createSaleRequestDescriptor instead')
const CreateSaleRequest$json = {
  '1': 'CreateSaleRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'receipt_no', '3': 2, '4': 1, '5': 9, '10': 'receiptNo'},
    {
      '1': 'items',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.SaleItemInput',
      '10': 'items'
    },
    {'1': 'cash_received', '3': 4, '4': 1, '5': 3, '10': 'cashReceived'},
    {
      '1': 'payment_method',
      '3': 5,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.PaymentMethod',
      '10': 'paymentMethod'
    },
    {'1': 'coupon_code', '3': 6, '4': 1, '5': 9, '10': 'couponCode'},
    {
      '1': 'selected_discount_id',
      '3': 7,
      '4': 1,
      '5': 9,
      '10': 'selectedDiscountId'
    },
  ],
};

/// Descriptor for `CreateSaleRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createSaleRequestDescriptor = $convert.base64Decode(
    'ChFDcmVhdGVTYWxlUmVxdWVzdBIOCgJpZBgBIAEoCVICaWQSHQoKcmVjZWlwdF9ubxgCIAEoCV'
    'IJcmVjZWlwdE5vEisKBWl0ZW1zGAMgAygLMhUucG9zLnYxLlNhbGVJdGVtSW5wdXRSBWl0ZW1z'
    'EiMKDWNhc2hfcmVjZWl2ZWQYBCABKANSDGNhc2hSZWNlaXZlZBI8Cg5wYXltZW50X21ldGhvZB'
    'gFIAEoDjIVLnBvcy52MS5QYXltZW50TWV0aG9kUg1wYXltZW50TWV0aG9kEh8KC2NvdXBvbl9j'
    'b2RlGAYgASgJUgpjb3Vwb25Db2RlEjAKFHNlbGVjdGVkX2Rpc2NvdW50X2lkGAcgASgJUhJzZW'
    'xlY3RlZERpc2NvdW50SWQ=');

@$core.Deprecated('Use createSaleResponseDescriptor instead')
const CreateSaleResponse$json = {
  '1': 'CreateSaleResponse',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'receipt_no', '3': 2, '4': 1, '5': 9, '10': 'receiptNo'},
    {'1': 'total', '3': 3, '4': 1, '5': 3, '10': 'total'},
    {'1': 'cash_received', '3': 4, '4': 1, '5': 3, '10': 'cashReceived'},
    {'1': 'change', '3': 5, '4': 1, '5': 3, '10': 'change'},
    {'1': 'duplicate', '3': 6, '4': 1, '5': 8, '10': 'duplicate'},
    {'1': 'cashier_id', '3': 7, '4': 1, '5': 9, '10': 'cashierId'},
    {'1': 'cashier_name', '3': 8, '4': 1, '5': 9, '10': 'cashierName'},
    {
      '1': 'payment_method',
      '3': 9,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.PaymentMethod',
      '10': 'paymentMethod'
    },
    {'1': 'subtotal', '3': 10, '4': 1, '5': 3, '10': 'subtotal'},
    {'1': 'discount_amount', '3': 11, '4': 1, '5': 3, '10': 'discountAmount'},
    {'1': 'discount_name', '3': 12, '4': 1, '5': 9, '10': 'discountName'},
    {'1': 'coupon_code', '3': 13, '4': 1, '5': 9, '10': 'couponCode'},
  ],
};

/// Descriptor for `CreateSaleResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createSaleResponseDescriptor = $convert.base64Decode(
    'ChJDcmVhdGVTYWxlUmVzcG9uc2USDgoCaWQYASABKAlSAmlkEh0KCnJlY2VpcHRfbm8YAiABKA'
    'lSCXJlY2VpcHRObxIUCgV0b3RhbBgDIAEoA1IFdG90YWwSIwoNY2FzaF9yZWNlaXZlZBgEIAEo'
    'A1IMY2FzaFJlY2VpdmVkEhYKBmNoYW5nZRgFIAEoA1IGY2hhbmdlEhwKCWR1cGxpY2F0ZRgGIA'
    'EoCFIJZHVwbGljYXRlEh0KCmNhc2hpZXJfaWQYByABKAlSCWNhc2hpZXJJZBIhCgxjYXNoaWVy'
    'X25hbWUYCCABKAlSC2Nhc2hpZXJOYW1lEjwKDnBheW1lbnRfbWV0aG9kGAkgASgOMhUucG9zLn'
    'YxLlBheW1lbnRNZXRob2RSDXBheW1lbnRNZXRob2QSGgoIc3VidG90YWwYCiABKANSCHN1YnRv'
    'dGFsEicKD2Rpc2NvdW50X2Ftb3VudBgLIAEoA1IOZGlzY291bnRBbW91bnQSIwoNZGlzY291bn'
    'RfbmFtZRgMIAEoCVIMZGlzY291bnROYW1lEh8KC2NvdXBvbl9jb2RlGA0gASgJUgpjb3Vwb25D'
    'b2Rl');

@$core.Deprecated('Use storeReceiptSettingsDescriptor instead')
const StoreReceiptSettings$json = {
  '1': 'StoreReceiptSettings',
  '2': [
    {'1': 'store_name', '3': 1, '4': 1, '5': 9, '10': 'storeName'},
    {'1': 'address', '3': 2, '4': 1, '5': 9, '10': 'address'},
    {'1': 'phone', '3': 3, '4': 1, '5': 9, '10': 'phone'},
    {'1': 'footer_text', '3': 4, '4': 1, '5': 9, '10': 'footerText'},
  ],
};

/// Descriptor for `StoreReceiptSettings`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List storeReceiptSettingsDescriptor = $convert.base64Decode(
    'ChRTdG9yZVJlY2VpcHRTZXR0aW5ncxIdCgpzdG9yZV9uYW1lGAEgASgJUglzdG9yZU5hbWUSGA'
    'oHYWRkcmVzcxgCIAEoCVIHYWRkcmVzcxIUCgVwaG9uZRgDIAEoCVIFcGhvbmUSHwoLZm9vdGVy'
    'X3RleHQYBCABKAlSCmZvb3RlclRleHQ=');

@$core.Deprecated('Use receiptItemDescriptor instead')
const ReceiptItem$json = {
  '1': 'ReceiptItem',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'price', '3': 2, '4': 1, '5': 3, '10': 'price'},
    {'1': 'qty', '3': 3, '4': 1, '5': 3, '10': 'qty'},
    {'1': 'subtotal', '3': 4, '4': 1, '5': 3, '10': 'subtotal'},
  ],
};

/// Descriptor for `ReceiptItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List receiptItemDescriptor = $convert.base64Decode(
    'CgtSZWNlaXB0SXRlbRISCgRuYW1lGAEgASgJUgRuYW1lEhQKBXByaWNlGAIgASgDUgVwcmljZR'
    'IQCgNxdHkYAyABKANSA3F0eRIaCghzdWJ0b3RhbBgEIAEoA1IIc3VidG90YWw=');

@$core.Deprecated('Use receiptDescriptor instead')
const Receipt$json = {
  '1': 'Receipt',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
    {'1': 'receipt_no', '3': 2, '4': 1, '5': 9, '10': 'receiptNo'},
    {'1': 'created_at', '3': 3, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'cashier_name', '3': 4, '4': 1, '5': 9, '10': 'cashierName'},
    {
      '1': 'payment_method',
      '3': 5,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.PaymentMethod',
      '10': 'paymentMethod'
    },
    {
      '1': 'items',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.ReceiptItem',
      '10': 'items'
    },
    {'1': 'total', '3': 7, '4': 1, '5': 3, '10': 'total'},
    {'1': 'cash_received', '3': 8, '4': 1, '5': 3, '10': 'cashReceived'},
    {'1': 'change', '3': 9, '4': 1, '5': 3, '10': 'change'},
    {
      '1': 'store',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.StoreReceiptSettings',
      '10': 'store'
    },
    {'1': 'subtotal', '3': 11, '4': 1, '5': 3, '10': 'subtotal'},
    {'1': 'discount_amount', '3': 12, '4': 1, '5': 3, '10': 'discountAmount'},
    {'1': 'discount_name', '3': 13, '4': 1, '5': 9, '10': 'discountName'},
    {'1': 'coupon_code', '3': 14, '4': 1, '5': 9, '10': 'couponCode'},
    {'1': 'status', '3': 15, '4': 1, '5': 9, '10': 'status'},
    {'1': 'voided_at', '3': 16, '4': 1, '5': 9, '10': 'voidedAt'},
    {'1': 'voided_by_name', '3': 17, '4': 1, '5': 9, '10': 'voidedByName'},
    {'1': 'void_reason_code', '3': 18, '4': 1, '5': 9, '10': 'voidReasonCode'},
    {'1': 'void_note', '3': 19, '4': 1, '5': 9, '10': 'voidNote'},
    {'1': 'refund_amount', '3': 20, '4': 1, '5': 3, '10': 'refundAmount'},
    {'1': 'refund_method', '3': 21, '4': 1, '5': 9, '10': 'refundMethod'},
    {'1': 'source', '3': 22, '4': 1, '5': 9, '10': 'source'},
    {'1': 'needs_review', '3': 23, '4': 1, '5': 8, '10': 'needsReview'},
    {'1': 'review_reason', '3': 24, '4': 1, '5': 9, '10': 'reviewReason'},
    {
      '1': 'client_receipt_no',
      '3': 25,
      '4': 1,
      '5': 9,
      '10': 'clientReceiptNo'
    },
  ],
};

/// Descriptor for `Receipt`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List receiptDescriptor = $convert.base64Decode(
    'CgdSZWNlaXB0EiUKDnRyYW5zYWN0aW9uX2lkGAEgASgJUg10cmFuc2FjdGlvbklkEh0KCnJlY2'
    'VpcHRfbm8YAiABKAlSCXJlY2VpcHRObxIdCgpjcmVhdGVkX2F0GAMgASgJUgljcmVhdGVkQXQS'
    'IQoMY2FzaGllcl9uYW1lGAQgASgJUgtjYXNoaWVyTmFtZRI8Cg5wYXltZW50X21ldGhvZBgFIA'
    'EoDjIVLnBvcy52MS5QYXltZW50TWV0aG9kUg1wYXltZW50TWV0aG9kEikKBWl0ZW1zGAYgAygL'
    'MhMucG9zLnYxLlJlY2VpcHRJdGVtUgVpdGVtcxIUCgV0b3RhbBgHIAEoA1IFdG90YWwSIwoNY2'
    'FzaF9yZWNlaXZlZBgIIAEoA1IMY2FzaFJlY2VpdmVkEhYKBmNoYW5nZRgJIAEoA1IGY2hhbmdl'
    'EjIKBXN0b3JlGAogASgLMhwucG9zLnYxLlN0b3JlUmVjZWlwdFNldHRpbmdzUgVzdG9yZRIaCg'
    'hzdWJ0b3RhbBgLIAEoA1IIc3VidG90YWwSJwoPZGlzY291bnRfYW1vdW50GAwgASgDUg5kaXNj'
    'b3VudEFtb3VudBIjCg1kaXNjb3VudF9uYW1lGA0gASgJUgxkaXNjb3VudE5hbWUSHwoLY291cG'
    '9uX2NvZGUYDiABKAlSCmNvdXBvbkNvZGUSFgoGc3RhdHVzGA8gASgJUgZzdGF0dXMSGwoJdm9p'
    'ZGVkX2F0GBAgASgJUgh2b2lkZWRBdBIkCg52b2lkZWRfYnlfbmFtZRgRIAEoCVIMdm9pZGVkQn'
    'lOYW1lEigKEHZvaWRfcmVhc29uX2NvZGUYEiABKAlSDnZvaWRSZWFzb25Db2RlEhsKCXZvaWRf'
    'bm90ZRgTIAEoCVIIdm9pZE5vdGUSIwoNcmVmdW5kX2Ftb3VudBgUIAEoA1IMcmVmdW5kQW1vdW'
    '50EiMKDXJlZnVuZF9tZXRob2QYFSABKAlSDHJlZnVuZE1ldGhvZBIWCgZzb3VyY2UYFiABKAlS'
    'BnNvdXJjZRIhCgxuZWVkc19yZXZpZXcYFyABKAhSC25lZWRzUmV2aWV3EiMKDXJldmlld19yZW'
    'Fzb24YGCABKAlSDHJldmlld1JlYXNvbhIqChFjbGllbnRfcmVjZWlwdF9ubxgZIAEoCVIPY2xp'
    'ZW50UmVjZWlwdE5v');

@$core.Deprecated('Use getReceiptRequestDescriptor instead')
const GetReceiptRequest$json = {
  '1': 'GetReceiptRequest',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
  ],
};

/// Descriptor for `GetReceiptRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getReceiptRequestDescriptor = $convert.base64Decode(
    'ChFHZXRSZWNlaXB0UmVxdWVzdBIlCg50cmFuc2FjdGlvbl9pZBgBIAEoCVINdHJhbnNhY3Rpb2'
    '5JZA==');

@$core.Deprecated('Use getReceiptResponseDescriptor instead')
const GetReceiptResponse$json = {
  '1': 'GetReceiptResponse',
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

/// Descriptor for `GetReceiptResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getReceiptResponseDescriptor = $convert.base64Decode(
    'ChJHZXRSZWNlaXB0UmVzcG9uc2USKQoHcmVjZWlwdBgBIAEoCzIPLnBvcy52MS5SZWNlaXB0Ug'
    'dyZWNlaXB0');

@$core.Deprecated('Use getStoreReceiptSettingsRequestDescriptor instead')
const GetStoreReceiptSettingsRequest$json = {
  '1': 'GetStoreReceiptSettingsRequest',
};

/// Descriptor for `GetStoreReceiptSettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getStoreReceiptSettingsRequestDescriptor =
    $convert.base64Decode('Ch5HZXRTdG9yZVJlY2VpcHRTZXR0aW5nc1JlcXVlc3Q=');

@$core.Deprecated('Use getStoreReceiptSettingsResponseDescriptor instead')
const GetStoreReceiptSettingsResponse$json = {
  '1': 'GetStoreReceiptSettingsResponse',
  '2': [
    {
      '1': 'settings',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.StoreReceiptSettings',
      '10': 'settings'
    },
  ],
};

/// Descriptor for `GetStoreReceiptSettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getStoreReceiptSettingsResponseDescriptor =
    $convert.base64Decode(
        'Ch9HZXRTdG9yZVJlY2VpcHRTZXR0aW5nc1Jlc3BvbnNlEjgKCHNldHRpbmdzGAEgASgLMhwucG'
        '9zLnYxLlN0b3JlUmVjZWlwdFNldHRpbmdzUghzZXR0aW5ncw==');

@$core.Deprecated('Use updateStoreReceiptSettingsRequestDescriptor instead')
const UpdateStoreReceiptSettingsRequest$json = {
  '1': 'UpdateStoreReceiptSettingsRequest',
  '2': [
    {
      '1': 'settings',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.StoreReceiptSettings',
      '10': 'settings'
    },
  ],
};

/// Descriptor for `UpdateStoreReceiptSettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateStoreReceiptSettingsRequestDescriptor =
    $convert.base64Decode(
        'CiFVcGRhdGVTdG9yZVJlY2VpcHRTZXR0aW5nc1JlcXVlc3QSOAoIc2V0dGluZ3MYASABKAsyHC'
        '5wb3MudjEuU3RvcmVSZWNlaXB0U2V0dGluZ3NSCHNldHRpbmdz');

@$core.Deprecated('Use updateStoreReceiptSettingsResponseDescriptor instead')
const UpdateStoreReceiptSettingsResponse$json = {
  '1': 'UpdateStoreReceiptSettingsResponse',
  '2': [
    {
      '1': 'settings',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.StoreReceiptSettings',
      '10': 'settings'
    },
  ],
};

/// Descriptor for `UpdateStoreReceiptSettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateStoreReceiptSettingsResponseDescriptor =
    $convert.base64Decode(
        'CiJVcGRhdGVTdG9yZVJlY2VpcHRTZXR0aW5nc1Jlc3BvbnNlEjgKCHNldHRpbmdzGAEgASgLMh'
        'wucG9zLnYxLlN0b3JlUmVjZWlwdFNldHRpbmdzUghzZXR0aW5ncw==');

@$core.Deprecated('Use qrisSettingsDescriptor instead')
const QrisSettings$json = {
  '1': 'QrisSettings',
  '2': [
    {'1': 'configured', '3': 1, '4': 1, '5': 8, '10': 'configured'},
    {'1': 'merchant_name', '3': 2, '4': 1, '5': 9, '10': 'merchantName'},
    {'1': 'nmid', '3': 3, '4': 1, '5': 9, '10': 'nmid'},
  ],
};

/// Descriptor for `QrisSettings`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List qrisSettingsDescriptor = $convert.base64Decode(
    'CgxRcmlzU2V0dGluZ3MSHgoKY29uZmlndXJlZBgBIAEoCFIKY29uZmlndXJlZBIjCg1tZXJjaG'
    'FudF9uYW1lGAIgASgJUgxtZXJjaGFudE5hbWUSEgoEbm1pZBgDIAEoCVIEbm1pZA==');

@$core.Deprecated('Use getQrisSettingsRequestDescriptor instead')
const GetQrisSettingsRequest$json = {
  '1': 'GetQrisSettingsRequest',
};

/// Descriptor for `GetQrisSettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getQrisSettingsRequestDescriptor =
    $convert.base64Decode('ChZHZXRRcmlzU2V0dGluZ3NSZXF1ZXN0');

@$core.Deprecated('Use getQrisSettingsResponseDescriptor instead')
const GetQrisSettingsResponse$json = {
  '1': 'GetQrisSettingsResponse',
  '2': [
    {
      '1': 'settings',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.QrisSettings',
      '10': 'settings'
    },
  ],
};

/// Descriptor for `GetQrisSettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getQrisSettingsResponseDescriptor =
    $convert.base64Decode(
        'ChdHZXRRcmlzU2V0dGluZ3NSZXNwb25zZRIwCghzZXR0aW5ncxgBIAEoCzIULnBvcy52MS5Rcm'
        'lzU2V0dGluZ3NSCHNldHRpbmdz');

@$core.Deprecated('Use updateQrisSettingsRequestDescriptor instead')
const UpdateQrisSettingsRequest$json = {
  '1': 'UpdateQrisSettingsRequest',
  '2': [
    {
      '1': 'qris_static_payload',
      '3': 1,
      '4': 1,
      '5': 9,
      '10': 'qrisStaticPayload'
    },
  ],
};

/// Descriptor for `UpdateQrisSettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateQrisSettingsRequestDescriptor =
    $convert.base64Decode(
        'ChlVcGRhdGVRcmlzU2V0dGluZ3NSZXF1ZXN0Ei4KE3FyaXNfc3RhdGljX3BheWxvYWQYASABKA'
        'lSEXFyaXNTdGF0aWNQYXlsb2Fk');

@$core.Deprecated('Use updateQrisSettingsResponseDescriptor instead')
const UpdateQrisSettingsResponse$json = {
  '1': 'UpdateQrisSettingsResponse',
  '2': [
    {
      '1': 'settings',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.QrisSettings',
      '10': 'settings'
    },
  ],
};

/// Descriptor for `UpdateQrisSettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateQrisSettingsResponseDescriptor =
    $convert.base64Decode(
        'ChpVcGRhdGVRcmlzU2V0dGluZ3NSZXNwb25zZRIwCghzZXR0aW5ncxgBIAEoCzIULnBvcy52MS'
        '5RcmlzU2V0dGluZ3NSCHNldHRpbmdz');

@$core.Deprecated('Use createQrisPaymentRequestDescriptor instead')
const CreateQrisPaymentRequest$json = {
  '1': 'CreateQrisPaymentRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'receipt_no', '3': 2, '4': 1, '5': 9, '10': 'receiptNo'},
    {
      '1': 'items',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.SaleItemInput',
      '10': 'items'
    },
    {'1': 'coupon_code', '3': 4, '4': 1, '5': 9, '10': 'couponCode'},
    {
      '1': 'selected_discount_id',
      '3': 5,
      '4': 1,
      '5': 9,
      '10': 'selectedDiscountId'
    },
  ],
};

/// Descriptor for `CreateQrisPaymentRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createQrisPaymentRequestDescriptor = $convert.base64Decode(
    'ChhDcmVhdGVRcmlzUGF5bWVudFJlcXVlc3QSDgoCaWQYASABKAlSAmlkEh0KCnJlY2VpcHRfbm'
    '8YAiABKAlSCXJlY2VpcHRObxIrCgVpdGVtcxgDIAMoCzIVLnBvcy52MS5TYWxlSXRlbUlucHV0'
    'UgVpdGVtcxIfCgtjb3Vwb25fY29kZRgEIAEoCVIKY291cG9uQ29kZRIwChRzZWxlY3RlZF9kaX'
    'Njb3VudF9pZBgFIAEoCVISc2VsZWN0ZWREaXNjb3VudElk');

@$core.Deprecated('Use createQrisPaymentResponseDescriptor instead')
const CreateQrisPaymentResponse$json = {
  '1': 'CreateQrisPaymentResponse',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
    {'1': 'receipt_no', '3': 2, '4': 1, '5': 9, '10': 'receiptNo'},
    {'1': 'total', '3': 3, '4': 1, '5': 3, '10': 'total'},
    {'1': 'dynamic_payload', '3': 4, '4': 1, '5': 9, '10': 'dynamicPayload'},
    {'1': 'merchant_name', '3': 5, '4': 1, '5': 9, '10': 'merchantName'},
    {'1': 'subtotal', '3': 6, '4': 1, '5': 3, '10': 'subtotal'},
    {'1': 'discount_amount', '3': 7, '4': 1, '5': 3, '10': 'discountAmount'},
    {'1': 'discount_name', '3': 8, '4': 1, '5': 9, '10': 'discountName'},
    {'1': 'coupon_code', '3': 9, '4': 1, '5': 9, '10': 'couponCode'},
  ],
};

/// Descriptor for `CreateQrisPaymentResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createQrisPaymentResponseDescriptor = $convert.base64Decode(
    'ChlDcmVhdGVRcmlzUGF5bWVudFJlc3BvbnNlEiUKDnRyYW5zYWN0aW9uX2lkGAEgASgJUg10cm'
    'Fuc2FjdGlvbklkEh0KCnJlY2VpcHRfbm8YAiABKAlSCXJlY2VpcHRObxIUCgV0b3RhbBgDIAEo'
    'A1IFdG90YWwSJwoPZHluYW1pY19wYXlsb2FkGAQgASgJUg5keW5hbWljUGF5bG9hZBIjCg1tZX'
    'JjaGFudF9uYW1lGAUgASgJUgxtZXJjaGFudE5hbWUSGgoIc3VidG90YWwYBiABKANSCHN1YnRv'
    'dGFsEicKD2Rpc2NvdW50X2Ftb3VudBgHIAEoA1IOZGlzY291bnRBbW91bnQSIwoNZGlzY291bn'
    'RfbmFtZRgIIAEoCVIMZGlzY291bnROYW1lEh8KC2NvdXBvbl9jb2RlGAkgASgJUgpjb3Vwb25D'
    'b2Rl');

@$core.Deprecated('Use confirmQrisPaymentRequestDescriptor instead')
const ConfirmQrisPaymentRequest$json = {
  '1': 'ConfirmQrisPaymentRequest',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
  ],
};

/// Descriptor for `ConfirmQrisPaymentRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmQrisPaymentRequestDescriptor =
    $convert.base64Decode(
        'ChlDb25maXJtUXJpc1BheW1lbnRSZXF1ZXN0EiUKDnRyYW5zYWN0aW9uX2lkGAEgASgJUg10cm'
        'Fuc2FjdGlvbklk');

@$core.Deprecated('Use getStockFeatureSettingRequestDescriptor instead')
const GetStockFeatureSettingRequest$json = {
  '1': 'GetStockFeatureSettingRequest',
};

/// Descriptor for `GetStockFeatureSettingRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getStockFeatureSettingRequestDescriptor =
    $convert.base64Decode('Ch1HZXRTdG9ja0ZlYXR1cmVTZXR0aW5nUmVxdWVzdA==');

@$core.Deprecated('Use getStockFeatureSettingResponseDescriptor instead')
const GetStockFeatureSettingResponse$json = {
  '1': 'GetStockFeatureSettingResponse',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '10': 'enabled'},
  ],
};

/// Descriptor for `GetStockFeatureSettingResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getStockFeatureSettingResponseDescriptor =
    $convert.base64Decode(
        'Ch5HZXRTdG9ja0ZlYXR1cmVTZXR0aW5nUmVzcG9uc2USGAoHZW5hYmxlZBgBIAEoCFIHZW5hYm'
        'xlZA==');

@$core.Deprecated('Use updateStockFeatureSettingRequestDescriptor instead')
const UpdateStockFeatureSettingRequest$json = {
  '1': 'UpdateStockFeatureSettingRequest',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '10': 'enabled'},
  ],
};

/// Descriptor for `UpdateStockFeatureSettingRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateStockFeatureSettingRequestDescriptor =
    $convert.base64Decode(
        'CiBVcGRhdGVTdG9ja0ZlYXR1cmVTZXR0aW5nUmVxdWVzdBIYCgdlbmFibGVkGAEgASgIUgdlbm'
        'FibGVk');

@$core.Deprecated('Use updateStockFeatureSettingResponseDescriptor instead')
const UpdateStockFeatureSettingResponse$json = {
  '1': 'UpdateStockFeatureSettingResponse',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '10': 'enabled'},
  ],
};

/// Descriptor for `UpdateStockFeatureSettingResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateStockFeatureSettingResponseDescriptor =
    $convert.base64Decode(
        'CiFVcGRhdGVTdG9ja0ZlYXR1cmVTZXR0aW5nUmVzcG9uc2USGAoHZW5hYmxlZBgBIAEoCFIHZW'
        '5hYmxlZA==');

@$core.Deprecated('Use voidSaleRequestDescriptor instead')
const VoidSaleRequest$json = {
  '1': 'VoidSaleRequest',
  '2': [
    {'1': 'sale_id', '3': 1, '4': 1, '5': 9, '10': 'saleId'},
    {'1': 'reason_code', '3': 2, '4': 1, '5': 9, '10': 'reasonCode'},
    {'1': 'note', '3': 3, '4': 1, '5': 9, '10': 'note'},
    {'1': 'owner_pin', '3': 4, '4': 1, '5': 9, '10': 'ownerPin'},
  ],
};

/// Descriptor for `VoidSaleRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List voidSaleRequestDescriptor = $convert.base64Decode(
    'Cg9Wb2lkU2FsZVJlcXVlc3QSFwoHc2FsZV9pZBgBIAEoCVIGc2FsZUlkEh8KC3JlYXNvbl9jb2'
    'RlGAIgASgJUgpyZWFzb25Db2RlEhIKBG5vdGUYAyABKAlSBG5vdGUSGwoJb3duZXJfcGluGAQg'
    'ASgJUghvd25lclBpbg==');

@$core.Deprecated('Use voidedStockItemDescriptor instead')
const VoidedStockItem$json = {
  '1': 'VoidedStockItem',
  '2': [
    {'1': 'product_id', '3': 1, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'product_name', '3': 2, '4': 1, '5': 9, '10': 'productName'},
    {'1': 'restored_qty', '3': 3, '4': 1, '5': 5, '10': 'restoredQty'},
  ],
};

/// Descriptor for `VoidedStockItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List voidedStockItemDescriptor = $convert.base64Decode(
    'Cg9Wb2lkZWRTdG9ja0l0ZW0SHQoKcHJvZHVjdF9pZBgBIAEoCVIJcHJvZHVjdElkEiEKDHByb2'
    'R1Y3RfbmFtZRgCIAEoCVILcHJvZHVjdE5hbWUSIQoMcmVzdG9yZWRfcXR5GAMgASgFUgtyZXN0'
    'b3JlZFF0eQ==');

@$core.Deprecated('Use voidSaleResponseDescriptor instead')
const VoidSaleResponse$json = {
  '1': 'VoidSaleResponse',
  '2': [
    {'1': 'sale_id', '3': 1, '4': 1, '5': 9, '10': 'saleId'},
    {'1': 'receipt_no', '3': 2, '4': 1, '5': 9, '10': 'receiptNo'},
    {'1': 'status', '3': 3, '4': 1, '5': 9, '10': 'status'},
    {'1': 'voided_at', '3': 4, '4': 1, '5': 9, '10': 'voidedAt'},
    {
      '1': 'restored_items',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.VoidedStockItem',
      '10': 'restoredItems'
    },
    {'1': 'coupon_restored', '3': 6, '4': 1, '5': 8, '10': 'couponRestored'},
    {'1': 'refund_amount', '3': 7, '4': 1, '5': 3, '10': 'refundAmount'},
    {'1': 'refund_method', '3': 8, '4': 1, '5': 9, '10': 'refundMethod'},
  ],
};

/// Descriptor for `VoidSaleResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List voidSaleResponseDescriptor = $convert.base64Decode(
    'ChBWb2lkU2FsZVJlc3BvbnNlEhcKB3NhbGVfaWQYASABKAlSBnNhbGVJZBIdCgpyZWNlaXB0X2'
    '5vGAIgASgJUglyZWNlaXB0Tm8SFgoGc3RhdHVzGAMgASgJUgZzdGF0dXMSGwoJdm9pZGVkX2F0'
    'GAQgASgJUgh2b2lkZWRBdBI+Cg5yZXN0b3JlZF9pdGVtcxgFIAMoCzIXLnBvcy52MS5Wb2lkZW'
    'RTdG9ja0l0ZW1SDXJlc3RvcmVkSXRlbXMSJwoPY291cG9uX3Jlc3RvcmVkGAYgASgIUg5jb3Vw'
    'b25SZXN0b3JlZBIjCg1yZWZ1bmRfYW1vdW50GAcgASgDUgxyZWZ1bmRBbW91bnQSIwoNcmVmdW'
    '5kX21ldGhvZBgIIAEoCVIMcmVmdW5kTWV0aG9k');

@$core.Deprecated('Use voidSettingsDescriptor instead')
const VoidSettings$json = {
  '1': 'VoidSettings',
  '2': [
    {'1': 'has_pin', '3': 1, '4': 1, '5': 8, '10': 'hasPin'},
    {
      '1': 'employee_void_window_minutes',
      '3': 2,
      '4': 1,
      '5': 5,
      '10': 'employeeVoidWindowMinutes'
    },
  ],
};

/// Descriptor for `VoidSettings`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List voidSettingsDescriptor = $convert.base64Decode(
    'CgxWb2lkU2V0dGluZ3MSFwoHaGFzX3BpbhgBIAEoCFIGaGFzUGluEj8KHGVtcGxveWVlX3ZvaW'
    'Rfd2luZG93X21pbnV0ZXMYAiABKAVSGWVtcGxveWVlVm9pZFdpbmRvd01pbnV0ZXM=');

@$core.Deprecated('Use getVoidSettingsRequestDescriptor instead')
const GetVoidSettingsRequest$json = {
  '1': 'GetVoidSettingsRequest',
};

/// Descriptor for `GetVoidSettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getVoidSettingsRequestDescriptor =
    $convert.base64Decode('ChZHZXRWb2lkU2V0dGluZ3NSZXF1ZXN0');

@$core.Deprecated('Use getVoidSettingsResponseDescriptor instead')
const GetVoidSettingsResponse$json = {
  '1': 'GetVoidSettingsResponse',
  '2': [
    {
      '1': 'settings',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.VoidSettings',
      '10': 'settings'
    },
  ],
};

/// Descriptor for `GetVoidSettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getVoidSettingsResponseDescriptor =
    $convert.base64Decode(
        'ChdHZXRWb2lkU2V0dGluZ3NSZXNwb25zZRIwCghzZXR0aW5ncxgBIAEoCzIULnBvcy52MS5Wb2'
        'lkU2V0dGluZ3NSCHNldHRpbmdz');

@$core.Deprecated('Use setVoidPinRequestDescriptor instead')
const SetVoidPinRequest$json = {
  '1': 'SetVoidPinRequest',
  '2': [
    {'1': 'new_pin', '3': 1, '4': 1, '5': 9, '10': 'newPin'},
    {'1': 'current_pin', '3': 2, '4': 1, '5': 9, '10': 'currentPin'},
  ],
};

/// Descriptor for `SetVoidPinRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setVoidPinRequestDescriptor = $convert.base64Decode(
    'ChFTZXRWb2lkUGluUmVxdWVzdBIXCgduZXdfcGluGAEgASgJUgZuZXdQaW4SHwoLY3VycmVudF'
    '9waW4YAiABKAlSCmN1cnJlbnRQaW4=');

@$core.Deprecated('Use setVoidPinResponseDescriptor instead')
const SetVoidPinResponse$json = {
  '1': 'SetVoidPinResponse',
  '2': [
    {'1': 'has_pin', '3': 1, '4': 1, '5': 8, '10': 'hasPin'},
  ],
};

/// Descriptor for `SetVoidPinResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setVoidPinResponseDescriptor =
    $convert.base64Decode(
        'ChJTZXRWb2lkUGluUmVzcG9uc2USFwoHaGFzX3BpbhgBIAEoCFIGaGFzUGlu');

@$core.Deprecated('Use updateVoidSettingsRequestDescriptor instead')
const UpdateVoidSettingsRequest$json = {
  '1': 'UpdateVoidSettingsRequest',
  '2': [
    {
      '1': 'employee_void_window_minutes',
      '3': 1,
      '4': 1,
      '5': 5,
      '10': 'employeeVoidWindowMinutes'
    },
  ],
};

/// Descriptor for `UpdateVoidSettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateVoidSettingsRequestDescriptor =
    $convert.base64Decode(
        'ChlVcGRhdGVWb2lkU2V0dGluZ3NSZXF1ZXN0Ej8KHGVtcGxveWVlX3ZvaWRfd2luZG93X21pbn'
        'V0ZXMYASABKAVSGWVtcGxveWVlVm9pZFdpbmRvd01pbnV0ZXM=');

@$core.Deprecated('Use updateVoidSettingsResponseDescriptor instead')
const UpdateVoidSettingsResponse$json = {
  '1': 'UpdateVoidSettingsResponse',
  '2': [
    {
      '1': 'settings',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.VoidSettings',
      '10': 'settings'
    },
  ],
};

/// Descriptor for `UpdateVoidSettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateVoidSettingsResponseDescriptor =
    $convert.base64Decode(
        'ChpVcGRhdGVWb2lkU2V0dGluZ3NSZXNwb25zZRIwCghzZXR0aW5ncxgBIAEoCzIULnBvcy52MS'
        '5Wb2lkU2V0dGluZ3NSCHNldHRpbmdz');

@$core.Deprecated('Use offlineSaleItemInputDescriptor instead')
const OfflineSaleItemInput$json = {
  '1': 'OfflineSaleItemInput',
  '2': [
    {'1': 'product_id', '3': 1, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'qty', '3': 2, '4': 1, '5': 3, '10': 'qty'},
    {'1': 'client_unit_price', '3': 3, '4': 1, '5': 3, '10': 'clientUnitPrice'},
    {'1': 'product_name', '3': 4, '4': 1, '5': 9, '10': 'productName'},
  ],
};

/// Descriptor for `OfflineSaleItemInput`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List offlineSaleItemInputDescriptor = $convert.base64Decode(
    'ChRPZmZsaW5lU2FsZUl0ZW1JbnB1dBIdCgpwcm9kdWN0X2lkGAEgASgJUglwcm9kdWN0SWQSEA'
    'oDcXR5GAIgASgDUgNxdHkSKgoRY2xpZW50X3VuaXRfcHJpY2UYAyABKANSD2NsaWVudFVuaXRQ'
    'cmljZRIhCgxwcm9kdWN0X25hbWUYBCABKAlSC3Byb2R1Y3ROYW1l');

@$core.Deprecated('Use offlineSaleInputDescriptor instead')
const OfflineSaleInput$json = {
  '1': 'OfflineSaleInput',
  '2': [
    {'1': 'client_sale_id', '3': 1, '4': 1, '5': 9, '10': 'clientSaleId'},
    {'1': 'client_receipt_no', '3': 2, '4': 1, '5': 9, '10': 'clientReceiptNo'},
    {'1': 'device_id', '3': 3, '4': 1, '5': 9, '10': 'deviceId'},
    {'1': 'occurred_at', '3': 4, '4': 1, '5': 9, '10': 'occurredAt'},
    {'1': 'cashier_id', '3': 5, '4': 1, '5': 9, '10': 'cashierId'},
    {
      '1': 'items',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.OfflineSaleItemInput',
      '10': 'items'
    },
    {'1': 'cash_received', '3': 7, '4': 1, '5': 3, '10': 'cashReceived'},
    {'1': 'shift_id', '3': 8, '4': 1, '5': 9, '10': 'shiftId'},
  ],
};

/// Descriptor for `OfflineSaleInput`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List offlineSaleInputDescriptor = $convert.base64Decode(
    'ChBPZmZsaW5lU2FsZUlucHV0EiQKDmNsaWVudF9zYWxlX2lkGAEgASgJUgxjbGllbnRTYWxlSW'
    'QSKgoRY2xpZW50X3JlY2VpcHRfbm8YAiABKAlSD2NsaWVudFJlY2VpcHRObxIbCglkZXZpY2Vf'
    'aWQYAyABKAlSCGRldmljZUlkEh8KC29jY3VycmVkX2F0GAQgASgJUgpvY2N1cnJlZEF0Eh0KCm'
    'Nhc2hpZXJfaWQYBSABKAlSCWNhc2hpZXJJZBIyCgVpdGVtcxgGIAMoCzIcLnBvcy52MS5PZmZs'
    'aW5lU2FsZUl0ZW1JbnB1dFIFaXRlbXMSIwoNY2FzaF9yZWNlaXZlZBgHIAEoA1IMY2FzaFJlY2'
    'VpdmVkEhkKCHNoaWZ0X2lkGAggASgJUgdzaGlmdElk');

@$core.Deprecated('Use syncOfflineSalesRequestDescriptor instead')
const SyncOfflineSalesRequest$json = {
  '1': 'SyncOfflineSalesRequest',
  '2': [
    {
      '1': 'sales',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.OfflineSaleInput',
      '10': 'sales'
    },
  ],
};

/// Descriptor for `SyncOfflineSalesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncOfflineSalesRequestDescriptor =
    $convert.base64Decode(
        'ChdTeW5jT2ZmbGluZVNhbGVzUmVxdWVzdBIuCgVzYWxlcxgBIAMoCzIYLnBvcy52MS5PZmZsaW'
        '5lU2FsZUlucHV0UgVzYWxlcw==');

@$core.Deprecated('Use offlineSyncItemResultDescriptor instead')
const OfflineSyncItemResult$json = {
  '1': 'OfflineSyncItemResult',
  '2': [
    {'1': 'client_sale_id', '3': 1, '4': 1, '5': 9, '10': 'clientSaleId'},
    {'1': 'status', '3': 2, '4': 1, '5': 9, '10': 'status'},
    {'1': 'sale_id', '3': 3, '4': 1, '5': 9, '10': 'saleId'},
    {'1': 'receipt_no', '3': 4, '4': 1, '5': 9, '10': 'receiptNo'},
    {'1': 'needs_review', '3': 5, '4': 1, '5': 8, '10': 'needsReview'},
    {'1': 'review_reason', '3': 6, '4': 1, '5': 9, '10': 'reviewReason'},
    {'1': 'message', '3': 7, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `OfflineSyncItemResult`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List offlineSyncItemResultDescriptor = $convert.base64Decode(
    'ChVPZmZsaW5lU3luY0l0ZW1SZXN1bHQSJAoOY2xpZW50X3NhbGVfaWQYASABKAlSDGNsaWVudF'
    'NhbGVJZBIWCgZzdGF0dXMYAiABKAlSBnN0YXR1cxIXCgdzYWxlX2lkGAMgASgJUgZzYWxlSWQS'
    'HQoKcmVjZWlwdF9ubxgEIAEoCVIJcmVjZWlwdE5vEiEKDG5lZWRzX3JldmlldxgFIAEoCFILbm'
    'VlZHNSZXZpZXcSIwoNcmV2aWV3X3JlYXNvbhgGIAEoCVIMcmV2aWV3UmVhc29uEhgKB21lc3Nh'
    'Z2UYByABKAlSB21lc3NhZ2U=');

@$core.Deprecated('Use syncOfflineSalesResponseDescriptor instead')
const SyncOfflineSalesResponse$json = {
  '1': 'SyncOfflineSalesResponse',
  '2': [
    {
      '1': 'results',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.OfflineSyncItemResult',
      '10': 'results'
    },
  ],
};

/// Descriptor for `SyncOfflineSalesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncOfflineSalesResponseDescriptor =
    $convert.base64Decode(
        'ChhTeW5jT2ZmbGluZVNhbGVzUmVzcG9uc2USNwoHcmVzdWx0cxgBIAMoCzIdLnBvcy52MS5PZm'
        'ZsaW5lU3luY0l0ZW1SZXN1bHRSB3Jlc3VsdHM=');

@$core.Deprecated('Use markSaleReviewedRequestDescriptor instead')
const MarkSaleReviewedRequest$json = {
  '1': 'MarkSaleReviewedRequest',
  '2': [
    {'1': 'sale_id', '3': 1, '4': 1, '5': 9, '10': 'saleId'},
  ],
};

/// Descriptor for `MarkSaleReviewedRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markSaleReviewedRequestDescriptor =
    $convert.base64Decode(
        'ChdNYXJrU2FsZVJldmlld2VkUmVxdWVzdBIXCgdzYWxlX2lkGAEgASgJUgZzYWxlSWQ=');

@$core.Deprecated('Use markSaleReviewedResponseDescriptor instead')
const MarkSaleReviewedResponse$json = {
  '1': 'MarkSaleReviewedResponse',
  '2': [
    {'1': 'sale_id', '3': 1, '4': 1, '5': 9, '10': 'saleId'},
    {'1': 'needs_review', '3': 2, '4': 1, '5': 8, '10': 'needsReview'},
  ],
};

/// Descriptor for `MarkSaleReviewedResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markSaleReviewedResponseDescriptor =
    $convert.base64Decode(
        'ChhNYXJrU2FsZVJldmlld2VkUmVzcG9uc2USFwoHc2FsZV9pZBgBIAEoCVIGc2FsZUlkEiEKDG'
        '5lZWRzX3JldmlldxgCIAEoCFILbmVlZHNSZXZpZXc=');

const $core.Map<$core.String, $core.dynamic> SaleServiceBase$json = {
  '1': 'SaleService',
  '2': [
    {
      '1': 'CreateSale',
      '2': '.pos.v1.CreateSaleRequest',
      '3': '.pos.v1.CreateSaleResponse'
    },
    {
      '1': 'GetReceipt',
      '2': '.pos.v1.GetReceiptRequest',
      '3': '.pos.v1.GetReceiptResponse'
    },
    {
      '1': 'GetStoreReceiptSettings',
      '2': '.pos.v1.GetStoreReceiptSettingsRequest',
      '3': '.pos.v1.GetStoreReceiptSettingsResponse'
    },
    {
      '1': 'UpdateStoreReceiptSettings',
      '2': '.pos.v1.UpdateStoreReceiptSettingsRequest',
      '3': '.pos.v1.UpdateStoreReceiptSettingsResponse'
    },
    {
      '1': 'GetQrisSettings',
      '2': '.pos.v1.GetQrisSettingsRequest',
      '3': '.pos.v1.GetQrisSettingsResponse'
    },
    {
      '1': 'UpdateQrisSettings',
      '2': '.pos.v1.UpdateQrisSettingsRequest',
      '3': '.pos.v1.UpdateQrisSettingsResponse'
    },
    {
      '1': 'CreateQrisPayment',
      '2': '.pos.v1.CreateQrisPaymentRequest',
      '3': '.pos.v1.CreateQrisPaymentResponse'
    },
    {
      '1': 'ConfirmQrisPayment',
      '2': '.pos.v1.ConfirmQrisPaymentRequest',
      '3': '.pos.v1.CreateSaleResponse'
    },
    {
      '1': 'GetStockFeatureSetting',
      '2': '.pos.v1.GetStockFeatureSettingRequest',
      '3': '.pos.v1.GetStockFeatureSettingResponse'
    },
    {
      '1': 'UpdateStockFeatureSetting',
      '2': '.pos.v1.UpdateStockFeatureSettingRequest',
      '3': '.pos.v1.UpdateStockFeatureSettingResponse'
    },
    {
      '1': 'VoidSale',
      '2': '.pos.v1.VoidSaleRequest',
      '3': '.pos.v1.VoidSaleResponse'
    },
    {
      '1': 'GetVoidSettings',
      '2': '.pos.v1.GetVoidSettingsRequest',
      '3': '.pos.v1.GetVoidSettingsResponse'
    },
    {
      '1': 'SetVoidPin',
      '2': '.pos.v1.SetVoidPinRequest',
      '3': '.pos.v1.SetVoidPinResponse'
    },
    {
      '1': 'UpdateVoidSettings',
      '2': '.pos.v1.UpdateVoidSettingsRequest',
      '3': '.pos.v1.UpdateVoidSettingsResponse'
    },
    {
      '1': 'SyncOfflineSales',
      '2': '.pos.v1.SyncOfflineSalesRequest',
      '3': '.pos.v1.SyncOfflineSalesResponse'
    },
    {
      '1': 'MarkSaleReviewed',
      '2': '.pos.v1.MarkSaleReviewedRequest',
      '3': '.pos.v1.MarkSaleReviewedResponse'
    },
  ],
};

@$core.Deprecated('Use saleServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    SaleServiceBase$messageJson = {
  '.pos.v1.CreateSaleRequest': CreateSaleRequest$json,
  '.pos.v1.SaleItemInput': SaleItemInput$json,
  '.pos.v1.CreateSaleResponse': CreateSaleResponse$json,
  '.pos.v1.GetReceiptRequest': GetReceiptRequest$json,
  '.pos.v1.GetReceiptResponse': GetReceiptResponse$json,
  '.pos.v1.Receipt': Receipt$json,
  '.pos.v1.ReceiptItem': ReceiptItem$json,
  '.pos.v1.StoreReceiptSettings': StoreReceiptSettings$json,
  '.pos.v1.GetStoreReceiptSettingsRequest': GetStoreReceiptSettingsRequest$json,
  '.pos.v1.GetStoreReceiptSettingsResponse':
      GetStoreReceiptSettingsResponse$json,
  '.pos.v1.UpdateStoreReceiptSettingsRequest':
      UpdateStoreReceiptSettingsRequest$json,
  '.pos.v1.UpdateStoreReceiptSettingsResponse':
      UpdateStoreReceiptSettingsResponse$json,
  '.pos.v1.GetQrisSettingsRequest': GetQrisSettingsRequest$json,
  '.pos.v1.GetQrisSettingsResponse': GetQrisSettingsResponse$json,
  '.pos.v1.QrisSettings': QrisSettings$json,
  '.pos.v1.UpdateQrisSettingsRequest': UpdateQrisSettingsRequest$json,
  '.pos.v1.UpdateQrisSettingsResponse': UpdateQrisSettingsResponse$json,
  '.pos.v1.CreateQrisPaymentRequest': CreateQrisPaymentRequest$json,
  '.pos.v1.CreateQrisPaymentResponse': CreateQrisPaymentResponse$json,
  '.pos.v1.ConfirmQrisPaymentRequest': ConfirmQrisPaymentRequest$json,
  '.pos.v1.GetStockFeatureSettingRequest': GetStockFeatureSettingRequest$json,
  '.pos.v1.GetStockFeatureSettingResponse': GetStockFeatureSettingResponse$json,
  '.pos.v1.UpdateStockFeatureSettingRequest':
      UpdateStockFeatureSettingRequest$json,
  '.pos.v1.UpdateStockFeatureSettingResponse':
      UpdateStockFeatureSettingResponse$json,
  '.pos.v1.VoidSaleRequest': VoidSaleRequest$json,
  '.pos.v1.VoidSaleResponse': VoidSaleResponse$json,
  '.pos.v1.VoidedStockItem': VoidedStockItem$json,
  '.pos.v1.GetVoidSettingsRequest': GetVoidSettingsRequest$json,
  '.pos.v1.GetVoidSettingsResponse': GetVoidSettingsResponse$json,
  '.pos.v1.VoidSettings': VoidSettings$json,
  '.pos.v1.SetVoidPinRequest': SetVoidPinRequest$json,
  '.pos.v1.SetVoidPinResponse': SetVoidPinResponse$json,
  '.pos.v1.UpdateVoidSettingsRequest': UpdateVoidSettingsRequest$json,
  '.pos.v1.UpdateVoidSettingsResponse': UpdateVoidSettingsResponse$json,
  '.pos.v1.SyncOfflineSalesRequest': SyncOfflineSalesRequest$json,
  '.pos.v1.OfflineSaleInput': OfflineSaleInput$json,
  '.pos.v1.OfflineSaleItemInput': OfflineSaleItemInput$json,
  '.pos.v1.SyncOfflineSalesResponse': SyncOfflineSalesResponse$json,
  '.pos.v1.OfflineSyncItemResult': OfflineSyncItemResult$json,
  '.pos.v1.MarkSaleReviewedRequest': MarkSaleReviewedRequest$json,
  '.pos.v1.MarkSaleReviewedResponse': MarkSaleReviewedResponse$json,
};

/// Descriptor for `SaleService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List saleServiceDescriptor = $convert.base64Decode(
    'CgtTYWxlU2VydmljZRJDCgpDcmVhdGVTYWxlEhkucG9zLnYxLkNyZWF0ZVNhbGVSZXF1ZXN0Gh'
    'oucG9zLnYxLkNyZWF0ZVNhbGVSZXNwb25zZRJDCgpHZXRSZWNlaXB0EhkucG9zLnYxLkdldFJl'
    'Y2VpcHRSZXF1ZXN0GhoucG9zLnYxLkdldFJlY2VpcHRSZXNwb25zZRJqChdHZXRTdG9yZVJlY2'
    'VpcHRTZXR0aW5ncxImLnBvcy52MS5HZXRTdG9yZVJlY2VpcHRTZXR0aW5nc1JlcXVlc3QaJy5w'
    'b3MudjEuR2V0U3RvcmVSZWNlaXB0U2V0dGluZ3NSZXNwb25zZRJzChpVcGRhdGVTdG9yZVJlY2'
    'VpcHRTZXR0aW5ncxIpLnBvcy52MS5VcGRhdGVTdG9yZVJlY2VpcHRTZXR0aW5nc1JlcXVlc3Qa'
    'Ki5wb3MudjEuVXBkYXRlU3RvcmVSZWNlaXB0U2V0dGluZ3NSZXNwb25zZRJSCg9HZXRRcmlzU2'
    'V0dGluZ3MSHi5wb3MudjEuR2V0UXJpc1NldHRpbmdzUmVxdWVzdBofLnBvcy52MS5HZXRRcmlz'
    'U2V0dGluZ3NSZXNwb25zZRJbChJVcGRhdGVRcmlzU2V0dGluZ3MSIS5wb3MudjEuVXBkYXRlUX'
    'Jpc1NldHRpbmdzUmVxdWVzdBoiLnBvcy52MS5VcGRhdGVRcmlzU2V0dGluZ3NSZXNwb25zZRJY'
    'ChFDcmVhdGVRcmlzUGF5bWVudBIgLnBvcy52MS5DcmVhdGVRcmlzUGF5bWVudFJlcXVlc3QaIS'
    '5wb3MudjEuQ3JlYXRlUXJpc1BheW1lbnRSZXNwb25zZRJTChJDb25maXJtUXJpc1BheW1lbnQS'
    'IS5wb3MudjEuQ29uZmlybVFyaXNQYXltZW50UmVxdWVzdBoaLnBvcy52MS5DcmVhdGVTYWxlUm'
    'VzcG9uc2USZwoWR2V0U3RvY2tGZWF0dXJlU2V0dGluZxIlLnBvcy52MS5HZXRTdG9ja0ZlYXR1'
    'cmVTZXR0aW5nUmVxdWVzdBomLnBvcy52MS5HZXRTdG9ja0ZlYXR1cmVTZXR0aW5nUmVzcG9uc2'
    'UScAoZVXBkYXRlU3RvY2tGZWF0dXJlU2V0dGluZxIoLnBvcy52MS5VcGRhdGVTdG9ja0ZlYXR1'
    'cmVTZXR0aW5nUmVxdWVzdBopLnBvcy52MS5VcGRhdGVTdG9ja0ZlYXR1cmVTZXR0aW5nUmVzcG'
    '9uc2USPQoIVm9pZFNhbGUSFy5wb3MudjEuVm9pZFNhbGVSZXF1ZXN0GhgucG9zLnYxLlZvaWRT'
    'YWxlUmVzcG9uc2USUgoPR2V0Vm9pZFNldHRpbmdzEh4ucG9zLnYxLkdldFZvaWRTZXR0aW5nc1'
    'JlcXVlc3QaHy5wb3MudjEuR2V0Vm9pZFNldHRpbmdzUmVzcG9uc2USQwoKU2V0Vm9pZFBpbhIZ'
    'LnBvcy52MS5TZXRWb2lkUGluUmVxdWVzdBoaLnBvcy52MS5TZXRWb2lkUGluUmVzcG9uc2USWw'
    'oSVXBkYXRlVm9pZFNldHRpbmdzEiEucG9zLnYxLlVwZGF0ZVZvaWRTZXR0aW5nc1JlcXVlc3Qa'
    'Ii5wb3MudjEuVXBkYXRlVm9pZFNldHRpbmdzUmVzcG9uc2USVQoQU3luY09mZmxpbmVTYWxlcx'
    'IfLnBvcy52MS5TeW5jT2ZmbGluZVNhbGVzUmVxdWVzdBogLnBvcy52MS5TeW5jT2ZmbGluZVNh'
    'bGVzUmVzcG9uc2USVQoQTWFya1NhbGVSZXZpZXdlZBIfLnBvcy52MS5NYXJrU2FsZVJldmlld2'
    'VkUmVxdWVzdBogLnBvcy52MS5NYXJrU2FsZVJldmlld2VkUmVzcG9uc2U=');
