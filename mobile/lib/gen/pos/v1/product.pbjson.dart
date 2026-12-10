// This is a generated file - do not edit.
//
// Generated from pos/v1/product.proto.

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

@$core.Deprecated('Use productCategoryDescriptor instead')
const ProductCategory$json = {
  '1': 'ProductCategory',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'sort_order', '3': 3, '4': 1, '5': 5, '10': 'sortOrder'},
    {'1': 'product_count', '3': 4, '4': 1, '5': 5, '10': 'productCount'},
  ],
};

/// Descriptor for `ProductCategory`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List productCategoryDescriptor = $convert.base64Decode(
    'Cg9Qcm9kdWN0Q2F0ZWdvcnkSDgoCaWQYASABKAlSAmlkEhIKBG5hbWUYAiABKAlSBG5hbWUSHQ'
    'oKc29ydF9vcmRlchgDIAEoBVIJc29ydE9yZGVyEiMKDXByb2R1Y3RfY291bnQYBCABKAVSDHBy'
    'b2R1Y3RDb3VudA==');

@$core.Deprecated('Use productDescriptor instead')
const Product$json = {
  '1': 'Product',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'price', '3': 3, '4': 1, '5': 3, '10': 'price'},
    {'1': 'is_active', '3': 4, '4': 1, '5': 8, '10': 'isActive'},
    {'1': 'image_url', '3': 5, '4': 1, '5': 9, '10': 'imageUrl'},
    {'1': 'category_id', '3': 6, '4': 1, '5': 9, '10': 'categoryId'},
    {'1': 'track_stock', '3': 7, '4': 1, '5': 8, '10': 'trackStock'},
    {'1': 'stock_quantity', '3': 8, '4': 1, '5': 5, '10': 'stockQuantity'},
    {
      '1': 'low_stock_threshold',
      '3': 9,
      '4': 1,
      '5': 5,
      '10': 'lowStockThreshold'
    },
    {'1': 'archived_at', '3': 10, '4': 1, '5': 9, '10': 'archivedAt'},
    {'1': 'updated_at', '3': 11, '4': 1, '5': 9, '10': 'updatedAt'},
  ],
};

/// Descriptor for `Product`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List productDescriptor = $convert.base64Decode(
    'CgdQcm9kdWN0Eg4KAmlkGAEgASgJUgJpZBISCgRuYW1lGAIgASgJUgRuYW1lEhQKBXByaWNlGA'
    'MgASgDUgVwcmljZRIbCglpc19hY3RpdmUYBCABKAhSCGlzQWN0aXZlEhsKCWltYWdlX3VybBgF'
    'IAEoCVIIaW1hZ2VVcmwSHwoLY2F0ZWdvcnlfaWQYBiABKAlSCmNhdGVnb3J5SWQSHwoLdHJhY2'
    'tfc3RvY2sYByABKAhSCnRyYWNrU3RvY2sSJQoOc3RvY2tfcXVhbnRpdHkYCCABKAVSDXN0b2Nr'
    'UXVhbnRpdHkSLgoTbG93X3N0b2NrX3RocmVzaG9sZBgJIAEoBVIRbG93U3RvY2tUaHJlc2hvbG'
    'QSHwoLYXJjaGl2ZWRfYXQYCiABKAlSCmFyY2hpdmVkQXQSHQoKdXBkYXRlZF9hdBgLIAEoCVIJ'
    'dXBkYXRlZEF0');

@$core.Deprecated('Use stockMovementDescriptor instead')
const StockMovement$json = {
  '1': 'StockMovement',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'product_id', '3': 2, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'type', '3': 3, '4': 1, '5': 9, '10': 'type'},
    {'1': 'quantity_delta', '3': 4, '4': 1, '5': 5, '10': 'quantityDelta'},
    {'1': 'quantity_after', '3': 5, '4': 1, '5': 5, '10': 'quantityAfter'},
    {'1': 'note', '3': 6, '4': 1, '5': 9, '10': 'note'},
    {'1': 'reference_id', '3': 7, '4': 1, '5': 9, '10': 'referenceId'},
    {'1': 'created_by_name', '3': 8, '4': 1, '5': 9, '10': 'createdByName'},
    {'1': 'created_at', '3': 9, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `StockMovement`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List stockMovementDescriptor = $convert.base64Decode(
    'Cg1TdG9ja01vdmVtZW50Eg4KAmlkGAEgASgJUgJpZBIdCgpwcm9kdWN0X2lkGAIgASgJUglwcm'
    '9kdWN0SWQSEgoEdHlwZRgDIAEoCVIEdHlwZRIlCg5xdWFudGl0eV9kZWx0YRgEIAEoBVINcXVh'
    'bnRpdHlEZWx0YRIlCg5xdWFudGl0eV9hZnRlchgFIAEoBVINcXVhbnRpdHlBZnRlchISCgRub3'
    'RlGAYgASgJUgRub3RlEiEKDHJlZmVyZW5jZV9pZBgHIAEoCVILcmVmZXJlbmNlSWQSJgoPY3Jl'
    'YXRlZF9ieV9uYW1lGAggASgJUg1jcmVhdGVkQnlOYW1lEh0KCmNyZWF0ZWRfYXQYCSABKAlSCW'
    'NyZWF0ZWRBdA==');

@$core.Deprecated('Use createProductRequestDescriptor instead')
const CreateProductRequest$json = {
  '1': 'CreateProductRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'price', '3': 2, '4': 1, '5': 3, '10': 'price'},
    {'1': 'image_url', '3': 3, '4': 1, '5': 9, '10': 'imageUrl'},
    {'1': 'category_id', '3': 4, '4': 1, '5': 9, '10': 'categoryId'},
  ],
};

/// Descriptor for `CreateProductRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createProductRequestDescriptor = $convert.base64Decode(
    'ChRDcmVhdGVQcm9kdWN0UmVxdWVzdBISCgRuYW1lGAEgASgJUgRuYW1lEhQKBXByaWNlGAIgAS'
    'gDUgVwcmljZRIbCglpbWFnZV91cmwYAyABKAlSCGltYWdlVXJsEh8KC2NhdGVnb3J5X2lkGAQg'
    'ASgJUgpjYXRlZ29yeUlk');

@$core.Deprecated('Use createProductResponseDescriptor instead')
const CreateProductResponse$json = {
  '1': 'CreateProductResponse',
  '2': [
    {
      '1': 'product',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Product',
      '10': 'product'
    },
  ],
};

/// Descriptor for `CreateProductResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createProductResponseDescriptor = $convert.base64Decode(
    'ChVDcmVhdGVQcm9kdWN0UmVzcG9uc2USKQoHcHJvZHVjdBgBIAEoCzIPLnBvcy52MS5Qcm9kdW'
    'N0Ugdwcm9kdWN0');

@$core.Deprecated('Use listProductsRequestDescriptor instead')
const ListProductsRequest$json = {
  '1': 'ListProductsRequest',
  '2': [
    {'1': 'include_archived', '3': 1, '4': 1, '5': 8, '10': 'includeArchived'},
    {'1': 'search', '3': 2, '4': 1, '5': 9, '10': 'search'},
    {'1': 'category_id', '3': 3, '4': 1, '5': 9, '10': 'categoryId'},
  ],
};

/// Descriptor for `ListProductsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listProductsRequestDescriptor = $convert.base64Decode(
    'ChNMaXN0UHJvZHVjdHNSZXF1ZXN0EikKEGluY2x1ZGVfYXJjaGl2ZWQYASABKAhSD2luY2x1ZG'
    'VBcmNoaXZlZBIWCgZzZWFyY2gYAiABKAlSBnNlYXJjaBIfCgtjYXRlZ29yeV9pZBgDIAEoCVIK'
    'Y2F0ZWdvcnlJZA==');

@$core.Deprecated('Use listProductsResponseDescriptor instead')
const ListProductsResponse$json = {
  '1': 'ListProductsResponse',
  '2': [
    {
      '1': 'products',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.Product',
      '10': 'products'
    },
  ],
};

/// Descriptor for `ListProductsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listProductsResponseDescriptor = $convert.base64Decode(
    'ChRMaXN0UHJvZHVjdHNSZXNwb25zZRIrCghwcm9kdWN0cxgBIAMoCzIPLnBvcy52MS5Qcm9kdW'
    'N0Ughwcm9kdWN0cw==');

@$core.Deprecated('Use listProductCategoriesRequestDescriptor instead')
const ListProductCategoriesRequest$json = {
  '1': 'ListProductCategoriesRequest',
};

/// Descriptor for `ListProductCategoriesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listProductCategoriesRequestDescriptor =
    $convert.base64Decode('ChxMaXN0UHJvZHVjdENhdGVnb3JpZXNSZXF1ZXN0');

@$core.Deprecated('Use listProductCategoriesResponseDescriptor instead')
const ListProductCategoriesResponse$json = {
  '1': 'ListProductCategoriesResponse',
  '2': [
    {
      '1': 'categories',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.ProductCategory',
      '10': 'categories'
    },
    {
      '1': 'uncategorized_count',
      '3': 2,
      '4': 1,
      '5': 5,
      '10': 'uncategorizedCount'
    },
  ],
};

/// Descriptor for `ListProductCategoriesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listProductCategoriesResponseDescriptor =
    $convert.base64Decode(
        'Ch1MaXN0UHJvZHVjdENhdGVnb3JpZXNSZXNwb25zZRI3CgpjYXRlZ29yaWVzGAEgAygLMhcucG'
        '9zLnYxLlByb2R1Y3RDYXRlZ29yeVIKY2F0ZWdvcmllcxIvChN1bmNhdGVnb3JpemVkX2NvdW50'
        'GAIgASgFUhJ1bmNhdGVnb3JpemVkQ291bnQ=');

@$core.Deprecated('Use updateProductRequestDescriptor instead')
const UpdateProductRequest$json = {
  '1': 'UpdateProductRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'price', '3': 3, '4': 1, '5': 3, '10': 'price'},
    {'1': 'category_id', '3': 4, '4': 1, '5': 9, '10': 'categoryId'},
    {'1': 'image_url', '3': 5, '4': 1, '5': 9, '10': 'imageUrl'},
    {'1': 'clear_image', '3': 6, '4': 1, '5': 8, '10': 'clearImage'},
    {'1': 'updated_at', '3': 7, '4': 1, '5': 9, '10': 'updatedAt'},
  ],
};

/// Descriptor for `UpdateProductRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateProductRequestDescriptor = $convert.base64Decode(
    'ChRVcGRhdGVQcm9kdWN0UmVxdWVzdBIOCgJpZBgBIAEoCVICaWQSEgoEbmFtZRgCIAEoCVIEbm'
    'FtZRIUCgVwcmljZRgDIAEoA1IFcHJpY2USHwoLY2F0ZWdvcnlfaWQYBCABKAlSCmNhdGVnb3J5'
    'SWQSGwoJaW1hZ2VfdXJsGAUgASgJUghpbWFnZVVybBIfCgtjbGVhcl9pbWFnZRgGIAEoCFIKY2'
    'xlYXJJbWFnZRIdCgp1cGRhdGVkX2F0GAcgASgJUgl1cGRhdGVkQXQ=');

@$core.Deprecated('Use updateProductResponseDescriptor instead')
const UpdateProductResponse$json = {
  '1': 'UpdateProductResponse',
  '2': [
    {
      '1': 'product',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Product',
      '10': 'product'
    },
  ],
};

/// Descriptor for `UpdateProductResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateProductResponseDescriptor = $convert.base64Decode(
    'ChVVcGRhdGVQcm9kdWN0UmVzcG9uc2USKQoHcHJvZHVjdBgBIAEoCzIPLnBvcy52MS5Qcm9kdW'
    'N0Ugdwcm9kdWN0');

@$core.Deprecated('Use archiveProductRequestDescriptor instead')
const ArchiveProductRequest$json = {
  '1': 'ArchiveProductRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `ArchiveProductRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List archiveProductRequestDescriptor = $convert
    .base64Decode('ChVBcmNoaXZlUHJvZHVjdFJlcXVlc3QSDgoCaWQYASABKAlSAmlk');

@$core.Deprecated('Use archiveProductResponseDescriptor instead')
const ArchiveProductResponse$json = {
  '1': 'ArchiveProductResponse',
  '2': [
    {
      '1': 'product',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Product',
      '10': 'product'
    },
  ],
};

/// Descriptor for `ArchiveProductResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List archiveProductResponseDescriptor =
    $convert.base64Decode(
        'ChZBcmNoaXZlUHJvZHVjdFJlc3BvbnNlEikKB3Byb2R1Y3QYASABKAsyDy5wb3MudjEuUHJvZH'
        'VjdFIHcHJvZHVjdA==');

@$core.Deprecated('Use restoreProductRequestDescriptor instead')
const RestoreProductRequest$json = {
  '1': 'RestoreProductRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `RestoreProductRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List restoreProductRequestDescriptor = $convert
    .base64Decode('ChVSZXN0b3JlUHJvZHVjdFJlcXVlc3QSDgoCaWQYASABKAlSAmlk');

@$core.Deprecated('Use restoreProductResponseDescriptor instead')
const RestoreProductResponse$json = {
  '1': 'RestoreProductResponse',
  '2': [
    {
      '1': 'product',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Product',
      '10': 'product'
    },
  ],
};

/// Descriptor for `RestoreProductResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List restoreProductResponseDescriptor =
    $convert.base64Decode(
        'ChZSZXN0b3JlUHJvZHVjdFJlc3BvbnNlEikKB3Byb2R1Y3QYASABKAsyDy5wb3MudjEuUHJvZH'
        'VjdFIHcHJvZHVjdA==');

@$core.Deprecated('Use createProductCategoryRequestDescriptor instead')
const CreateProductCategoryRequest$json = {
  '1': 'CreateProductCategoryRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `CreateProductCategoryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createProductCategoryRequestDescriptor =
    $convert.base64Decode(
        'ChxDcmVhdGVQcm9kdWN0Q2F0ZWdvcnlSZXF1ZXN0EhIKBG5hbWUYASABKAlSBG5hbWU=');

@$core.Deprecated('Use createProductCategoryResponseDescriptor instead')
const CreateProductCategoryResponse$json = {
  '1': 'CreateProductCategoryResponse',
  '2': [
    {
      '1': 'category',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.ProductCategory',
      '10': 'category'
    },
  ],
};

/// Descriptor for `CreateProductCategoryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createProductCategoryResponseDescriptor =
    $convert.base64Decode(
        'Ch1DcmVhdGVQcm9kdWN0Q2F0ZWdvcnlSZXNwb25zZRIzCghjYXRlZ29yeRgBIAEoCzIXLnBvcy'
        '52MS5Qcm9kdWN0Q2F0ZWdvcnlSCGNhdGVnb3J5');

@$core.Deprecated('Use updateProductCategoryRequestDescriptor instead')
const UpdateProductCategoryRequest$json = {
  '1': 'UpdateProductCategoryRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `UpdateProductCategoryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateProductCategoryRequestDescriptor =
    $convert.base64Decode(
        'ChxVcGRhdGVQcm9kdWN0Q2F0ZWdvcnlSZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZBISCgRuYW1lGA'
        'IgASgJUgRuYW1l');

@$core.Deprecated('Use updateProductCategoryResponseDescriptor instead')
const UpdateProductCategoryResponse$json = {
  '1': 'UpdateProductCategoryResponse',
  '2': [
    {
      '1': 'category',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.ProductCategory',
      '10': 'category'
    },
  ],
};

/// Descriptor for `UpdateProductCategoryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateProductCategoryResponseDescriptor =
    $convert.base64Decode(
        'Ch1VcGRhdGVQcm9kdWN0Q2F0ZWdvcnlSZXNwb25zZRIzCghjYXRlZ29yeRgBIAEoCzIXLnBvcy'
        '52MS5Qcm9kdWN0Q2F0ZWdvcnlSCGNhdGVnb3J5');

@$core.Deprecated('Use previewDeleteProductCategoryRequestDescriptor instead')
const PreviewDeleteProductCategoryRequest$json = {
  '1': 'PreviewDeleteProductCategoryRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `PreviewDeleteProductCategoryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List previewDeleteProductCategoryRequestDescriptor =
    $convert.base64Decode(
        'CiNQcmV2aWV3RGVsZXRlUHJvZHVjdENhdGVnb3J5UmVxdWVzdBIOCgJpZBgBIAEoCVICaWQ=');

@$core.Deprecated('Use previewDeleteProductCategoryResponseDescriptor instead')
const PreviewDeleteProductCategoryResponse$json = {
  '1': 'PreviewDeleteProductCategoryResponse',
  '2': [
    {
      '1': 'affected_products',
      '3': 1,
      '4': 1,
      '5': 5,
      '10': 'affectedProducts'
    },
    {
      '1': 'affected_discounts',
      '3': 2,
      '4': 1,
      '5': 5,
      '10': 'affectedDiscounts'
    },
  ],
};

/// Descriptor for `PreviewDeleteProductCategoryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List previewDeleteProductCategoryResponseDescriptor =
    $convert.base64Decode(
        'CiRQcmV2aWV3RGVsZXRlUHJvZHVjdENhdGVnb3J5UmVzcG9uc2USKwoRYWZmZWN0ZWRfcHJvZH'
        'VjdHMYASABKAVSEGFmZmVjdGVkUHJvZHVjdHMSLQoSYWZmZWN0ZWRfZGlzY291bnRzGAIgASgF'
        'UhFhZmZlY3RlZERpc2NvdW50cw==');

@$core.Deprecated('Use deleteProductCategoryRequestDescriptor instead')
const DeleteProductCategoryRequest$json = {
  '1': 'DeleteProductCategoryRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `DeleteProductCategoryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteProductCategoryRequestDescriptor =
    $convert.base64Decode(
        'ChxEZWxldGVQcm9kdWN0Q2F0ZWdvcnlSZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZA==');

@$core.Deprecated('Use deleteProductCategoryResponseDescriptor instead')
const DeleteProductCategoryResponse$json = {
  '1': 'DeleteProductCategoryResponse',
  '2': [
    {
      '1': 'affected_products',
      '3': 1,
      '4': 1,
      '5': 5,
      '10': 'affectedProducts'
    },
    {
      '1': 'deactivated_discounts',
      '3': 2,
      '4': 1,
      '5': 5,
      '10': 'deactivatedDiscounts'
    },
  ],
};

/// Descriptor for `DeleteProductCategoryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteProductCategoryResponseDescriptor =
    $convert.base64Decode(
        'Ch1EZWxldGVQcm9kdWN0Q2F0ZWdvcnlSZXNwb25zZRIrChFhZmZlY3RlZF9wcm9kdWN0cxgBIA'
        'EoBVIQYWZmZWN0ZWRQcm9kdWN0cxIzChVkZWFjdGl2YXRlZF9kaXNjb3VudHMYAiABKAVSFGRl'
        'YWN0aXZhdGVkRGlzY291bnRz');

@$core.Deprecated('Use reorderProductCategoriesRequestDescriptor instead')
const ReorderProductCategoriesRequest$json = {
  '1': 'ReorderProductCategoriesRequest',
  '2': [
    {'1': 'ids', '3': 1, '4': 3, '5': 9, '10': 'ids'},
  ],
};

/// Descriptor for `ReorderProductCategoriesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reorderProductCategoriesRequestDescriptor =
    $convert.base64Decode(
        'Ch9SZW9yZGVyUHJvZHVjdENhdGVnb3JpZXNSZXF1ZXN0EhAKA2lkcxgBIAMoCVIDaWRz');

@$core.Deprecated('Use reorderProductCategoriesResponseDescriptor instead')
const ReorderProductCategoriesResponse$json = {
  '1': 'ReorderProductCategoriesResponse',
};

/// Descriptor for `ReorderProductCategoriesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reorderProductCategoriesResponseDescriptor =
    $convert.base64Decode('CiBSZW9yZGVyUHJvZHVjdENhdGVnb3JpZXNSZXNwb25zZQ==');

@$core.Deprecated('Use addStockRequestDescriptor instead')
const AddStockRequest$json = {
  '1': 'AddStockRequest',
  '2': [
    {'1': 'product_id', '3': 1, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'quantity', '3': 2, '4': 1, '5': 5, '10': 'quantity'},
    {'1': 'note', '3': 3, '4': 1, '5': 9, '10': 'note'},
  ],
};

/// Descriptor for `AddStockRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addStockRequestDescriptor = $convert.base64Decode(
    'Cg9BZGRTdG9ja1JlcXVlc3QSHQoKcHJvZHVjdF9pZBgBIAEoCVIJcHJvZHVjdElkEhoKCHF1YW'
    '50aXR5GAIgASgFUghxdWFudGl0eRISCgRub3RlGAMgASgJUgRub3Rl');

@$core.Deprecated('Use addStockResponseDescriptor instead')
const AddStockResponse$json = {
  '1': 'AddStockResponse',
  '2': [
    {
      '1': 'product',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Product',
      '10': 'product'
    },
    {
      '1': 'movement',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.StockMovement',
      '10': 'movement'
    },
  ],
};

/// Descriptor for `AddStockResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addStockResponseDescriptor = $convert.base64Decode(
    'ChBBZGRTdG9ja1Jlc3BvbnNlEikKB3Byb2R1Y3QYASABKAsyDy5wb3MudjEuUHJvZHVjdFIHcH'
    'JvZHVjdBIxCghtb3ZlbWVudBgCIAEoCzIVLnBvcy52MS5TdG9ja01vdmVtZW50Ughtb3ZlbWVu'
    'dA==');

@$core.Deprecated('Use adjustStockRequestDescriptor instead')
const AdjustStockRequest$json = {
  '1': 'AdjustStockRequest',
  '2': [
    {'1': 'product_id', '3': 1, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'new_quantity', '3': 2, '4': 1, '5': 5, '10': 'newQuantity'},
    {'1': 'note', '3': 3, '4': 1, '5': 9, '10': 'note'},
  ],
};

/// Descriptor for `AdjustStockRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adjustStockRequestDescriptor = $convert.base64Decode(
    'ChJBZGp1c3RTdG9ja1JlcXVlc3QSHQoKcHJvZHVjdF9pZBgBIAEoCVIJcHJvZHVjdElkEiEKDG'
    '5ld19xdWFudGl0eRgCIAEoBVILbmV3UXVhbnRpdHkSEgoEbm90ZRgDIAEoCVIEbm90ZQ==');

@$core.Deprecated('Use adjustStockResponseDescriptor instead')
const AdjustStockResponse$json = {
  '1': 'AdjustStockResponse',
  '2': [
    {
      '1': 'product',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Product',
      '10': 'product'
    },
    {
      '1': 'movement',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.StockMovement',
      '10': 'movement'
    },
  ],
};

/// Descriptor for `AdjustStockResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adjustStockResponseDescriptor = $convert.base64Decode(
    'ChNBZGp1c3RTdG9ja1Jlc3BvbnNlEikKB3Byb2R1Y3QYASABKAsyDy5wb3MudjEuUHJvZHVjdF'
    'IHcHJvZHVjdBIxCghtb3ZlbWVudBgCIAEoCzIVLnBvcy52MS5TdG9ja01vdmVtZW50Ughtb3Zl'
    'bWVudA==');

@$core.Deprecated('Use updateStockSettingsRequestDescriptor instead')
const UpdateStockSettingsRequest$json = {
  '1': 'UpdateStockSettingsRequest',
  '2': [
    {'1': 'product_id', '3': 1, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'track_stock', '3': 2, '4': 1, '5': 8, '10': 'trackStock'},
    {
      '1': 'low_stock_threshold',
      '3': 3,
      '4': 1,
      '5': 5,
      '10': 'lowStockThreshold'
    },
    {'1': 'initial_stock', '3': 4, '4': 1, '5': 5, '10': 'initialStock'},
  ],
};

/// Descriptor for `UpdateStockSettingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateStockSettingsRequestDescriptor = $convert.base64Decode(
    'ChpVcGRhdGVTdG9ja1NldHRpbmdzUmVxdWVzdBIdCgpwcm9kdWN0X2lkGAEgASgJUglwcm9kdW'
    'N0SWQSHwoLdHJhY2tfc3RvY2sYAiABKAhSCnRyYWNrU3RvY2sSLgoTbG93X3N0b2NrX3RocmVz'
    'aG9sZBgDIAEoBVIRbG93U3RvY2tUaHJlc2hvbGQSIwoNaW5pdGlhbF9zdG9jaxgEIAEoBVIMaW'
    '5pdGlhbFN0b2Nr');

@$core.Deprecated('Use updateStockSettingsResponseDescriptor instead')
const UpdateStockSettingsResponse$json = {
  '1': 'UpdateStockSettingsResponse',
  '2': [
    {
      '1': 'product',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Product',
      '10': 'product'
    },
  ],
};

/// Descriptor for `UpdateStockSettingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateStockSettingsResponseDescriptor =
    $convert.base64Decode(
        'ChtVcGRhdGVTdG9ja1NldHRpbmdzUmVzcG9uc2USKQoHcHJvZHVjdBgBIAEoCzIPLnBvcy52MS'
        '5Qcm9kdWN0Ugdwcm9kdWN0');

@$core.Deprecated('Use listStockMovementsRequestDescriptor instead')
const ListStockMovementsRequest$json = {
  '1': 'ListStockMovementsRequest',
  '2': [
    {'1': 'product_id', '3': 1, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'limit', '3': 2, '4': 1, '5': 5, '10': 'limit'},
    {'1': 'cursor', '3': 3, '4': 1, '5': 9, '10': 'cursor'},
  ],
};

/// Descriptor for `ListStockMovementsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listStockMovementsRequestDescriptor =
    $convert.base64Decode(
        'ChlMaXN0U3RvY2tNb3ZlbWVudHNSZXF1ZXN0Eh0KCnByb2R1Y3RfaWQYASABKAlSCXByb2R1Y3'
        'RJZBIUCgVsaW1pdBgCIAEoBVIFbGltaXQSFgoGY3Vyc29yGAMgASgJUgZjdXJzb3I=');

@$core.Deprecated('Use listStockMovementsResponseDescriptor instead')
const ListStockMovementsResponse$json = {
  '1': 'ListStockMovementsResponse',
  '2': [
    {
      '1': 'movements',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.StockMovement',
      '10': 'movements'
    },
    {'1': 'next_cursor', '3': 2, '4': 1, '5': 9, '10': 'nextCursor'},
  ],
};

/// Descriptor for `ListStockMovementsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listStockMovementsResponseDescriptor =
    $convert.base64Decode(
        'ChpMaXN0U3RvY2tNb3ZlbWVudHNSZXNwb25zZRIzCgltb3ZlbWVudHMYASADKAsyFS5wb3Mudj'
        'EuU3RvY2tNb3ZlbWVudFIJbW92ZW1lbnRzEh8KC25leHRfY3Vyc29yGAIgASgJUgpuZXh0Q3Vy'
        'c29y');

const $core.Map<$core.String, $core.dynamic> ProductServiceBase$json = {
  '1': 'ProductService',
  '2': [
    {
      '1': 'CreateProduct',
      '2': '.pos.v1.CreateProductRequest',
      '3': '.pos.v1.CreateProductResponse'
    },
    {
      '1': 'ListProducts',
      '2': '.pos.v1.ListProductsRequest',
      '3': '.pos.v1.ListProductsResponse'
    },
    {
      '1': 'UpdateProduct',
      '2': '.pos.v1.UpdateProductRequest',
      '3': '.pos.v1.UpdateProductResponse'
    },
    {
      '1': 'ArchiveProduct',
      '2': '.pos.v1.ArchiveProductRequest',
      '3': '.pos.v1.ArchiveProductResponse'
    },
    {
      '1': 'RestoreProduct',
      '2': '.pos.v1.RestoreProductRequest',
      '3': '.pos.v1.RestoreProductResponse'
    },
    {
      '1': 'ListProductCategories',
      '2': '.pos.v1.ListProductCategoriesRequest',
      '3': '.pos.v1.ListProductCategoriesResponse'
    },
    {
      '1': 'CreateProductCategory',
      '2': '.pos.v1.CreateProductCategoryRequest',
      '3': '.pos.v1.CreateProductCategoryResponse'
    },
    {
      '1': 'UpdateProductCategory',
      '2': '.pos.v1.UpdateProductCategoryRequest',
      '3': '.pos.v1.UpdateProductCategoryResponse'
    },
    {
      '1': 'PreviewDeleteProductCategory',
      '2': '.pos.v1.PreviewDeleteProductCategoryRequest',
      '3': '.pos.v1.PreviewDeleteProductCategoryResponse'
    },
    {
      '1': 'DeleteProductCategory',
      '2': '.pos.v1.DeleteProductCategoryRequest',
      '3': '.pos.v1.DeleteProductCategoryResponse'
    },
    {
      '1': 'ReorderProductCategories',
      '2': '.pos.v1.ReorderProductCategoriesRequest',
      '3': '.pos.v1.ReorderProductCategoriesResponse'
    },
    {
      '1': 'AddStock',
      '2': '.pos.v1.AddStockRequest',
      '3': '.pos.v1.AddStockResponse'
    },
    {
      '1': 'AdjustStock',
      '2': '.pos.v1.AdjustStockRequest',
      '3': '.pos.v1.AdjustStockResponse'
    },
    {
      '1': 'UpdateStockSettings',
      '2': '.pos.v1.UpdateStockSettingsRequest',
      '3': '.pos.v1.UpdateStockSettingsResponse'
    },
    {
      '1': 'ListStockMovements',
      '2': '.pos.v1.ListStockMovementsRequest',
      '3': '.pos.v1.ListStockMovementsResponse'
    },
  ],
};

@$core.Deprecated('Use productServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    ProductServiceBase$messageJson = {
  '.pos.v1.CreateProductRequest': CreateProductRequest$json,
  '.pos.v1.CreateProductResponse': CreateProductResponse$json,
  '.pos.v1.Product': Product$json,
  '.pos.v1.ListProductsRequest': ListProductsRequest$json,
  '.pos.v1.ListProductsResponse': ListProductsResponse$json,
  '.pos.v1.UpdateProductRequest': UpdateProductRequest$json,
  '.pos.v1.UpdateProductResponse': UpdateProductResponse$json,
  '.pos.v1.ArchiveProductRequest': ArchiveProductRequest$json,
  '.pos.v1.ArchiveProductResponse': ArchiveProductResponse$json,
  '.pos.v1.RestoreProductRequest': RestoreProductRequest$json,
  '.pos.v1.RestoreProductResponse': RestoreProductResponse$json,
  '.pos.v1.ListProductCategoriesRequest': ListProductCategoriesRequest$json,
  '.pos.v1.ListProductCategoriesResponse': ListProductCategoriesResponse$json,
  '.pos.v1.ProductCategory': ProductCategory$json,
  '.pos.v1.CreateProductCategoryRequest': CreateProductCategoryRequest$json,
  '.pos.v1.CreateProductCategoryResponse': CreateProductCategoryResponse$json,
  '.pos.v1.UpdateProductCategoryRequest': UpdateProductCategoryRequest$json,
  '.pos.v1.UpdateProductCategoryResponse': UpdateProductCategoryResponse$json,
  '.pos.v1.PreviewDeleteProductCategoryRequest':
      PreviewDeleteProductCategoryRequest$json,
  '.pos.v1.PreviewDeleteProductCategoryResponse':
      PreviewDeleteProductCategoryResponse$json,
  '.pos.v1.DeleteProductCategoryRequest': DeleteProductCategoryRequest$json,
  '.pos.v1.DeleteProductCategoryResponse': DeleteProductCategoryResponse$json,
  '.pos.v1.ReorderProductCategoriesRequest':
      ReorderProductCategoriesRequest$json,
  '.pos.v1.ReorderProductCategoriesResponse':
      ReorderProductCategoriesResponse$json,
  '.pos.v1.AddStockRequest': AddStockRequest$json,
  '.pos.v1.AddStockResponse': AddStockResponse$json,
  '.pos.v1.StockMovement': StockMovement$json,
  '.pos.v1.AdjustStockRequest': AdjustStockRequest$json,
  '.pos.v1.AdjustStockResponse': AdjustStockResponse$json,
  '.pos.v1.UpdateStockSettingsRequest': UpdateStockSettingsRequest$json,
  '.pos.v1.UpdateStockSettingsResponse': UpdateStockSettingsResponse$json,
  '.pos.v1.ListStockMovementsRequest': ListStockMovementsRequest$json,
  '.pos.v1.ListStockMovementsResponse': ListStockMovementsResponse$json,
};

/// Descriptor for `ProductService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List productServiceDescriptor = $convert.base64Decode(
    'Cg5Qcm9kdWN0U2VydmljZRJMCg1DcmVhdGVQcm9kdWN0EhwucG9zLnYxLkNyZWF0ZVByb2R1Y3'
    'RSZXF1ZXN0Gh0ucG9zLnYxLkNyZWF0ZVByb2R1Y3RSZXNwb25zZRJJCgxMaXN0UHJvZHVjdHMS'
    'Gy5wb3MudjEuTGlzdFByb2R1Y3RzUmVxdWVzdBocLnBvcy52MS5MaXN0UHJvZHVjdHNSZXNwb2'
    '5zZRJMCg1VcGRhdGVQcm9kdWN0EhwucG9zLnYxLlVwZGF0ZVByb2R1Y3RSZXF1ZXN0Gh0ucG9z'
    'LnYxLlVwZGF0ZVByb2R1Y3RSZXNwb25zZRJPCg5BcmNoaXZlUHJvZHVjdBIdLnBvcy52MS5Bcm'
    'NoaXZlUHJvZHVjdFJlcXVlc3QaHi5wb3MudjEuQXJjaGl2ZVByb2R1Y3RSZXNwb25zZRJPCg5S'
    'ZXN0b3JlUHJvZHVjdBIdLnBvcy52MS5SZXN0b3JlUHJvZHVjdFJlcXVlc3QaHi5wb3MudjEuUm'
    'VzdG9yZVByb2R1Y3RSZXNwb25zZRJkChVMaXN0UHJvZHVjdENhdGVnb3JpZXMSJC5wb3MudjEu'
    'TGlzdFByb2R1Y3RDYXRlZ29yaWVzUmVxdWVzdBolLnBvcy52MS5MaXN0UHJvZHVjdENhdGVnb3'
    'JpZXNSZXNwb25zZRJkChVDcmVhdGVQcm9kdWN0Q2F0ZWdvcnkSJC5wb3MudjEuQ3JlYXRlUHJv'
    'ZHVjdENhdGVnb3J5UmVxdWVzdBolLnBvcy52MS5DcmVhdGVQcm9kdWN0Q2F0ZWdvcnlSZXNwb2'
    '5zZRJkChVVcGRhdGVQcm9kdWN0Q2F0ZWdvcnkSJC5wb3MudjEuVXBkYXRlUHJvZHVjdENhdGVn'
    'b3J5UmVxdWVzdBolLnBvcy52MS5VcGRhdGVQcm9kdWN0Q2F0ZWdvcnlSZXNwb25zZRJ5ChxQcm'
    'V2aWV3RGVsZXRlUHJvZHVjdENhdGVnb3J5EisucG9zLnYxLlByZXZpZXdEZWxldGVQcm9kdWN0'
    'Q2F0ZWdvcnlSZXF1ZXN0GiwucG9zLnYxLlByZXZpZXdEZWxldGVQcm9kdWN0Q2F0ZWdvcnlSZX'
    'Nwb25zZRJkChVEZWxldGVQcm9kdWN0Q2F0ZWdvcnkSJC5wb3MudjEuRGVsZXRlUHJvZHVjdENh'
    'dGVnb3J5UmVxdWVzdBolLnBvcy52MS5EZWxldGVQcm9kdWN0Q2F0ZWdvcnlSZXNwb25zZRJtCh'
    'hSZW9yZGVyUHJvZHVjdENhdGVnb3JpZXMSJy5wb3MudjEuUmVvcmRlclByb2R1Y3RDYXRlZ29y'
    'aWVzUmVxdWVzdBooLnBvcy52MS5SZW9yZGVyUHJvZHVjdENhdGVnb3JpZXNSZXNwb25zZRI9Cg'
    'hBZGRTdG9jaxIXLnBvcy52MS5BZGRTdG9ja1JlcXVlc3QaGC5wb3MudjEuQWRkU3RvY2tSZXNw'
    'b25zZRJGCgtBZGp1c3RTdG9jaxIaLnBvcy52MS5BZGp1c3RTdG9ja1JlcXVlc3QaGy5wb3Mudj'
    'EuQWRqdXN0U3RvY2tSZXNwb25zZRJeChNVcGRhdGVTdG9ja1NldHRpbmdzEiIucG9zLnYxLlVw'
    'ZGF0ZVN0b2NrU2V0dGluZ3NSZXF1ZXN0GiMucG9zLnYxLlVwZGF0ZVN0b2NrU2V0dGluZ3NSZX'
    'Nwb25zZRJbChJMaXN0U3RvY2tNb3ZlbWVudHMSIS5wb3MudjEuTGlzdFN0b2NrTW92ZW1lbnRz'
    'UmVxdWVzdBoiLnBvcy52MS5MaXN0U3RvY2tNb3ZlbWVudHNSZXNwb25zZQ==');
