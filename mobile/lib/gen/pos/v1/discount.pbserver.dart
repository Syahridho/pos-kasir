// This is a generated file - do not edit.
//
// Generated from pos/v1/discount.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'discount.pb.dart' as $1;
import 'discount.pbjson.dart';

export 'discount.pb.dart';

abstract class DiscountServiceBase extends $pb.GeneratedService {
  $async.Future<$1.ListDiscountsResponse> listDiscounts(
      $pb.ServerContext ctx, $1.ListDiscountsRequest request);
  $async.Future<$1.CreateDiscountResponse> createDiscount(
      $pb.ServerContext ctx, $1.CreateDiscountRequest request);
  $async.Future<$1.UpdateDiscountResponse> updateDiscount(
      $pb.ServerContext ctx, $1.UpdateDiscountRequest request);
  $async.Future<$1.SetDiscountActiveResponse> setDiscountActive(
      $pb.ServerContext ctx, $1.SetDiscountActiveRequest request);
  $async.Future<$1.DeleteDiscountResponse> deleteDiscount(
      $pb.ServerContext ctx, $1.DeleteDiscountRequest request);
  $async.Future<$1.PreviewCartResponse> previewCart(
      $pb.ServerContext ctx, $1.PreviewCartRequest request);
  $async.Future<$1.ListAvailableDiscountsResponse> listAvailableDiscounts(
      $pb.ServerContext ctx, $1.ListAvailableDiscountsRequest request);
  $async.Future<$1.GetDiscountUsageAuditResponse> getDiscountUsageAudit(
      $pb.ServerContext ctx, $1.GetDiscountUsageAuditRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'ListDiscounts':
        return $1.ListDiscountsRequest();
      case 'CreateDiscount':
        return $1.CreateDiscountRequest();
      case 'UpdateDiscount':
        return $1.UpdateDiscountRequest();
      case 'SetDiscountActive':
        return $1.SetDiscountActiveRequest();
      case 'DeleteDiscount':
        return $1.DeleteDiscountRequest();
      case 'PreviewCart':
        return $1.PreviewCartRequest();
      case 'ListAvailableDiscounts':
        return $1.ListAvailableDiscountsRequest();
      case 'GetDiscountUsageAudit':
        return $1.GetDiscountUsageAuditRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'ListDiscounts':
        return listDiscounts(ctx, request as $1.ListDiscountsRequest);
      case 'CreateDiscount':
        return createDiscount(ctx, request as $1.CreateDiscountRequest);
      case 'UpdateDiscount':
        return updateDiscount(ctx, request as $1.UpdateDiscountRequest);
      case 'SetDiscountActive':
        return setDiscountActive(ctx, request as $1.SetDiscountActiveRequest);
      case 'DeleteDiscount':
        return deleteDiscount(ctx, request as $1.DeleteDiscountRequest);
      case 'PreviewCart':
        return previewCart(ctx, request as $1.PreviewCartRequest);
      case 'ListAvailableDiscounts':
        return listAvailableDiscounts(
            ctx, request as $1.ListAvailableDiscountsRequest);
      case 'GetDiscountUsageAudit':
        return getDiscountUsageAudit(
            ctx, request as $1.GetDiscountUsageAuditRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => DiscountServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => DiscountServiceBase$messageJson;
}
