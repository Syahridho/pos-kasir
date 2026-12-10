// This is a generated file - do not edit.
//
// Generated from pos/v1/sales_monitor.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'sales_monitor.pb.dart' as $1;
import 'sales_monitor.pbjson.dart';

export 'sales_monitor.pb.dart';

abstract class SalesMonitorServiceBase extends $pb.GeneratedService {
  $async.Future<$1.GetTodaySummaryResponse> getTodaySummary(
      $pb.ServerContext ctx, $1.GetTodaySummaryRequest request);
  $async.Future<$1.ListRecentSalesResponse> listRecentSales(
      $pb.ServerContext ctx, $1.ListRecentSalesRequest request);
  $async.Future<$1.StreamSalesResponse> streamSales(
      $pb.ServerContext ctx, $1.StreamSalesRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'GetTodaySummary':
        return $1.GetTodaySummaryRequest();
      case 'ListRecentSales':
        return $1.ListRecentSalesRequest();
      case 'StreamSales':
        return $1.StreamSalesRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'GetTodaySummary':
        return getTodaySummary(ctx, request as $1.GetTodaySummaryRequest);
      case 'ListRecentSales':
        return listRecentSales(ctx, request as $1.ListRecentSalesRequest);
      case 'StreamSales':
        return streamSales(ctx, request as $1.StreamSalesRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json =>
      SalesMonitorServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => SalesMonitorServiceBase$messageJson;
}
