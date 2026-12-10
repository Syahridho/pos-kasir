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

import 'package:protobuf/protobuf.dart' as $pb;

import 'sale.pb.dart' as $0;
import 'sale.pbjson.dart';

export 'sale.pb.dart';

abstract class SaleServiceBase extends $pb.GeneratedService {
  $async.Future<$0.CreateSaleResponse> createSale(
      $pb.ServerContext ctx, $0.CreateSaleRequest request);
  $async.Future<$0.GetReceiptResponse> getReceipt(
      $pb.ServerContext ctx, $0.GetReceiptRequest request);
  $async.Future<$0.GetStoreReceiptSettingsResponse> getStoreReceiptSettings(
      $pb.ServerContext ctx, $0.GetStoreReceiptSettingsRequest request);
  $async.Future<$0.UpdateStoreReceiptSettingsResponse>
      updateStoreReceiptSettings(
          $pb.ServerContext ctx, $0.UpdateStoreReceiptSettingsRequest request);
  $async.Future<$0.GetQrisSettingsResponse> getQrisSettings(
      $pb.ServerContext ctx, $0.GetQrisSettingsRequest request);
  $async.Future<$0.UpdateQrisSettingsResponse> updateQrisSettings(
      $pb.ServerContext ctx, $0.UpdateQrisSettingsRequest request);
  $async.Future<$0.CreateQrisPaymentResponse> createQrisPayment(
      $pb.ServerContext ctx, $0.CreateQrisPaymentRequest request);
  $async.Future<$0.CreateSaleResponse> confirmQrisPayment(
      $pb.ServerContext ctx, $0.ConfirmQrisPaymentRequest request);
  $async.Future<$0.GetStockFeatureSettingResponse> getStockFeatureSetting(
      $pb.ServerContext ctx, $0.GetStockFeatureSettingRequest request);
  $async.Future<$0.UpdateStockFeatureSettingResponse> updateStockFeatureSetting(
      $pb.ServerContext ctx, $0.UpdateStockFeatureSettingRequest request);
  $async.Future<$0.VoidSaleResponse> voidSale(
      $pb.ServerContext ctx, $0.VoidSaleRequest request);
  $async.Future<$0.GetVoidSettingsResponse> getVoidSettings(
      $pb.ServerContext ctx, $0.GetVoidSettingsRequest request);
  $async.Future<$0.SetVoidPinResponse> setVoidPin(
      $pb.ServerContext ctx, $0.SetVoidPinRequest request);
  $async.Future<$0.UpdateVoidSettingsResponse> updateVoidSettings(
      $pb.ServerContext ctx, $0.UpdateVoidSettingsRequest request);
  $async.Future<$0.SyncOfflineSalesResponse> syncOfflineSales(
      $pb.ServerContext ctx, $0.SyncOfflineSalesRequest request);
  $async.Future<$0.MarkSaleReviewedResponse> markSaleReviewed(
      $pb.ServerContext ctx, $0.MarkSaleReviewedRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'CreateSale':
        return $0.CreateSaleRequest();
      case 'GetReceipt':
        return $0.GetReceiptRequest();
      case 'GetStoreReceiptSettings':
        return $0.GetStoreReceiptSettingsRequest();
      case 'UpdateStoreReceiptSettings':
        return $0.UpdateStoreReceiptSettingsRequest();
      case 'GetQrisSettings':
        return $0.GetQrisSettingsRequest();
      case 'UpdateQrisSettings':
        return $0.UpdateQrisSettingsRequest();
      case 'CreateQrisPayment':
        return $0.CreateQrisPaymentRequest();
      case 'ConfirmQrisPayment':
        return $0.ConfirmQrisPaymentRequest();
      case 'GetStockFeatureSetting':
        return $0.GetStockFeatureSettingRequest();
      case 'UpdateStockFeatureSetting':
        return $0.UpdateStockFeatureSettingRequest();
      case 'VoidSale':
        return $0.VoidSaleRequest();
      case 'GetVoidSettings':
        return $0.GetVoidSettingsRequest();
      case 'SetVoidPin':
        return $0.SetVoidPinRequest();
      case 'UpdateVoidSettings':
        return $0.UpdateVoidSettingsRequest();
      case 'SyncOfflineSales':
        return $0.SyncOfflineSalesRequest();
      case 'MarkSaleReviewed':
        return $0.MarkSaleReviewedRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'CreateSale':
        return createSale(ctx, request as $0.CreateSaleRequest);
      case 'GetReceipt':
        return getReceipt(ctx, request as $0.GetReceiptRequest);
      case 'GetStoreReceiptSettings':
        return getStoreReceiptSettings(
            ctx, request as $0.GetStoreReceiptSettingsRequest);
      case 'UpdateStoreReceiptSettings':
        return updateStoreReceiptSettings(
            ctx, request as $0.UpdateStoreReceiptSettingsRequest);
      case 'GetQrisSettings':
        return getQrisSettings(ctx, request as $0.GetQrisSettingsRequest);
      case 'UpdateQrisSettings':
        return updateQrisSettings(ctx, request as $0.UpdateQrisSettingsRequest);
      case 'CreateQrisPayment':
        return createQrisPayment(ctx, request as $0.CreateQrisPaymentRequest);
      case 'ConfirmQrisPayment':
        return confirmQrisPayment(ctx, request as $0.ConfirmQrisPaymentRequest);
      case 'GetStockFeatureSetting':
        return getStockFeatureSetting(
            ctx, request as $0.GetStockFeatureSettingRequest);
      case 'UpdateStockFeatureSetting':
        return updateStockFeatureSetting(
            ctx, request as $0.UpdateStockFeatureSettingRequest);
      case 'VoidSale':
        return voidSale(ctx, request as $0.VoidSaleRequest);
      case 'GetVoidSettings':
        return getVoidSettings(ctx, request as $0.GetVoidSettingsRequest);
      case 'SetVoidPin':
        return setVoidPin(ctx, request as $0.SetVoidPinRequest);
      case 'UpdateVoidSettings':
        return updateVoidSettings(ctx, request as $0.UpdateVoidSettingsRequest);
      case 'SyncOfflineSales':
        return syncOfflineSales(ctx, request as $0.SyncOfflineSalesRequest);
      case 'MarkSaleReviewed':
        return markSaleReviewed(ctx, request as $0.MarkSaleReviewedRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => SaleServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => SaleServiceBase$messageJson;
}
