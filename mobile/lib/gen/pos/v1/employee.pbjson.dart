// This is a generated file - do not edit.
//
// Generated from pos/v1/employee.proto.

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

@$core.Deprecated('Use employeeDescriptor instead')
const Employee$json = {
  '1': 'Employee',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'email', '3': 3, '4': 1, '5': 9, '10': 'email'},
    {'1': 'phone', '3': 4, '4': 1, '5': 9, '10': 'phone'},
    {'1': 'role', '3': 5, '4': 1, '5': 9, '10': 'role'},
    {'1': 'is_active', '3': 6, '4': 1, '5': 8, '10': 'isActive'},
    {'1': 'status', '3': 7, '4': 1, '5': 9, '10': 'status'},
    {'1': 'avatar_url', '3': 8, '4': 1, '5': 9, '10': 'avatarUrl'},
    {'1': 'created_at', '3': 9, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `Employee`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List employeeDescriptor = $convert.base64Decode(
    'CghFbXBsb3llZRIOCgJpZBgBIAEoCVICaWQSEgoEbmFtZRgCIAEoCVIEbmFtZRIUCgVlbWFpbB'
    'gDIAEoCVIFZW1haWwSFAoFcGhvbmUYBCABKAlSBXBob25lEhIKBHJvbGUYBSABKAlSBHJvbGUS'
    'GwoJaXNfYWN0aXZlGAYgASgIUghpc0FjdGl2ZRIWCgZzdGF0dXMYByABKAlSBnN0YXR1cxIdCg'
    'phdmF0YXJfdXJsGAggASgJUglhdmF0YXJVcmwSHQoKY3JlYXRlZF9hdBgJIAEoCVIJY3JlYXRl'
    'ZEF0');

@$core.Deprecated('Use getMeRequestDescriptor instead')
const GetMeRequest$json = {
  '1': 'GetMeRequest',
};

/// Descriptor for `GetMeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMeRequestDescriptor =
    $convert.base64Decode('CgxHZXRNZVJlcXVlc3Q=');

@$core.Deprecated('Use getMeResponseDescriptor instead')
const GetMeResponse$json = {
  '1': 'GetMeResponse',
  '2': [
    {
      '1': 'employee',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Employee',
      '10': 'employee'
    },
  ],
};

/// Descriptor for `GetMeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMeResponseDescriptor = $convert.base64Decode(
    'Cg1HZXRNZVJlc3BvbnNlEiwKCGVtcGxveWVlGAEgASgLMhAucG9zLnYxLkVtcGxveWVlUghlbX'
    'Bsb3llZQ==');

@$core.Deprecated('Use listEmployeesRequestDescriptor instead')
const ListEmployeesRequest$json = {
  '1': 'ListEmployeesRequest',
};

/// Descriptor for `ListEmployeesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listEmployeesRequestDescriptor =
    $convert.base64Decode('ChRMaXN0RW1wbG95ZWVzUmVxdWVzdA==');

@$core.Deprecated('Use listEmployeesResponseDescriptor instead')
const ListEmployeesResponse$json = {
  '1': 'ListEmployeesResponse',
  '2': [
    {
      '1': 'employees',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pos.v1.Employee',
      '10': 'employees'
    },
  ],
};

/// Descriptor for `ListEmployeesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listEmployeesResponseDescriptor = $convert.base64Decode(
    'ChVMaXN0RW1wbG95ZWVzUmVzcG9uc2USLgoJZW1wbG95ZWVzGAEgAygLMhAucG9zLnYxLkVtcG'
    'xveWVlUgllbXBsb3llZXM=');

@$core.Deprecated('Use createEmployeeRequestDescriptor instead')
const CreateEmployeeRequest$json = {
  '1': 'CreateEmployeeRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'email', '3': 2, '4': 1, '5': 9, '10': 'email'},
    {'1': 'phone', '3': 3, '4': 1, '5': 9, '10': 'phone'},
    {'1': 'role', '3': 4, '4': 1, '5': 9, '10': 'role'},
  ],
};

/// Descriptor for `CreateEmployeeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createEmployeeRequestDescriptor = $convert.base64Decode(
    'ChVDcmVhdGVFbXBsb3llZVJlcXVlc3QSEgoEbmFtZRgBIAEoCVIEbmFtZRIUCgVlbWFpbBgCIA'
    'EoCVIFZW1haWwSFAoFcGhvbmUYAyABKAlSBXBob25lEhIKBHJvbGUYBCABKAlSBHJvbGU=');

@$core.Deprecated('Use createEmployeeResponseDescriptor instead')
const CreateEmployeeResponse$json = {
  '1': 'CreateEmployeeResponse',
  '2': [
    {
      '1': 'employee',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Employee',
      '10': 'employee'
    },
  ],
};

/// Descriptor for `CreateEmployeeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createEmployeeResponseDescriptor =
    $convert.base64Decode(
        'ChZDcmVhdGVFbXBsb3llZVJlc3BvbnNlEiwKCGVtcGxveWVlGAEgASgLMhAucG9zLnYxLkVtcG'
        'xveWVlUghlbXBsb3llZQ==');

@$core.Deprecated('Use updateEmployeeRequestDescriptor instead')
const UpdateEmployeeRequest$json = {
  '1': 'UpdateEmployeeRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'phone', '3': 3, '4': 1, '5': 9, '10': 'phone'},
    {'1': 'role', '3': 4, '4': 1, '5': 9, '10': 'role'},
    {'1': 'is_active', '3': 5, '4': 1, '5': 8, '10': 'isActive'},
  ],
};

/// Descriptor for `UpdateEmployeeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateEmployeeRequestDescriptor = $convert.base64Decode(
    'ChVVcGRhdGVFbXBsb3llZVJlcXVlc3QSDgoCaWQYASABKAlSAmlkEhIKBG5hbWUYAiABKAlSBG'
    '5hbWUSFAoFcGhvbmUYAyABKAlSBXBob25lEhIKBHJvbGUYBCABKAlSBHJvbGUSGwoJaXNfYWN0'
    'aXZlGAUgASgIUghpc0FjdGl2ZQ==');

@$core.Deprecated('Use updateEmployeeResponseDescriptor instead')
const UpdateEmployeeResponse$json = {
  '1': 'UpdateEmployeeResponse',
  '2': [
    {
      '1': 'employee',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Employee',
      '10': 'employee'
    },
  ],
};

/// Descriptor for `UpdateEmployeeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateEmployeeResponseDescriptor =
    $convert.base64Decode(
        'ChZVcGRhdGVFbXBsb3llZVJlc3BvbnNlEiwKCGVtcGxveWVlGAEgASgLMhAucG9zLnYxLkVtcG'
        'xveWVlUghlbXBsb3llZQ==');

@$core.Deprecated('Use removeEmployeeRequestDescriptor instead')
const RemoveEmployeeRequest$json = {
  '1': 'RemoveEmployeeRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `RemoveEmployeeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeEmployeeRequestDescriptor = $convert
    .base64Decode('ChVSZW1vdmVFbXBsb3llZVJlcXVlc3QSDgoCaWQYASABKAlSAmlk');

@$core.Deprecated('Use removeEmployeeResponseDescriptor instead')
const RemoveEmployeeResponse$json = {
  '1': 'RemoveEmployeeResponse',
  '2': [
    {
      '1': 'employee',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pos.v1.Employee',
      '10': 'employee'
    },
  ],
};

/// Descriptor for `RemoveEmployeeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeEmployeeResponseDescriptor =
    $convert.base64Decode(
        'ChZSZW1vdmVFbXBsb3llZVJlc3BvbnNlEiwKCGVtcGxveWVlGAEgASgLMhAucG9zLnYxLkVtcG'
        'xveWVlUghlbXBsb3llZQ==');

const $core.Map<$core.String, $core.dynamic> EmployeeServiceBase$json = {
  '1': 'EmployeeService',
  '2': [
    {'1': 'GetMe', '2': '.pos.v1.GetMeRequest', '3': '.pos.v1.GetMeResponse'},
    {
      '1': 'ListEmployees',
      '2': '.pos.v1.ListEmployeesRequest',
      '3': '.pos.v1.ListEmployeesResponse'
    },
    {
      '1': 'CreateEmployee',
      '2': '.pos.v1.CreateEmployeeRequest',
      '3': '.pos.v1.CreateEmployeeResponse'
    },
    {
      '1': 'UpdateEmployee',
      '2': '.pos.v1.UpdateEmployeeRequest',
      '3': '.pos.v1.UpdateEmployeeResponse'
    },
    {
      '1': 'RemoveEmployee',
      '2': '.pos.v1.RemoveEmployeeRequest',
      '3': '.pos.v1.RemoveEmployeeResponse'
    },
  ],
};

@$core.Deprecated('Use employeeServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    EmployeeServiceBase$messageJson = {
  '.pos.v1.GetMeRequest': GetMeRequest$json,
  '.pos.v1.GetMeResponse': GetMeResponse$json,
  '.pos.v1.Employee': Employee$json,
  '.pos.v1.ListEmployeesRequest': ListEmployeesRequest$json,
  '.pos.v1.ListEmployeesResponse': ListEmployeesResponse$json,
  '.pos.v1.CreateEmployeeRequest': CreateEmployeeRequest$json,
  '.pos.v1.CreateEmployeeResponse': CreateEmployeeResponse$json,
  '.pos.v1.UpdateEmployeeRequest': UpdateEmployeeRequest$json,
  '.pos.v1.UpdateEmployeeResponse': UpdateEmployeeResponse$json,
  '.pos.v1.RemoveEmployeeRequest': RemoveEmployeeRequest$json,
  '.pos.v1.RemoveEmployeeResponse': RemoveEmployeeResponse$json,
};

/// Descriptor for `EmployeeService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List employeeServiceDescriptor = $convert.base64Decode(
    'Cg9FbXBsb3llZVNlcnZpY2USNAoFR2V0TWUSFC5wb3MudjEuR2V0TWVSZXF1ZXN0GhUucG9zLn'
    'YxLkdldE1lUmVzcG9uc2USTAoNTGlzdEVtcGxveWVlcxIcLnBvcy52MS5MaXN0RW1wbG95ZWVz'
    'UmVxdWVzdBodLnBvcy52MS5MaXN0RW1wbG95ZWVzUmVzcG9uc2USTwoOQ3JlYXRlRW1wbG95ZW'
    'USHS5wb3MudjEuQ3JlYXRlRW1wbG95ZWVSZXF1ZXN0Gh4ucG9zLnYxLkNyZWF0ZUVtcGxveWVl'
    'UmVzcG9uc2USTwoOVXBkYXRlRW1wbG95ZWUSHS5wb3MudjEuVXBkYXRlRW1wbG95ZWVSZXF1ZX'
    'N0Gh4ucG9zLnYxLlVwZGF0ZUVtcGxveWVlUmVzcG9uc2USTwoOUmVtb3ZlRW1wbG95ZWUSHS5w'
    'b3MudjEuUmVtb3ZlRW1wbG95ZWVSZXF1ZXN0Gh4ucG9zLnYxLlJlbW92ZUVtcGxveWVlUmVzcG'
    '9uc2U=');
