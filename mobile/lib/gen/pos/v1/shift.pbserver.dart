// This is a generated file - do not edit.
//
// Generated from pos/v1/shift.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'shift.pb.dart' as $1;
import 'shift.pbjson.dart';

export 'shift.pb.dart';

abstract class ShiftServiceBase extends $pb.GeneratedService {
  $async.Future<$1.OpenShiftResponse> openShift(
      $pb.ServerContext ctx, $1.OpenShiftRequest request);
  $async.Future<$1.GetCurrentShiftResponse> getCurrentShift(
      $pb.ServerContext ctx, $1.GetCurrentShiftRequest request);
  $async.Future<$1.CloseShiftResponse> closeShift(
      $pb.ServerContext ctx, $1.CloseShiftRequest request);
  $async.Future<$1.CreateCashMovementResponse> createCashMovement(
      $pb.ServerContext ctx, $1.CreateCashMovementRequest request);
  $async.Future<$1.ListShiftsResponse> listShifts(
      $pb.ServerContext ctx, $1.ListShiftsRequest request);
  $async.Future<$1.GetShiftDetailResponse> getShiftDetail(
      $pb.ServerContext ctx, $1.GetShiftDetailRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'OpenShift':
        return $1.OpenShiftRequest();
      case 'GetCurrentShift':
        return $1.GetCurrentShiftRequest();
      case 'CloseShift':
        return $1.CloseShiftRequest();
      case 'CreateCashMovement':
        return $1.CreateCashMovementRequest();
      case 'ListShifts':
        return $1.ListShiftsRequest();
      case 'GetShiftDetail':
        return $1.GetShiftDetailRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'OpenShift':
        return openShift(ctx, request as $1.OpenShiftRequest);
      case 'GetCurrentShift':
        return getCurrentShift(ctx, request as $1.GetCurrentShiftRequest);
      case 'CloseShift':
        return closeShift(ctx, request as $1.CloseShiftRequest);
      case 'CreateCashMovement':
        return createCashMovement(ctx, request as $1.CreateCashMovementRequest);
      case 'ListShifts':
        return listShifts(ctx, request as $1.ListShiftsRequest);
      case 'GetShiftDetail':
        return getShiftDetail(ctx, request as $1.GetShiftDetailRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => ShiftServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => ShiftServiceBase$messageJson;
}
