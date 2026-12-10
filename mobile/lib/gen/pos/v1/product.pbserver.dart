// This is a generated file - do not edit.
//
// Generated from pos/v1/product.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'product.pb.dart' as $0;
import 'product.pbjson.dart';

export 'product.pb.dart';

abstract class ProductServiceBase extends $pb.GeneratedService {
  $async.Future<$0.CreateProductResponse> createProduct(
      $pb.ServerContext ctx, $0.CreateProductRequest request);
  $async.Future<$0.ListProductsResponse> listProducts(
      $pb.ServerContext ctx, $0.ListProductsRequest request);
  $async.Future<$0.UpdateProductResponse> updateProduct(
      $pb.ServerContext ctx, $0.UpdateProductRequest request);
  $async.Future<$0.ArchiveProductResponse> archiveProduct(
      $pb.ServerContext ctx, $0.ArchiveProductRequest request);
  $async.Future<$0.RestoreProductResponse> restoreProduct(
      $pb.ServerContext ctx, $0.RestoreProductRequest request);
  $async.Future<$0.ListProductCategoriesResponse> listProductCategories(
      $pb.ServerContext ctx, $0.ListProductCategoriesRequest request);
  $async.Future<$0.CreateProductCategoryResponse> createProductCategory(
      $pb.ServerContext ctx, $0.CreateProductCategoryRequest request);
  $async.Future<$0.UpdateProductCategoryResponse> updateProductCategory(
      $pb.ServerContext ctx, $0.UpdateProductCategoryRequest request);
  $async.Future<$0.PreviewDeleteProductCategoryResponse>
      previewDeleteProductCategory($pb.ServerContext ctx,
          $0.PreviewDeleteProductCategoryRequest request);
  $async.Future<$0.DeleteProductCategoryResponse> deleteProductCategory(
      $pb.ServerContext ctx, $0.DeleteProductCategoryRequest request);
  $async.Future<$0.ReorderProductCategoriesResponse> reorderProductCategories(
      $pb.ServerContext ctx, $0.ReorderProductCategoriesRequest request);
  $async.Future<$0.AddStockResponse> addStock(
      $pb.ServerContext ctx, $0.AddStockRequest request);
  $async.Future<$0.AdjustStockResponse> adjustStock(
      $pb.ServerContext ctx, $0.AdjustStockRequest request);
  $async.Future<$0.UpdateStockSettingsResponse> updateStockSettings(
      $pb.ServerContext ctx, $0.UpdateStockSettingsRequest request);
  $async.Future<$0.ListStockMovementsResponse> listStockMovements(
      $pb.ServerContext ctx, $0.ListStockMovementsRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'CreateProduct':
        return $0.CreateProductRequest();
      case 'ListProducts':
        return $0.ListProductsRequest();
      case 'UpdateProduct':
        return $0.UpdateProductRequest();
      case 'ArchiveProduct':
        return $0.ArchiveProductRequest();
      case 'RestoreProduct':
        return $0.RestoreProductRequest();
      case 'ListProductCategories':
        return $0.ListProductCategoriesRequest();
      case 'CreateProductCategory':
        return $0.CreateProductCategoryRequest();
      case 'UpdateProductCategory':
        return $0.UpdateProductCategoryRequest();
      case 'PreviewDeleteProductCategory':
        return $0.PreviewDeleteProductCategoryRequest();
      case 'DeleteProductCategory':
        return $0.DeleteProductCategoryRequest();
      case 'ReorderProductCategories':
        return $0.ReorderProductCategoriesRequest();
      case 'AddStock':
        return $0.AddStockRequest();
      case 'AdjustStock':
        return $0.AdjustStockRequest();
      case 'UpdateStockSettings':
        return $0.UpdateStockSettingsRequest();
      case 'ListStockMovements':
        return $0.ListStockMovementsRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'CreateProduct':
        return createProduct(ctx, request as $0.CreateProductRequest);
      case 'ListProducts':
        return listProducts(ctx, request as $0.ListProductsRequest);
      case 'UpdateProduct':
        return updateProduct(ctx, request as $0.UpdateProductRequest);
      case 'ArchiveProduct':
        return archiveProduct(ctx, request as $0.ArchiveProductRequest);
      case 'RestoreProduct':
        return restoreProduct(ctx, request as $0.RestoreProductRequest);
      case 'ListProductCategories':
        return listProductCategories(
            ctx, request as $0.ListProductCategoriesRequest);
      case 'CreateProductCategory':
        return createProductCategory(
            ctx, request as $0.CreateProductCategoryRequest);
      case 'UpdateProductCategory':
        return updateProductCategory(
            ctx, request as $0.UpdateProductCategoryRequest);
      case 'PreviewDeleteProductCategory':
        return previewDeleteProductCategory(
            ctx, request as $0.PreviewDeleteProductCategoryRequest);
      case 'DeleteProductCategory':
        return deleteProductCategory(
            ctx, request as $0.DeleteProductCategoryRequest);
      case 'ReorderProductCategories':
        return reorderProductCategories(
            ctx, request as $0.ReorderProductCategoriesRequest);
      case 'AddStock':
        return addStock(ctx, request as $0.AddStockRequest);
      case 'AdjustStock':
        return adjustStock(ctx, request as $0.AdjustStockRequest);
      case 'UpdateStockSettings':
        return updateStockSettings(
            ctx, request as $0.UpdateStockSettingsRequest);
      case 'ListStockMovements':
        return listStockMovements(ctx, request as $0.ListStockMovementsRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => ProductServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => ProductServiceBase$messageJson;
}
