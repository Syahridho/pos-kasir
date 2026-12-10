// This is a generated file - do not edit.
//
// Generated from pos/v1/discount.proto.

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

@$core.Deprecated('Use discountTypeDescriptor instead')
const DiscountType$json = {
  '1': 'DiscountType',
  '2': [
    {'1': 'PERCENT', '2': 0},
    {'1': 'FIXED', '2': 1},
  ],
};

/// Descriptor for `DiscountType`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List discountTypeDescriptor = $convert
    .base64Decode('CgxEaXNjb3VudFR5cGUSCwoHUEVSQ0VOVBAAEgkKBUZJWEVEEAE=');

@$core.Deprecated('Use discountScopeDescriptor instead')
const DiscountScope$json = {
  '1': 'DiscountScope',
  '2': [
    {'1': 'ALL', '2': 0},
    {'1': 'CATEGORIES', '2': 1},
    {'1': 'PRODUCTS', '2': 2},
  ],
};

/// Descriptor for `DiscountScope`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List discountScopeDescriptor = $convert.base64Decode(
    'Cg1EaXNjb3VudFNjb3BlEgcKA0FMTBAAEg4KCkNBVEVHT1JJRVMQARIMCghQUk9EVUNUUxAC');

@$core.Deprecated('Use discountTriggerDescriptor instead')
const DiscountTrigger$json = {
  '1': 'DiscountTrigger',
  '2': [
    {'1': 'AUTO', '2': 0},
    {'1': 'COUPON', '2': 1},
  ],
};

/// Descriptor for `DiscountTrigger`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List discountTriggerDescriptor = $convert
    .base64Decode('Cg9EaXNjb3VudFRyaWdnZXISCAoEQVVUTxAAEgoKBkNPVVBPThAB');

@$core.Deprecated('Use discountDescriptor instead')
const Discount$json = {
  '1': 'Discount',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'description', '3': 3, '4': 1, '5': 9, '10': 'description'},
    {'1': 'is_active', '3': 4, '4': 1, '5': 8, '10': 'isActive'},
    {
      '1': 'type',
      '3': 5,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.DiscountType',
      '10': 'type'
    },
    {'1': 'value', '3': 6, '4': 1, '5': 3, '10': 'value'},
    {
      '1': 'max_discount_amount',
      '3': 7,
      '4': 1,
      '5': 3,
      '10': 'maxDiscountAmount'
    },
    {
      '1': 'min_purchase_amount',
      '3': 8,
      '4': 1,
      '5': 3,
      '10': 'minPurchaseAmount'
    },
    {
      '1': 'scope',
      '3': 9,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.DiscountScope',
      '10': 'scope'
    },
    {
      '1': 'trigger',
      '3': 10,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.DiscountTrigger',
      '10': 'trigger'
    },
    {'1': 'coupon_code', '3': 11, '4': 1, '5': 9, '10': 'couponCode'},
    {'1': 'usage_limit', '3': 12, '4': 1, '5': 5, '10': 'usageLimit'},
    {'1': 'used_count', '3': 13, '4': 1, '5': 5, '10': 'usedCount'},
    {'1': 'starts_at', '3': 14, '4': 1, '5': 9, '10': 'startsAt'},
    {'1': 'ends_at', '3': 15, '4': 1, '5': 9, '10': 'endsAt'},
    {'1': 'days_of_week', '3': 16, '4': 1, '5': 5, '10': 'daysOfWeek'},
    {'1': 'time_start', '3': 17, '4': 1, '5': 9, '10': 'timeStart'},
    {'1': 'time_end', '3': 18, '4': 1, '5': 9, '10': 'timeEnd'},
    {'1': 'category_ids', '3': 19, '4': 3, '5': 9, '10': 'categoryIds'},
    {'1': 'product_ids', '3': 20, '4': 3, '5': 9, '10': 'productIds'},
    {'1': 'created_at', '3': 21, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'show_in_pos', '3': 22, '4': 1, '5': 8, '10': 'showInPos'},
  ],
};

/// Descriptor for `Discount`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List discountDescriptor = $convert.base64Decode(
    'CghEaXNjb3VudBIOCgJpZBgBIAEoCVICaWQSEgoEbmFtZRgCIAEoCVIEbmFtZRIgCgtkZXNjcm'
    'lwdGlvbhgDIAEoCVILZGVzY3JpcHRpb24SGwoJaXNfYWN0aXZlGAQgASgIUghpc0FjdGl2ZRIo'
    'CgR0eXBlGAUgASgOMhQucG9zLnYxLkRpc2NvdW50VHlwZVIEdHlwZRIUCgV2YWx1ZRgGIAEoA1'
    'IFdmFsdWUSLgoTbWF4X2Rpc2NvdW50X2Ftb3VudBgHIAEoA1IRbWF4RGlzY291bnRBbW91bnQS'
    'LgoTbWluX3B1cmNoYXNlX2Ftb3VudBgIIAEoA1IRbWluUHVyY2hhc2VBbW91bnQSKwoFc2NvcG'
    'UYCSABKA4yFS5wb3MudjEuRGlzY291bnRTY29wZVIFc2NvcGUSMQoHdHJpZ2dlchgKIAEoDjIX'
    'LnBvcy52MS5EaXNjb3VudFRyaWdnZXJSB3RyaWdnZXISHwoLY291cG9uX2NvZGUYCyABKAlSCm'
    'NvdXBvbkNvZGUSHwoLdXNhZ2VfbGltaXQYDCABKAVSCnVzYWdlTGltaXQSHQoKdXNlZF9jb3Vu'
    'dBgNIAEoBVIJdXNlZENvdW50EhsKCXN0YXJ0c19hdBgOIAEoCVIIc3RhcnRzQXQSFwoHZW5kc1'
    '9hdBgPIAEoCVIGZW5kc0F0EiAKDGRheXNfb2Zfd2VlaxgQIAEoBVIKZGF5c09mV2VlaxIdCgp0'
    'aW1lX3N0YXJ0GBEgASgJUgl0aW1lU3RhcnQSGQoIdGltZV9lbmQYEiABKAlSB3RpbWVFbmQSIQ'
    'oMY2F0ZWdvcnlfaWRzGBMgAygJUgtjYXRlZ29yeUlkcxIfCgtwcm9kdWN0X2lkcxgUIAMoCVIK'
    'cHJvZHVjdElkcxIdCgpjcmVhdGVkX2F0GBUgASgJUgljcmVhdGVkQXQSHgoLc2hvd19pbl9wb3'
    'MYFiABKAhSCXNob3dJblBvcw==');

@$core.Deprecated('Use listDiscountsRequestDescriptor instead')
const ListDiscountsRequest$json = {
  '1': 'ListDiscountsRequest',
};

/// Descriptor for `ListDiscountsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listDiscountsRequestDescriptor =
    $convert.base64Decode('ChRMaXN0RGlzY291bnRzUmVxdWVzdA==');

@$core.Deprecated('Use listDiscountsResponseDescriptor instead')
const ListDiscountsResponse$json = {
  '1': 'ListDiscountsResponse',
  '2': [
    {
      '1': 'discounts',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.Discount',
      '10': 'discounts'
    },
  ],
};

/// Descriptor for `ListDiscountsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listDiscountsResponseDescriptor = $convert.base64Decode(
    'ChVMaXN0RGlzY291bnRzUmVzcG9uc2USLgoJZGlzY291bnRzGAEgAygLMhAucG9zLnYxLkRpc2'
    'NvdW50UglkaXNjb3VudHM=');

@$core.Deprecated('Use createDiscountRequestDescriptor instead')
const CreateDiscountRequest$json = {
  '1': 'CreateDiscountRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'description', '3': 2, '4': 1, '5': 9, '10': 'description'},
    {'1': 'is_active', '3': 3, '4': 1, '5': 8, '10': 'isActive'},
    {
      '1': 'type',
      '3': 4,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.DiscountType',
      '10': 'type'
    },
    {'1': 'value', '3': 5, '4': 1, '5': 3, '10': 'value'},
    {
      '1': 'max_discount_amount',
      '3': 6,
      '4': 1,
      '5': 3,
      '10': 'maxDiscountAmount'
    },
    {
      '1': 'min_purchase_amount',
      '3': 7,
      '4': 1,
      '5': 3,
      '10': 'minPurchaseAmount'
    },
    {
      '1': 'scope',
      '3': 8,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.DiscountScope',
      '10': 'scope'
    },
    {
      '1': 'trigger',
      '3': 9,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.DiscountTrigger',
      '10': 'trigger'
    },
    {'1': 'coupon_code', '3': 10, '4': 1, '5': 9, '10': 'couponCode'},
    {'1': 'usage_limit', '3': 11, '4': 1, '5': 5, '10': 'usageLimit'},
    {'1': 'starts_at', '3': 12, '4': 1, '5': 9, '10': 'startsAt'},
    {'1': 'ends_at', '3': 13, '4': 1, '5': 9, '10': 'endsAt'},
    {'1': 'days_of_week', '3': 14, '4': 1, '5': 5, '10': 'daysOfWeek'},
    {'1': 'time_start', '3': 15, '4': 1, '5': 9, '10': 'timeStart'},
    {'1': 'time_end', '3': 16, '4': 1, '5': 9, '10': 'timeEnd'},
    {'1': 'category_ids', '3': 17, '4': 3, '5': 9, '10': 'categoryIds'},
    {'1': 'product_ids', '3': 18, '4': 3, '5': 9, '10': 'productIds'},
    {'1': 'show_in_pos', '3': 19, '4': 1, '5': 8, '10': 'showInPos'},
  ],
};

/// Descriptor for `CreateDiscountRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createDiscountRequestDescriptor = $convert.base64Decode(
    'ChVDcmVhdGVEaXNjb3VudFJlcXVlc3QSEgoEbmFtZRgBIAEoCVIEbmFtZRIgCgtkZXNjcmlwdG'
    'lvbhgCIAEoCVILZGVzY3JpcHRpb24SGwoJaXNfYWN0aXZlGAMgASgIUghpc0FjdGl2ZRIoCgR0'
    'eXBlGAQgASgOMhQucG9zLnYxLkRpc2NvdW50VHlwZVIEdHlwZRIUCgV2YWx1ZRgFIAEoA1IFdm'
    'FsdWUSLgoTbWF4X2Rpc2NvdW50X2Ftb3VudBgGIAEoA1IRbWF4RGlzY291bnRBbW91bnQSLgoT'
    'bWluX3B1cmNoYXNlX2Ftb3VudBgHIAEoA1IRbWluUHVyY2hhc2VBbW91bnQSKwoFc2NvcGUYCC'
    'ABKA4yFS5wb3MudjEuRGlzY291bnRTY29wZVIFc2NvcGUSMQoHdHJpZ2dlchgJIAEoDjIXLnBv'
    'cy52MS5EaXNjb3VudFRyaWdnZXJSB3RyaWdnZXISHwoLY291cG9uX2NvZGUYCiABKAlSCmNvdX'
    'BvbkNvZGUSHwoLdXNhZ2VfbGltaXQYCyABKAVSCnVzYWdlTGltaXQSGwoJc3RhcnRzX2F0GAwg'
    'ASgJUghzdGFydHNBdBIXCgdlbmRzX2F0GA0gASgJUgZlbmRzQXQSIAoMZGF5c19vZl93ZWVrGA'
    '4gASgFUgpkYXlzT2ZXZWVrEh0KCnRpbWVfc3RhcnQYDyABKAlSCXRpbWVTdGFydBIZCgh0aW1l'
    'X2VuZBgQIAEoCVIHdGltZUVuZBIhCgxjYXRlZ29yeV9pZHMYESADKAlSC2NhdGVnb3J5SWRzEh'
    '8KC3Byb2R1Y3RfaWRzGBIgAygJUgpwcm9kdWN0SWRzEh4KC3Nob3dfaW5fcG9zGBMgASgIUglz'
    'aG93SW5Qb3M=');

@$core.Deprecated('Use createDiscountResponseDescriptor instead')
const CreateDiscountResponse$json = {
  '1': 'CreateDiscountResponse',
  '2': [
    {
      '1': 'discount',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Discount',
      '10': 'discount'
    },
  ],
};

/// Descriptor for `CreateDiscountResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createDiscountResponseDescriptor =
    $convert.base64Decode(
        'ChZDcmVhdGVEaXNjb3VudFJlc3BvbnNlEiwKCGRpc2NvdW50GAEgASgLMhAucG9zLnYxLkRpc2'
        'NvdW50UghkaXNjb3VudA==');

@$core.Deprecated('Use updateDiscountRequestDescriptor instead')
const UpdateDiscountRequest$json = {
  '1': 'UpdateDiscountRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'description', '3': 3, '4': 1, '5': 9, '10': 'description'},
    {'1': 'is_active', '3': 4, '4': 1, '5': 8, '10': 'isActive'},
    {
      '1': 'type',
      '3': 5,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.DiscountType',
      '10': 'type'
    },
    {'1': 'value', '3': 6, '4': 1, '5': 3, '10': 'value'},
    {
      '1': 'max_discount_amount',
      '3': 7,
      '4': 1,
      '5': 3,
      '10': 'maxDiscountAmount'
    },
    {
      '1': 'min_purchase_amount',
      '3': 8,
      '4': 1,
      '5': 3,
      '10': 'minPurchaseAmount'
    },
    {
      '1': 'scope',
      '3': 9,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.DiscountScope',
      '10': 'scope'
    },
    {
      '1': 'trigger',
      '3': 10,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.DiscountTrigger',
      '10': 'trigger'
    },
    {'1': 'coupon_code', '3': 11, '4': 1, '5': 9, '10': 'couponCode'},
    {'1': 'usage_limit', '3': 12, '4': 1, '5': 5, '10': 'usageLimit'},
    {'1': 'starts_at', '3': 13, '4': 1, '5': 9, '10': 'startsAt'},
    {'1': 'ends_at', '3': 14, '4': 1, '5': 9, '10': 'endsAt'},
    {'1': 'days_of_week', '3': 15, '4': 1, '5': 5, '10': 'daysOfWeek'},
    {'1': 'time_start', '3': 16, '4': 1, '5': 9, '10': 'timeStart'},
    {'1': 'time_end', '3': 17, '4': 1, '5': 9, '10': 'timeEnd'},
    {'1': 'category_ids', '3': 18, '4': 3, '5': 9, '10': 'categoryIds'},
    {'1': 'product_ids', '3': 19, '4': 3, '5': 9, '10': 'productIds'},
    {'1': 'show_in_pos', '3': 20, '4': 1, '5': 8, '10': 'showInPos'},
  ],
};

/// Descriptor for `UpdateDiscountRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateDiscountRequestDescriptor = $convert.base64Decode(
    'ChVVcGRhdGVEaXNjb3VudFJlcXVlc3QSDgoCaWQYASABKAlSAmlkEhIKBG5hbWUYAiABKAlSBG'
    '5hbWUSIAoLZGVzY3JpcHRpb24YAyABKAlSC2Rlc2NyaXB0aW9uEhsKCWlzX2FjdGl2ZRgEIAEo'
    'CFIIaXNBY3RpdmUSKAoEdHlwZRgFIAEoDjIULnBvcy52MS5EaXNjb3VudFR5cGVSBHR5cGUSFA'
    'oFdmFsdWUYBiABKANSBXZhbHVlEi4KE21heF9kaXNjb3VudF9hbW91bnQYByABKANSEW1heERp'
    'c2NvdW50QW1vdW50Ei4KE21pbl9wdXJjaGFzZV9hbW91bnQYCCABKANSEW1pblB1cmNoYXNlQW'
    '1vdW50EisKBXNjb3BlGAkgASgOMhUucG9zLnYxLkRpc2NvdW50U2NvcGVSBXNjb3BlEjEKB3Ry'
    'aWdnZXIYCiABKA4yFy5wb3MudjEuRGlzY291bnRUcmlnZ2VyUgd0cmlnZ2VyEh8KC2NvdXBvbl'
    '9jb2RlGAsgASgJUgpjb3Vwb25Db2RlEh8KC3VzYWdlX2xpbWl0GAwgASgFUgp1c2FnZUxpbWl0'
    'EhsKCXN0YXJ0c19hdBgNIAEoCVIIc3RhcnRzQXQSFwoHZW5kc19hdBgOIAEoCVIGZW5kc0F0Ei'
    'AKDGRheXNfb2Zfd2VlaxgPIAEoBVIKZGF5c09mV2VlaxIdCgp0aW1lX3N0YXJ0GBAgASgJUgl0'
    'aW1lU3RhcnQSGQoIdGltZV9lbmQYESABKAlSB3RpbWVFbmQSIQoMY2F0ZWdvcnlfaWRzGBIgAy'
    'gJUgtjYXRlZ29yeUlkcxIfCgtwcm9kdWN0X2lkcxgTIAMoCVIKcHJvZHVjdElkcxIeCgtzaG93'
    'X2luX3BvcxgUIAEoCFIJc2hvd0luUG9z');

@$core.Deprecated('Use updateDiscountResponseDescriptor instead')
const UpdateDiscountResponse$json = {
  '1': 'UpdateDiscountResponse',
  '2': [
    {
      '1': 'discount',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Discount',
      '10': 'discount'
    },
  ],
};

/// Descriptor for `UpdateDiscountResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateDiscountResponseDescriptor =
    $convert.base64Decode(
        'ChZVcGRhdGVEaXNjb3VudFJlc3BvbnNlEiwKCGRpc2NvdW50GAEgASgLMhAucG9zLnYxLkRpc2'
        'NvdW50UghkaXNjb3VudA==');

@$core.Deprecated('Use setDiscountActiveRequestDescriptor instead')
const SetDiscountActiveRequest$json = {
  '1': 'SetDiscountActiveRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'is_active', '3': 2, '4': 1, '5': 8, '10': 'isActive'},
  ],
};

/// Descriptor for `SetDiscountActiveRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setDiscountActiveRequestDescriptor =
    $convert.base64Decode(
        'ChhTZXREaXNjb3VudEFjdGl2ZVJlcXVlc3QSDgoCaWQYASABKAlSAmlkEhsKCWlzX2FjdGl2ZR'
        'gCIAEoCFIIaXNBY3RpdmU=');

@$core.Deprecated('Use setDiscountActiveResponseDescriptor instead')
const SetDiscountActiveResponse$json = {
  '1': 'SetDiscountActiveResponse',
  '2': [
    {
      '1': 'discount',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Discount',
      '10': 'discount'
    },
  ],
};

/// Descriptor for `SetDiscountActiveResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setDiscountActiveResponseDescriptor =
    $convert.base64Decode(
        'ChlTZXREaXNjb3VudEFjdGl2ZVJlc3BvbnNlEiwKCGRpc2NvdW50GAEgASgLMhAucG9zLnYxLk'
        'Rpc2NvdW50UghkaXNjb3VudA==');

@$core.Deprecated('Use deleteDiscountRequestDescriptor instead')
const DeleteDiscountRequest$json = {
  '1': 'DeleteDiscountRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `DeleteDiscountRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteDiscountRequestDescriptor = $convert
    .base64Decode('ChVEZWxldGVEaXNjb3VudFJlcXVlc3QSDgoCaWQYASABKAlSAmlk');

@$core.Deprecated('Use deleteDiscountResponseDescriptor instead')
const DeleteDiscountResponse$json = {
  '1': 'DeleteDiscountResponse',
};

/// Descriptor for `DeleteDiscountResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteDiscountResponseDescriptor =
    $convert.base64Decode('ChZEZWxldGVEaXNjb3VudFJlc3BvbnNl');

@$core.Deprecated('Use previewCartRequestDescriptor instead')
const PreviewCartRequest$json = {
  '1': 'PreviewCartRequest',
  '2': [
    {
      '1': 'items',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.SaleItemInput',
      '10': 'items'
    },
    {'1': 'coupon_code', '3': 2, '4': 1, '5': 9, '10': 'couponCode'},
    {
      '1': 'selected_discount_id',
      '3': 3,
      '4': 1,
      '5': 9,
      '10': 'selectedDiscountId'
    },
  ],
};

/// Descriptor for `PreviewCartRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List previewCartRequestDescriptor = $convert.base64Decode(
    'ChJQcmV2aWV3Q2FydFJlcXVlc3QSKwoFaXRlbXMYASADKAsyFS5wb3MudjEuU2FsZUl0ZW1Jbn'
    'B1dFIFaXRlbXMSHwoLY291cG9uX2NvZGUYAiABKAlSCmNvdXBvbkNvZGUSMAoUc2VsZWN0ZWRf'
    'ZGlzY291bnRfaWQYAyABKAlSEnNlbGVjdGVkRGlzY291bnRJZA==');

@$core.Deprecated('Use appliedDiscountInfoDescriptor instead')
const AppliedDiscountInfo$json = {
  '1': 'AppliedDiscountInfo',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'amount', '3': 3, '4': 1, '5': 3, '10': 'amount'},
    {'1': 'coupon_code', '3': 4, '4': 1, '5': 9, '10': 'couponCode'},
  ],
};

/// Descriptor for `AppliedDiscountInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appliedDiscountInfoDescriptor = $convert.base64Decode(
    'ChNBcHBsaWVkRGlzY291bnRJbmZvEg4KAmlkGAEgASgJUgJpZBISCgRuYW1lGAIgASgJUgRuYW'
    '1lEhYKBmFtb3VudBgDIAEoA1IGYW1vdW50Eh8KC2NvdXBvbl9jb2RlGAQgASgJUgpjb3Vwb25D'
    'b2Rl');

@$core.Deprecated('Use previewCartResponseDescriptor instead')
const PreviewCartResponse$json = {
  '1': 'PreviewCartResponse',
  '2': [
    {'1': 'subtotal', '3': 1, '4': 1, '5': 3, '10': 'subtotal'},
    {
      '1': 'applied_discount',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.AppliedDiscountInfo',
      '10': 'appliedDiscount'
    },
    {'1': 'total', '3': 3, '4': 1, '5': 3, '10': 'total'},
    {'1': 'coupon_error', '3': 4, '4': 1, '5': 9, '10': 'couponError'},
    {'1': 'coupon_notice', '3': 5, '4': 1, '5': 9, '10': 'couponNotice'},
  ],
};

/// Descriptor for `PreviewCartResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List previewCartResponseDescriptor = $convert.base64Decode(
    'ChNQcmV2aWV3Q2FydFJlc3BvbnNlEhoKCHN1YnRvdGFsGAEgASgDUghzdWJ0b3RhbBJGChBhcH'
    'BsaWVkX2Rpc2NvdW50GAIgASgLMhsucG9zLnYxLkFwcGxpZWREaXNjb3VudEluZm9SD2FwcGxp'
    'ZWREaXNjb3VudBIUCgV0b3RhbBgDIAEoA1IFdG90YWwSIQoMY291cG9uX2Vycm9yGAQgASgJUg'
    'tjb3Vwb25FcnJvchIjCg1jb3Vwb25fbm90aWNlGAUgASgJUgxjb3Vwb25Ob3RpY2U=');

@$core.Deprecated('Use availableDiscountDescriptor instead')
const AvailableDiscount$json = {
  '1': 'AvailableDiscount',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'description', '3': 3, '4': 1, '5': 9, '10': 'description'},
    {
      '1': 'type',
      '3': 4,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.DiscountType',
      '10': 'type'
    },
    {'1': 'value', '3': 5, '4': 1, '5': 3, '10': 'value'},
    {
      '1': 'max_discount_amount',
      '3': 6,
      '4': 1,
      '5': 3,
      '10': 'maxDiscountAmount'
    },
    {
      '1': 'min_purchase_amount',
      '3': 7,
      '4': 1,
      '5': 3,
      '10': 'minPurchaseAmount'
    },
    {
      '1': 'scope',
      '3': 8,
      '4': 1,
      '5': 14,
      '6': '.pos.v1.DiscountScope',
      '10': 'scope'
    },
    {'1': 'estimated_amount', '3': 9, '4': 1, '5': 3, '10': 'estimatedAmount'},
    {'1': 'eligible', '3': 10, '4': 1, '5': 8, '10': 'eligible'},
    {
      '1': 'ineligible_reason',
      '3': 11,
      '4': 1,
      '5': 9,
      '10': 'ineligibleReason'
    },
    {'1': 'remaining_quota', '3': 12, '4': 1, '5': 5, '10': 'remainingQuota'},
    {'1': 'has_quota_limit', '3': 13, '4': 1, '5': 8, '10': 'hasQuotaLimit'},
    {'1': 'scope_summary', '3': 14, '4': 1, '5': 9, '10': 'scopeSummary'},
  ],
};

/// Descriptor for `AvailableDiscount`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List availableDiscountDescriptor = $convert.base64Decode(
    'ChFBdmFpbGFibGVEaXNjb3VudBIOCgJpZBgBIAEoCVICaWQSEgoEbmFtZRgCIAEoCVIEbmFtZR'
    'IgCgtkZXNjcmlwdGlvbhgDIAEoCVILZGVzY3JpcHRpb24SKAoEdHlwZRgEIAEoDjIULnBvcy52'
    'MS5EaXNjb3VudFR5cGVSBHR5cGUSFAoFdmFsdWUYBSABKANSBXZhbHVlEi4KE21heF9kaXNjb3'
    'VudF9hbW91bnQYBiABKANSEW1heERpc2NvdW50QW1vdW50Ei4KE21pbl9wdXJjaGFzZV9hbW91'
    'bnQYByABKANSEW1pblB1cmNoYXNlQW1vdW50EisKBXNjb3BlGAggASgOMhUucG9zLnYxLkRpc2'
    'NvdW50U2NvcGVSBXNjb3BlEikKEGVzdGltYXRlZF9hbW91bnQYCSABKANSD2VzdGltYXRlZEFt'
    'b3VudBIaCghlbGlnaWJsZRgKIAEoCFIIZWxpZ2libGUSKwoRaW5lbGlnaWJsZV9yZWFzb24YCy'
    'ABKAlSEGluZWxpZ2libGVSZWFzb24SJwoPcmVtYWluaW5nX3F1b3RhGAwgASgFUg5yZW1haW5p'
    'bmdRdW90YRImCg9oYXNfcXVvdGFfbGltaXQYDSABKAhSDWhhc1F1b3RhTGltaXQSIwoNc2NvcG'
    'Vfc3VtbWFyeRgOIAEoCVIMc2NvcGVTdW1tYXJ5');

@$core.Deprecated('Use listAvailableDiscountsRequestDescriptor instead')
const ListAvailableDiscountsRequest$json = {
  '1': 'ListAvailableDiscountsRequest',
  '2': [
    {
      '1': 'items',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.SaleItemInput',
      '10': 'items'
    },
  ],
};

/// Descriptor for `ListAvailableDiscountsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listAvailableDiscountsRequestDescriptor =
    $convert.base64Decode(
        'Ch1MaXN0QXZhaWxhYmxlRGlzY291bnRzUmVxdWVzdBIrCgVpdGVtcxgBIAMoCzIVLnBvcy52MS'
        '5TYWxlSXRlbUlucHV0UgVpdGVtcw==');

@$core.Deprecated('Use listAvailableDiscountsResponseDescriptor instead')
const ListAvailableDiscountsResponse$json = {
  '1': 'ListAvailableDiscountsResponse',
  '2': [
    {
      '1': 'discounts',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.AvailableDiscount',
      '10': 'discounts'
    },
    {
      '1': 'auto_discount',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.AppliedDiscountInfo',
      '10': 'autoDiscount'
    },
  ],
};

/// Descriptor for `ListAvailableDiscountsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listAvailableDiscountsResponseDescriptor =
    $convert.base64Decode(
        'Ch5MaXN0QXZhaWxhYmxlRGlzY291bnRzUmVzcG9uc2USNwoJZGlzY291bnRzGAEgAygLMhkucG'
        '9zLnYxLkF2YWlsYWJsZURpc2NvdW50UglkaXNjb3VudHMSQAoNYXV0b19kaXNjb3VudBgCIAEo'
        'CzIbLnBvcy52MS5BcHBsaWVkRGlzY291bnRJbmZvUgxhdXRvRGlzY291bnQ=');

@$core.Deprecated('Use discountUsageAuditItemDescriptor instead')
const DiscountUsageAuditItem$json = {
  '1': 'DiscountUsageAuditItem',
  '2': [
    {'1': 'discount_id', '3': 1, '4': 1, '5': 9, '10': 'discountId'},
    {'1': 'discount_name', '3': 2, '4': 1, '5': 9, '10': 'discountName'},
    {'1': 'cashier_id', '3': 3, '4': 1, '5': 9, '10': 'cashierId'},
    {'1': 'cashier_name', '3': 4, '4': 1, '5': 9, '10': 'cashierName'},
    {'1': 'usage_count', '3': 5, '4': 1, '5': 3, '10': 'usageCount'},
    {
      '1': 'total_discount_amount',
      '3': 6,
      '4': 1,
      '5': 3,
      '10': 'totalDiscountAmount'
    },
  ],
};

/// Descriptor for `DiscountUsageAuditItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List discountUsageAuditItemDescriptor = $convert.base64Decode(
    'ChZEaXNjb3VudFVzYWdlQXVkaXRJdGVtEh8KC2Rpc2NvdW50X2lkGAEgASgJUgpkaXNjb3VudE'
    'lkEiMKDWRpc2NvdW50X25hbWUYAiABKAlSDGRpc2NvdW50TmFtZRIdCgpjYXNoaWVyX2lkGAMg'
    'ASgJUgljYXNoaWVySWQSIQoMY2FzaGllcl9uYW1lGAQgASgJUgtjYXNoaWVyTmFtZRIfCgt1c2'
    'FnZV9jb3VudBgFIAEoA1IKdXNhZ2VDb3VudBIyChV0b3RhbF9kaXNjb3VudF9hbW91bnQYBiAB'
    'KANSE3RvdGFsRGlzY291bnRBbW91bnQ=');

@$core.Deprecated('Use getDiscountUsageAuditRequestDescriptor instead')
const GetDiscountUsageAuditRequest$json = {
  '1': 'GetDiscountUsageAuditRequest',
};

/// Descriptor for `GetDiscountUsageAuditRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDiscountUsageAuditRequestDescriptor =
    $convert.base64Decode('ChxHZXREaXNjb3VudFVzYWdlQXVkaXRSZXF1ZXN0');

@$core.Deprecated('Use getDiscountUsageAuditResponseDescriptor instead')
const GetDiscountUsageAuditResponse$json = {
  '1': 'GetDiscountUsageAuditResponse',
  '2': [
    {
      '1': 'items',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.DiscountUsageAuditItem',
      '10': 'items'
    },
  ],
};

/// Descriptor for `GetDiscountUsageAuditResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDiscountUsageAuditResponseDescriptor =
    $convert.base64Decode(
        'Ch1HZXREaXNjb3VudFVzYWdlQXVkaXRSZXNwb25zZRI0CgVpdGVtcxgBIAMoCzIeLnBvcy52MS'
        '5EaXNjb3VudFVzYWdlQXVkaXRJdGVtUgVpdGVtcw==');

const $core.Map<$core.String, $core.dynamic> DiscountServiceBase$json = {
  '1': 'DiscountService',
  '2': [
    {
      '1': 'ListDiscounts',
      '2': '.pos.v1.ListDiscountsRequest',
      '3': '.pos.v1.ListDiscountsResponse'
    },
    {
      '1': 'CreateDiscount',
      '2': '.pos.v1.CreateDiscountRequest',
      '3': '.pos.v1.CreateDiscountResponse'
    },
    {
      '1': 'UpdateDiscount',
      '2': '.pos.v1.UpdateDiscountRequest',
      '3': '.pos.v1.UpdateDiscountResponse'
    },
    {
      '1': 'SetDiscountActive',
      '2': '.pos.v1.SetDiscountActiveRequest',
      '3': '.pos.v1.SetDiscountActiveResponse'
    },
    {
      '1': 'DeleteDiscount',
      '2': '.pos.v1.DeleteDiscountRequest',
      '3': '.pos.v1.DeleteDiscountResponse'
    },
    {
      '1': 'PreviewCart',
      '2': '.pos.v1.PreviewCartRequest',
      '3': '.pos.v1.PreviewCartResponse'
    },
    {
      '1': 'ListAvailableDiscounts',
      '2': '.pos.v1.ListAvailableDiscountsRequest',
      '3': '.pos.v1.ListAvailableDiscountsResponse'
    },
    {
      '1': 'GetDiscountUsageAudit',
      '2': '.pos.v1.GetDiscountUsageAuditRequest',
      '3': '.pos.v1.GetDiscountUsageAuditResponse'
    },
  ],
};

@$core.Deprecated('Use discountServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    DiscountServiceBase$messageJson = {
  '.pos.v1.ListDiscountsRequest': ListDiscountsRequest$json,
  '.pos.v1.ListDiscountsResponse': ListDiscountsResponse$json,
  '.pos.v1.Discount': Discount$json,
  '.pos.v1.CreateDiscountRequest': CreateDiscountRequest$json,
  '.pos.v1.CreateDiscountResponse': CreateDiscountResponse$json,
  '.pos.v1.UpdateDiscountRequest': UpdateDiscountRequest$json,
  '.pos.v1.UpdateDiscountResponse': UpdateDiscountResponse$json,
  '.pos.v1.SetDiscountActiveRequest': SetDiscountActiveRequest$json,
  '.pos.v1.SetDiscountActiveResponse': SetDiscountActiveResponse$json,
  '.pos.v1.DeleteDiscountRequest': DeleteDiscountRequest$json,
  '.pos.v1.DeleteDiscountResponse': DeleteDiscountResponse$json,
  '.pos.v1.PreviewCartRequest': PreviewCartRequest$json,
  '.pos.v1.SaleItemInput': $0.SaleItemInput$json,
  '.pos.v1.PreviewCartResponse': PreviewCartResponse$json,
  '.pos.v1.AppliedDiscountInfo': AppliedDiscountInfo$json,
  '.pos.v1.ListAvailableDiscountsRequest': ListAvailableDiscountsRequest$json,
  '.pos.v1.ListAvailableDiscountsResponse': ListAvailableDiscountsResponse$json,
  '.pos.v1.AvailableDiscount': AvailableDiscount$json,
  '.pos.v1.GetDiscountUsageAuditRequest': GetDiscountUsageAuditRequest$json,
  '.pos.v1.GetDiscountUsageAuditResponse': GetDiscountUsageAuditResponse$json,
  '.pos.v1.DiscountUsageAuditItem': DiscountUsageAuditItem$json,
};

/// Descriptor for `DiscountService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List discountServiceDescriptor = $convert.base64Decode(
    'Cg9EaXNjb3VudFNlcnZpY2USTAoNTGlzdERpc2NvdW50cxIcLnBvcy52MS5MaXN0RGlzY291bn'
    'RzUmVxdWVzdBodLnBvcy52MS5MaXN0RGlzY291bnRzUmVzcG9uc2USTwoOQ3JlYXRlRGlzY291'
    'bnQSHS5wb3MudjEuQ3JlYXRlRGlzY291bnRSZXF1ZXN0Gh4ucG9zLnYxLkNyZWF0ZURpc2NvdW'
    '50UmVzcG9uc2USTwoOVXBkYXRlRGlzY291bnQSHS5wb3MudjEuVXBkYXRlRGlzY291bnRSZXF1'
    'ZXN0Gh4ucG9zLnYxLlVwZGF0ZURpc2NvdW50UmVzcG9uc2USWAoRU2V0RGlzY291bnRBY3Rpdm'
    'USIC5wb3MudjEuU2V0RGlzY291bnRBY3RpdmVSZXF1ZXN0GiEucG9zLnYxLlNldERpc2NvdW50'
    'QWN0aXZlUmVzcG9uc2USTwoORGVsZXRlRGlzY291bnQSHS5wb3MudjEuRGVsZXRlRGlzY291bn'
    'RSZXF1ZXN0Gh4ucG9zLnYxLkRlbGV0ZURpc2NvdW50UmVzcG9uc2USRgoLUHJldmlld0NhcnQS'
    'Gi5wb3MudjEuUHJldmlld0NhcnRSZXF1ZXN0GhsucG9zLnYxLlByZXZpZXdDYXJ0UmVzcG9uc2'
    'USZwoWTGlzdEF2YWlsYWJsZURpc2NvdW50cxIlLnBvcy52MS5MaXN0QXZhaWxhYmxlRGlzY291'
    'bnRzUmVxdWVzdBomLnBvcy52MS5MaXN0QXZhaWxhYmxlRGlzY291bnRzUmVzcG9uc2USZAoVR2'
    'V0RGlzY291bnRVc2FnZUF1ZGl0EiQucG9zLnYxLkdldERpc2NvdW50VXNhZ2VBdWRpdFJlcXVl'
    'c3QaJS5wb3MudjEuR2V0RGlzY291bnRVc2FnZUF1ZGl0UmVzcG9uc2U=');
