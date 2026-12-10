// This is a generated file - do not edit.
//
// Generated from pos/v1/employee.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'employee.pb.dart' as $0;
import 'employee.pbjson.dart';

export 'employee.pb.dart';

abstract class EmployeeServiceBase extends $pb.GeneratedService {
  $async.Future<$0.GetMeResponse> getMe(
      $pb.ServerContext ctx, $0.GetMeRequest request);
  $async.Future<$0.ListEmployeesResponse> listEmployees(
      $pb.ServerContext ctx, $0.ListEmployeesRequest request);
  $async.Future<$0.CreateEmployeeResponse> createEmployee(
      $pb.ServerContext ctx, $0.CreateEmployeeRequest request);
  $async.Future<$0.UpdateEmployeeResponse> updateEmployee(
      $pb.ServerContext ctx, $0.UpdateEmployeeRequest request);
  $async.Future<$0.RemoveEmployeeResponse> removeEmployee(
      $pb.ServerContext ctx, $0.RemoveEmployeeRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'GetMe':
        return $0.GetMeRequest();
      case 'ListEmployees':
        return $0.ListEmployeesRequest();
      case 'CreateEmployee':
        return $0.CreateEmployeeRequest();
      case 'UpdateEmployee':
        return $0.UpdateEmployeeRequest();
      case 'RemoveEmployee':
        return $0.RemoveEmployeeRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'GetMe':
        return getMe(ctx, request as $0.GetMeRequest);
      case 'ListEmployees':
        return listEmployees(ctx, request as $0.ListEmployeesRequest);
      case 'CreateEmployee':
        return createEmployee(ctx, request as $0.CreateEmployeeRequest);
      case 'UpdateEmployee':
        return updateEmployee(ctx, request as $0.UpdateEmployeeRequest);
      case 'RemoveEmployee':
        return removeEmployee(ctx, request as $0.RemoveEmployeeRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => EmployeeServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => EmployeeServiceBase$messageJson;
}
