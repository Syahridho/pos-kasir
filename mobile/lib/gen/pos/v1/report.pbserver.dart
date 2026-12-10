// This is a generated file - do not edit.
//
// Generated from pos/v1/report.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'report.pb.dart' as $1;
import 'report.pbjson.dart';

export 'report.pb.dart';

abstract class ReportServiceBase extends $pb.GeneratedService {
  $async.Future<$1.ListSalesResponse> listSales(
      $pb.ServerContext ctx, $1.ListSalesRequest request);
  $async.Future<$1.GetSalesDetailResponse> getSalesDetail(
      $pb.ServerContext ctx, $1.GetSalesDetailRequest request);
  $async.Future<$1.GetSalesReportResponse> getSalesReport(
      $pb.ServerContext ctx, $1.GetSalesReportRequest request);
  $async.Future<$1.ExportSalesReportResponse> exportSalesReport(
      $pb.ServerContext ctx, $1.ExportSalesReportRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'ListSales':
        return $1.ListSalesRequest();
      case 'GetSalesDetail':
        return $1.GetSalesDetailRequest();
      case 'GetSalesReport':
        return $1.GetSalesReportRequest();
      case 'ExportSalesReport':
        return $1.ExportSalesReportRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'ListSales':
        return listSales(ctx, request as $1.ListSalesRequest);
      case 'GetSalesDetail':
        return getSalesDetail(ctx, request as $1.GetSalesDetailRequest);
      case 'GetSalesReport':
        return getSalesReport(ctx, request as $1.GetSalesReportRequest);
      case 'ExportSalesReport':
        return exportSalesReport(ctx, request as $1.ExportSalesReportRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => ReportServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => ReportServiceBase$messageJson;
}
